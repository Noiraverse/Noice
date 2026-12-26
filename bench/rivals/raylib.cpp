// raylib: the drawing scenes. It has no lists, tables or text boxes, so those are left out.
#include "raylib.h"
#include "rlgl.h"
#define WITHOUT_WINDOWS_H
#include "common.h"
extern "C" __declspec(dllimport) const char*__stdcall glGetString(unsigned);
extern "C" __declspec(dllimport) void __stdcall glReadPixels(int,int,int,int,unsigned,unsigned,void*);
int main(int n,char**v){
  arguments(n,v);SetTraceLogLevel(LOG_ERROR);InitWindow(W,H,"raylib");size_is(GetRenderWidth(),GetRenderHeight());on_card(glGetString(0x1F01));
  Texture2D cat=LoadTexture("cat.png");
  // Its size is the height of a line, and whole. 19 is the closest to what the others draw at 16, 2% larger.
  Font font=LoadFontEx("font.ttf",19,nullptr,0);
  std::vector<Vector2> pts(N);
  while(!WindowShouldClose()){
    if(measured("raylib"))break;
    BeginDrawing();ClearBackground(Color{30,30,40,255});
    if(kind=="pictures")for(int i=0;i<N;i++)DrawTextureV(cat,{px(i,32),py(i,32)},WHITE);
    else if(kind=="boxes")for(int i=0;i<N;i++)DrawRectangleV({px(i,12),py(i,12)},{12,12},Color{(unsigned char)cr(i),(unsigned char)cg(i),120,255});
    else if(kind=="round")for(int i=0;i<N;i++)DrawRectangleRounded({px(i,48),py(i,24),48,24},0.5f,4,Color{(unsigned char)cr(i),(unsigned char)cg(i),120,255});
    else if(kind=="circles")for(int i=0;i<N;i++)DrawCircleV({px(i,16)+8,py(i,16)+8},8,Color{(unsigned char)cr(i),(unsigned char)cg(i),120,255});
    else if(kind=="lines")for(int i=0;i<N;i++){float x=px(i,80)+40,y=py(i,30);DrawLineEx({x,y},{x+40-i%80,y+30},2,Color{(unsigned char)cr(i),(unsigned char)cg(i),120,255});}
    else if(kind=="letters")for(int k=0;k<N/40;k++)DrawTextEx(font,line40(k),{px(k,330),py(k,20)},19,0,WHITE);
    else if(kind=="mixed")for(int i=0;i<N;i++){float x=px(i,80),y=py(i,32);if(i%3==0)DrawTextureV(cat,{x,y},WHITE);else if(i%3==1)DrawRectangleV({x,y},{12,12},Color{(unsigned char)cr(i),(unsigned char)cg(i),120,255});else DrawTextEx(font,TextFormat("Item %05d",(i+frame_no)%100000),{x,y},19,0,WHITE);}
    else if(kind=="boxtext")for(int i=0;i<N;i++){float x=px(i,76),y=py(i,24);DrawRectangleV({x,y},{76,24},Color{(unsigned char)cr(i),(unsigned char)cg(i),120,255});DrawTextEx(font,TextFormat("B %05d",(i+frame_no)%100000),{x+8,y+4},19,0,WHITE);}
    else if(kind=="chart"){for(int i=0;i<N;i++)pts[i]={float(i)*W/N,float(H/2+(i*7919LL%1000-500)*0.3*((frame_no%50)/50.0+0.5))};DrawLineStrip(pts.data(),N,SKYBLUE);}
    else {puts("no");return 1;}
    if(look_now()){rlDrawRenderBatchActive();std::vector<unsigned char> d(W*H*4);glReadPixels(0,0,W,H,0x1908,0x1401,d.data());save_look(W,H,d.data(),W*4,false,true);}
    EndDrawing();
  }
}
// The ready library asks for this name, which other versions of MinGW write in another way.
#include <sys/stat.h>
extern "C" int stat64i32(const char*p,struct _stat64i32*b){return _stat64i32(p,b);}
