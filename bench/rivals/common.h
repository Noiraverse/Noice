// What the C++ programs share: the size of the window, the clock, the places and colors, and how the result is printed.
#pragma once
#define NOMINMAX
#define WIN32_LEAN_AND_MEAN
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>
#ifndef WITHOUT_WINDOWS_H
#include <windows.h>
static double now_ms(){static double f=0;LARGE_INTEGER t;if(!f){QueryPerformanceFrequency(&t);f=t.QuadPart/1000.0;}QueryPerformanceCounter(&t);return t.QuadPart/f;}
#else
// raylib and windows.h have functions with the same names.
extern "C" __declspec(dllimport) int __stdcall QueryPerformanceCounter(long long*);
extern "C" __declspec(dllimport) int __stdcall QueryPerformanceFrequency(long long*);
static double now_ms(){static double f=0;long long t;if(!f){QueryPerformanceFrequency(&t);f=t/1000.0;}QueryPerformanceCounter(&t);return t/f;}
#endif
static std::string kind="pictures";static int N=1000,W=1280,H=720,frame_no=0;static double limit_ms=500;
// How long a program runs before it counts, so that everything is loaded and Noice has found out who draws.
static const double warm_ms=1000;
static std::string real="?",card="?";
static void on_card(const char*c){card=c?c:"?";for(char&x:card)if(x==','||x=='\n')x=' ';}
static void size_is(int w,int h){real=std::to_string(w)+"x"+std::to_string(h);}
static std::vector<double> frames;static double last=0,began=0;
static void arguments(int n,char**v){if(n>1)kind=v[1];if(n>2)N=atoi(v[2]);if(n>3)W=atoi(v[3]);if(n>4)H=atoi(v[4]);if(n>5)limit_ms=atof(v[5])*1000;}
// Called at the start of each frame. True when enough was measured.
static bool measured(const char*who){
  double t=now_ms();frame_no++;static double first=t;
  if(frame_no<=20||t-first<warm_ms){last=t;began=t;return false;}
  frames.push_back(t-last);last=t;
  if(t-began<limit_ms||(frames.size()<8&&t-began<limit_ms*4))return false;
  std::sort(frames.begin(),frames.end());
  printf("\n%s,%s,%d,%.4f,%.4f,%d,%s,%s,average %.4f\n",who,kind.c_str(),N,frames[frames.size()/2],frames[size_t(frames.size()*0.99)],(int)frames.size(),real.c_str(),card.c_str(),(t-began)/frames.size());fflush(stdout);return true;}
static int step(){return frame_no%60;}
static float px(int i,int w){return float(i*7919LL%(W-w-60)+step());}
static float py(int i,int h){return float(i*104729LL%(H-h));}
static int cr(int i){return i*37%256;} static int cg(int i){return i*59%256;}
static const char*line40(int k){static char b[64];snprintf(b,64,"Row %05d frame %05d: the quick brown fox",k%100000,frame_no%100000);return b;}
// With VERSUS_LOOK=file.bmp a program saves its 40th picture, read back from its own drawing and never from the screen.
static const char*look_file=getenv("VERSUS_LOOK");
static bool look_now(){return look_file&&frame_no==40;}
static void save_look(int w,int h,const unsigned char*dots,int row,bool bgr,bool flipped){
  FILE*f=fopen(look_file,"wb");if(!f)return;
  unsigned char head[54]={'B','M'};auto put=[&](int at,int v){memcpy(head+at,&v,4);};put(2,54+w*h*4);put(10,54);put(14,40);put(18,w);put(22,-h);put(26,1|32<<16);put(34,w*h*4);fwrite(head,1,54,f);
  std::vector<unsigned char> line(w*4);for(int y=0;y<h;y++){auto*from=dots+size_t(flipped?h-1-y:y)*row;for(int x=0;x<w*4;x+=4){line[x]=from[x+(bgr?0:2)];line[x+1]=from[x+1];line[x+2]=from[x+(bgr?2:0)];line[x+3]=255;}fwrite(line.data(),1,w*4,f);}
  fclose(f);}
