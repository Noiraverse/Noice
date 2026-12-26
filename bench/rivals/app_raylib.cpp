// raylib. It has no widgets, so this only draws what one would see, and it waits until something happens (EnableEventWaiting).
#include "raylib.h"
#include "rlgl.h"
#include <cstdio>
#include <string>
#include <vector>
double since_start();double now_ms();
int main(){
  SetTraceLogLevel(LOG_ERROR);SetConfigFlags(FLAG_VSYNC_HINT);InitWindow(480,320,"App");EnableEventWaiting();std::string name;double first=0;std::vector<double> typed;bool shows=true;
  while(!WindowShouldClose()){
    while(int c=GetCharPressed()){name+=char(c);shows=true;}
    BeginDrawing();ClearBackground(RAYWHITE);DrawText("Clicked 0 times",10,10,20,BLACK);DrawRectangle(10,40,460,30,LIGHTGRAY);DrawText(name.c_str(),14,45,20,BLACK);DrawRectangle(10,80,460,30,GRAY);DrawText("Click me",190,85,20,BLACK);
    // What EndDrawing does, but with the clock between showing the picture and waiting for the next thing to happen.
    rlDrawRenderBatchActive();SwapScreenBuffer();
    if(shows){shows=false;if(first==0)first=since_start();else typed.push_back(now_ms());}
    PollInputEvents();
  }
  printf("first %.3f\ntyped",first);for(double t:typed)printf(" %.4f",t);puts("");
}
#include <sys/stat.h>
extern "C" int stat64i32(const char*p,struct _stat64i32*b){return _stat64i32(p,b);}
