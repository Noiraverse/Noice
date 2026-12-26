// Dear ImGui: the drawing scenes and the widgets.
#include "window_imgui.h"
#define STB_IMAGE_IMPLEMENTATION
#include "stb_image.h"
int main(int n,char**v){
  arguments(n,v);open_window("imgui",W,H,false);auto&io=ImGui::GetIO();
  // Its size is the height of a line. 18.625 draws DejaVu Sans as large as the others do at 16.
  io.Fonts->AddFontFromFileTTF("font.ttf",18.625f);
  int a,b,c;auto*p=stbi_load("cat.png",&a,&b,&c,4);auto cat=picture(p,a,b);std::string who="imgui-"+way;
  std::string text;if(kind=="text"||kind=="type"){for(int i=0;i<N;i++)text+="Line "+std::to_string(i)+" of a longer text with some words\n";text.resize(text.size()+100000);}
  std::vector<ImVec2> pts(N);float slide=0.3f;char name[64]="A name";
  while(!closed){
    if(measured(who.c_str()))break;
    messages();if(kind=="type"&&frame_no>3)io.AddInputCharacter('a');
    if(kind=="text"){io.AddMouseWheelEvent(0,frame_no%200<100?-1.f:1.f);io.AddMousePosEvent(W/2.f,H/2.f);}
    new_frame();
    auto*d=ImGui::GetBackgroundDrawList();auto col=[](int i){return IM_COL32(cr(i),cg(i),120,255);};
    ImGui::SetNextWindowPos({0,0});ImGui::SetNextWindowSize({(float)W,(float)H});
    auto open=[&]{ImGui::Begin("w",nullptr,ImGuiWindowFlags_NoDecoration);};
    if(kind=="pictures")for(int i=0;i<N;i++){float x=px(i,32),y=py(i,32);d->AddImage(cat,{x,y},{x+32,y+32});}
    else if(kind=="boxes")for(int i=0;i<N;i++){float x=px(i,12),y=py(i,12);d->AddRectFilled({x,y},{x+12,y+12},col(i));}
    else if(kind=="round")for(int i=0;i<N;i++){float x=px(i,48),y=py(i,24);d->AddRectFilled({x,y},{x+48,y+24},col(i),6);}
    else if(kind=="circles")for(int i=0;i<N;i++)d->AddCircleFilled({px(i,16)+8,py(i,16)+8},8,col(i));
    else if(kind=="lines")for(int i=0;i<N;i++){float x=px(i,80)+40,y=py(i,30);d->AddLine({x,y},{x+40-i%80,y+30},col(i),2);}
    else if(kind=="letters")for(int k=0;k<N/40;k++)d->AddText({px(k,330),py(k,20)},IM_COL32_WHITE,line40(k));
    else if(kind=="mixed")for(int i=0;i<N;i++){float x=px(i,80),y=py(i,32);if(i%3==0)d->AddImage(cat,{x,y},{x+32,y+32});else if(i%3==1)d->AddRectFilled({x,y},{x+12,y+12},col(i));else{char q[32];snprintf(q,32,"Item %05d",(i+frame_no)%100000);d->AddText({x,y},IM_COL32_WHITE,q);}}
    else if(kind=="boxtext")for(int i=0;i<N;i++){float x=px(i,76),y=py(i,24);d->AddRectFilled({x,y},{x+76,y+24},col(i));char q[32];snprintf(q,32,"B %05d",(i+frame_no)%100000);d->AddText({x+8,y+4},IM_COL32_WHITE,q);}
    else if(kind=="chart"){for(int i=0;i<N;i++)pts[i]={float(i)*W/N,float(H/2+(i*7919LL%1000-500)*0.3*((frame_no%50)/50.0+0.5))};d->AddPolyline(pts.data(),N,IM_COL32(100,190,255,255),1.0f,0);}
    else if(kind=="list"){open();ImGui::BeginChild("l");ImGui::SetScrollY(float(frame_no*3%std::max(1,N-60))*ImGui::GetTextLineHeightWithSpacing());ImGuiListClipper k;k.Begin(N);while(k.Step())for(int i=k.DisplayStart;i<k.DisplayEnd;i++){char q[48];snprintf(q,48,"Name of row %d",i);ImGui::Selectable(q,i==3);}ImGui::EndChild();ImGui::End();}
    else if(kind=="table"){open();if(ImGui::BeginTable("t",5,ImGuiTableFlags_ScrollY|ImGuiTableFlags_Borders)){ImGui::SetScrollY(float(frame_no*3%std::max(1,N-60))*ImGui::GetTextLineHeightWithSpacing());ImGuiListClipper k;k.Begin(N);while(k.Step())for(int i=k.DisplayStart;i<k.DisplayEnd;i++){ImGui::TableNextRow();for(int j=0;j<5;j++){ImGui::TableNextColumn();ImGui::Text("Cell %d of %d",j,i);}}ImGui::EndTable();}ImGui::End();}
    else if(kind=="text"||kind=="type"){open();if(frame_no==1)ImGui::SetKeyboardFocusHere();ImGui::InputTextMultiline("##t",text.data(),text.size(),{-1,-1});ImGui::End();}
    // "still": the names never change. "few": only those in 2 of 20 rows do.
    else if(kind=="buttons"||kind=="still"||kind=="few"){open();for(int i=0;i<N;i++){int k=kind=="buttons"?frame_no:kind=="few"&&i/15%10==3?1000+frame_no%9000:1000;char q[32];snprintf(q,32,"B %d %d",i,k);ImGui::PushID(i);ImGui::Button(q,{76,24});ImGui::PopID();if(i%15!=14)ImGui::SameLine();}ImGui::End();}
    else if(kind=="form"){open();for(int i=0;i<N;i++){ImGui::PushID(i);char q[32];snprintf(q,32,"Button %d %d",i,frame_no);ImGui::Button(q,{380,24});ImGui::SameLine();ImGui::SetNextItemWidth(380);ImGui::InputText("##e",name,64);ImGui::SameLine();ImGui::SetNextItemWidth(380);slide=frame_no%10/10.f;ImGui::SliderFloat("##s",&slide,0,1);ImGui::PopID();}ImGui::End();}
    else{puts("no");return 1;}
    show_frame();
  }
}
