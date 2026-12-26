# What a desktop does over D-Bus, for tests on Linux: a bar with icons, messages, and the setting for dark apps. It needs python3-gi. It
# prints what programs tell it, and chooses the third entry of the menu of each icon:
#   dbus-run-session -- python3 tools/desk.py
import sys

from gi.repository import Gio, GLib

ways = Gio.DBusNodeInfo.new_for_xml("""<node>
<interface name="org.kde.StatusNotifierWatcher"><method name="RegisterStatusNotifierItem"><arg type="s" direction="in"/></method></interface>
<interface name="org.freedesktop.Notifications">
<method name="GetCapabilities"><arg type="as" direction="out"/></method>
<method name="Notify"><arg type="s" direction="in"/><arg type="u" direction="in"/><arg type="s" direction="in"/><arg type="s" direction="in"/>
<arg type="s" direction="in"/><arg type="as" direction="in"/><arg type="a{sv}" direction="in"/><arg type="i" direction="in"/><arg type="u" direction="out"/></method>
</interface>
<interface name="org.freedesktop.portal.Settings">
<method name="Read"><arg type="s" direction="in"/><arg type="s" direction="in"/><arg type="v" direction="out"/></method>
</interface></node>""")
desk = Gio.bus_get_sync(Gio.BusType.SESSION)


def say(*all):
    print(*all, flush=True)


def ask(who, path, face, name, what, then):
    def answer(_, got):
        try:
            then(desk.call_finish(got).unpack())
        except GLib.Error as problem:
            say("problem", problem.message)
    desk.call(who, path, face, name, what, None, 0, 2000, None, answer)


def show_menu(who, path):
    menu = "com.canonical.dbusmenu"

    def got_menu(all):
        _, (_, _, entries) = all
        say("menu", [one[1].get("label", one[1].get("type")) for one in entries])
        ask(who, path, menu, "Event", GLib.Variant("(isvu)", (entries[2][0], "clicked", GLib.Variant("i", 0), 0)), lambda _: say("chosen"))
    ask(who, path, menu, "GetLayout", GLib.Variant("(iias)", (0, -1, [])), got_menu)


def called(_, who, path, face, name, what, call):
    what = what.unpack()
    if name == "RegisterStatusNotifierItem":
        call.return_value(None)

        def got_facts(all):
            facts = all[0]
            wide, high, dots = facts["IconPixmap"][0]
            say("icon", facts["Title"], facts["ToolTip"][2], wide, high, len(dots))
            show_menu(who, facts["Menu"])
        ask(who, what[0], "org.freedesktop.DBus.Properties", "GetAll", GLib.Variant("(s)", ("org.kde.StatusNotifierItem",)), got_facts)
    elif name == "GetCapabilities":
        call.return_value(GLib.Variant("(as)", (["body", "body-markup"],)))
    elif name == "Notify":
        say("message", what[0], what[1], what[3], what[4])
        call.return_value(GLib.Variant("(u)", (7,)))
    else:
        # 1 is dark.
        call.return_value(GLib.Variant("(v)", (GLib.Variant("v", GLib.Variant("u", 1)),)))


for path, way, name in [("/StatusNotifierWatcher", 0, "org.kde.StatusNotifierWatcher"), ("/org/freedesktop/Notifications", 1, "org.freedesktop.Notifications"),
                        ("/org/freedesktop/portal/desktop", 2, "org.freedesktop.portal.Desktop")]:
    desk.register_object(path, ways.interfaces[way], called, None, None)
    Gio.bus_own_name_on_connection(desk, name, 0, None, None)
GLib.timeout_add(500, lambda: say("ready"))
GLib.MainLoop().run()
