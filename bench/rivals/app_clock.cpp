// For app_raylib.cpp, because raylib and windows.h have functions with the same names.
#include <windows.h>
double since_start(){FILETIME a,b,c,d,n;GetProcessTimes(GetCurrentProcess(),&a,&b,&c,&d);GetSystemTimePreciseAsFileTime(&n);auto w=[](FILETIME f){return f.dwHighDateTime*4294967296.0+f.dwLowDateTime;};return (w(n)-w(a))/1e4;}
double now_ms(){LARGE_INTEGER t,f;QueryPerformanceCounter(&t);QueryPerformanceFrequency(&f);return t.QuadPart*1000.0/f.QuadPart;}
