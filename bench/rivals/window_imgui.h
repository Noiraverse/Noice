// A window for Dear ImGui through its own Win32 backend, drawn with Direct3D 11, OpenGL 3 or Vulkan (IMGUI_WITH=dx11, gl or vk).
#pragma once
#include "common.h"
#include "imgui.h"
#include "imgui_impl_win32.h"
#include "imgui_impl_dx11.h"
#include "imgui_impl_opengl3.h"
#define VK_USE_PLATFORM_WIN32_KHR
#define IMGUI_IMPL_VULKAN_NO_PROTOTYPES
#include "imgui_impl_vulkan.h"
#include <d3d11.h>
#include <dxgi1_5.h>
#include <GL/gl.h>
extern IMGUI_IMPL_API LRESULT ImGui_ImplWin32_WndProcHandler(HWND,UINT,WPARAM,LPARAM);
static HWND hwnd;static bool closed=false;static std::string way="dx11";static bool waits=false;
static LRESULT CALLBACK on_message(HWND h,UINT m,WPARAM a,LPARAM b){
  if(ImGui_ImplWin32_WndProcHandler(h,m,a,b))return 1;
  if(m==WM_CLOSE||m==WM_DESTROY){closed=true;return 0;}
  return DefWindowProcW(h,m,a,b);}
// Direct3D 11
static ID3D11Device*dev;static ID3D11DeviceContext*ctx;static IDXGISwapChain1*chain;static ID3D11RenderTargetView*target;static UINT tear;
// OpenGL
static HDC dc;
// Vulkan
static VkInstance vi;static VkPhysicalDevice vp;static VkDevice vd;static VkQueue vq;static uint32_t vf;static ImGui_ImplVulkanH_Window vw;
#define VF(X) X(vkCreateInstance) X(vkCreateDevice) X(vkGetDeviceQueue) X(vkCreateWin32SurfaceKHR) X(vkGetPhysicalDeviceProperties) X(vkAcquireNextImageKHR) X(vkWaitForFences) X(vkResetFences) X(vkResetCommandPool) X(vkBeginCommandBuffer) X(vkCmdBeginRenderPass) X(vkCmdEndRenderPass) X(vkEndCommandBuffer) X(vkQueueSubmit) X(vkQueuePresentKHR) X(vkDeviceWaitIdle) X(vkCmdPipelineBarrier) X(vkCmdCopyImageToBuffer) X(vkCreateBuffer) X(vkGetBufferMemoryRequirements) X(vkAllocateMemory) X(vkBindBufferMemory) X(vkMapMemory) X(vkGetPhysicalDeviceMemoryProperties)
#define X(n) static PFN_##n n;
VF(X)
#undef X
static PFN_vkGetInstanceProcAddr gipa;
static void good(VkResult r){if(r<0){printf("Vulkan says %d\n",r);exit(1);}}
static void start_vk(){
  auto l=LoadLibraryA("vulkan-1.dll");gipa=(PFN_vkGetInstanceProcAddr)(void*)GetProcAddress(l,"vkGetInstanceProcAddr");vkCreateInstance=(PFN_vkCreateInstance)gipa(nullptr,"vkCreateInstance");
  const char*ie[]={"VK_KHR_surface","VK_KHR_win32_surface"};VkApplicationInfo ai{VK_STRUCTURE_TYPE_APPLICATION_INFO};ai.apiVersion=VK_API_VERSION_1_1;
  VkInstanceCreateInfo ic{VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO};ic.pApplicationInfo=&ai;ic.enabledExtensionCount=2;ic.ppEnabledExtensionNames=ie;good(vkCreateInstance(&ic,nullptr,&vi));
#define X(n) if(!n)n=(PFN_##n)gipa(vi,#n);
  VF(X)
#undef X
  ImGui_ImplVulkan_LoadFunctions(VK_API_VERSION_1_1,[](const char*n,void*){return gipa(vi,n);});
  vp=ImGui_ImplVulkanH_SelectPhysicalDevice(vi);vf=ImGui_ImplVulkanH_SelectQueueFamilyIndex(vp);
  VkPhysicalDeviceProperties pr;vkGetPhysicalDeviceProperties(vp,&pr);on_card(pr.deviceName);
  float one=1;VkDeviceQueueCreateInfo q{VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO};q.queueFamilyIndex=vf;q.queueCount=1;q.pQueuePriorities=&one;const char*de[]={"VK_KHR_swapchain"};
  VkDeviceCreateInfo dci{VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO};dci.queueCreateInfoCount=1;dci.pQueueCreateInfos=&q;dci.enabledExtensionCount=1;dci.ppEnabledExtensionNames=de;good(vkCreateDevice(vp,&dci,nullptr,&vd));vkGetDeviceQueue(vd,vf,0,&vq);
  VkWin32SurfaceCreateInfoKHR s{VK_STRUCTURE_TYPE_WIN32_SURFACE_CREATE_INFO_KHR};s.hinstance=GetModuleHandle(0);s.hwnd=hwnd;good(vkCreateWin32SurfaceKHR(vi,&s,nullptr,&vw.Surface));
  VkFormat fm[]={VK_FORMAT_B8G8R8A8_UNORM,VK_FORMAT_R8G8B8A8_UNORM};vw.SurfaceFormat=ImGui_ImplVulkanH_SelectSurfaceFormat(vp,vw.Surface,fm,2,VK_COLORSPACE_SRGB_NONLINEAR_KHR);
  VkPresentModeKHR pm[]={VK_PRESENT_MODE_IMMEDIATE_KHR,VK_PRESENT_MODE_MAILBOX_KHR,VK_PRESENT_MODE_FIFO_KHR};VkPresentModeKHR fi[]={VK_PRESENT_MODE_FIFO_KHR};
  vw.PresentMode=waits?ImGui_ImplVulkanH_SelectPresentMode(vp,vw.Surface,fi,1):ImGui_ImplVulkanH_SelectPresentMode(vp,vw.Surface,pm,3);
  ImGui_ImplVulkanH_CreateOrResizeWindow(vi,vp,vd,&vw,vf,nullptr,W,H,3,look_file?VK_IMAGE_USAGE_TRANSFER_SRC_BIT:0);size_is(vw.Width,vw.Height);
  ImGui_ImplVulkan_InitInfo ii{};ii.ApiVersion=VK_API_VERSION_1_1;ii.Instance=vi;ii.PhysicalDevice=vp;ii.Device=vd;ii.QueueFamily=vf;ii.Queue=vq;ii.DescriptorPoolSize=64;ii.MinImageCount=3;ii.ImageCount=vw.ImageCount;ii.PipelineInfoMain.RenderPass=vw.RenderPass;ii.PipelineInfoMain.MSAASamples=VK_SAMPLE_COUNT_1_BIT;ii.CheckVkResultFn=good;
  if(!ImGui_ImplVulkan_Init(&ii))exit(1);}
static void look_vk(ImGui_ImplVulkanH_Frame&fd){
  VkBuffer b;VkDeviceMemory m;VkBufferCreateInfo bi{VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO};bi.size=VkDeviceSize(W)*H*4;bi.usage=VK_BUFFER_USAGE_TRANSFER_DST_BIT;good(vkCreateBuffer(vd,&bi,nullptr,&b));VkMemoryRequirements r;vkGetBufferMemoryRequirements(vd,b,&r);
  VkPhysicalDeviceMemoryProperties mp;vkGetPhysicalDeviceMemoryProperties(vp,&mp);uint32_t t=0;while(!(r.memoryTypeBits>>t&1&&(mp.memoryTypes[t].propertyFlags&6)==6))t++;
  VkMemoryAllocateInfo ma{VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO};ma.allocationSize=r.size;ma.memoryTypeIndex=t;good(vkAllocateMemory(vd,&ma,nullptr,&m));vkBindBufferMemory(vd,b,m,0);
  vkDeviceWaitIdle(vd);vkResetCommandPool(vd,fd.CommandPool,0);VkCommandBufferBeginInfo cb{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};vkBeginCommandBuffer(fd.CommandBuffer,&cb);
  VkImageMemoryBarrier ib{VK_STRUCTURE_TYPE_IMAGE_MEMORY_BARRIER};ib.dstAccessMask=VK_ACCESS_TRANSFER_READ_BIT;ib.oldLayout=VK_IMAGE_LAYOUT_PRESENT_SRC_KHR;ib.newLayout=VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL;ib.image=fd.Backbuffer;ib.subresourceRange={VK_IMAGE_ASPECT_COLOR_BIT,0,1,0,1};
  vkCmdPipelineBarrier(fd.CommandBuffer,VK_PIPELINE_STAGE_ALL_COMMANDS_BIT,VK_PIPELINE_STAGE_TRANSFER_BIT,0,0,0,0,0,1,&ib);VkBufferImageCopy c{};c.imageSubresource={VK_IMAGE_ASPECT_COLOR_BIT,0,0,1};c.imageExtent={(uint32_t)W,(uint32_t)H,1};
  vkCmdCopyImageToBuffer(fd.CommandBuffer,fd.Backbuffer,VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL,b,1,&c);std::swap(ib.oldLayout,ib.newLayout);vkCmdPipelineBarrier(fd.CommandBuffer,VK_PIPELINE_STAGE_TRANSFER_BIT,VK_PIPELINE_STAGE_ALL_COMMANDS_BIT,0,0,0,0,0,1,&ib);vkEndCommandBuffer(fd.CommandBuffer);
  VkSubmitInfo si{VK_STRUCTURE_TYPE_SUBMIT_INFO};si.commandBufferCount=1;si.pCommandBuffers=&fd.CommandBuffer;vkQueueSubmit(vq,1,&si,0);vkDeviceWaitIdle(vd);void*p;vkMapMemory(vd,m,0,bi.size,0,&p);save_look(W,H,(unsigned char*)p,W*4,vw.SurfaceFormat.format==VK_FORMAT_B8G8R8A8_UNORM,false);}
static void show_vk(){
  auto&sm=vw.FrameSemaphores[vw.SemaphoreIndex];good(vkAcquireNextImageKHR(vd,vw.Swapchain,UINT64_MAX,sm.ImageAcquiredSemaphore,0,&vw.FrameIndex));auto&fd=vw.Frames[vw.FrameIndex];
  vkWaitForFences(vd,1,&fd.Fence,1,UINT64_MAX);vkResetFences(vd,1,&fd.Fence);vkResetCommandPool(vd,fd.CommandPool,0);VkCommandBufferBeginInfo cb{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};cb.flags=VK_COMMAND_BUFFER_USAGE_ONE_TIME_SUBMIT_BIT;vkBeginCommandBuffer(fd.CommandBuffer,&cb);
  VkClearValue cv{};cv.color={{30/255.f,30/255.f,40/255.f,1}};VkRenderPassBeginInfo rb{VK_STRUCTURE_TYPE_RENDER_PASS_BEGIN_INFO};rb.renderPass=vw.RenderPass;rb.framebuffer=fd.Framebuffer;rb.renderArea.extent={(uint32_t)vw.Width,(uint32_t)vw.Height};rb.clearValueCount=1;rb.pClearValues=&cv;
  vkCmdBeginRenderPass(fd.CommandBuffer,&rb,VK_SUBPASS_CONTENTS_INLINE);ImGui_ImplVulkan_RenderDrawData(ImGui::GetDrawData(),fd.CommandBuffer);vkCmdEndRenderPass(fd.CommandBuffer);
  VkPipelineStageFlags st=VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT;auto&done=vw.FrameSemaphores[vw.SemaphoreIndex].RenderCompleteSemaphore;VkSubmitInfo si{VK_STRUCTURE_TYPE_SUBMIT_INFO};si.waitSemaphoreCount=1;si.pWaitSemaphores=&sm.ImageAcquiredSemaphore;si.pWaitDstStageMask=&st;si.commandBufferCount=1;si.pCommandBuffers=&fd.CommandBuffer;si.signalSemaphoreCount=1;si.pSignalSemaphores=&done;
  vkEndCommandBuffer(fd.CommandBuffer);good(vkQueueSubmit(vq,1,&si,fd.Fence));
  VkPresentInfoKHR pi{VK_STRUCTURE_TYPE_PRESENT_INFO_KHR};pi.waitSemaphoreCount=1;pi.pWaitSemaphores=&done;pi.swapchainCount=1;pi.pSwapchains=&vw.Swapchain;pi.pImageIndices=&vw.FrameIndex;good(vkQueuePresentKHR(vq,&pi));
  if(look_now())look_vk(fd);
  vw.SemaphoreIndex=(vw.SemaphoreIndex+1)%vw.SemaphoreCount;}
// `wait`: follows the pace of the screen, as an app does. Otherwise it draws as many frames as it can.
static void open_window(const char*title,int w,int h,bool wait){
  W=w;H=h;waits=wait;if(auto*e=getenv("IMGUI_WITH"))way=e;SetProcessDpiAwarenessContext(DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2);
  WNDCLASSEXW c{sizeof c};c.style=CS_OWNDC;c.lpfnWndProc=on_message;c.hInstance=GetModuleHandle(0);c.hCursor=LoadCursor(0,IDC_ARROW);c.lpszClassName=L"imgui";RegisterClassExW(&c);
  RECT r{0,0,w,h};hwnd=CreateWindowW(L"imgui",L"imgui",WS_OVERLAPPEDWINDOW,60,60,100,100,0,0,c.hInstance,0);AdjustWindowRectExForDpi(&r,WS_OVERLAPPEDWINDOW,0,0,GetDpiForWindow(hwnd));SetWindowPos(hwnd,0,0,0,r.right-r.left,r.bottom-r.top,SWP_NOMOVE|SWP_NOZORDER);
  ImGui::CreateContext();ImGui::GetIO().IniFilename=nullptr;ImGui::StyleColorsDark();
  if(way=="gl"){ImGui_ImplWin32_InitForOpenGL(hwnd);dc=GetDC(hwnd);PIXELFORMATDESCRIPTOR p{sizeof p,1,PFD_DRAW_TO_WINDOW|PFD_SUPPORT_OPENGL|PFD_DOUBLEBUFFER,PFD_TYPE_RGBA,32};SetPixelFormat(dc,ChoosePixelFormat(dc,&p),&p);wglMakeCurrent(dc,wglCreateContext(dc));
    if(auto s=(BOOL(WINAPI*)(int))(void*)wglGetProcAddress("wglSwapIntervalEXT"))s(wait);ImGui_ImplOpenGL3_Init();on_card((const char*)glGetString(GL_RENDERER));}
  else ImGui_ImplWin32_Init(hwnd);
  if(way=="dx11"){D3D_FEATURE_LEVEL got;if(D3D11CreateDevice(0,D3D_DRIVER_TYPE_HARDWARE,0,0,0,0,D3D11_SDK_VERSION,&dev,&got,&ctx)<0){puts("no Direct3D 11");exit(1);}
    IDXGIDevice1*dd;IDXGIAdapter*a;IDXGIFactory5*f;dev->QueryInterface(__uuidof(IDXGIDevice1),(void**)&dd);dd->GetAdapter(&a);a->GetParent(__uuidof(IDXGIFactory5),(void**)&f);DXGI_ADAPTER_DESC ad;a->GetDesc(&ad);char q[128];snprintf(q,128,"%ls",ad.Description);on_card(q);
    BOOL can=0;f->CheckFeatureSupport(DXGI_FEATURE_PRESENT_ALLOW_TEARING,&can,sizeof can);tear=can&&!wait?1:0;
    DXGI_SWAP_CHAIN_DESC1 d{};d.Width=w;d.Height=h;d.Format=DXGI_FORMAT_R8G8B8A8_UNORM;d.SampleDesc.Count=1;d.BufferUsage=DXGI_USAGE_RENDER_TARGET_OUTPUT;d.BufferCount=3;d.SwapEffect=DXGI_SWAP_EFFECT_FLIP_DISCARD;d.Flags=tear?DXGI_SWAP_CHAIN_FLAG_ALLOW_TEARING:0;
    if(f->CreateSwapChainForHwnd(dev,hwnd,&d,0,0,&chain)<0){puts("no swap chain");exit(1);}ID3D11Texture2D*t;chain->GetBuffer(0,__uuidof(ID3D11Texture2D),(void**)&t);dev->CreateRenderTargetView(t,0,&target);t->Release();ImGui_ImplDX11_Init(dev,ctx);}
  if(way=="vk")start_vk();
  ShowWindow(hwnd,SW_SHOWNORMAL);GetClientRect(hwnd,&r);size_is(r.right,r.bottom);}
static ImTextureID picture(const unsigned char*dots,int w,int h){
  if(way=="gl"){GLuint t;glGenTextures(1,&t);glBindTexture(GL_TEXTURE_2D,t);glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MIN_FILTER,GL_LINEAR);glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MAG_FILTER,GL_LINEAR);glTexImage2D(GL_TEXTURE_2D,0,GL_RGBA,w,h,0,GL_RGBA,GL_UNSIGNED_BYTE,dots);return t;}
  if(way=="dx11"){D3D11_TEXTURE2D_DESC d{};d.Width=w;d.Height=h;d.MipLevels=d.ArraySize=d.SampleDesc.Count=1;d.Format=DXGI_FORMAT_R8G8B8A8_UNORM;d.BindFlags=D3D11_BIND_SHADER_RESOURCE;D3D11_SUBRESOURCE_DATA s{dots,(UINT)w*4};ID3D11Texture2D*t;ID3D11ShaderResourceView*v;dev->CreateTexture2D(&d,&s,&t);dev->CreateShaderResourceView(t,0,&v);return (ImTextureID)v;}
  // Dear ImGui's own Vulkan backend puts it on the card.
  auto*t=new ImTextureData;t->Create(ImTextureFormat_RGBA32,w,h);memcpy(t->GetPixels(),dots,w*h*4);ImGui_ImplVulkan_UpdateTexture(t);return t->GetTexID();}
static void messages(){MSG m;while(PeekMessageW(&m,0,0,0,PM_REMOVE)){TranslateMessage(&m);DispatchMessageW(&m);}}
static void new_frame(){if(way=="gl")ImGui_ImplOpenGL3_NewFrame();else if(way=="vk")ImGui_ImplVulkan_NewFrame();else ImGui_ImplDX11_NewFrame();ImGui_ImplWin32_NewFrame();ImGui::NewFrame();}
static void show_frame(){
  ImGui::Render();
  if(way=="gl"){glViewport(0,0,W,H);glClearColor(30/255.f,30/255.f,40/255.f,1);glClear(GL_COLOR_BUFFER_BIT);ImGui_ImplOpenGL3_RenderDrawData(ImGui::GetDrawData());
    if(look_now()){std::vector<unsigned char> q(W*H*4);glReadPixels(0,0,W,H,GL_RGBA,GL_UNSIGNED_BYTE,q.data());save_look(W,H,q.data(),W*4,false,true);}SwapBuffers(dc);}
  else if(way=="vk")show_vk();
  else{float c[]={30/255.f,30/255.f,40/255.f,1};ctx->OMSetRenderTargets(1,&target,0);ctx->ClearRenderTargetView(target,c);ImGui_ImplDX11_RenderDrawData(ImGui::GetDrawData());
    if(look_now()){ID3D11Texture2D*b,*s;chain->GetBuffer(0,__uuidof(ID3D11Texture2D),(void**)&b);D3D11_TEXTURE2D_DESC d;b->GetDesc(&d);d.Usage=D3D11_USAGE_STAGING;d.BindFlags=0;d.CPUAccessFlags=D3D11_CPU_ACCESS_READ;d.MiscFlags=0;dev->CreateTexture2D(&d,0,&s);ctx->CopyResource(s,b);D3D11_MAPPED_SUBRESOURCE m;ctx->Map(s,0,D3D11_MAP_READ,0,&m);save_look(W,H,(unsigned char*)m.pData,m.RowPitch,false,false);ctx->Unmap(s,0);}
    chain->Present(waits?1:0,tear?DXGI_PRESENT_ALLOW_TEARING:0);}}
