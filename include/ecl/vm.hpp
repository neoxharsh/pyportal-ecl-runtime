#pragma once
#include <cstdint>
#include <cstddef>
#include <functional>
#include <limits>
#include <string>

namespace ecl {
enum class Op : uint8_t {
  Halt=0, PushI32, Load, Store, Add, Sub, Mul, Div, Mod,
  Eq, Ne, Lt, Le, Gt, Ge, Neg, Not, Jump, JumpIfFalse,
  GpioMode, GpioWrite, GpioRead, WaitMs, Print, Pop,
  ScreenClear, ScreenText, ScreenRect, ScreenCircle, ScreenLine,
  ScreenTextColor, TouchPressed, TouchX, TouchY, AppSwitch,
  AppsCount, AppsDraw, AppMenu, TimeMs, ScreenTextSize,
  FileWriteText, FileAppendText, FileWriteNumber, FileAppendNumber,
  TouchRawX, TouchRawY, ArrayRead, ArrayWrite, RandomRange, AnalogRead,
  NeoPixelBegin, NeoPixelSet, NeoPixelShow, SpeakerTone, SpeakerStop, TemperatureCentiC,
  WifiConnect, WifiConnected, WifiHttpGet, ImageBmp, ImagePng, FileSize, FileReadByte, ScreenNumber,
  WifiHttpStatus, WifiHttpBytes, TouchCalibrationReload,
  AppFolderCount, AppFolderId, AppFolderDraw, AppFolderTitle,
  AppsCountInFolder, AppsDrawInFolder, AppRunInFolder,
  LauncherStateGet, LauncherStateSet, AppFolderValid, AppFolderParent, FileWriteOk,
  I2cRead, I2cWrite, I2cProbe, SerialBegin, SerialAvailable, SerialRead, SerialWrite,
  SpiBegin, SpiSelect, SpiTransfer, SpiEnd, AnalogWrite, PulseIn,
  WifiScan, WifiNetworkCount, WifiNetworkDraw,
  UsbSerialAvailable, UsbSerialRead, UsbSerialWrite, ScreenRotation,
  KeyboardShow, KeyboardRead, ScreenChar, ScreenWidth, ScreenHeight,
  WifiWeatherGet, WifiWeatherTemperature, WifiWeatherHumidity, WifiWeatherCode, WifiHttpDone,
  UiButton, UiSlider, ScreenBrightness, NtpSync, NtpEpoch, WifiRandomImage,
  PushF32, ScreenFloat, TouchJustPressed, TouchDragging, TouchReleased, WifiImageError,
  BleBegin, BlePoll, BleConnected, BleAvailable, BleRead, BleWrite,
  BleScanStart, BleScanStop, BleScanCount, BleScanDraw, WifiImageGet,
  WifiHttpsGet, WifiHttpPost, WifiHttpsPost, WifiHttpBodySize,
  WifiHttpBodyByte, JsonNumber, JsonBool, JsonStringLength, JsonStringByte
};
struct Host {
  std::function<void(int,int)> gpioMode;
  std::function<void(int,int)> gpioWrite;
  std::function<int(int)> gpioRead;
  std::function<void(uint32_t)> waitMs;
  std::function<void()> service;
  std::function<bool()> exitRequested;
  std::function<void(int32_t)> print;
  std::function<void(float)> printFloat;
  std::function<void(int32_t)> screenClear;
  std::function<void(int,int,const char*)> screenText;
  std::function<void(int,int,int32_t)> screenNumber;
  std::function<void(int,int,float,int)> screenFloat;
  std::function<void(int,int,int,int,int32_t)> screenRect;
  std::function<void(int,int,int,int32_t)> screenCircle;
  std::function<void(int,int,int,int,int32_t)> screenLine;
  std::function<void(int32_t)> screenTextColor;
  std::function<void(int32_t)> screenTextSize;
  std::function<void(int32_t)> screenBrightness;
  std::function<void(int)> screenRotation;
  std::function<void(int,int,int)> screenChar;
  std::function<bool(int,int,int,int,const char*)> uiButton;
  std::function<int(int,int,int,int)> uiSlider;
  std::function<void()> keyboardShow;
  std::function<int()> keyboardRead;
  std::function<int()> screenWidth;
  std::function<int()> screenHeight;
  std::function<int()> usbSerialAvailable;
  std::function<int()> usbSerialRead;
  std::function<bool(int)> usbSerialWrite;
  std::function<bool(const char*,const char*,int32_t,bool,bool)> fileWrite;
  std::function<int32_t(const char*)> fileSize;
  std::function<int32_t(const char*,int32_t)> fileReadByte;
  std::function<bool()> touchPressed;
  std::function<bool()> touchJustPressed;
  std::function<bool()> touchDragging;
  std::function<bool()> touchReleased;
  std::function<int()> touchX;
  std::function<int()> touchY;
  std::function<int()> touchRawX;
  std::function<int()> touchRawY;
  std::function<bool()> touchCalibrationReload;
  std::function<int32_t(int32_t,int32_t)> randomRange;
  std::function<int(int)> analogRead;
  std::function<void(int,int)> analogWrite;
  std::function<int(int,uint32_t,uint32_t)> pulseIn;
  std::function<int(int,int)> i2cRead;
  std::function<bool(int,int,int)> i2cWrite;
  std::function<bool(int)> i2cProbe;
  std::function<bool(int)> serialBegin;
  std::function<int()> serialAvailable;
  std::function<int()> serialRead;
  std::function<bool(int)> serialWrite;
  std::function<bool(int,int)> spiBegin;
  std::function<bool(int,bool)> spiSelect;
  std::function<int(int)> spiTransfer;
  std::function<void()> spiEnd;
  std::function<bool(int,int)> neoPixelBegin;
  std::function<bool(int,int,int,int)> neoPixelSet;
  std::function<void()> neoPixelShow;
  std::function<void(int,int)> speakerTone;
  std::function<void()> speakerStop;
  std::function<int32_t()> temperatureCentiC;
  std::function<bool()> wifiConnect;
  std::function<bool()> wifiConnected;
  std::function<bool(const char*,const char*)> wifiHttpGet;
  std::function<bool(const char*,const char*)> wifiHttpsGet;
  std::function<bool(const char*,const char*,const char*)> wifiHttpPost;
  std::function<bool(const char*,const char*,const char*)> wifiHttpsPost;
  std::function<int()> wifiHttpBodySize;
  std::function<int(int)> wifiHttpBodyByte;
  std::function<float(const char*)> jsonNumber;
  std::function<int(const char*)> jsonBool;
  std::function<int(const char*)> jsonStringLength;
  std::function<int(const char*,int)> jsonStringByte;
  std::function<bool(const char*,const char*)> wifiImageGet;
  std::function<int32_t()> wifiHttpStatus;
  std::function<int32_t()> wifiHttpBytes;
  std::function<int()> wifiScan;
  std::function<int()> wifiNetworkCount;
  std::function<void(int,int,int)> wifiNetworkDraw;
  std::function<bool()> wifiWeatherGet;
  std::function<int()> wifiWeatherTemperature;
  std::function<int()> wifiWeatherHumidity;
  std::function<int()> wifiWeatherCode;
  std::function<bool()> wifiHttpDone;
  std::function<bool()> ntpSync;
  std::function<int32_t()> ntpEpoch;
  std::function<bool(int)> wifiRandomImage;
  std::function<int()> wifiImageError;
  std::function<bool()> bleBegin;
  std::function<void()> blePoll;
  std::function<bool()> bleConnected;
  std::function<int()> bleAvailable;
  std::function<int()> bleRead;
  std::function<bool(int)> bleWrite;
  std::function<bool()> bleScanStart;
  std::function<void()> bleScanStop;
  std::function<int()> bleScanCount;
  std::function<void(int,int,int)> bleScanDraw;
  std::function<bool(const char*,int,int)> imageBmp;
  std::function<bool(const char*,int,int)> imagePng;
  std::function<int()> appCount;
  std::function<void(int,int,int)> appDraw;
  std::function<bool(int)> appSwitch;
  std::function<int(int)> appFolderCount;
  std::function<int(int,int)> appFolderId;
  std::function<bool(int)> appFolderValid;
  std::function<int(int)> appFolderParent;
  std::function<void(int,int,int,int)> appFolderDraw;
  std::function<void(int,int,int)> appFolderTitle;
  std::function<int(int)> appsCountInFolder;
  std::function<void(int,int,int,int)> appsDrawInFolder;
  std::function<bool(int,int)> appRunInFolder;
  std::function<int(int)> launcherStateGet;
  std::function<void(int,int)> launcherStateSet;
  std::function<uint32_t()> timeMs;
};
class VM {
public:
  static constexpr size_t MaxStack=64, MaxVars=64, MaxStepsPerRun=100000;
  static constexpr size_t MaxArrayItems=1000;
  explicit VM(Host host);
  // Verification uses two bytes of caller-provided workspace per byte of code.
  static size_t workspaceSize(size_t bytecodeSize) {
    return bytecodeSize > std::numeric_limits<size_t>::max() / 2
        ? std::numeric_limits<size_t>::max() : bytecodeSize * 2;
  }
  bool load(const uint8_t* data, size_t size,
            uint8_t* codeStorage, size_t codeCapacity,
            uint8_t* workspace, size_t workspaceCapacity,
            std::string& error);
  bool run(std::string& error, size_t maxSteps=MaxStepsPerRun);
  void reset();
private:
  struct Value {
    union { int32_t integer; float real; };
    bool isFloat;
  };
  Host host_;
  uint8_t* code_=nullptr;
  size_t codeSize_=0;
  Value vars_[MaxVars]{};
  Value stack_[MaxStack]{};
  Value array_[MaxArrayItems]{};
  size_t sp_=0, pc_=0;
  bool lastFileWriteOk_=true;
  bool pop(int32_t& value);
  bool push(int32_t value);
  bool popValue(Value& value);
  bool pushValue(const Value& value);
  bool readU8(uint8_t& value);
  bool readI32(int32_t& value);
};
}
