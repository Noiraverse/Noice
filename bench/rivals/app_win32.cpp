// Windows' own controls, without any framework. That is about the least that a window needs.
#include "app.h"
static HWND text,name,button;static WNDPROC usual;static int clicks=0;
static LRESULT CALLBACK on_box(HWND h,UINT m,WPARAM a,LPARAM b){if(m==WM_CHAR)shows=true;auto r=CallWindowProcW(usual,h,m,a,b);if(m==WM_PAINT||m==WM_CHAR){if(m==WM_CHAR)UpdateWindow(h);GdiFlush();shown();}return r;}
static LRESULT CALLBACK on_message(HWND h,UINT m,WPARAM a,LPARAM b){
  if(m==WM_COMMAND&&(HWND)b==button&&HIWORD(a)==BN_CLICKED){wchar_t q[64];wsprintfW(q,L"Clicked %d times",++clicks);SetWindowTextW(text,q);}
  if(m==WM_DESTROY)PostQuitMessage(0);
  return DefWindowProcW(h,m,a,b);}
int WINAPI WinMain(HINSTANCE i,HINSTANCE,LPSTR,int){
  WNDCLASSEXW c{sizeof c};c.lpfnWndProc=on_message;c.hInstance=i;c.hCursor=LoadCursor(0,IDC_ARROW);c.hbrBackground=(HBRUSH)(COLOR_WINDOW+1);c.lpszClassName=L"app";RegisterClassExW(&c);
  auto w=CreateWindowW(L"app",L"App",WS_OVERLAPPEDWINDOW,CW_USEDEFAULT,CW_USEDEFAULT,496,359,0,0,i,0);
  text=CreateWindowW(L"STATIC",L"Clicked 0 times",WS_CHILD|WS_VISIBLE,8,8,464,20,w,0,i,0);name=CreateWindowW(L"EDIT",L"",WS_CHILD|WS_VISIBLE|WS_BORDER,8,32,464,24,w,0,i,0);button=CreateWindowW(L"BUTTON",L"Click me",WS_CHILD|WS_VISIBLE,8,64,464,28,w,0,i,0);
  for(auto h:{text,name,button})SendMessageW(h,WM_SETFONT,(WPARAM)GetStockObject(DEFAULT_GUI_FONT),1);
  usual=(WNDPROC)SetWindowLongPtrW(name,GWLP_WNDPROC,(LONG_PTR)on_box);SetFocus(name);ShowWindow(w,SW_SHOWNORMAL);UpdateWindow(w);
  MSG m;while(GetMessageW(&m,0,0,0)>0){TranslateMessage(&m);DispatchMessageW(&m);}say();}
