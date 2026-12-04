#include "ecl/vm.hpp"
#include <cstring>
#include <limits>

namespace ecl {
namespace {
uint32_t readU32(const uint8_t* p) {
  return uint32_t(p[0]) | (uint32_t(p[1]) << 8) |
         (uint32_t(p[2]) << 16) | (uint32_t(p[3]) << 24);
}
int32_t readI32At(const uint8_t* p) { return static_cast<int32_t>(readU32(p)); }

bool instructionSize(const uint8_t* code, size_t size, size_t pc, size_t& bytes) {
  if (pc >= size) return false;
  const Op op = static_cast<Op>(code[pc]);
  size_t operandBytes = 0;
  if (op == Op::PushI32 || op == Op::Jump || op == Op::JumpIfFalse) operandBytes = 4;
  else if (op == Op::Load || op == Op::Store) operandBytes = 1;
  else if (op == Op::ScreenText || op == Op::UiButton) {
    if (size - pc < 2) return false;
    const size_t stringBytes = code[pc + 1];
    if (!stringBytes || stringBytes > size - pc - 2 || code[pc + 1 + stringBytes] != 0) return false;
    bytes = 2 + stringBytes;
    return true;
  }
  else if (op == Op::FileWriteText || op == Op::FileAppendText ||
           op == Op::FileWriteNumber || op == Op::FileAppendNumber) {
    if (size - pc < 2) return false;
    const size_t pathBytes = code[pc + 1];
    if (!pathBytes || pathBytes > size - pc - 2 || code[pc + 1 + pathBytes] != 0) return false;
    size_t total = 2 + pathBytes;
    if (op == Op::FileWriteText || op == Op::FileAppendText) {
      if (total >= size - pc || !code[pc + total]) return false;
      const size_t textBytes = code[pc + total];
      if (textBytes > size - pc - total - 1 || code[pc + total + textBytes] != 0) return false;
      total += 1 + textBytes;
    }
    bytes = total;
    return true;
  }
  else if (op == Op::WifiHttpGet) {
    if (size - pc < 4) return false;
    const size_t hostBytes = code[pc + 1];
    if (!hostBytes || hostBytes > size - pc - 3 || code[pc + 1 + hostBytes] != 0) return false;
    const size_t pathOffset = pc + 2 + hostBytes;
    if (pathOffset >= size || !code[pathOffset]) return false;
    const size_t pathBytes = code[pathOffset];
    if (pathBytes > size - pathOffset - 1 || code[pathOffset + pathBytes] != 0) return false;
    bytes = 3 + hostBytes + pathBytes;
    return true;
  }
  else if (op == Op::ImageBmp || op == Op::ImagePng || op == Op::FileSize || op == Op::FileReadByte) {
    if (size - pc < 2) return false;
    const size_t pathBytes = code[pc + 1];
    if (!pathBytes || pathBytes > size - pc - 2 || code[pc + 1 + pathBytes] != 0) return false;
    bytes = 2 + pathBytes;
    return true;
  }
  if (operandBytes > size - pc - 1) return false;
  bytes = 1 + operandBytes;
  return true;
}

bool verify(const uint8_t* code, size_t size, uint8_t* boundaries,
            uint8_t* depths, std::string& error) {
  if (!size) { error = "Empty bytecode program"; return false; }
  std::memset(boundaries, 0, size);
  std::memset(depths, 0xff, size);

  // Decode the entire stream first, so no jump can land inside an operand.
  for (size_t pc = 0; pc < size;) {
    boundaries[pc] = 1;
    const uint8_t raw = code[pc];
    if (raw > static_cast<uint8_t>(Op::UiSlider)) {
      error = "Unknown opcode"; return false;
    }
    const Op op = static_cast<Op>(raw);
    size_t bytes = 0;
    if (!instructionSize(code, size, pc, bytes)) { error = "Truncated or invalid instruction operand"; return false; }
    if ((op == Op::Load || op == Op::Store) && code[pc + 1] >= VM::MaxVars) {
      error = "Variable index out of range"; return false;
    }
    pc += bytes;
  }

  // Check jump destinations after all instruction boundaries are known.
  for (size_t pc = 0; pc < size;) {
    const Op op = static_cast<Op>(code[pc]);
    const size_t operand = pc + 1;
    if (op == Op::Jump || op == Op::JumpIfFalse) {
      const int32_t target = readI32At(code + operand);
      if (target < 0 || static_cast<size_t>(target) >= size || !boundaries[target]) {
        error = "Jump target is not an instruction boundary"; return false;
      }
    }
    size_t bytes = 0;
    if (!instructionSize(code, size, pc, bytes)) { error = "Truncated instruction operand"; return false; }
    pc += bytes;
  }

  depths[0] = 0;
  // Propagate stack heights through the control-flow graph. Repeated ordered
  // scans avoid a heap-backed work queue and converge in at most size passes.
  for (size_t pass = 0; pass < size; ++pass) {
    bool changed = false;
    for (size_t pc = 0; pc < size;) {
      const Op op = static_cast<Op>(code[pc]);
      size_t bytes = 0;
      if (!instructionSize(code, size, pc, bytes)) { error = "Truncated instruction operand"; return false; }
      const size_t next = pc + bytes;
      const uint8_t in = depths[pc];
      if (in != 0xff) {
        size_t required = 0;
        int delta = 0;
        switch (op) {
          case Op::PushI32: case Op::Load: case Op::GpioRead: delta = 1; required = op == Op::GpioRead ? 1 : 0; break;
          case Op::Store: case Op::WaitMs: case Op::Print: case Op::Pop: delta = -1; required = 1; break;
          case Op::ScreenClear: case Op::ScreenTextColor: case Op::ScreenTextSize: delta = -1; required = 1; break;
          case Op::ScreenNumber: delta = -3; required = 3; break;
          case Op::FileWriteNumber: case Op::FileAppendNumber: delta = -1; required = 1; break;
          case Op::FileWriteText: case Op::FileAppendText: break;
          case Op::FileSize: delta = 1; break;
          case Op::FileReadByte: required = 1; break;
          case Op::WifiHttpStatus: case Op::WifiHttpBytes: delta = 1; break;
          case Op::TouchCalibrationReload: delta = 1; break;
          case Op::AppFolderCount: case Op::AppsCountInFolder: case Op::LauncherStateGet:
          case Op::AppFolderValid: case Op::AppFolderParent: required = 1; break;
          case Op::FileWriteOk: delta = 1; break;
          case Op::I2cRead: delta = -1; required = 2; break;
          case Op::I2cWrite: delta = -2; required = 3; break;
          case Op::I2cProbe: required = 1; break;
          case Op::SerialBegin: case Op::SerialWrite: delta = -1; required = 1; break;
          case Op::SerialAvailable: case Op::SerialRead: delta = 1; break;
          case Op::SpiBegin: case Op::SpiSelect: delta = -2; required = 2; break;
          case Op::SpiTransfer: required = 1; break;
          case Op::SpiEnd: break;
          case Op::AnalogWrite: delta = -2; required = 2; break;
          case Op::PulseIn: delta = -2; required = 3; break;
          case Op::WifiNetworkCount: delta = 1; break;
          case Op::WifiNetworkDraw: delta = -3; required = 3; break;
          case Op::UsbSerialAvailable: case Op::UsbSerialRead: case Op::KeyboardRead:
          case Op::ScreenWidth: case Op::ScreenHeight: delta = 1; break;
          case Op::UsbSerialWrite: case Op::ScreenRotation: delta = -1; required = 1; break;
          case Op::KeyboardShow: break;
          case Op::ScreenChar: delta = -3; required = 3; break;
          case Op::WifiWeatherGet: break;
          case Op::WifiWeatherTemperature: case Op::WifiWeatherHumidity: case Op::WifiWeatherCode: case Op::WifiHttpDone: delta = 1; break;
          case Op::UiButton: delta = -4; required = 4; break;
          case Op::UiSlider: delta = -3; required = 4; break;
          case Op::AppFolderId: delta = -1; required = 2; break;
          case Op::AppFolderDraw: case Op::AppsDrawInFolder: delta = -4; required = 4; break;
          case Op::AppFolderTitle: delta = -3; required = 3; break;
          case Op::AppRunInFolder: case Op::LauncherStateSet: delta = -2; required = 2; break;
          case Op::ArrayRead: case Op::AnalogRead: required = 1; break;
          case Op::ArrayWrite: delta = -2; required = 2; break;
          case Op::RandomRange: delta = -1; required = 2; break;
          case Op::NeoPixelBegin: delta = -2; required = 2; break;
          case Op::NeoPixelSet: delta = -4; required = 4; break;
          case Op::SpeakerTone: delta = -2; required = 2; break;
          case Op::NeoPixelShow: case Op::SpeakerStop: break;
          case Op::TemperatureCentiC: delta = 1; break;
          case Op::WifiConnected: delta = 1; break;
          case Op::ScreenText: delta = -2; required = 2; break;
          case Op::ScreenRect: delta = -5; required = 5; break;
          case Op::ScreenCircle: delta = -4; required = 4; break;
          case Op::ScreenLine: delta = -5; required = 5; break;
          case Op::ImageBmp: case Op::ImagePng: delta = -2; required = 2; break;
          case Op::TouchPressed: case Op::TouchX: case Op::TouchY: case Op::TouchRawX: case Op::TouchRawY: delta = 1; break;
          case Op::AppSwitch: delta = -1; required = 1; break;
          case Op::AppsCount: case Op::TimeMs: delta = 1; break;
          case Op::AppsDraw: delta = -3; required = 3; break;
          case Op::Add: case Op::Sub: case Op::Mul: case Op::Div: case Op::Mod:
          case Op::Eq: case Op::Ne: case Op::Lt: case Op::Le: case Op::Gt: case Op::Ge:
            delta = -1; required = 2; break;
          case Op::Neg: case Op::Not: required = 1; break;
          case Op::JumpIfFalse: delta = -1; required = 1; break;
          case Op::GpioMode: case Op::GpioWrite: delta = -2; required = 2; break;
          default: break;
        }
        if (in < required) { error = "Bytecode stack underflow"; return false; }
        const int out = static_cast<int>(in) + delta;
        if (out < 0 || out > static_cast<int>(VM::MaxStack)) { error = "Bytecode stack limit exceeded"; return false; }
        auto propagate = [&](size_t dest) -> bool {
          if (depths[dest] == 0xff) { depths[dest] = static_cast<uint8_t>(out); changed = true; return true; }
          if (depths[dest] != out) { error = "Inconsistent stack depth at control-flow join"; return false; }
          return true;
        };
        if (op != Op::Halt && op != Op::Jump) {
          if (next >= size) { error = "Execution can fall off end of bytecode"; return false; }
          if (!propagate(next)) return false;
        }
        if (op == Op::Jump || op == Op::JumpIfFalse) {
          const size_t target = static_cast<size_t>(readI32At(code + pc + 1));
          if (!propagate(target)) return false;
        }
      }
      pc = next;
    }
    if (!changed) return true;
  }
  error = "Bytecode control flow did not converge";
  return false;
}
}

VM::VM(Host host):host_(std::move(host)){}
void VM::reset(){ std::memset(vars_,0,sizeof(vars_)); std::memset(array_,0,sizeof(array_)); sp_=0; pc_=0; lastFileWriteOk_=true; }
bool VM::pop(int32_t& v){ if(!sp_) return false; v=stack_[--sp_]; return true; }
bool VM::push(int32_t v){ if(sp_>=MaxStack) return false; stack_[sp_++]=v; return true; }
bool VM::readU8(uint8_t& v){ if(pc_>=codeSize_) return false; v=code_[pc_++]; return true; }
bool VM::readI32(int32_t& v){ if(pc_+4>codeSize_) return false; v=readI32At(code_+pc_); pc_+=4; return true; }
bool VM::load(const uint8_t* d,size_t n,uint8_t* storage,size_t capacity,
              uint8_t* workspace,size_t workspaceCapacity,std::string& e){
  code_=nullptr; codeSize_=0; reset();
  if(!d || n<8 || std::memcmp(d,"ECL1",4)!=0){e="Invalid ECL bytecode header";return false;}
  const uint32_t len=readU32(d+4);
  if(len>n-8 || static_cast<size_t>(len)!=n-8){e="Invalid bytecode length";return false;}
  if(!len || !storage || capacity<len){e="Bytecode storage buffer is too small";return false;}
  if(!workspace || workspaceCapacity<workspaceSize(len)){e="Verifier workspace is too small";return false;}
  uint8_t* boundaries=workspace;
  uint8_t* depths=workspace+len;
  if(!verify(d+8,len,boundaries,depths,e)) return false;
  std::memmove(storage,d+8,len);
  code_=storage; codeSize_=len; reset(); return true;
}
bool VM::run(std::string& e,size_t maxSteps){
  if(!code_){e="No bytecode loaded";return false;}
  size_t steps=0, serviceTicks=0; while(pc_<codeSize_){
    if(++serviceTicks>=256){serviceTicks=0;if(host_.service)host_.service();if(host_.exitRequested&&host_.exitRequested())return true;}
    if(maxSteps && ++steps>maxSteps){e="Execution step limit reached";return false;}
    uint8_t raw; if(!readU8(raw)){e="Unexpected end of bytecode";return false;} Op op=(Op)raw; int32_t a,b,c;
    switch(op){
      case Op::Halt:return true;
      case Op::PushI32: if(!readI32(a)||!push(a)){e="Push overflow or truncated operand";return false;} break;
      case Op::Load: if(!readU8(raw)||raw>=MaxVars||!push(vars_[raw])){e="Invalid variable load";return false;} break;
      case Op::Store: if(!readU8(raw)||raw>=MaxVars||!pop(a)){e="Invalid variable store";return false;} vars_[raw]=a; break;
      case Op::Add: case Op::Sub: case Op::Mul: case Op::Div: case Op::Mod:
      case Op::Eq: case Op::Ne: case Op::Lt: case Op::Le: case Op::Gt: case Op::Ge:
        if(!pop(b)||!pop(a)){e="Stack underflow";return false;}
        if(op==Op::Add)a=static_cast<int32_t>(uint32_t(a)+uint32_t(b)); else if(op==Op::Sub)a=static_cast<int32_t>(uint32_t(a)-uint32_t(b)); else if(op==Op::Mul)a=static_cast<int32_t>(uint32_t(a)*uint32_t(b));
        else if(op==Op::Div){if(!b){e="Division by zero";return false;}if(a==std::numeric_limits<int32_t>::min()&&b==-1){e="Division overflow";return false;}a/=b;}
        else if(op==Op::Mod){if(!b){e="Modulo by zero";return false;}if(a==std::numeric_limits<int32_t>::min()&&b==-1){e="Modulo overflow";return false;}a%=b;}
        else if(op==Op::Eq)a=(a==b); else if(op==Op::Ne)a=(a!=b); else if(op==Op::Lt)a=(a<b); else if(op==Op::Le)a=(a<=b); else if(op==Op::Gt)a=(a>b); else a=(a>=b);
        if(!push(a)){e="Stack overflow";return false;} break;
      case Op::Neg: if(!pop(a)||!push(static_cast<int32_t>(uint32_t(0)-uint32_t(a)))){e="Stack error";return false;} break;
      case Op::Not: if(!pop(a)||!push(!a)){e="Stack error";return false;} break;
      case Op::Jump: if(!readI32(a)){e="Invalid jump";return false;} pc_=(size_t)a; break;
      case Op::JumpIfFalse: if(!readI32(a)||!pop(b)){e="Invalid conditional jump";return false;} if(!b)pc_=(size_t)a; break;
      case Op::GpioMode: if(!pop(b)||!pop(a)){e="GPIO mode stack error";return false;} if(host_.gpioMode)host_.gpioMode(a,b); break;
      case Op::GpioWrite: if(!pop(b)||!pop(a)){e="GPIO write stack error";return false;} if(host_.gpioWrite)host_.gpioWrite(a,b); break;
      case Op::GpioRead: if(!pop(a)||!push(host_.gpioRead?host_.gpioRead(a):0)){e="GPIO read stack error";return false;} break;
      case Op::WaitMs: if(!pop(a)){e="WAIT stack error";return false;} if(a<0){e="Negative wait";return false;} if(host_.waitMs)host_.waitMs((uint32_t)a); break;
      case Op::Print: if(!pop(a)){e="PRINT stack error";return false;} if(host_.print)host_.print(a); break;
      case Op::Pop: if(!pop(a)){e="Stack underflow";return false;} break;
      case Op::ScreenClear: if(!pop(a)){e="SCREEN_CLEAR stack error";return false;} if(host_.screenClear)host_.screenClear(a); break;
      case Op::ScreenText:
        if(!readU8(raw)||raw==0||raw>codeSize_-pc_||code_[pc_+raw-1]!=0){e="Invalid screen text operand";return false;}
        if(!pop(b)||!pop(a)){e="SCREEN_TEXT stack error";return false;}
        if(host_.screenText)host_.screenText(a,b,reinterpret_cast<const char*>(code_+pc_));
        pc_+=raw;
        break;
      case Op::ScreenRect:
        if(!pop(a)){e="SCREEN_RECT stack error";return false;}
        { int32_t h,w,y,x; if(!pop(h)||!pop(w)||!pop(y)||!pop(x)){e="SCREEN_RECT stack error";return false;} if(host_.screenRect)host_.screenRect(x,y,w,h,a); }
        break;
      case Op::ScreenCircle:
        if(!pop(a)){e="SCREEN_CIRCLE stack error";return false;}
        { int32_t radius,y,x; if(!pop(radius)||!pop(y)||!pop(x)){e="SCREEN_CIRCLE stack error";return false;} if(host_.screenCircle)host_.screenCircle(x,y,radius,a); }
        break;
      case Op::ScreenLine:
        if(!pop(a)){e="SCREEN_LINE stack error";return false;}
        { int32_t y2,x2,y1,x1; if(!pop(y2)||!pop(x2)||!pop(y1)||!pop(x1)){e="SCREEN_LINE stack error";return false;} if(host_.screenLine)host_.screenLine(x1,y1,x2,y2,a); }
        break;
      case Op::ScreenTextColor:
        if(!pop(a)){e="SCREEN_TEXT_COLOR stack error";return false;} if(host_.screenTextColor)host_.screenTextColor(a); break;
      case Op::ScreenNumber:
        if(!pop(a)||!pop(b)){e="SCREEN_NUMBER stack error";return false;}
        { int32_t x; if(!pop(x)){e="SCREEN_NUMBER stack error";return false;} if(host_.screenNumber)host_.screenNumber(x,b,a); }
        break;
      case Op::TouchPressed: if(!push(host_.touchPressed&&host_.touchPressed()?1:0)){e="Stack overflow";return false;} break;
      case Op::TouchX: if(!push(host_.touchX?host_.touchX():-1)){e="Stack overflow";return false;} break;
      case Op::TouchY: if(!push(host_.touchY?host_.touchY():-1)){e="Stack overflow";return false;} break;
      case Op::AppSwitch:
        if(!pop(a)||a<0||!host_.appSwitch||!host_.appSwitch(a)){e="App index is unavailable";return false;}
        return true;
      case Op::AppsCount: if(!push(host_.appCount?host_.appCount():0)){e="Stack overflow";return false;} break;
      case Op::AppsDraw:
        { int32_t y,x,index; if(!pop(y)||!pop(x)||!pop(index)){e="APPS_DRAW stack error";return false;} if(host_.appDraw)host_.appDraw(index,x,y); }
        break;
      case Op::AppFolderCount:
        if(!pop(a)||!push(host_.appFolderCount?host_.appFolderCount(a):0)){e="APP_FOLDER_COUNT stack error";return false;}
        break;
      case Op::AppFolderId:
        if(!pop(b)||!pop(a)||!push(host_.appFolderId?host_.appFolderId(a,b):-1)){e="APP_FOLDER_ID stack error";return false;}
        break;
      case Op::AppFolderValid:
        if(!pop(a)||!push(host_.appFolderValid&&host_.appFolderValid(a)?1:0)){e="APP_FOLDER_VALID stack error";return false;}
        break;
      case Op::AppFolderParent:
        if(!pop(a)||!push(host_.appFolderParent?host_.appFolderParent(a):0)){e="APP_FOLDER_PARENT stack error";return false;}
        break;
      case Op::AppFolderDraw:
        { int32_t y,x,index,parent; if(!pop(y)||!pop(x)||!pop(index)||!pop(parent)){e="APP_FOLDER_DRAW stack error";return false;} if(host_.appFolderDraw)host_.appFolderDraw(parent,index,x,y); }
        break;
      case Op::AppFolderTitle:
        { int32_t y,x,folder; if(!pop(y)||!pop(x)||!pop(folder)){e="APP_FOLDER_TITLE stack error";return false;} if(host_.appFolderTitle)host_.appFolderTitle(folder,x,y); }
        break;
      case Op::AppsCountInFolder:
        if(!pop(a)||!push(host_.appsCountInFolder?host_.appsCountInFolder(a):0)){e="APP_COUNT_IN_FOLDER stack error";return false;}
        break;
      case Op::AppsDrawInFolder:
        { int32_t y,x,index,folder; if(!pop(y)||!pop(x)||!pop(index)||!pop(folder)){e="APP_DRAW_IN_FOLDER stack error";return false;} if(host_.appsDrawInFolder)host_.appsDrawInFolder(folder,index,x,y); }
        break;
      case Op::AppRunInFolder:
        if(!pop(b)||!pop(a)||!host_.appRunInFolder||!host_.appRunInFolder(a,b)){e="App in folder is unavailable";return false;}
        return true;
      case Op::LauncherStateGet:
        if(!pop(a)||!push(host_.launcherStateGet?host_.launcherStateGet(a):0)){e="LAUNCHER_STATE_GET stack error";return false;}
        break;
      case Op::LauncherStateSet:
        if(!pop(b)||!pop(a)){e="LAUNCHER_STATE_SET stack error";return false;}
        if(host_.launcherStateSet)host_.launcherStateSet(a,b);
        break;
      case Op::FileWriteOk:
        if(!push(lastFileWriteOk_ ? 1 : 0)){e="FILE_WRITE_OK stack error";return false;}
        break;
      case Op::AppMenu:
        for (;;) {
          if (host_.service) host_.service();
          if (host_.exitRequested && host_.exitRequested()) return true;
          if (host_.waitMs) host_.waitMs(10);
        }
      case Op::TimeMs: if(!push(static_cast<int32_t>(host_.timeMs?host_.timeMs():0))){e="Stack overflow";return false;} break;
      case Op::ScreenTextSize:
        if(!pop(a)){e="SCREEN_TEXT_SIZE stack error";return false;}
        if(host_.screenTextSize)host_.screenTextSize(a);
        break;
      case Op::TouchRawX: if(!push(host_.touchRawX?host_.touchRawX():-1)){e="Stack overflow";return false;} break;
      case Op::TouchRawY: if(!push(host_.touchRawY?host_.touchRawY():-1)){e="Stack overflow";return false;} break;
      case Op::ArrayRead:
        if(!pop(a) || a < 0 || static_cast<size_t>(a) >= MaxArrayItems){e="Array index out of range";return false;}
        if(!push(array_[a])){e="Stack overflow";return false;}
        break;
      case Op::ArrayWrite:
        if(!pop(b)||!pop(a)||a<0||static_cast<size_t>(a)>=MaxArrayItems){e="Array index out of range";return false;}
        array_[a]=b;
        break;
      case Op::RandomRange:
        if(!pop(b)||!pop(a)||b<=a){e="Invalid random range";return false;}
        if(!push(host_.randomRange?host_.randomRange(a,b):a)){e="Stack overflow";return false;}
        break;
      case Op::AnalogRead:
        if(!pop(a)){e="ANALOG_READ stack error";return false;}
        if(!push(host_.analogRead?host_.analogRead(a):0)){e="Stack overflow";return false;}
        break;
      case Op::AnalogWrite:
        if(!pop(b)||!pop(a)){e="ANALOG_WRITE stack error";return false;}
        if(host_.analogWrite)host_.analogWrite(a,b);
        break;
      case Op::PulseIn:
        { int32_t timeout, level, pin; if(!pop(timeout)||!pop(level)||!pop(pin)||timeout<0||!push(host_.pulseIn?host_.pulseIn(pin,static_cast<uint32_t>(level),static_cast<uint32_t>(timeout)):0)){e="PULSE_IN stack error";return false;} }
        break;
      case Op::WifiScan:
        if(host_.wifiScan) host_.wifiScan();
        break;
      case Op::WifiNetworkCount:
        if(!push(host_.wifiNetworkCount?host_.wifiNetworkCount():0)){e="WiFi scan stack error";return false;}
        break;
      case Op::WifiNetworkDraw:
        if(!pop(c)||!pop(b)||!pop(a)){e="WiFi network draw stack error";return false;}
        if(host_.wifiNetworkDraw) host_.wifiNetworkDraw(a,b,c);
        break;
      case Op::UsbSerialAvailable:
        if(!push(host_.usbSerialAvailable?host_.usbSerialAvailable():0)){e="USB_SERIAL_AVAILABLE stack error";return false;}
        break;
      case Op::UsbSerialRead:
        if(!push(host_.usbSerialRead?host_.usbSerialRead():-1)){e="USB_SERIAL_READ stack error";return false;}
        break;
      case Op::UsbSerialWrite:
        if(!pop(a)||!host_.usbSerialWrite||!host_.usbSerialWrite(a)){e="USB_SERIAL_WRITE failed";return false;}
        break;
      case Op::ScreenRotation:
        if(!pop(a)||a<0||a>3){e="SCREEN_ROTATION expects 0..3";return false;}
        if(host_.screenRotation)host_.screenRotation(a);
        break;
      case Op::KeyboardShow:
        if(host_.keyboardShow)host_.keyboardShow();
        break;
      case Op::KeyboardRead:
        if(!push(host_.keyboardRead?host_.keyboardRead():-1)){e="KEYBOARD_READ stack error";return false;}
        break;
      case Op::ScreenChar:
        if(!pop(c)||!pop(b)||!pop(a)){e="SCREEN_CHAR stack error";return false;}
        if(host_.screenChar)host_.screenChar(a,b,c);
        break;
      case Op::ScreenWidth:
        if(!push(host_.screenWidth?host_.screenWidth():240)){e="SCREEN_WIDTH stack error";return false;}
        break;
      case Op::ScreenHeight:
        if(!push(host_.screenHeight?host_.screenHeight():320)){e="SCREEN_HEIGHT stack error";return false;}
        break;
      case Op::WifiWeatherGet:
        if(host_.wifiWeatherGet) host_.wifiWeatherGet();
        break;
      case Op::WifiWeatherTemperature:
        if(!push(host_.wifiWeatherTemperature?host_.wifiWeatherTemperature():-99999)){e="Weather temperature stack error";return false;}
        break;
      case Op::WifiWeatherHumidity:
        if(!push(host_.wifiWeatherHumidity?host_.wifiWeatherHumidity():-1)){e="Weather humidity stack error";return false;}
        break;
      case Op::WifiWeatherCode:
        if(!push(host_.wifiWeatherCode?host_.wifiWeatherCode():-1)){e="Weather code stack error";return false;}
        break;
      case Op::WifiHttpDone:
        if(!push(host_.wifiHttpDone&&host_.wifiHttpDone()?1:0)){e="WiFi HTTP done stack error";return false;}
        break;
      case Op::UiButton:
        { if(!readU8(raw)||!raw||raw>codeSize_-pc_||code_[pc_+raw-1]!=0){e="UI_BUTTON label operand error";return false;}
          const char* label=reinterpret_cast<const char*>(code_+pc_); pc_+=raw;
          if(!pop(c)||!pop(b)||!pop(a)){e="UI_BUTTON stack error";return false;}
          int32_t x; if(!pop(x)||!push(host_.uiButton&&host_.uiButton(x,a,b,c,label)?1:0)){e="UI_BUTTON stack error";return false;} }
        break;
      case Op::UiSlider:
        if(!pop(c)||!pop(b)||!pop(a)){e="UI_SLIDER stack error";return false;}
        { int32_t x; if(!pop(x)||!push(host_.uiSlider?host_.uiSlider(x,a,b,c):c)){e="UI_SLIDER stack error";return false;} }
        break;
      case Op::I2cRead:
        if(!pop(b)||!pop(a)||!push(host_.i2cRead?host_.i2cRead(a,b):-1)){e="I2C_READ stack error";return false;}
        break;
      case Op::I2cWrite:
        { int32_t value, reg, address; if(!pop(value)||!pop(reg)||!pop(address)||!push(host_.i2cWrite&&host_.i2cWrite(address,reg,value)?1:0)){e="I2C_WRITE stack error";return false;} }
        break;
      case Op::I2cProbe:
        if(!pop(a)||!push(host_.i2cProbe&&host_.i2cProbe(a)?1:0)){e="I2C_PROBE stack error";return false;}
        break;
      case Op::SerialBegin:
        if(!pop(a)||!host_.serialBegin||!host_.serialBegin(a)){e="SERIAL_BEGIN failed";return false;}
        break;
      case Op::SerialAvailable:
        if(!push(host_.serialAvailable?host_.serialAvailable():0)){e="SERIAL_AVAILABLE stack error";return false;}
        break;
      case Op::SerialRead:
        if(!push(host_.serialRead?host_.serialRead():-1)){e="SERIAL_READ stack error";return false;}
        break;
      case Op::SerialWrite:
        if(!pop(a)||!host_.serialWrite||!host_.serialWrite(a)){e="SERIAL_WRITE failed";return false;}
        break;
      case Op::SpiBegin:
        if(!pop(b)||!pop(a)||!host_.spiBegin||!host_.spiBegin(a,b)){e="SPI_BEGIN failed";return false;}
        break;
      case Op::SpiSelect:
        if(!pop(b)||!pop(a)||!host_.spiSelect||!host_.spiSelect(a,b!=0)){e="SPI_SELECT failed";return false;}
        break;
      case Op::SpiTransfer:
        if(!pop(a)||!host_.spiTransfer||!push(host_.spiTransfer(a))){e="SPI_TRANSFER failed";return false;}
        break;
      case Op::SpiEnd:
        if(host_.spiEnd)host_.spiEnd();
        break;
      case Op::NeoPixelBegin:
        if(!pop(b)||!pop(a)||!host_.neoPixelBegin||!host_.neoPixelBegin(a,b)){e="NEOPIXEL_BEGIN failed";return false;}
        break;
      case Op::NeoPixelSet:
        { int32_t blue,green,red,index;
          if(!pop(blue)||!pop(green)||!pop(red)||!pop(index)||!host_.neoPixelSet||!host_.neoPixelSet(index,red,green,blue)){e="NEOPIXEL_SET failed";return false;}
        }
        break;
      case Op::NeoPixelShow: if(host_.neoPixelShow)host_.neoPixelShow(); break;
      case Op::SpeakerTone:
        if(!pop(b)||!pop(a)||a<0||b<0){e="Invalid speaker tone";return false;}
        if(host_.speakerTone)host_.speakerTone(a,b);
        break;
      case Op::SpeakerStop: if(host_.speakerStop)host_.speakerStop(); break;
      case Op::TemperatureCentiC:
        if(!push(host_.temperatureCentiC?host_.temperatureCentiC():-99999)){e="Stack overflow";return false;}
        break;
      case Op::WifiConnect:
        if(host_.wifiConnect)host_.wifiConnect();
        break;
      case Op::WifiConnected:
        if(!push(host_.wifiConnected&&host_.wifiConnected()?1:0)){e="Stack overflow";return false;}
        break;
      case Op::WifiHttpGet: {
        uint8_t hostLength=0, pathLength=0;
        if(!readU8(hostLength)||!hostLength||hostLength>codeSize_-pc_||code_[pc_+hostLength-1]!=0){e="Invalid HTTP host";return false;}
        const char* host=reinterpret_cast<const char*>(code_+pc_); pc_+=hostLength;
        if(!readU8(pathLength)||!pathLength||pathLength>codeSize_-pc_||code_[pc_+pathLength-1]!=0){e="Invalid HTTP path";return false;}
        const char* path=reinterpret_cast<const char*>(code_+pc_); pc_+=pathLength;
        if(host_.wifiHttpGet)host_.wifiHttpGet(host,path);
        break;
      }
      case Op::WifiHttpStatus:
        if(!push(host_.wifiHttpStatus?host_.wifiHttpStatus():-1)){e="Stack overflow";return false;}
        break;
      case Op::WifiHttpBytes:
        if(!push(host_.wifiHttpBytes?host_.wifiHttpBytes():0)){e="Stack overflow";return false;}
        break;
      case Op::TouchCalibrationReload:
        if(!push(host_.touchCalibrationReload&&host_.touchCalibrationReload()?1:0)){e="Stack overflow";return false;}
        break;
      case Op::ImageBmp: case Op::ImagePng: {
        uint8_t pathLength=0;
        if(!readU8(pathLength)||!pathLength||pathLength>codeSize_-pc_||code_[pc_+pathLength-1]!=0){e="Invalid image path";return false;}
        const char* path=reinterpret_cast<const char*>(code_+pc_); pc_+=pathLength;
        if(!pop(b)||!pop(a)){e="IMAGE stack error";return false;}
        const bool ok = op==Op::ImageBmp ? (host_.imageBmp&&host_.imageBmp(path,a,b)) : (host_.imagePng&&host_.imagePng(path,a,b));
        if(!ok){e="Image decode failed";return false;}
        break;
      }
      case Op::FileSize: case Op::FileReadByte: {
        uint8_t pathLength=0;
        if(!readU8(pathLength)||!pathLength||pathLength>codeSize_-pc_||code_[pc_+pathLength-1]!=0){e="Invalid file path";return false;}
        const char* path=reinterpret_cast<const char*>(code_+pc_); pc_+=pathLength;
        if(op==Op::FileSize) {
          if(!host_.fileSize||!push(host_.fileSize(path))){e="FILE_SIZE failed";return false;}
        } else {
          if(!pop(a)||!host_.fileReadByte||!push(host_.fileReadByte(path,a))){e="FILE_READ_BYTE failed";return false;}
        }
        break;
      }
      case Op::FileWriteText: case Op::FileAppendText: case Op::FileWriteNumber: case Op::FileAppendNumber: {
        uint8_t pathLength = 0;
        if(!readU8(pathLength) || !pathLength || pathLength > codeSize_ - pc_ || code_[pc_ + pathLength - 1] != 0) {
          e="Invalid file path operand";return false;
        }
        const char* path = reinterpret_cast<const char*>(code_ + pc_);
        pc_ += pathLength;
        const bool isNumber = op == Op::FileWriteNumber || op == Op::FileAppendNumber;
        const bool append = op == Op::FileAppendText || op == Op::FileAppendNumber;
        const char* text = nullptr;
        int32_t number = 0;
        if (isNumber) {
          if(!pop(number)){e="FILE_WRITE stack error";return false;}
        } else {
          uint8_t textLength = 0;
          if(!readU8(textLength) || !textLength || textLength > codeSize_ - pc_ || code_[pc_ + textLength - 1] != 0) {
            e="Invalid file text operand";return false;
          }
          text = reinterpret_cast<const char*>(code_ + pc_);
          pc_ += textLength;
        }
        lastFileWriteOk_ = host_.fileWrite && host_.fileWrite(path,text,number,isNumber,append);
        break;
      }
      default:e="Unknown opcode";return false;
    }
  } e="Program ended without HALT"; return false;
}
}
