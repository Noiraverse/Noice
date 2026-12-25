//! Hands what `noice.read_out` says to the screen readers of Linux (AT-SPI) and Windows (UI Automation) through
//! AccessKit, and gives back what they ask for. Noira can't be called back, so the program asks in every frame.
#[cfg(not(windows))]
use accesskit::DeactivationHandler;
use accesskit::{
    Action, ActionData, ActionHandler, ActionRequest, ActivationHandler, HasPopup, Live, Node, NodeId, Rect, Role,
    TextPosition, TextSelection, Toggled, TreeId, TreeInfo, TreeUpdate,
};
use std::collections::HashMap;
use std::ffi::{CStr, c_char};
use std::sync::{Arc, Mutex};

const ROOT: NodeId = NodeId(1);
const SAID: NodeId = NodeId(2);
const WIDGETS: u64 = 16;
const TEXTS: u64 = 1 << 32;
const RUNS: u64 = 1 << 40;
const PARTS: u64 = 1 << 62;
const GROUPS: u64 = 1 << 33;
const DIALOG: NodeId = NodeId(3);
/// A run has fewer letters than this, because AccessKit counts the words of a run in bytes.
const RUN_LETTERS: usize = 200;

/// One run of a text box: where it begins in the text, and how many bytes each of its letters has.
struct Run {
    from: usize,
    letters: Vec<u8>,
}

/// What the helper has to remember of a widget to carry out what a screen reader asks.
struct Known {
    number: usize,
    runs: Vec<Run>,
}

#[derive(Default)]
struct Shared {
    read: String,
    title: String,
    said: String,
    said_count: u64,
    known: HashMap<u64, Known>,
    asked: Vec<String>,
    active: bool,
}

struct Handler(Arc<Mutex<Shared>>);

impl ActivationHandler for Handler {
    fn request_initial_tree(&mut self) -> Option<TreeUpdate> {
        let mut shared = self.0.lock().unwrap();
        shared.active = true;
        Some(tree_of(&mut shared))
    }
}

#[cfg(not(windows))]
impl DeactivationHandler for Handler {
    fn deactivate_accessibility(&mut self) {
        self.0.lock().unwrap().active = false;
    }
}

impl ActionHandler for Handler {
    fn do_action(&mut self, request: ActionRequest) {
        let mut shared = self.0.lock().unwrap();
        let target = request.target_node.0;
        if (RUNS..PARTS).contains(&target) {
            return;
        }
        let Some(number) = shared.known.get(&target).map(|k| k.number) else { return };
        match (request.action, request.data) {
            (Action::Focus, _) => shared.asked.push(format!("focus {number}")),
            (Action::Click, _) => shared.asked.push(format!("press {number}")),
            (Action::SetTextSelection, Some(ActionData::SetTextSelection(to))) => {
                let known = &shared.known[&target];
                let (Some(mark), Some(cursor)) = (byte_of(known, target, &to.anchor), byte_of(known, target, &to.focus))
                else {
                    return;
                };
                shared.asked.push(format!("cursor {number} {cursor} {mark}"));
            }
            _ => {}
        }
    }
}

fn run_id(widget: u64, run: usize) -> NodeId {
    NodeId(RUNS + (widget << 20) + run as u64)
}

/// Where a place that a screen reader names is in the text, in bytes.
fn byte_of(known: &Known, widget: u64, at: &TextPosition) -> Option<usize> {
    let first = run_id(widget, 0).0;
    let run = known.runs.get(at.node.0.checked_sub(first)? as usize)?;
    let letters = run.letters.get(..at.character_index.min(run.letters.len()))?;
    Some(run.from + letters.iter().map(|n| *n as usize).sum::<usize>())
}

/// The place of a byte of the text, for a screen reader.
fn place_of(runs: &[Run], widget: u64, byte: usize) -> TextPosition {
    let mut which = 0;
    for (i, run) in runs.iter().enumerate() {
        if run.from <= byte {
            which = i;
        }
    }
    let run = &runs[which];
    let mut at = run.from;
    let mut index = 0;
    for n in &run.letters {
        if at >= byte {
            break;
        }
        at += *n as usize;
        index += 1;
    }
    // The end of a line is the start of the next one, so that the cursor isn't after the line break.
    if which + 1 < runs.len() && index == run.letters.len() && index > 0 {
        return TextPosition { node: run_id(widget, which + 1), character_index: 0 };
    }
    TextPosition { node: run_id(widget, which), character_index: index }
}

/// A text as runs: one for each line, with its line break, and more for a very long line.
fn runs_of(value: &str) -> Vec<(Run, String, Vec<u8>, bool)> {
    let mut out = Vec::new();
    let mut run = Run { from: 0, letters: Vec::new() };
    let mut text = String::new();
    let mut words = Vec::new();
    let mut in_word = false;
    let mut letters = value.char_indices().peekable();
    while let Some((at, letter)) = letters.next() {
        let mut size = letter.len_utf8();
        let mut ends = letter == '\n';
        if letter == '\r' && matches!(letters.peek(), Some((_, '\n'))) {
            letters.next();
            size += 1;
            ends = true;
            text.push_str("\r\n");
        } else {
            text.push(letter);
        }
        let word = !letter.is_whitespace();
        if word && !in_word {
            words.push(run.letters.len() as u8);
        }
        in_word = word;
        run.letters.push(size as u8);
        if ends || run.letters.len() >= RUN_LETTERS {
            let next = at + size;
            out.push((
                std::mem::replace(&mut run, Run { from: next, letters: Vec::new() }),
                std::mem::take(&mut text),
                std::mem::take(&mut words),
                !ends,
            ));
            in_word = in_word && !ends;
        }
    }
    // A text box always has a last line, also an empty one, for the cursor to be in.
    out.push((run, text, words, false));
    out
}

fn plain(part: &str) -> String {
    if !part.contains('\\') {
        return part.to_string();
    }
    let mut out = String::with_capacity(part.len());
    let mut letters = part.chars();
    while let Some(letter) = letters.next() {
        if letter != '\\' {
            out.push(letter);
            continue;
        }
        match letters.next() {
            Some('t') => out.push('\t'),
            Some('n') => out.push('\n'),
            Some('r') => out.push('\r'),
            Some(other) => out.push(other),
            None => {}
        }
    }
    out
}

fn role_of(kind: i64) -> Role {
    match kind {
        1 => Role::Button,
        2 => Role::Slider,
        3 => Role::RadioGroup,
        4 => Role::CheckBox,
        5 | 22 | 23 => Role::TextInput,
        6 | 17 => Role::MultilineTextInput,
        7 => Role::TabList,
        8 => Role::SpinButton,
        9 => Role::ComboBox,
        10 => Role::MenuItem,
        11 => Role::ListBoxOption,
        12 => Role::Button,
        13 => Role::Table,
        14 => Role::ColorWell,
        15 => Role::Splitter,
        16 => Role::Image,
        19 => Role::Tree,
        20 => Role::PasswordInput,
        21 => Role::Link,
        _ => Role::GenericContainer,
    }
}

/// One line of `noice.read_out`.
struct Line {
    number: usize,
    id: i64,
    kind: i64,
    flags: String,
    bounds: Rect,
    top: i64,
    left: i64,
    cursor: i64,
    mark: i64,
    name: String,
    value: String,
}

fn line_of(line: &str) -> Option<Line> {
    let parts: Vec<&str> = line.split('\t').collect();
    if parts.len() < 12 {
        return None;
    }
    let number = |i: usize| parts[i].parse::<i64>().unwrap_or(-1);
    Some(Line {
        number: number(0).max(0) as usize,
        id: number(1),
        kind: number(2),
        flags: parts[3].to_string(),
        bounds: Rect {
            x0: number(4) as f64,
            y0: number(5) as f64,
            x1: (number(4) + number(6).max(0)) as f64,
            y1: (number(5) + number(7).max(0)) as f64,
        },
        top: number(5),
        left: number(4),
        cursor: number(8),
        mark: number(9),
        name: plain(parts[10]),
        value: plain(parts[11]),
    })
}

impl Line {
    fn has(&self, flag: char) -> bool {
        self.flags.contains(flag)
    }
}

/// What is built while the lines are read.
struct Built {
    nodes: Vec<(NodeId, Node)>,
    focus: NodeId,
    known: HashMap<u64, Known>,
    texts: u64,
}

impl Built {
    /// A text that stands for itself.
    fn label(&mut self, line: &Line) -> NodeId {
        let id = NodeId(TEXTS + self.texts);
        self.texts += 1;
        let mut node = Node::new(Role::Label);
        node.set_value(line.name.clone());
        node.set_bounds(line.bounds);
        if line.has('h') {
            node.set_hidden();
        }
        self.nodes.push((id, node));
        id
    }

    /// A part of a widget that Noice doesn't count as one, such as a tab or the row of a table. What a screen reader
    /// asks of it goes to the widget.
    fn part(&mut self, widget: u64, number: usize, at: usize, role: Role, name: &str, bounds: Rect) -> (NodeId, Node) {
        let id = part_id(widget, at);
        let mut node = Node::new(role);
        if !name.is_empty() {
            node.set_label(name.to_string());
        }
        node.set_bounds(bounds);
        node.add_action(Action::Focus);
        self.known.insert(id.0, Known { number, runs: Vec::new() });
        (id, node)
    }
}

fn part_id(widget: u64, at: usize) -> NodeId {
    NodeId(PARTS + (widget << 20) + at as u64)
}

fn around(a: Rect, b: Rect) -> Rect {
    Rect { x0: a.x0.min(b.x0), y0: a.y0.min(b.y0), x1: a.x1.max(b.x1), y1: a.y1.max(b.y1) }
}

/// The tree for AccessKit, from the lines of `noice.read_out`.
fn tree_of(shared: &mut Shared) -> TreeUpdate {
    let read = std::mem::take(&mut shared.read);
    let all: Vec<Line> = read.lines().filter_map(line_of).collect();
    // While a dialog is open, only what is in it can be used.
    let dialog = all.iter().any(|l| l.has('b'));
    let lines: Vec<&Line> = all.iter().filter(|l| !l.has('b')).collect();
    let mut built = Built { nodes: Vec::new(), focus: ROOT, known: HashMap::new(), texts: 0 };
    let mut top: Vec<NodeId> = Vec::new();
    let mut title = String::new();
    // Items and menus that follow each other are one list and one bar.
    let mut group: Option<(i64, NodeId, Vec<NodeId>, Rect)> = None;
    let mut i = 0;
    while i < lines.len() {
        let line = lines[i];
        i += 1;
        if line.kind < 0 {
            if dialog && title.is_empty() {
                title = line.name.clone();
            }
            close_group(&mut built, &mut group, &mut top);
            let id = built.label(line);
            top.push(id);
            continue;
        }
        if line.id < 0 {
            close_group(&mut built, &mut group, &mut top);
            continue;
        }
        // The texts in it, and the items of its open list.
        let from = i;
        while i < lines.len() && lines[i].kind < 0 && (lines[i].has('i') || lines[i].has('l')) {
            i += 1;
        }
        let id = widget_of(&mut built, line, &lines[from..i]);
        if line.kind == 10 || line.kind == 11 {
            if group.as_ref().is_some_and(|g| g.0 != line.kind) {
                close_group(&mut built, &mut group, &mut top);
            }
            match &mut group {
                Some(g) => {
                    g.2.push(id);
                    g.3 = around(g.3, line.bounds);
                }
                None => group = Some((line.kind, NodeId(GROUPS + line.id as u64), vec![id], line.bounds)),
            }
        } else {
            close_group(&mut built, &mut group, &mut top);
            top.push(id);
        }
    }
    close_group(&mut built, &mut group, &mut top);
    shared.read = read;
    shared.known = built.known;
    let mut nodes = built.nodes;
    // What the program announces. A screen reader says it when it changes.
    let mut said = Node::new(Role::Label);
    said.set_live(Live::Polite);
    if !shared.said.is_empty() {
        said.set_value(shared.said.clone());
    }
    nodes.push((SAID, said));
    let mut root = Node::new(Role::Window);
    root.set_label(shared.title.clone());
    if dialog {
        let mut inner = Node::new(Role::Dialog);
        inner.set_modal();
        if !title.is_empty() {
            inner.set_label(title);
        }
        inner.set_children(top);
        nodes.push((DIALOG, inner));
        root.set_children(vec![SAID, DIALOG]);
    } else {
        top.insert(0, SAID);
        root.set_children(top);
    }
    nodes.push((ROOT, root));
    let mut tree = TreeInfo::new(ROOT);
    tree.toolkit_name = Some("Noice".into());
    TreeUpdate { nodes, tree: Some(tree), tree_id: TreeId::ROOT, focus: built.focus }
}

fn close_group(built: &mut Built, group: &mut Option<(i64, NodeId, Vec<NodeId>, Rect)>, top: &mut Vec<NodeId>) {
    if let Some((kind, id, children, bounds)) = group.take() {
        let mut node = Node::new(if kind == 10 { Role::MenuBar } else { Role::ListBox });
        node.set_bounds(bounds);
        node.set_children(children);
        built.nodes.push((id, node));
        top.push(id);
    }
}

/// One widget with what is in it. Gives its node's id.
fn widget_of(built: &mut Built, line: &Line, inner: &[&Line]) -> NodeId {
    let kind = line.kind;
    let widget = WIDGETS + line.id as u64;
    let id = NodeId(widget);
    let keys = line.has('k');
    let mut node = Node::new(role_of(kind));
    node.set_bounds(line.bounds);
    let mut name = line.name.clone();
    if name.is_empty() {
        name = match kind {
            22 => "Date".into(),
            23 => "Time".into(),
            _ => name,
        };
    }
    if !name.is_empty() {
        node.set_label(name);
    }
    if line.has('o') {
        node.set_disabled();
    } else {
        node.add_action(Action::Focus);
        if matches!(kind, 1 | 4 | 9 | 10 | 11 | 12 | 21) {
            node.add_action(Action::Click);
        }
    }
    if line.has('h') {
        node.set_hidden();
    }
    if keys {
        built.focus = id;
    }
    let value = &line.value;
    let mut children: Vec<NodeId> = Vec::new();
    let mut runs = Vec::new();
    match kind {
        5 | 6 | 17 | 22 | 23 => {
            if kind == 17 {
                node.set_read_only();
            }
            let all = runs_of(value);
            let count = all.len();
            for (i, (run, text, words, more)) in all.into_iter().enumerate() {
                let mut child = Node::new(Role::TextRun);
                child.set_value(text);
                child.set_character_lengths(run.letters.clone());
                child.set_word_starts(words);
                // A long line is several runs, and a screen reader reads them as one line.
                if more && i + 1 < count {
                    child.set_next_on_line(run_id(widget, i + 1));
                }
                if i > 0 && runs.len() == i && built_more(&built.nodes, widget, i) {
                    child.set_previous_on_line(run_id(widget, i - 1));
                }
                built.nodes.push((run_id(widget, i), child));
                children.push(run_id(widget, i));
                runs.push(run);
            }
            if line.cursor >= 0 && line.mark >= 0 {
                node.add_action(Action::SetTextSelection);
                node.set_text_selection(TextSelection {
                    anchor: place_of(&runs, widget, line.mark as usize),
                    focus: place_of(&runs, widget, line.cursor as usize),
                });
            }
            if kind == 5 && inner.iter().any(|t| is_listed(t)) {
                node.set_has_popup(HasPopup::Listbox);
                node.set_expanded(true);
                children.push(open_list(built, line, inner));
            }
        }
        4 => node.set_toggled(if value == "on" { Toggled::True } else { Toggled::False }),
        12 => {
            node.set_expanded(value == "on");
            // The screen readers of Linux aren't told about that yet, so it is said in words too.
            node.set_description(if value == "on" { "open" } else { "closed" });
        }
        2 | 8 => {
            if let Ok(n) = value.parse::<f64>() {
                node.set_numeric_value(n);
            }
            node.set_value(value.clone());
        }
        11 => node.set_selected(value == "chosen"),
        // The pages of tabs and the items of a choice.
        3 | 7 => {
            let role = if kind == 7 { Role::Tab } else { Role::RadioButton };
            let count = inner.len();
            for (at, text) in inner.iter().enumerate() {
                let (part, mut child) = built.part(widget, line.number, at, role, &text.name, text.bounds);
                let chosen = &text.name == value;
                if kind == 7 {
                    child.set_selected(chosen);
                } else {
                    child.set_toggled(if chosen { Toggled::True } else { Toggled::False });
                }
                child.set_position_in_set(at);
                child.set_size_of_set(count);
                if chosen && keys {
                    built.focus = part;
                }
                built.nodes.push((part, child));
                children.push(part);
            }
        }
        // A menu and a dropdown, with their items while they are open.
        9 | 10 => {
            let open = inner.iter().any(|t| is_listed(t));
            if kind == 9 {
                node.set_value(value.clone());
                node.set_has_popup(HasPopup::Listbox);
            } else {
                node.set_has_popup(HasPopup::Menu);
            }
            node.set_expanded(open);
            if open {
                children.push(open_list(built, line, inner));
            }
            if !open && kind == 9 && !value.is_empty() {
                // A closed dropdown still has the item that is chosen, which is what a screen reader reads.
                let (part, mut child) = built.part(widget, line.number, 1, Role::ListBoxOption, value, line.bounds);
                child.set_selected(true);
                built.nodes.push((part, child));
                let list = part_id(widget, 0);
                let mut holder = Node::new(Role::ListBox);
                holder.set_children(vec![part]);
                built.nodes.push((list, holder));
                children.push(list);
            }
        }
        13 => table_of(built, line, inner, &mut node, &mut children),
        19 => tree_items(built, line, inner, &mut children),
        20 => {}
        _ => {
            if !value.is_empty() {
                node.set_value(value.clone());
            }
        }
    }
    // Other texts that lie in it.
    if !matches!(kind, 3 | 5 | 6 | 7 | 9 | 10 | 13 | 17 | 19 | 22 | 23) {
        for text in inner {
            children.push(built.label(text));
        }
    }
    if !children.is_empty() {
        node.set_children(children);
    }
    built.known.insert(widget, Known { number: line.number, runs });
    built.nodes.push((id, node));
    id
}

/// Whether a text is an item of an open list, and not the keys at its right.
fn is_listed(text: &Line) -> bool {
    text.has('l') && text.value != "shortcut"
}

/// The open items under a menu, a dropdown or a text box that suggests something. The one that Enter would take has the keys.
fn open_list(built: &mut Built, line: &Line, inner: &[&Line]) -> NodeId {
    let widget = WIDGETS + line.id as u64;
    let menu = line.kind == 10;
    let count = inner.iter().filter(|t| is_listed(t)).count();
    let mut items = Vec::new();
    let mut bounds: Option<Rect> = None;
    for (k, text) in inner.iter().enumerate() {
        if !is_listed(text) {
            continue;
        }
        let at = items.len();
        let role = if menu { Role::MenuItem } else { Role::ListBoxOption };
        let (part, mut child) = built.part(widget, line.number, at + 1, role, &text.name, text.bounds);
        if let Some(keys) = inner.get(k + 1).filter(|t| t.value == "shortcut") {
            child.set_keyboard_shortcut(keys.name.clone());
        }
        child.set_position_in_set(at);
        child.set_size_of_set(count);
        if !menu {
            child.set_selected(text.value == "chosen");
        }
        if text.value == "chosen" && line.has('k') {
            built.focus = part;
        }
        bounds = Some(bounds.map_or(text.bounds, |b| around(b, text.bounds)));
        built.nodes.push((part, child));
        items.push(part);
    }
    let list = part_id(widget, 0);
    let mut holder = Node::new(if menu { Role::Menu } else { Role::ListBox });
    if let Some(bounds) = bounds {
        holder.set_bounds(bounds);
    }
    holder.set_children(items);
    built.nodes.push((list, holder));
    list
}

/// Whether the run before this one of a text box goes on in the same line.
fn built_more(nodes: &[(NodeId, Node)], widget: u64, at: usize) -> bool {
    let before = run_id(widget, at - 1);
    nodes.iter().rev().find(|(id, _)| *id == before).is_some_and(|(_, node)| node.next_on_line().is_some())
}

/// The rows of a table. The texts of one row are at the same height, and the names over the columns say so.
fn table_of(built: &mut Built, line: &Line, inner: &[&Line], node: &mut Node, children: &mut Vec<NodeId>) {
    let widget = WIDGETS + line.id as u64;
    let keys = line.has('k');
    let mut rows: Vec<Vec<&Line>> = Vec::new();
    for text in inner {
        match rows.last_mut() {
            Some(row) if row[0].top == text.top && (row[0].value == "column") == (text.value == "column") => row.push(text),
            _ => rows.push(vec![text]),
        }
    }
    let mut at = 0;
    let mut columns = 0;
    for (r, row) in rows.iter().enumerate() {
        let head = row[0].value == "column";
        columns = columns.max(row.len());
        let mut cells = Vec::new();
        let mut bounds = row[0].bounds;
        let row_part = at;
        at += 1;
        for (c, text) in row.iter().enumerate() {
            let role = if head { Role::ColumnHeader } else { Role::Cell };
            let (part, mut cell) = built.part(widget, line.number, at, role, &text.name, text.bounds);
            at += 1;
            cell.set_row_index(r);
            cell.set_column_index(c);
            bounds = around(bounds, text.bounds);
            built.nodes.push((part, cell));
            cells.push(part);
        }
        let chosen = !head && row.iter().any(|t| t.value == "chosen");
        // A screen reader reads the row that has the keys, so the row is named after all that is in it.
        let names: Vec<&str> = row.iter().map(|t| t.name.as_str()).filter(|n| !n.is_empty()).collect();
        let (part, mut whole) = built.part(widget, line.number, row_part, Role::Row, &names.join(", "), bounds);
        whole.set_row_index(r);
        if !head {
            whole.set_selected(chosen);
        }
        if chosen && keys {
            built.focus = part;
        }
        whole.set_children(cells);
        built.nodes.push((part, whole));
        children.push(part);
    }
    node.set_row_count(rows.len());
    node.set_column_count(columns);
    if !line.value.is_empty() {
        node.set_description(line.value.clone());
    }
}

/// The entries of a tree. How far one is from the left says how deep it is.
fn tree_items(built: &mut Built, line: &Line, inner: &[&Line], children: &mut Vec<NodeId>) {
    let widget = WIDGETS + line.id as u64;
    let mut lefts: Vec<i64> = inner.iter().map(|t| t.left).collect();
    lefts.sort();
    lefts.dedup();
    for (at, text) in inner.iter().enumerate() {
        let (part, mut item) = built.part(widget, line.number, at, Role::TreeItem, &text.name, text.bounds);
        item.set_level(lefts.iter().position(|l| *l == text.left).unwrap_or(0) + 1);
        let how: Vec<&str> = text.value.split(", ").collect();
        let level = lefts.iter().position(|l| *l == text.left).unwrap_or(0) + 1;
        // The screen readers of Linux aren't told how deep an entry is or whether it is open, so it is said in words too.
        let mut words = format!("level {level}");
        if how.contains(&"open") {
            item.set_expanded(true);
            words = format!("open folder, {words}");
        } else if how.contains(&"closed") {
            item.set_expanded(false);
            words = format!("closed folder, {words}");
        }
        item.set_description(words);
        let chosen = how.contains(&"chosen");
        item.set_selected(chosen);
        if chosen && line.has('k') {
            built.focus = part;
        }
        built.nodes.push((part, item));
        children.push(part);
    }
}

/// The part that differs between the systems: Linux answers on a thread of its own over D-Bus.
#[cfg(not(windows))]
mod system {
    use super::*;
    use accesskit_unix::Adapter;

    pub struct Reader(Adapter);

    pub fn start(shared: &Arc<Mutex<Shared>>, _window: isize) -> Option<Reader> {
        Some(Reader(Adapter::new(Handler(shared.clone()), Handler(shared.clone()), Handler(shared.clone()))))
    }

    impl Reader {
        pub fn place(&mut self, bounds: Rect, front: bool) {
            self.0.set_root_window_bounds(bounds, bounds);
            self.0.update_window_focus_state(front);
        }

        pub fn update(&mut self, shared: &Arc<Mutex<Shared>>) -> impl FnOnce() + use<> {
            self.0.update_if_active(|| tree_of(&mut shared.lock().unwrap()));
            || ()
        }
    }
}

/// The part that differs between the systems: Windows asks the window itself, with the message WM_GETOBJECT, so the
/// helper reads the window's messages before Noice does. All of it happens on the thread that owns the window.
#[cfg(windows)]
mod system {
    use super::*;
    use accesskit_windows::{Adapter, HWND, LPARAM, LRESULT, WPARAM};
    use std::sync::atomic::{AtomicIsize, Ordering};
    use windows::Win32::UI::Input::KeyboardAndMouse::GetFocus;
    use windows::Win32::UI::WindowsAndMessaging::{
        CallWindowProcW, GWLP_WNDPROC, IsWindow, SetWindowLongPtrW, WM_GETOBJECT, WM_KILLFOCUS, WM_NCDESTROY,
        WM_SETFOCUS, WNDPROC,
    };

    pub struct Reader {
        adapter: Adapter,
        handler: Handler,
    }

    // The window's handle is only a number, and the helper is only called from the thread that owns the window.
    unsafe impl Send for Reader {}

    /// What read the window's messages before the helper did.
    static BEFORE: AtomicIsize = AtomicIsize::new(0);

    pub fn start(shared: &Arc<Mutex<Shared>>, window: isize) -> Option<Reader> {
        let hwnd = HWND(window as *mut _);
        if window == 0 || !unsafe { IsWindow(Some(hwnd)) }.as_bool() {
            return None;
        }
        let front = unsafe { GetFocus() } == hwnd;
        let adapter = Adapter::new(hwnd, front, Handler(shared.clone()));
        let before = unsafe { SetWindowLongPtrW(hwnd, GWLP_WNDPROC, on_message as *const () as isize) };
        if before == 0 {
            return None;
        }
        BEFORE.store(before, Ordering::SeqCst);
        Some(Reader { adapter, handler: Handler(shared.clone()) })
    }

    extern "system" fn on_message(window: HWND, message: u32, wparam: WPARAM, lparam: LPARAM) -> LRESULT {
        let before = BEFORE.load(Ordering::SeqCst);
        if message == WM_GETOBJECT || message == WM_SETFOCUS || message == WM_KILLFOCUS {
            // While the helper itself is at work its state is taken, and the message goes on unanswered. The answers
            // and events are only handed over after the state is free again, because they can send messages too.
            if let Ok(mut state) = STATE.try_lock() {
                if let Some(State { reader, .. }) = state.as_mut() {
                    if message == WM_GETOBJECT {
                        let answer = reader.adapter.handle_wm_getobject(wparam, lparam, &mut reader.handler);
                        drop(state);
                        if let Some(answer) = answer {
                            return answer.into();
                        }
                    } else {
                        let events = reader.adapter.update_window_focus_state(message == WM_SETFOCUS);
                        drop(state);
                        if let Some(events) = events {
                            events.raise();
                        }
                    }
                }
            }
        }
        if message == WM_NCDESTROY {
            // The window is gone, and with it everything that may be asked about it.
            unsafe { SetWindowLongPtrW(window, GWLP_WNDPROC, before) };
            if let Ok(mut state) = STATE.try_lock() {
                state.take();
            }
        }
        let before: WNDPROC = unsafe { std::mem::transmute::<isize, WNDPROC>(before) };
        unsafe { CallWindowProcW(before, window, message, wparam, lparam) }
    }

    impl Reader {
        // Windows knows where the window is and tells the helper when the keys come and go.
        pub fn place(&mut self, _bounds: Rect, _front: bool) {}

        pub fn update(&mut self, shared: &Arc<Mutex<Shared>>) -> impl FnOnce() + use<> {
            let events = self.adapter.update_if_active(|| tree_of(&mut shared.lock().unwrap()));
            move || {
                if let Some(events) = events {
                    events.raise();
                }
            }
        }
    }
}

struct State {
    shared: Arc<Mutex<Shared>>,
    reader: system::Reader,
}

static STATE: Mutex<Option<State>> = Mutex::new(None);

fn text_of(what: *const c_char) -> String {
    if what.is_null() {
        return String::new();
    }
    unsafe { CStr::from_ptr(what) }.to_string_lossy().into_owned()
}

/// Begins to answer screen readers, once, for the window with this title. `window` is the window's handle on Windows
/// (its HWND) and isn't used on Linux. Gives 1, or 0 when the window can't be used.
#[unsafe(no_mangle)]
pub extern "C" fn noice_access_start(title: *const c_char, window: isize) -> i32 {
    let mut state = STATE.lock().unwrap();
    if state.is_some() {
        return 1;
    }
    let shared = Arc::new(Mutex::new(Shared { title: text_of(title), ..Shared::default() }));
    let Some(reader) = system::start(&shared, window) else { return 0 };
    *state = Some(State { shared, reader });
    1
}

/// 1 while a screen reader listens, or else 0. The program only has to describe its frames then.
#[unsafe(no_mangle)]
pub extern "C" fn noice_access_listens() -> i32 {
    let state = STATE.lock().unwrap();
    state.as_ref().is_some_and(|s| s.shared.lock().unwrap().active) as i32
}

/// What the frame shows, as `noice.read_out` gives it, where the window is on the screen, and whether it has the keys
/// of the system. Gives 1 when it was something new.
#[unsafe(no_mangle)]
pub extern "C" fn noice_access_update(read: *const c_char, x: i32, y: i32, w: i32, h: i32, front: i32) -> i32 {
    let read = text_of(read);
    let after = {
        let mut state = STATE.lock().unwrap();
        let Some(state) = state.as_mut() else { return 0 };
        let bounds = Rect { x0: x as f64, y0: y as f64, x1: (x + w) as f64, y1: (y + h) as f64 };
        state.reader.place(bounds, front != 0);
        {
            let mut shared = state.shared.lock().unwrap();
            if shared.read == read {
                return 0;
            }
            shared.read = read;
        }
        let shared = state.shared.clone();
        state.reader.update(&shared)
    };
    after();
    1
}

/// Something for the screen reader to say that isn't a widget, such as "Saved".
#[unsafe(no_mangle)]
pub extern "C" fn noice_access_say(what: *const c_char) -> i32 {
    let after = {
        let mut state = STATE.lock().unwrap();
        let Some(state) = state.as_mut() else { return 0 };
        {
            let mut shared = state.shared.lock().unwrap();
            shared.said_count += 1;
            // The same words again are new too, so they get an end that isn't spoken.
            shared.said = text_of(what) + if shared.said_count % 2 == 0 { "" } else { "\u{200b}" };
        }
        let shared = state.shared.clone();
        state.reader.update(&shared)
    };
    after();
    1
}

/// The next thing that a screen reader asked for, as a text that ends in 0: "focus 3", "press 3" or "cursor 3 10 4" with
/// the widget's number, and for the cursor its place and the other end of what is marked, in bytes. Gives how long it
/// is, or 0 when there is none.
#[unsafe(no_mangle)]
pub extern "C" fn noice_access_asked(into: *mut u8, size: i32) -> i32 {
    let state = STATE.lock().unwrap();
    let Some(state) = state.as_ref() else { return 0 };
    let mut shared = state.shared.lock().unwrap();
    if shared.asked.is_empty() || size < 2 || into.is_null() {
        return 0;
    }
    let step = shared.asked.remove(0);
    let n = step.len().min(size as usize - 1);
    unsafe {
        std::ptr::copy_nonoverlapping(step.as_ptr(), into, n);
        *into.add(n) = 0;
    }
    n as i32
}
