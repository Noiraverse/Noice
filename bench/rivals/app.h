// The small app of the C++ programs: a text, a text box and a button. See app.na for what they print at the end.
#pragma once
#include "common.h"
static double first=0;static std::vector<double> typed;static bool shows=true;
static double since_start(){FILETIME a,b,c,d,n;GetProcessTimes(GetCurrentProcess(),&a,&b,&c,&d);GetSystemTimePreciseAsFileTime(&n);auto w=[](FILETIME f){return f.dwHighDateTime*4294967296.0+f.dwLowDateTime;};return (w(n)-w(a))/1e4;}
// After a picture was handed to Windows.
static void shown(){if(!shows)return;shows=false;if(first==0)first=since_start();else typed.push_back(now_ms());}
static void say(){printf("first %.3f\ntyped",first);for(double t:typed)printf(" %.4f",t);puts("");fflush(stdout);}
