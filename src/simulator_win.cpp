#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <commdlg.h>
#include <commctrl.h>
#include <windowsx.h>
#include "ecl/vm.hpp"
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <fstream>
#include <filesystem>
#include <iomanip>
#include <memory>
#include <limits>
#include <sstream>
#include <string>
#include <vector>

#ifndef ECL_PROJECT_ROOT
#define ECL_PROJECT_ROOT L"."
#endif

namespace {
constexpr int ID_OPEN=101, ID_SAVE=102, ID_BUILD_RUN=103, ID_STOP=104, ID_TEXT=105, ID_BUTTON=106, ID_SLIDER=107, ID_RECT=108;
constexpr UINT TIMER_ID=1;
constexpr int SCREEN_W=240, SCREEN_H=320, CANVAS_X=620, CANVAS_Y=52, SCALE=2;
HWND g_window=nullptr, g_editor=nullptr, g_log=nullptr;
HDC g_screenDc=nullptr;
HBITMAP g_bitmap=nullptr;
HGDIOBJ g_oldBitmap=nullptr;
std::unique_ptr<ecl::VM> g_vm;
std::vector<uint8_t> g_file, g_code, g_verify;
std::wstring g_currentFile;
COLORREF g_textColor=RGB(255,255,255);
int g_textSize=1, g_touchX=-1, g_touchY=-1, g_sliderX=-1, g_sliderY=-1, g_sliderW=0;
bool g_touch=false, g_dragging=false, g_justPressed=false, g_released=false, g_clickPending=false;
bool g_screenDirty=false;
POINT g_pressPoint{};
struct SliderCache { int x=0,y=0,w=0,value=-1; bool valid=false,dirty=true; };
struct ButtonCache { int x=0,y=0,w=0,h=0; std::wstring label; bool valid=false,dirty=true; };
SliderCache g_sliderCache[8];
ButtonCache g_buttonCache[12];
std::chrono::steady_clock::time_point g_started;

COLORREF color565(int32_t c) {
  const unsigned r=(static_cast<uint32_t>(c)>>11)&31, g=(static_cast<uint32_t>(c)>>5)&63, b=static_cast<uint32_t>(c)&31;
  return RGB((r*255+15)/31,(g*255+31)/63,(b*255+15)/31);
}
RECT canvasRect() { return {CANVAS_X,CANVAS_Y,CANVAS_X+SCREEN_W*SCALE,CANVAS_Y+SCREEN_H*SCALE}; }
void refresh() { if(g_window){RECT r=canvasRect();InvalidateRect(g_window,&r,FALSE);} }
void fill(int x,int y,int w,int h,COLORREF c) {
  if(!g_screenDc)return; RECT r{x,y,x+w,y+h}; HBRUSH b=CreateSolidBrush(c); FillRect(g_screenDc,&r,b); DeleteObject(b); g_screenDirty=true;
}
void line(int x1,int y1,int x2,int y2,COLORREF c) {
  if(!g_screenDc)return; HPEN p=CreatePen(PS_SOLID,1,c); auto old=SelectObject(g_screenDc,p); MoveToEx(g_screenDc,x1,y1,nullptr); LineTo(g_screenDc,x2,y2); SelectObject(g_screenDc,old); DeleteObject(p); g_screenDirty=true;
}
void circle(int x,int y,int r,COLORREF c) {
  if(!g_screenDc)return; HBRUSH b=CreateSolidBrush(c); auto old=SelectObject(g_screenDc,b); auto pen=SelectObject(g_screenDc,GetStockObject(NULL_PEN)); Ellipse(g_screenDc,x-r,y-r,x+r+1,y+r+1); SelectObject(g_screenDc,pen); SelectObject(g_screenDc,old); DeleteObject(b); g_screenDirty=true;
}
void text(int x,int y,const std::wstring& value) {
  if(!g_screenDc)return; SetBkMode(g_screenDc,TRANSPARENT); SetTextColor(g_screenDc,g_textColor);
  HFONT font=CreateFontW(8*g_textSize,6*g_textSize,0,0,FW_NORMAL,FALSE,FALSE,FALSE,ANSI_CHARSET,OUT_DEFAULT_PRECIS,CLIP_DEFAULT_PRECIS,NONANTIALIASED_QUALITY,FF_MODERN,L"Consolas");
  auto old=SelectObject(g_screenDc,font); TextOutW(g_screenDc,x,y,value.c_str(),static_cast<int>(value.size())); SelectObject(g_screenDc,old); DeleteObject(font); g_screenDirty=true;
}
void invalidateWidgets(int x,int y,int w,int h) {
  const int r=x+w,b=y+h;
  for(auto& s:g_sliderCache) if(s.valid&&x<s.x+s.w+7&&r>s.x-7&&y<s.y+11&&b>s.y-3)s.dirty=true;
  for(auto& q:g_buttonCache) if(q.valid&&x<q.x+q.w&&r>q.x&&y<q.y+q.h&&b>q.y)q.dirty=true;
}
std::wstring widen(const char* s) {
  if(!s)return L""; const int n=MultiByteToWideChar(CP_UTF8,0,s,-1,nullptr,0); if(n<=1)return L"";
  std::wstring out(n,L'\0'); MultiByteToWideChar(CP_UTF8,0,s,-1,out.data(),n); out.pop_back(); return out;
}
void logLine(const std::wstring& s) {
  if(!g_log)return; const int n=GetWindowTextLengthW(g_log); SendMessageW(g_log,EM_SETSEL,n,n); SendMessageW(g_log,EM_REPLACESEL,FALSE,reinterpret_cast<LPARAM>((s+L"\r\n").c_str()));
}
std::wstring readFile(const std::wstring& path) {
  std::ifstream f(std::filesystem::path(path),std::ios::binary); if(!f)return L"";
  std::string bytes((std::istreambuf_iterator<char>(f)),{}); if(bytes.empty())return L"";
  int n=MultiByteToWideChar(CP_UTF8,0,bytes.data(),static_cast<int>(bytes.size()),nullptr,0); std::wstring out(n,L'\0'); MultiByteToWideChar(CP_UTF8,0,bytes.data(),static_cast<int>(bytes.size()),out.data(),n); return out;
}
std::string narrow(const std::wstring& s) {
  int n=WideCharToMultiByte(CP_UTF8,0,s.data(),static_cast<int>(s.size()),nullptr,0,nullptr,nullptr); std::string out(n,'\0'); WideCharToMultiByte(CP_UTF8,0,s.data(),static_cast<int>(s.size()),out.data(),n,nullptr,nullptr); return out;
}
bool compileSource() {
  const int count=GetWindowTextLengthW(g_editor); std::wstring source(count+1,L'\0'); GetWindowTextW(g_editor,source.data(),count+1); source.resize(count);
  wchar_t tempDir[MAX_PATH], srcPath[MAX_PATH], outPath[MAX_PATH]; GetTempPathW(MAX_PATH,tempDir);
  GetTempFileNameW(tempDir,L"ecl",0,srcPath); std::wstring sourcePath=srcPath; sourcePath+=L".ecl"; DeleteFileW(srcPath);
  std::wstring bytecodePath=std::wstring(tempDir)+L"ecl-simulator.ecb";
  { std::ofstream f(std::filesystem::path(sourcePath),std::ios::binary); const auto utf8=narrow(source); f.write(utf8.data(),static_cast<std::streamsize>(utf8.size())); }
  const std::wstring compiler=std::wstring(ECL_PROJECT_ROOT)+L"\\tools\\eclc.py";
  std::wstring command=L"python \""+compiler+L"\" \""+sourcePath+L"\" -o \""+bytecodePath+L"\"";
  SECURITY_ATTRIBUTES sa{sizeof(sa),nullptr,TRUE}; HANDLE outRead=nullptr,outWrite=nullptr;
  if(!CreatePipe(&outRead,&outWrite,&sa,0)){logLine(L"Could not create compiler output pipe");return false;}
  SetHandleInformation(outRead,HANDLE_FLAG_INHERIT,0);
  STARTUPINFOW si{}; si.cb=sizeof(si); si.dwFlags=STARTF_USESTDHANDLES; si.hStdOutput=outWrite; si.hStdError=outWrite; si.hStdInput=GetStdHandle(STD_INPUT_HANDLE);
  PROCESS_INFORMATION pi{}; BOOL created=CreateProcessW(nullptr,command.data(),nullptr,nullptr,TRUE,CREATE_NO_WINDOW,nullptr,ECL_PROJECT_ROOT,&si,&pi);
  CloseHandle(outWrite);
  if(!created){CloseHandle(outRead);logLine(L"Could not start Python. Install Python 3 and ensure python.exe is on PATH.");return false;}
  std::string output; char buf[512]; DWORD got=0; while(ReadFile(outRead,buf,sizeof(buf),&got,nullptr)&&got)output.append(buf,got);
  WaitForSingleObject(pi.hProcess,10000); DWORD code=1; GetExitCodeProcess(pi.hProcess,&code); CloseHandle(pi.hThread); CloseHandle(pi.hProcess); CloseHandle(outRead);
  DeleteFileW(sourcePath.c_str());
  if(code!=0){logLine(L"Compile failed:");logLine(widen(output.c_str()));return false;}
  std::ifstream f(std::filesystem::path(bytecodePath),std::ios::binary); if(!f){logLine(L"Compiler did not create bytecode");return false;}
  g_file.assign(std::istreambuf_iterator<char>(f),{}); g_code.resize(g_file.size()); g_verify.resize(ecl::VM::workspaceSize(g_file.size()>=8?g_file.size()-8:0));
  logLine(L"Compiled ECL successfully"); return true;
}
void stopVm() { KillTimer(g_window,TIMER_ID); g_vm.reset(); logLine(L"Stopped"); }
void drawButton(int x,int y,int w,int h,const char* label) {
  const std::wstring name=widen(label); int slot=-1;
  for(int i=0;i<12;++i){auto& q=g_buttonCache[i];if(q.valid&&q.x==x&&q.y==y&&q.w==w&&q.h==h&&q.label==name){slot=i;break;}if(slot<0&&!q.valid)slot=i;}
  if(slot>=0&&g_buttonCache[slot].valid&&!g_buttonCache[slot].dirty)return;
  if(slot>=0){g_buttonCache[slot]={x,y,w,h,name,true,false};}
  fill(x,y,w,h,RGB(35,48,65)); line(x,y,x+w,y,RGB(105,135,165)); line(x,y+h,x+w,y+h,RGB(105,135,165));
  line(x,y,x,y+h,RGB(105,135,165)); line(x+w,y,x+w,y+h,RGB(105,135,165)); text(x+5,y+4,name);
}
bool tapped(int x,int y,int w,int h) {
  if(!g_clickPending || g_touchX<x || g_touchY<y || g_touchX>=x+w || g_touchY>=y+h)return false;
  g_clickPending=false; return true;
}
ecl::Host makeHost() {
  ecl::Host h;
  h.service=[](){}; h.exitRequested=[](){return false;}; h.waitMs=[](uint32_t){};
  h.print=[](int32_t v){logLine(std::to_wstring(v));}; h.printFloat=[](float v){std::wostringstream s;s<<std::fixed<<std::setprecision(4)<<v;logLine(s.str());};
  h.timeMs=[](){return static_cast<uint32_t>(std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::steady_clock::now()-g_started).count());};
  h.screenClear=[](int32_t c){fill(0,0,SCREEN_W,SCREEN_H,color565(c));for(auto& s:g_sliderCache)s.valid=false;for(auto& b:g_buttonCache)b.valid=false;};
  h.screenText=[](int x,int y,const char* s){text(x,y,widen(s));};
  h.screenNumber=[](int x,int y,int32_t v){text(x,y,std::to_wstring(v));};
  h.screenFloat=[](int x,int y,float v,int d){std::wostringstream s;s<<std::fixed<<std::setprecision(std::clamp(d,0,6))<<v;text(x,y,s.str());};
  h.screenTextColor=[](int32_t c){g_textColor=color565(c);}; h.screenTextSize=[](int32_t s){g_textSize=std::clamp(s,1,4);};
  h.screenRect=[](int x,int y,int w,int hh,int32_t c){invalidateWidgets(x,y,w,hh);fill(x,y,w,hh,color565(c));};
  h.screenCircle=[](int x,int y,int r,int32_t c){invalidateWidgets(x-r,y-r,2*r+1,2*r+1);circle(x,y,r,color565(c));};
  h.screenLine=[](int x1,int y1,int x2,int y2,int32_t c){invalidateWidgets(std::min(x1,x2),std::min(y1,y2),std::abs(x2-x1)+1,std::abs(y2-y1)+1);line(x1,y1,x2,y2,color565(c));};
  h.screenChar=[](int x,int y,int c){text(x,y,std::wstring(1,static_cast<wchar_t>(c&255)));};
  h.screenBrightness=[](int){}; h.screenRotation=[](int){}; h.screenWidth=[](){return SCREEN_W;}; h.screenHeight=[](){return SCREEN_H;};
  h.touchPressed=[](){return g_touch;}; h.touchJustPressed=[](){bool v=g_justPressed;g_justPressed=false;return v;};
  h.touchDragging=[](){return g_touch&&g_dragging;}; h.touchReleased=[](){bool v=g_released;g_released=false;return v;};
  h.touchX=[](){return g_touchX;}; h.touchY=[](){return g_touchY;}; h.touchRawX=[](){return g_touchX;}; h.touchRawY=[](){return g_touchY;};
  h.uiButton=[](int x,int y,int w,int hh,const char* label){drawButton(x,y,w,hh,label);return tapped(x,y,w,hh);};
  h.uiSlider=[](int x,int y,int w,int value){
    if(g_touch && g_touchY>=y-8 && g_touchY<=y+20 && g_touchX>=x-4 && g_touchX<=x+w+4){value=std::clamp((g_touchX-x)*1000/std::max(1,w),0,1000);g_sliderX=x;g_sliderY=y;g_sliderW=w;}
    value=std::clamp(value,0,1000);int slot=-1;
    for(int i=0;i<8;++i){auto& s=g_sliderCache[i];if(s.valid&&s.x==x&&s.y==y&&s.w==w){slot=i;break;}if(slot<0&&!s.valid)slot=i;}
    if(slot>=0&&(!g_sliderCache[slot].valid||g_sliderCache[slot].dirty||g_sliderCache[slot].value!=value)){
      auto& s=g_sliderCache[slot];s={x,y,w,value,true,false};
      fill(x-5,y-2,w+10,12,RGB(66,66,66));
      fill(x,y+1,(w*value)/1000,6,RGB(0,205,235));
      circle(x+(w*value)/1000,y+4,5,RGB(245,250,255));
    }
    return value;
  };
  h.randomRange=[](int32_t lo,int32_t hi){static uint32_t seed=0x1234567;seed=seed*1664525u+1013904223u;return hi>lo?lo+static_cast<int32_t>(seed%static_cast<uint32_t>(hi-lo)):lo;};
  h.gpioMode=[](int p,int m){logLine(L"GPIO mode simulated: "+std::to_wstring(p)+L", "+std::to_wstring(m));};
  h.gpioWrite=[](int p,int v){logLine(L"GPIO write simulated: "+std::to_wstring(p)+L" = "+std::to_wstring(v));};
  h.gpioRead=[](int){return 0;}; h.analogRead=[](int){return 512;}; h.analogWrite=[](int,int){}; h.temperatureCentiC=[](){return 2150;};
  h.neoPixelBegin=[](int,int){return true;}; h.neoPixelSet=[](int,int,int,int){return true;}; h.neoPixelShow=[](){}; h.speakerTone=[](int,int){}; h.speakerStop=[](){};
  h.wifiConnect=[](){logLine(L"Wi-Fi is simulated; no network request was made");return true;}; h.wifiConnected=[](){return false;};
  h.wifiHttpGet=[](const char*,const char*){logLine(L"HTTP is unavailable in simulator");return false;}; h.wifiHttpStatus=[](){return 0;}; h.wifiHttpBytes=[](){return 0;}; h.wifiHttpDone=[](){return true;};
  h.wifiHttpsGet=[](const char*,const char*){logLine(L"HTTPS GET is unavailable in simulator");return false;};
  h.wifiHttpPost=[](const char*,const char*,const char*){logLine(L"HTTP POST is unavailable in simulator");return false;};
  h.wifiHttpsPost=[](const char*,const char*,const char*){logLine(L"HTTPS POST is unavailable in simulator");return false;};
  h.wifiHttpBodySize=[](){return 0;}; h.wifiHttpBodyByte=[](int){return -1;};
  h.jsonNumber=[](const char*){return std::numeric_limits<float>::quiet_NaN();}; h.jsonBool=[](const char*){return -1;}; h.jsonStringLength=[](const char*){return -1;}; h.jsonStringByte=[](const char*,int){return -1;};
  h.wifiImageGet=[](const char* host,const char* path){logLine(L"Simulated HTTPS image request: "+widen(host)+L"/"+widen(path));return false;};
  h.wifiWeatherGet=[](){return false;}; h.wifiWeatherTemperature=[](){return -99999;}; h.wifiWeatherHumidity=[](){return -1;}; h.wifiWeatherCode=[](){return -1;}; h.wifiScan=[](){return 0;}; h.wifiNetworkCount=[](){return 0;}; h.wifiNetworkDraw=[](int,int,int){};
  h.wifiImageError=[](){return 0;}; h.ntpSync=[](){return false;};h.ntpEpoch=[](){return -1;};
  h.bleBegin=[](){logLine(L"BLE requires the PyPortal NINA hardware; unavailable in desktop simulator");return false;};
  h.blePoll=[](){};h.bleConnected=[](){return false;};h.bleAvailable=[](){return 0;};h.bleRead=[](){return -1;};h.bleWrite=[](int){return false;};h.bleScanStart=[](){logLine(L"BLE scan requires the PyPortal NINA hardware");return false;};h.bleScanStop=[](){};h.bleScanCount=[](){return 0;};h.bleScanDraw=[](int,int,int){};
  h.serialBegin=[](int){return true;};h.serialAvailable=[](){return 0;};h.serialRead=[](){return -1;};h.serialWrite=[](int){return true;};
  h.usbSerialAvailable=[](){return 0;};h.usbSerialRead=[](){return -1;};h.usbSerialWrite=[](int){return true;};h.keyboardShow=[](){};h.keyboardRead=[](){return -1;};
  h.fileWrite=[](const char* p,const char* s,int32_t n,bool num,bool append){logLine(std::wstring(append?L"file_append: ":L"file_write: ")+widen(p)+L" (simulated)");return true;};
  h.fileSize=[](const char*){return 0;};h.fileReadByte=[](const char*,int32_t){return -1;}; h.imageBmp=[](const char*,int,int){return false;};h.imagePng=[](const char*,int,int){return false;};
  h.appCount=[](){return 0;};h.appDraw=[](int,int,int){};h.appSwitch=[](int){logLine(L"App switching is not simulated");return true;};
  h.appFolderCount=[](int){return 0;};h.appFolderId=[](int,int){return -1;};h.appFolderValid=[](int){return false;};h.appFolderParent=[](int){return -1;};h.appFolderDraw=[](int,int,int,int){};h.appFolderTitle=[](int,int,int){};h.appsCountInFolder=[](int){return 0;};h.appsDrawInFolder=[](int,int,int,int){};h.appRunInFolder=[](int,int){return false;};h.launcherStateGet=[](int){return 0;};h.launcherStateSet=[](int,int){};
  h.i2cRead=[](int,int){return -1;};h.i2cWrite=[](int,int,int){return false;};h.i2cProbe=[](int){return false;};h.spiBegin=[](int,int){return true;};h.spiSelect=[](int,bool){return true;};h.spiTransfer=[](int){return 255;};h.spiEnd=[](){};h.pulseIn=[](int,int,uint32_t){return 0;};h.touchCalibrationReload=[](){return false;};
  return h;
}
void runCompiled() {
  if(!compileSource())return;
  g_vm=std::make_unique<ecl::VM>(makeHost()); std::string error;
  if(!g_vm->load(g_file.data(),g_file.size(),g_code.data(),g_code.size(),g_verify.data(),g_verify.size(),error)){g_vm.reset();logLine(L"Load failed: "+widen(error.c_str()));return;}
  g_started=std::chrono::steady_clock::now(); SetTimer(g_window,TIMER_ID,16,nullptr); logLine(L"Running. Click inside the LCD preview to send touch input.");
}
void openSource() {
  wchar_t path[MAX_PATH]=L""; OPENFILENAMEW ofn{};ofn.lStructSize=sizeof(ofn);ofn.hwndOwner=g_window;ofn.lpstrFilter=L"ECL source (*.ecl)\0*.ecl\0All files\0*.*\0";ofn.lpstrFile=path;ofn.nMaxFile=MAX_PATH;ofn.Flags=OFN_FILEMUSTEXIST|OFN_PATHMUSTEXIST;
  if(GetOpenFileNameW(&ofn)){g_currentFile=path;const std::wstring source=readFile(g_currentFile);SetWindowTextW(g_editor,source.c_str());logLine(L"Opened "+g_currentFile);}
}
void saveSource() {
  if(g_currentFile.empty()){openSource();if(g_currentFile.empty())return;}
  const int n=GetWindowTextLengthW(g_editor);std::wstring source(n+1,L'\0');GetWindowTextW(g_editor,source.data(),n+1);source.resize(n);const auto bytes=narrow(source);
  std::ofstream f(std::filesystem::path(g_currentFile),std::ios::binary|std::ios::trunc);f.write(bytes.data(),static_cast<std::streamsize>(bytes.size()));logLine(L"Saved "+g_currentFile);
}
void insertSnippet(const wchar_t* snippet) { SendMessageW(g_editor,EM_REPLACESEL,TRUE,reinterpret_cast<LPARAM>(snippet)); SetFocus(g_editor); }
LRESULT CALLBACK windowProc(HWND hwnd,UINT msg,WPARAM wp,LPARAM lp) {
  switch(msg){
    case WM_CREATE:{
      g_window=hwnd;g_editor=CreateWindowExW(WS_EX_CLIENTEDGE,L"EDIT",L"",WS_CHILD|WS_VISIBLE|WS_VSCROLL|WS_HSCROLL|ES_MULTILINE|ES_AUTOVSCROLL|ES_AUTOHSCROLL|ES_NOHIDESEL,12,48,590,706,hwnd,(HMENU)200,GetModuleHandleW(nullptr),nullptr);
      SendMessageW(g_editor,WM_SETFONT,(WPARAM)GetStockObject(ANSI_FIXED_FONT),TRUE);
      g_log=CreateWindowExW(WS_EX_CLIENTEDGE,L"EDIT",L"Simulator ready. Edit ECL source, then Build + Run.\r\n",WS_CHILD|WS_VISIBLE|WS_VSCROLL|ES_MULTILINE|ES_READONLY,620,712,480,116,hwnd,(HMENU)201,GetModuleHandleW(nullptr),nullptr);
      CreateWindowW(L"BUTTON",L"Open",WS_CHILD|WS_VISIBLE,12,10,65,30,hwnd,(HMENU)ID_OPEN,nullptr,nullptr);CreateWindowW(L"BUTTON",L"Save",WS_CHILD|WS_VISIBLE,82,10,65,30,hwnd,(HMENU)ID_SAVE,nullptr,nullptr);
      CreateWindowW(L"BUTTON",L"Build + Run",WS_CHILD|WS_VISIBLE,152,10,110,30,hwnd,(HMENU)ID_BUILD_RUN,nullptr,nullptr);CreateWindowW(L"BUTTON",L"Stop",WS_CHILD|WS_VISIBLE,268,10,62,30,hwnd,(HMENU)ID_STOP,nullptr,nullptr);
      CreateWindowW(L"BUTTON",L"Text",WS_CHILD|WS_VISIBLE,336,10,62,30,hwnd,(HMENU)ID_TEXT,nullptr,nullptr);CreateWindowW(L"BUTTON",L"Button",WS_CHILD|WS_VISIBLE,402,10,75,30,hwnd,(HMENU)ID_BUTTON,nullptr,nullptr);
      CreateWindowW(L"BUTTON",L"Slider",WS_CHILD|WS_VISIBLE,481,10,70,30,hwnd,(HMENU)ID_SLIDER,nullptr,nullptr);CreateWindowW(L"BUTTON",L"Rect",WS_CHILD|WS_VISIBLE,555,10,60,30,hwnd,(HMENU)ID_RECT,nullptr,nullptr);
      HDC dc=GetDC(hwnd);g_screenDc=CreateCompatibleDC(dc);g_bitmap=CreateCompatibleBitmap(dc,SCREEN_W,SCREEN_H);g_oldBitmap=SelectObject(g_screenDc,g_bitmap);ReleaseDC(hwnd,dc);fill(0,0,SCREEN_W,SCREEN_H,RGB(0,0,0));
      g_currentFile=std::wstring(ECL_PROJECT_ROOT)+L"\\examples\\gui_components.ecl";SetWindowTextW(g_editor,readFile(g_currentFile).c_str());return 0;}
    case WM_COMMAND:switch(LOWORD(wp)){case ID_OPEN:openSource();return 0;case ID_SAVE:saveSource();return 0;case ID_BUILD_RUN:KillTimer(hwnd,TIMER_ID);g_vm.reset();runCompiled();return 0;case ID_STOP:stopVm();return 0;
      case ID_TEXT:insertSnippet(L"screen_text(8.0, 40.0, \"Label\")\r\n");return 0;
      case ID_BUTTON:insertSnippet(L"if (ui_button(8.0, 260.0, 100.0, 32.0, \"BUTTON\")) { }\r\n");return 0;
      case ID_SLIDER:insertSnippet(L"let control_value = ui_slider(8.0, 210.0, 224.0, 500.0)\r\n");return 0;
      case ID_RECT:insertSnippet(L"screen_rect(8.0, 80.0, 120.0, 60.0, CYAN)\r\n");return 0;}break;
    case WM_TIMER:if(wp==TIMER_ID&&g_vm){std::string err;const bool done=g_vm->run(err,4000);if(done){KillTimer(hwnd,TIMER_ID);logLine(L"Program halted");}else if(err!="Execution step limit reached"){KillTimer(hwnd,TIMER_ID);logLine(L"Runtime error: "+widen(err.c_str()));}if(g_screenDirty){g_screenDirty=false;refresh();}}return 0;
    case WM_LBUTTONDOWN:{int px=GET_X_LPARAM(lp),py=GET_Y_LPARAM(lp);if(px>=CANVAS_X&&px<CANVAS_X+SCREEN_W*SCALE&&py>=CANVAS_Y&&py<CANVAS_Y+SCREEN_H*SCALE){g_touchX=(px-CANVAS_X)/SCALE;g_touchY=(py-CANVAS_Y)/SCALE;g_pressPoint={g_touchX,g_touchY};g_touch=true;g_dragging=false;g_justPressed=true;g_clickPending=true;SetCapture(hwnd);}return 0;}
    case WM_MOUSEMOVE:if(g_touch){g_touchX=(GET_X_LPARAM(lp)-CANVAS_X)/SCALE;g_touchY=(GET_Y_LPARAM(lp)-CANVAS_Y)/SCALE;if(std::abs(g_touchX-g_pressPoint.x)>=8||std::abs(g_touchY-g_pressPoint.y)>=8)g_dragging=true;}return 0;
    case WM_LBUTTONUP:if(g_touch){g_touchX=(GET_X_LPARAM(lp)-CANVAS_X)/SCALE;g_touchY=(GET_Y_LPARAM(lp)-CANVAS_Y)/SCALE;g_touch=false;g_released=true;ReleaseCapture();}return 0;
    case WM_PAINT:{PAINTSTRUCT ps;HDC dc=BeginPaint(hwnd,&ps);SetStretchBltMode(dc,COLORONCOLOR);StretchBlt(dc,CANVAS_X,CANVAS_Y,SCREEN_W*SCALE,SCREEN_H*SCALE,g_screenDc,0,0,SCREEN_W,SCREEN_H,SRCCOPY);EndPaint(hwnd,&ps);return 0;}
    case WM_DESTROY:KillTimer(hwnd,TIMER_ID);g_vm.reset();if(g_screenDc){SelectObject(g_screenDc,g_oldBitmap);DeleteObject(g_bitmap);DeleteDC(g_screenDc);}PostQuitMessage(0);return 0;
  }return DefWindowProcW(hwnd,msg,wp,lp);
}
}

int WINAPI WinMain(HINSTANCE instance,HINSTANCE,LPSTR,int show) {
  INITCOMMONCONTROLSEX icc{sizeof(icc),ICC_STANDARD_CLASSES};InitCommonControlsEx(&icc);
  WNDCLASSW wc{};wc.lpfnWndProc=windowProc;wc.hInstance=instance;wc.lpszClassName=L"ECLSimulatorWindow";wc.hCursor=LoadCursor(nullptr,IDC_ARROW);wc.hbrBackground=(HBRUSH)(COLOR_BTNFACE+1);RegisterClassW(&wc);
  HWND hwnd=CreateWindowW(wc.lpszClassName,L"ECL Simulator and GUI Preview",WS_OVERLAPPED|WS_CAPTION|WS_SYSMENU|WS_MINIMIZEBOX|WS_VISIBLE,80,60,1130,880,nullptr,nullptr,instance,nullptr);if(!hwnd)return 1;
  ShowWindow(hwnd,show);UpdateWindow(hwnd);MSG msg;while(GetMessageW(&msg,nullptr,0,0)>0){TranslateMessage(&msg);DispatchMessageW(&msg);}return static_cast<int>(msg.wParam);
}
