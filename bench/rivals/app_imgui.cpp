// Dear ImGui. It waits until something happens, which its examples don't do: they draw a new picture for each one of the screen, and
// APP_BUSY=1 does that too.
#include "app.h"
#include "window_imgui.h"
int WINAPI WinMain(HINSTANCE,HINSTANCE,LPSTR,int){
  open_window("App",480,320,true);bool busy=getenv("APP_BUSY");char name[256]="",before[256]="";int clicks=0,more=3;bool begins=true;
  while(!closed){
    // Two more pictures after everything that happens, because some things only show in the next one, and one now and then for the cursor.
    if(!busy&&more<=0&&MsgWaitForMultipleObjectsEx(0,0,500,QS_ALLINPUT,MWMO_INPUTAVAILABLE)==WAIT_OBJECT_0)more=3;
    messages();if(closed)break;more--;
    new_frame();ImGui::SetNextWindowPos({0,0});ImGui::SetNextWindowSize({(float)W,(float)H});ImGui::Begin("w",nullptr,ImGuiWindowFlags_NoDecoration);
    ImGui::Text("Clicked %d times",clicks);if(begins){ImGui::SetKeyboardFocusHere();begins=false;}
    ImGui::InputTextWithHint("##name","A name",name,256);if(strcmp(name,before)){strcpy(before,name);shows=true;}
    if(ImGui::Button("Click me"))clicks++;
    ImGui::End();show_frame();shown();
  }
  say();
  // Some drivers hang in Wine when a program ends by itself.
  TerminateProcess(GetCurrentProcess(),0);
}
