#include "ecl/vm.hpp"
#include <fstream>
#include <iostream>
#include <iterator>
#include <chrono>
#include <iomanip>
#include <limits>
int main(int argc,char**argv){
 if(argc!=2){std::cerr<<"usage: ecl-run app.ecb\n";return 2;}
 std::ifstream f(argv[1],std::ios::binary); if(!f){std::cerr<<"cannot open bytecode\n";return 2;}
 std::vector<uint8_t> b((std::istreambuf_iterator<char>(f)),{});
 ecl::Host h;
 h.gpioMode=[](int p,int m){std::cout<<"gpio_mode("<<p<<","<<m<<")\n";};
 h.gpioWrite=[](int p,int v){std::cout<<"gpio_write("<<p<<","<<v<<")\n";};
 h.gpioRead=[](int p){std::cout<<"gpio_read("<<p<<") -> 0 [simulated]\n";return 0;};
 h.waitMs=[](uint32_t ms){std::cout<<"wait("<<ms<<" ms) [simulated]\n";};
 h.print=[](int32_t v){std::cout<<v<<'\n';};
 h.printFloat=[](float v){std::cout<<std::fixed<<std::setprecision(4)<<v<<std::defaultfloat<<'\n';};
 h.screenClear=[](int32_t color){std::cout<<"screen_clear("<<color<<") [simulated]\n";};
 h.screenText=[](int x,int y,const char* text){std::cout<<"screen_text("<<x<<","<<y<<",\""<<text<<"\") [simulated]\n";};
 h.screenNumber=[](int x,int y,int32_t n){std::cout<<"screen_number("<<x<<","<<y<<","<<n<<") [simulated]\n";};
 h.screenFloat=[](int x,int y,float n,int d){std::cout<<"screen_float("<<x<<","<<y<<","<<n<<","<<d<<") [simulated]\n";};
 h.screenRect=[](int x,int y,int w,int h,int32_t c){std::cout<<"screen_rect("<<x<<","<<y<<","<<w<<","<<h<<","<<c<<") [simulated]\n";};
 h.screenCircle=[](int x,int y,int r,int32_t c){std::cout<<"screen_circle("<<x<<","<<y<<","<<r<<","<<c<<") [simulated]\n";};
 h.screenLine=[](int x1,int y1,int x2,int y2,int32_t c){std::cout<<"screen_line("<<x1<<","<<y1<<","<<x2<<","<<y2<<","<<c<<") [simulated]\n";};
 h.screenTextColor=[](int32_t c){std::cout<<"screen_text_color("<<c<<") [simulated]\n";};
 h.screenTextSize=[](int32_t s){std::cout<<"screen_text_size("<<s<<") [simulated]\n";};
 h.fileWrite=[](const char* path,const char* text,int32_t number,bool isNumber,bool append){
  std::cout<<(append?"file_append":"file_write")<<"("<<path<<","<<(isNumber?std::to_string(number):text)<<") [simulated]\n";return true;
 };
 h.fileSize=[](const char* path){std::cout<<"file_size("<<path<<") -> simulated\n";return 0;};
 h.fileReadByte=[](const char* path,int32_t index){std::cout<<"file_read_byte("<<path<<","<<index<<") -> -1 [simulated]\n";return -1;};
 h.touchPressed=[](){return false;};
 h.touchX=[](){return -1;};
 h.touchY=[](){return -1;};
 h.touchRawX=[](){return -1;};
 h.touchRawY=[](){return -1;};
 h.randomRange=[](int32_t low,int32_t){return low;};
 h.analogRead=[](int pin){std::cout<<"analog_read("<<pin<<") -> 0 [simulated]\n";return 0;};
 h.neoPixelBegin=[](int pin,int count){std::cout<<"neopixel_begin("<<pin<<","<<count<<") [simulated]\n";return true;};
 h.neoPixelSet=[](int i,int r,int g,int b){std::cout<<"neopixel_set("<<i<<","<<r<<","<<g<<","<<b<<") [simulated]\n";return true;};
 h.neoPixelShow=[](){std::cout<<"neopixel_show() [simulated]\n";};
 h.speakerTone=[](int hz,int ms){std::cout<<"speaker_tone("<<hz<<","<<ms<<") [simulated]\n";};
 h.speakerStop=[](){std::cout<<"speaker_stop() [simulated]\n";};
 h.temperatureCentiC=[](){return 2150;};
 h.wifiConnect=[](){std::cout<<"wifi_connect() [simulated]\n";return true;};
 h.wifiConnected=[](){return true;};
 h.wifiHttpGet=[](const char* host,const char* path){std::cout<<"wifi_http_get("<<host<<","<<path<<") [simulated]\n";return true;};
 h.wifiHttpsGet=[](const char* host,const char* path){std::cout<<"wifi_https_get("<<host<<","<<path<<") [simulated]\n";return true;};
 h.wifiHttpPost=[](const char* host,const char* path,const char* body){std::cout<<"wifi_http_post("<<host<<","<<path<<","<<body<<") [simulated]\n";return true;};
 h.wifiHttpsPost=[](const char* host,const char* path,const char* body){std::cout<<"wifi_https_post("<<host<<","<<path<<","<<body<<") [simulated]\n";return true;};
 h.wifiImageGet=[](const char* host,const char* path){std::cout<<"wifi_image_get("<<host<<","<<path<<") [simulated]\n";return true;};
 h.wifiHttpBodySize=[](){return 0;}; h.wifiHttpBodyByte=[](int){return -1;};
 h.jsonNumber=[](const char*){return std::numeric_limits<float>::quiet_NaN();};
 h.jsonBool=[](const char*){return -1;}; h.jsonStringLength=[](const char*){return -1;}; h.jsonStringByte=[](const char*,int){return -1;};
 h.wifiHttpStatus=[](){return 200;};
 h.wifiHttpBytes=[](){return 512;};
 h.imageBmp=[](const char* path,int x,int y){std::cout<<"image_bmp("<<path<<","<<x<<","<<y<<") [simulated]\n";return true;};
 h.imagePng=[](const char* path,int x,int y){std::cout<<"image_png("<<path<<","<<x<<","<<y<<") [simulated]\n";return true;};
 const auto startTime=std::chrono::steady_clock::now();
 h.appCount=[](){return 0;};
 h.appDraw=[](int i,int x,int y){std::cout<<"app_draw("<<i<<","<<x<<","<<y<<") [simulated]\n";};
 h.appSwitch=[](int id){std::cout<<(id<0?"app_menu()":"app_run(index)")<<" [simulated]\n";return true;};
 h.timeMs=[startTime](){return static_cast<uint32_t>(std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::steady_clock::now()-startTime).count());};
 std::vector<uint8_t> code(b.size());
 std::vector<uint8_t> workspace(ecl::VM::workspaceSize(b.size() >= 8 ? b.size()-8 : 0));
 ecl::VM vm(h);std::string err;
 if(!vm.load(b.data(),b.size(),code.data(),code.size(),workspace.data(),workspace.size(),err)||!vm.run(err)){std::cerr<<"runtime error: "<<err<<"\n";return 1;}return 0;
}
