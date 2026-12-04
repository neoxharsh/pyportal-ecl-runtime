#include <Arduino.h>
#include <SPI.h>
#include <SdFat_Adafruit_Fork.h>
#include <ECL.h>
#include <Adafruit_GFX.h>
#include <Adafruit_ILI9341.h>
#include <TouchScreen.h>
#include <Adafruit_NeoPixel.h>
#include <Adafruit_ADT7410.h>
#include <WiFiNINA.h>
#include <WiFiSSLClient.h>
#include <ArduinoBLE.h>
#include <JPEGDecoder.h>
#include <Adafruit_ImageReader.h>
#include <PNGdec.h>
#include <Adafruit_SPIFlash.h>
#include <qspi/Adafruit_FlashTransport_QSPI.h>
#include <Adafruit_TinyUSB.h>
#include <Wire.h>
#include <math.h>
#include <ctype.h>
#include <strings.h>

// PyPortal pinout: SD chip select is D32. The SD bus is shared with the ESP32.
// This runtime reads the SD card only when launching or switching applications.
static constexpr int SD_CS_PIN = 32;
static constexpr int TFT_D0 = 34;
static constexpr int TFT_WR = 26;
static constexpr int TFT_DC = 10;
static constexpr int TFT_CS = 11;
static constexpr int TFT_RST = 24;
static constexpr int TFT_RD = 9;
static constexpr int TFT_BACKLIGHT = 25;
static Adafruit_ILI9341 display(tft8bitbus, TFT_D0, TFT_WR, TFT_DC, TFT_CS, TFT_RST, TFT_RD);
static constexpr int TOUCH_YP = A4;
static constexpr int TOUCH_XM = A7;
static constexpr int TOUCH_YM = A6;
static constexpr int TOUCH_XP = A5;
static TouchScreen touchscreen(TOUCH_XP, TOUCH_YP, TOUCH_XM, TOUCH_YM, 300);
static Adafruit_NeoPixel pixels(1, 4, NEO_GRB + NEO_KHZ800);
static Adafruit_ADT7410 temperatureSensor;
static bool pixelsReady = false;
static bool temperatureReady = false;
static bool temperatureProbeDone = false;
static bool eclSpiTransactionActive = false;
static int eclSpiSelectedPin = -1;
static int eclWifiScanCount = 0;
static WiFiClient eclHttpClient;
static WiFiBearSSLClient eclHttpsClient;
static uint32_t eclNtpUtc = 0;
static uint32_t eclNtpSyncedAt = 0;
static bool eclKeyboardVisible = false;
static WiFiClient* eclActiveHttpClient = &eclHttpClient;
static bool eclHttpSecure = false;
static BLEService eclBleUartService("6e400001-b5a3-f393-e0a9-e50e24dcca9e");
static BLECharacteristic eclBleUartTx("6e400003-b5a3-f393-e0a9-e50e24dcca9e", BLENotify, 20);
static BLECharacteristic eclBleUartRx("6e400002-b5a3-f393-e0a9-e50e24dcca9e", BLEWrite | BLEWriteWithoutResponse, 20);
static bool eclBleStackReady = false;
static bool eclBleServiceReady = false;
static bool eclBleScanning = false;
static uint8_t eclBleRxRing[128] = {};
static uint8_t eclBleRxHead = 0;
static uint8_t eclBleRxTail = 0;
struct EclBleScanEntry { char address[18]; char name[20]; int rssi; bool used; };
static EclBleScanEntry eclBleScanEntries[8] = {};
static int eclBleScanCount = 0;
static bool eclHttpActive = false;
static bool eclWifiConnecting = false;
static uint32_t eclWifiConnectStartedAt = 0;
static uint32_t eclHttpStartedAt = 0;
static bool eclHttpFirstLine = true;
static char eclHttpStatusLine[64] = {};
static size_t eclHttpStatusLength = 0;
static char eclHttpBody[512] = {};
static size_t eclHttpBodySize = 0;
static char eclHttpHeaderTail[4] = {};
static uint8_t eclHttpHeaderTailUsed = 0;
static bool eclHttpInBody = false;
static int eclLastImageError = 0;
static int eclDisplayRotation = 0;
static bool eclHomeButtonDrawn = false;
static bool eclCurrentIsLauncher = true;
static bool eclUiButtonWasDown = false;
struct EclUiButtonCache { int x, y, w, h; char label[32]; bool valid; };
struct EclUiSliderCache { int x, y, w, value; bool valid; bool dirty; };
static EclUiButtonCache eclUiButtons[12] = {};
static EclUiSliderCache eclUiSliders[8] = {};
static int eclActiveSlider = -1;
static char wifiSsid[64] = {};
static char wifiPassword[64] = {};
static int32_t lastHttpStatus = -1;
static int32_t lastHttpBytes = 0;
static constexpr int SPEAKER_PIN = A0;
static constexpr int SPEAKER_ENABLE_PIN = 50;
static int lastTouchX = -1;
static int lastTouchY = -1;
static int lastRawTouchX = -1;
static int lastRawTouchY = -1;
static uint32_t touchOverlayPollAt = 0;
static bool touchCandidatePressed = false;
static bool touchStablePressed = false;
static uint32_t touchCandidateSince = 0;
static bool touchJustPressedEvent = false;
static bool touchReleasedEvent = false;
static bool touchIsDragging = false;
static int touchDownX = -1;
static int touchDownY = -1;
static bool touchCalibrationMode = false;
static int lastKeyboardTouchX = -1;
static int lastKeyboardTouchY = -1;
// Raw ADC values observed at edge and center calibration targets.
static int touchRawXLeft = 352;
static int touchRawXMiddle = 538;
static int touchRawXRight = 725;
static int touchRawYTop = 712;
static int touchRawYMiddle = 501;
static int touchRawYBottom = 290;
static constexpr int TOUCH_RAW_MARGIN = 220; // Allows the calibrated inset targets to cover the full panel.
static int touchCornerRawX[4] = {352, 725, 352, 725}; // TL, TR, BL, BR
static int touchCornerRawY[4] = {712, 712, 290, 290};
static int touchCenterRawX = 538;
static int touchCenterRawY = 501;
static bool touchCenterPointValid = false;
static bool touchCornerMapValid = false;
static constexpr char START_PATH[] = "/start.ecb";
static constexpr char FLASH_START_PATH[] = "/flash/start.ecb";
static constexpr char LEGACY_APP_PATH[] = "/APP.ECB";
static constexpr char APPS_DIR[] = "/apps";
static constexpr size_t APP_NAME_CAPACITY = 1021; // Up to 255 UTF-16 chars encoded as UTF-8 plus NUL.
static constexpr size_t APP_PATH_CAPACITY = 1027; // "/apps/" + maximum UTF-8 filename + NUL.
static constexpr int APP_FOLDER_CAPACITY = 128;
static constexpr uint8_t APP_FOLDER_MAX_DEPTH = 10;
// Keep launcher strings in stable, bounded storage instead of hundreds of
// small heap allocations. Apps run for long periods and use the same heap for
// libraries, networking, and file I/O; the launcher index must outlive them.
static constexpr size_t APP_INDEX_TEXT_POOL_SIZE = 4 * 1024;
static char appIndexTextPool[APP_INDEX_TEXT_POOL_SIZE];
static size_t appIndexTextPoolUsed = 0;
// Reused by the recursive directory walks. Each name is copied into a child
// path or app entry before descending, so keeping one large filename buffer
// avoids several kilobytes of nested stack use on the SAMD51.
static char appTraversalName[APP_NAME_CAPACITY];
static SdFat32 sd;
static Adafruit_FlashTransport_QSPI flashTransport;
static Adafruit_SPIFlash qspiFlash(&flashTransport);
static FatVolume qspiVolume;
static Adafruit_ImageReader qspiImageReader(qspiVolume);
static bool qspiReady = false;
static bool qspiPrimaryApps = false;
static bool sdReady = false;
static Adafruit_USBD_MSC qspiUsbMsc;
static bool qspiUsbMassStorageMode = false;
static constexpr char QSPI_USB_MODE_FILE[] = "/USBMODE.TXT";
static int32_t qspiMscRead(uint32_t lba, void* buffer, uint32_t size) {
  return qspiFlash.readBlocks(lba, static_cast<uint8_t*>(buffer), size / 512) ? static_cast<int32_t>(size) : -1;
}
static int32_t qspiMscWrite(uint32_t lba, uint8_t* buffer, uint32_t size) {
  return qspiFlash.writeBlocks(lba, buffer, size / 512) ? static_cast<int32_t>(size) : -1;
}
static void qspiMscFlush() { qspiFlash.syncBlocks(); }
static Adafruit_ImageReader imageReader(*sd.vol());
static PNG pngDecoder;
static File32 pngFile;
static uint16_t pngRow[320];
static int pngDrawX = 0;
static int pngDrawY = 0;
static uint8_t bytecode[24 * 1024]; // bounded staging buffer; tune after measuring real apps
static uint8_t codeStorage[24 * 1024]; // VM-owned-by-caller executable code buffer
static uint8_t verifierWorkspace[50 * 1024]; // two bytes per byte of executable code
static size_t bytecodeSize = 0;
static bool appSwitchRequested = false;
static char nextAppPath[APP_PATH_CAPACITY] = {};
static const char* lastAppLoadError = "not attempted";
struct AppIndexEntry { char* name; bool isFlash; int folderId; };
struct AppFolderEntry { char* name; char* path; bool isFlash; int parent; };
static AppIndexEntry* appIndex = nullptr;
static int appIndexCount = 0;
static bool appIndexReady = false;
static AppFolderEntry* appFolders = nullptr;
static int appFolderCount = 0;
static int launcherState[2] = {0, 0};

static char* allocateAppIndexText(size_t length) {
  if (length >= APP_INDEX_TEXT_POOL_SIZE - appIndexTextPoolUsed) return nullptr;
  char* result = appIndexTextPool + appIndexTextPoolUsed;
  appIndexTextPoolUsed += length + 1;
  return result;
}

static bool loadApp(const char* path) {
  File32 file;
  const bool fromFlash = strncmp(path, "/flash/", 7) == 0;
  const bool opened = fromFlash
      ? (qspiReady && file.open(&qspiVolume, path + 7, O_RDONLY))
      : file.open(sd.vol(), path, O_RDONLY);
  if (!opened) { lastAppLoadError = "open failed"; return false; }
  const uint32_t n = file.fileSize();
  if (n > sizeof(bytecode)) { lastAppLoadError = "file exceeds 24 KiB"; file.close(); return false; }
  bytecodeSize = file.read(bytecode, n);
  file.close();
  if (bytecodeSize != n) { lastAppLoadError = "short read"; return false; }
  lastAppLoadError = "loaded";
  return true;
}

static void printSdRootContents() {
  File32 root;
  if (!root.open(sd.vol(), "/", O_RDONLY) || !root.isDir()) {
    Serial.println("ECL: could not open SD root directory");
    return;
  }
  Serial.println("ECL: SD root entries (up to 20):");
  File32 entry;
  uint8_t shown = 0;
  while (shown < 20 && entry.openNext(&root, O_RDONLY)) {
    char name[96];
    if (entry.getName(name, sizeof(name))) {
      Serial.print("  "); Serial.print(name);
      if (entry.isDir()) Serial.println("/");
      else { Serial.print("  "); Serial.print(entry.fileSize()); Serial.println(" bytes"); }
      ++shown;
    }
    entry.close();
  }
  root.close();
  if (!shown) Serial.println("  (empty or unreadable)");
}

static bool hasEcbExtension(const char* name) {
  const size_t length = strlen(name);
  if (length < 4) return false;
  const char* ext = name + length - 4;
  return ext[0] == '.' && (ext[1] == 'e' || ext[1] == 'E') &&
         (ext[2] == 'c' || ext[2] == 'C') && (ext[3] == 'b' || ext[3] == 'B');
}

static int countAppsIn(FatVolume* volume, const char* path) {
  File32 directory;
  const bool opened = directory.open(volume, path, O_RDONLY);
  if (!opened || !directory.isDir()) return 0;
  File32 entry;
  int count = 0;
  while (entry.openNext(&directory, O_RDONLY)) {
    char name[APP_NAME_CAPACITY];
    if (entry.isFile() && !entry.isHidden() && entry.getName(name, sizeof(name)) && hasEcbExtension(name)) ++count;
    entry.close();
  }
  directory.close();
  return count;
}
static int countAppsTree(FatVolume* volume, const char* path, uint8_t depth) {
  if (depth > APP_FOLDER_MAX_DEPTH) return 0;
  Serial.print("ECL index: count "); Serial.println(path);
  File32 directory;
  if (!directory.open(volume, path, O_RDONLY) || !directory.isDir()) return 0;
  File32 entry;
  int count = 0;
  while (entry.openNext(&directory, O_RDONLY)) {
    const bool named = !entry.isHidden() && entry.getName(appTraversalName, sizeof(appTraversalName));
    const bool isApp = named && entry.isFile() && hasEcbExtension(appTraversalName);
    const bool isChild = named && entry.isDir() && depth < APP_FOLDER_MAX_DEPTH;
    char* childPath = nullptr;
    if (isChild) {
      const size_t pathLength = strlen(path), nameLength = strlen(appTraversalName);
      childPath = static_cast<char*>(malloc(pathLength + nameLength + 2));
      if (childPath) snprintf(childPath, pathLength + nameLength + 2, "%s/%s", path, appTraversalName);
    }
    entry.close();
    if (isApp) ++count;
    // Close the child handle before opening another directory. SdFat's FAT
    // volume shares directory state; recursive openNext calls can invalidate
    // the parent's iterator on some card/firmware combinations.
    if (isChild && childPath) count += countAppsTree(volume, childPath, depth + 1);
    free(childPath);
  }
  directory.close();
  return count;
}
static int countApps() {
  if (appIndexReady) return appIndexCount;
  const int sdCount = sdReady && !qspiPrimaryApps ? countAppsTree(sd.vol(), APPS_DIR, 0) : 0;
  return sdCount + (qspiReady ? countAppsTree(&qspiVolume, "/apps", 0) : 0);
}

static int compareAppNames(const char* left, const char* right) {
  while (*left && *right) {
    const int a = tolower(static_cast<unsigned char>(*left++));
    const int b = tolower(static_cast<unsigned char>(*right++));
    if (a != b) return a - b;
  }
  return tolower(static_cast<unsigned char>(*left)) - tolower(static_cast<unsigned char>(*right));
}

static int compareAppIndexEntries(const void* left, const void* right) {
  const AppIndexEntry* a = static_cast<const AppIndexEntry*>(left);
  const AppIndexEntry* b = static_cast<const AppIndexEntry*>(right);
  if (a->folderId != b->folderId) return a->folderId - b->folderId;
  const int names = compareAppNames(a->name, b->name);
  if (names) return names;
  return static_cast<int>(a->isFlash) - static_cast<int>(b->isFlash); // SD first for duplicate names.
}

static bool addAppFolder(const char* name, const char* path, bool isFlash, int parent, int& folderId) {
  if (!appFolders || appFolderCount >= APP_FOLDER_CAPACITY) return false;
  const size_t nameLength = strlen(name), pathLength = strlen(path);
  char* nameCopy = allocateAppIndexText(nameLength);
  char* pathCopy = allocateAppIndexText(pathLength);
  if (!nameCopy || !pathCopy) return false;
  memcpy(nameCopy, name, nameLength + 1);
  memcpy(pathCopy, path, pathLength + 1);
  folderId = appFolderCount++;
  appFolders[folderId] = {nameCopy, pathCopy, isFlash, parent};
  return true;
}

static bool appendAppIndexFrom(FatVolume* volume, const char* path, bool isFlash, int parentFolder,
                               uint8_t depth, int capacity) {
  if (depth > APP_FOLDER_MAX_DEPTH) return true;
  Serial.print("ECL index: append folder "); Serial.println(path); Serial.flush();
  File32 directory;
  const bool opened = directory.open(volume, path, O_RDONLY);
  if (!opened || !directory.isDir()) {
    Serial.print("ECL index: cannot open folder "); Serial.println(path); Serial.flush();
    return true;
  }
  bool ok = true;
  File32 entry;
  int entryNumber = 0;
  while (ok) {
    if (!entry.openNext(&directory, O_RDONLY)) break;
    ++entryNumber;
    const bool named = !entry.isHidden() && entry.getName(appTraversalName, sizeof(appTraversalName));
    const bool isApp = named && entry.isFile() && hasEcbExtension(appTraversalName);
    const bool isChild = named && entry.isDir() && depth < APP_FOLDER_MAX_DEPTH;
    char* childPath = nullptr;
    if (isChild) {
      const size_t pathLength = strlen(path), nameLength = strlen(appTraversalName);
      childPath = static_cast<char*>(malloc(pathLength + nameLength + 2));
      if (childPath) snprintf(childPath, pathLength + nameLength + 2, "%s/%s", path, appTraversalName);
    }
    if (isApp) {
      if (appIndexCount >= capacity) { ok = false; }
      else {
        const size_t length = strlen(appTraversalName);
          char* copy = allocateAppIndexText(length);
          if (!copy) ok = false;
        else {
          memcpy(copy, appTraversalName, length + 1);
          appIndex[appIndexCount++] = {copy, isFlash, parentFolder};
          if ((appIndexCount % 10) == 0 || appIndexCount == capacity) {
            Serial.print("ECL index: added "); Serial.print(appIndexCount);
            Serial.print("/"); Serial.println(capacity); Serial.flush();
          }
        }
      }
    }
    entry.close();
    if (ok && isChild) {
      int childFolder = -1;
      if (!childPath ||
          !addAppFolder(appTraversalName, childPath, isFlash, parentFolder, childFolder)) {
        Serial.print("ECL index: folder allocation failed at "); Serial.println(childPath); Serial.flush();
        ok = false;
      }
      else ok = appendAppIndexFrom(volume, childPath, isFlash, childFolder, depth + 1, capacity);
    }
    free(childPath);
  }
  directory.close();
  Serial.print("ECL index: finished folder "); Serial.print(path);
  Serial.print(" entries "); Serial.print(entryNumber);
  Serial.print(" indexed "); Serial.println(appIndexCount); Serial.flush();
  return ok;
}

static void buildAppIndex() {
  appIndexTextPoolUsed = 0;
  appFolders = static_cast<AppFolderEntry*>(calloc(APP_FOLDER_CAPACITY, sizeof(AppFolderEntry)));
  appFolderCount = 0;
  if (appFolders) {
    appFolders[0] = {nullptr, nullptr, false, -1}; // Virtual root merges SD and QSPI app trees.
    appFolderCount = 1;
  }
  if (qspiPrimaryApps) Serial.println("ECL index: QSPI is primary; skipping SD app scan");
  else Serial.println("ECL index: scanning SD /apps");
  Serial.flush();
  const int sdTotal = sdReady && !qspiPrimaryApps ? countAppsTree(sd.vol(), APPS_DIR, 0) : 0;
  Serial.print("ECL index: SD count "); Serial.println(sdTotal); Serial.flush();
  int qspiTotal = 0;
  if (qspiReady) {
    Serial.println("ECL index: scanning QSPI /apps"); Serial.flush();
    qspiTotal = countAppsTree(&qspiVolume, "/apps", 0);
    Serial.print("ECL index: QSPI count "); Serial.println(qspiTotal); Serial.flush();
  }
  const int total = sdTotal + qspiTotal;
  appIndex = total ? static_cast<AppIndexEntry*>(calloc(static_cast<size_t>(total), sizeof(AppIndexEntry))) : nullptr;
  appIndexCount = 0;
  if (total && !appIndex) { appIndexReady = false; return; }
  Serial.println("ECL index: building SD app entries"); Serial.flush();
  bool ok = appFolders && (qspiPrimaryApps ||
      appendAppIndexFrom(sd.vol(), APPS_DIR, false, 0, 0, total));
  if (ok && qspiReady) {
    Serial.println("ECL index: building QSPI app entries"); Serial.flush();
    ok = appendAppIndexFrom(&qspiVolume, "/apps", true, 0, 0, total);
  }
  if (!ok || appIndexCount != total) {
    free(appIndex);
    appIndex = nullptr;
    free(appFolders); appFolders = nullptr; appFolderCount = 0;
    appIndexTextPoolUsed = 0;
    appIndexCount = 0;
    appIndexReady = false;
    Serial.println("ECL: app name index allocation failed; using card directory order");
    return;
  }
  if (appIndexCount > 1) qsort(appIndex, static_cast<size_t>(appIndexCount), sizeof(AppIndexEntry), compareAppIndexEntries);
  appIndexReady = true;
  Serial.print("ECL: indexed "); Serial.print(appIndexCount); Serial.print(" apps in ");
  Serial.print(appFolderCount > 0 ? appFolderCount - 1 : 0); Serial.println(" folders");
}

static bool getAppNameIn(FatVolume* volume, const char* path, int index, char* name,
                         size_t capacity, bool isFlash, bool* resultIsFlash) {
  if (index < 0) return false;
  File32 directory;
  if (!directory.open(volume, path, O_RDONLY) || !directory.isDir()) return false;
  File32 entry;
  int current = 0;
  bool found = false;
  while (entry.openNext(&directory, O_RDONLY)) {
    char candidate[APP_NAME_CAPACITY];
    if (entry.isFile() && !entry.isHidden() && entry.getName(candidate, sizeof(candidate)) &&
        hasEcbExtension(candidate) && current++ == index) {
      const size_t length = strlen(candidate);
      if (length < capacity) { memcpy(name, candidate, length + 1); found = true; }
      entry.close();
      break;
    }
    entry.close();
  }
  directory.close();
  if (found && resultIsFlash) *resultIsFlash = isFlash;
  return found;
}

static bool getAppName(int index, char* name, size_t capacity, bool* isFlash = nullptr) {
  if (index < 0 || !name || capacity < 2) return false;
  if (appIndexReady) {
    if (index >= appIndexCount || strlen(appIndex[index].name) >= capacity) return false;
    strcpy(name, appIndex[index].name);
    if (isFlash) *isFlash = appIndex[index].isFlash;
    return true;
  }
  const int sdCount = sdReady && !qspiPrimaryApps ? countAppsIn(sd.vol(), APPS_DIR) : 0;
  if (index < sdCount) return getAppNameIn(sd.vol(), APPS_DIR, index, name, capacity, false, isFlash);
  return qspiReady && getAppNameIn(&qspiVolume, "/apps", index - sdCount, name, capacity, true, isFlash);
}

static bool getAppPath(int index, char* path, size_t capacity) {
  if (appIndexReady) {
    if (index < 0 || index >= appIndexCount) return false;
    const AppIndexEntry& app = appIndex[index];
    const char* base = app.folderId == 0 ? (app.isFlash ? "/apps" : APPS_DIR)
                                        : appFolders[app.folderId].path;
    const int written = app.isFlash ? snprintf(path, capacity, "/flash%s/%s", base, app.name)
                                    : snprintf(path, capacity, "%s/%s", base, app.name);
    return written > 0 && static_cast<size_t>(written) < capacity;
  }
  char name[APP_NAME_CAPACITY];
  bool isFlash = false;
  if (!getAppName(index, name, sizeof(name), &isFlash)) return false;
  const int written = isFlash ? snprintf(path, capacity, "/flash/apps/%s", name)
                              : snprintf(path, capacity, "/apps/%s", name);
  return written > 0 && static_cast<size_t>(written) < capacity;
}

static bool isValidAppPath(const char* path, size_t capacity) {
  if (!path || capacity < 2) return false;
  const size_t length = strnlen(path, capacity);
  if (length == 0 || length >= capacity || path[0] != '/') return false;
  const bool allowed = strcmp(path, START_PATH) == 0 || strcmp(path, FLASH_START_PATH) == 0 ||
      strcmp(path, LEGACY_APP_PATH) == 0 ||
      strncmp(path, "/apps/", 6) == 0 || strncmp(path, "/flash/apps/", 12) == 0;
  if (!allowed) return false;
  for (size_t i = 0; i < length; ++i) {
    const unsigned char c = static_cast<unsigned char>(path[i]);
    if (c < 0x20 || c == 0x7f) return false;
  }
  return true;
}

static int appFolderChildCount(int parent) {
  if (!appFolders || parent < 0 || parent >= appFolderCount) return 0;
  int count = 0;
  for (int i = 1; i < appFolderCount; ++i) if (appFolders[i].parent == parent) ++count;
  return count;
}

static int appFolderChildId(int parent, int index) {
  if (index < 0 || !appFolders || parent < 0 || parent >= appFolderCount) return -1;
  int children[APP_FOLDER_CAPACITY];
  int count = 0;
  for (int i = 1; i < appFolderCount; ++i) {
    if (appFolders[i].parent != parent) continue;
    int at = count++;
    while (at > 0) {
      const int cmp = compareAppNames(appFolders[children[at - 1]].name, appFolders[i].name);
      if (cmp < 0 || (cmp == 0 && appFolders[children[at - 1]].isFlash <= appFolders[i].isFlash)) break;
      children[at] = children[at - 1];
      --at;
    }
    children[at] = i;
  }
  return index < count ? children[index] : -1;
}

static int appIndexInFolder(int folder, int index) {
  if (!appIndexReady || folder < 0 || folder >= appFolderCount || index < 0) return -1;
  for (int i = 0, found = 0; i < appIndexCount; ++i) {
    if (appIndex[i].folderId == folder && found++ == index) return i;
  }
  return -1;
}

static int appCountInFolder(int folder) {
  if (!appIndexReady || folder < 0 || folder >= appFolderCount) return 0;
  int count = 0;
  for (int i = 0; i < appIndexCount; ++i) if (appIndex[i].folderId == folder) ++count;
  return count;
}

static bool appPathInFolder(int folder, int index, char* path, size_t capacity) {
  const int appId = appIndexInFolder(folder, index);
  if (appId < 0) return false;
  return getAppPath(appId, path, capacity);
}

static void loadLauncherState() {
  File32 file;
  const bool opened = qspiPrimaryApps ? file.open(&qspiVolume, "launcher.state", O_RDONLY)
                                      : (sdReady && file.open(sd.vol(), "/launcher.state", O_RDONLY));
  if (!opened) return;
  char line[40];
  size_t used = 0;
  auto parseLine = [&](char* value) {
    char* equals = strchr(value, '=');
    if (!equals) return;
    *equals++ = '\0';
    const long parsed = strtol(equals, nullptr, 10);
    if (parsed < 0 || parsed > 1000000) return;
    if (strcmp(value, "folder") == 0) launcherState[0] = static_cast<int>(parsed);
    else if (strcmp(value, "page") == 0) launcherState[1] = static_cast<int>(parsed);
  };
  while (file.available()) {
    const int c = file.read();
    if (c >= 0 && c != '\n') { if (used + 1 < sizeof(line)) line[used++] = static_cast<char>(c); continue; }
    line[used] = '\0'; parseLine(line); used = 0;
  }
  if (used) { line[used] = '\0'; parseLine(line); }
  file.close();
}

static void saveLauncherState(int slot, int value) {
  if (slot < 0 || slot > 1) return;
  launcherState[slot] = max(0, value);
  char data[48];
  const int length = snprintf(data, sizeof(data), "folder=%d\npage=%d\n", launcherState[0], launcherState[1]);
  if (length <= 0 || static_cast<size_t>(length) >= sizeof(data)) return;
  File32 file;
  const bool opened = qspiPrimaryApps ? file.open(&qspiVolume, "launcher.state", O_WRONLY | O_CREAT | O_TRUNC)
                                      : (sdReady && file.open(sd.vol(), "/launcher.state", O_WRONLY | O_CREAT | O_TRUNC));
  if (!opened) return;
  file.write(data, static_cast<size_t>(length));
  file.sync();
  file.close();
}

static bool loadTouchCalibration(bool logStatus = false) {
  int newXLeft = 352;
  int newXMiddle = (352 + 725) / 2;
  int newXRight = 725;
  int newYTop = 712;
  int newYMiddle = (712 + 290) / 2;
  int newYBottom = 290;
  int newCenterRawX = 538;
  int newCenterRawY = 501;
  uint16_t found = 0;
  int cornerX[4] = {newXLeft, newXRight, newXLeft, newXRight};
  int cornerY[4] = {newYTop, newYTop, newYBottom, newYBottom};
  File32 file;
  const bool opened = qspiPrimaryApps ? file.open(&qspiVolume, "calibration.txt", O_RDONLY)
                                     : (sdReady && file.open(sd.vol(), "/calibration.txt", O_RDONLY));
  if (!opened) {
    touchRawXLeft = newXLeft; touchRawXRight = newXRight;
    touchRawXMiddle = newXMiddle;
    touchRawYTop = newYTop; touchRawYBottom = newYBottom;
    touchRawYMiddle = newYMiddle;
    if (logStatus) Serial.println("Touch calibration: using built-in defaults");
    return false;
  }
  char line[64];
  size_t used = 0;
  auto parseLine = [&](char* lineText) {
    char* start = lineText;
    while (*start == ' ' || *start == '\t' || *start == '\r') ++start;
    if (!*start || *start == '#') return;
    char* equals = strchr(start, '=');
    if (!equals) return;
    *equals++ = '\0';
    char* keyEnd = start + strlen(start);
    while (keyEnd > start && (keyEnd[-1] == ' ' || keyEnd[-1] == '\t')) *--keyEnd = '\0';
    while (*equals == ' ' || *equals == '\t') ++equals;
    char* numberEnd = nullptr;
    const long raw = strtol(equals, &numberEnd, 10);
    while (numberEnd && (*numberEnd == ' ' || *numberEnd == '\t' || *numberEnd == '\r')) ++numberEnd;
    if (!numberEnd || numberEnd == equals || *numberEnd || raw < 0 || raw > 1023) return;
    if (strcmp(start, "touch_x_left") == 0) { newXLeft = static_cast<int>(raw); found |= 1; }
    else if (strcmp(start, "touch_x_right") == 0) { newXRight = static_cast<int>(raw); found |= 2; }
    else if (strcmp(start, "touch_y_top") == 0) { newYTop = static_cast<int>(raw); found |= 4; }
    else if (strcmp(start, "touch_y_bottom") == 0) { newYBottom = static_cast<int>(raw); found |= 8; }
    else if (strcmp(start, "touch_x_middle") == 0) { newXMiddle = static_cast<int>(raw); found |= 16; }
    else if (strcmp(start, "touch_y_middle") == 0) { newYMiddle = static_cast<int>(raw); found |= 32; }
    else if (strcmp(start, "touch_tl_x") == 0) { cornerX[0] = static_cast<int>(raw); found |= 64; }
    else if (strcmp(start, "touch_tl_y") == 0) { cornerY[0] = static_cast<int>(raw); found |= 128; }
    else if (strcmp(start, "touch_tr_x") == 0) { cornerX[1] = static_cast<int>(raw); found |= 256; }
    else if (strcmp(start, "touch_tr_y") == 0) { cornerY[1] = static_cast<int>(raw); found |= 512; }
    else if (strcmp(start, "touch_bl_x") == 0) { cornerX[2] = static_cast<int>(raw); found |= 1024; }
    else if (strcmp(start, "touch_bl_y") == 0) { cornerY[2] = static_cast<int>(raw); found |= 2048; }
    else if (strcmp(start, "touch_br_x") == 0) { cornerX[3] = static_cast<int>(raw); found |= 4096; }
    else if (strcmp(start, "touch_br_y") == 0) { cornerY[3] = static_cast<int>(raw); found |= 8192; }
    else if (strcmp(start, "touch_center_x") == 0) { newCenterRawX = static_cast<int>(raw); found |= 16384; }
    else if (strcmp(start, "touch_center_y") == 0) { newCenterRawY = static_cast<int>(raw); found |= 32768; }
  };
  while (file.available()) {
    const int value = file.read();
    if (value != '\n' && value >= 0) {
      if (used + 1 < sizeof(line)) line[used++] = static_cast<char>(value);
      continue;
    }
    line[used] = '\0';
    parseLine(line);
    used = 0;
  }
  if (used) { line[used] = '\0'; parseLine(line); }
  file.close();
  if (!(found & 16)) newXMiddle = (newXLeft + newXRight) / 2;
  if (!(found & 32)) newYMiddle = (newYTop + newYBottom) / 2;
  const bool hasFourEdges = (found & 15) == 15;
  const bool hasBothCentersOrNeither = (found & 48) == 0 || (found & 48) == 48;
  const bool hasAllCornersOrNone = (found & 16128) == 0 || (found & 16128) == 16128;
  const bool hasCorners = (found & 16128) == 16128;
  const bool hasCenterPointOrNeither = (found & 49152) == 0 || (found & 49152) == 49152;
  const bool xCenterInRange = newXMiddle >= min(newXLeft, newXRight) && newXMiddle <= max(newXLeft, newXRight);
  const bool yCenterInRange = newYMiddle >= min(newYTop, newYBottom) && newYMiddle <= max(newYTop, newYBottom);
  const bool valid = hasFourEdges && hasBothCentersOrNeither && hasAllCornersOrNone && hasCenterPointOrNeither && newXLeft != newXRight &&
                     newYTop != newYBottom && xCenterInRange && yCenterInRange;
  if (valid) {
    touchRawXLeft = newXLeft; touchRawXRight = newXRight;
    touchRawXMiddle = newXMiddle;
    touchRawYTop = newYTop; touchRawYBottom = newYBottom;
    touchRawYMiddle = newYMiddle;
    touchCenterRawX = newCenterRawX;
    touchCenterRawY = newCenterRawY;
    touchCenterPointValid = (found & 49152) == 49152;
    if (hasCorners) {
      memcpy(touchCornerRawX, cornerX, sizeof(touchCornerRawX));
      memcpy(touchCornerRawY, cornerY, sizeof(touchCornerRawY));
      const int64_t det = static_cast<int64_t>(cornerX[1] - cornerX[0]) * (cornerY[2] - cornerY[0]) -
                          static_cast<int64_t>(cornerX[2] - cornerX[0]) * (cornerY[1] - cornerY[0]);
      touchCornerMapValid = det != 0;
    } else {
      touchCornerMapValid = false;
    }
  } else {
    touchRawXLeft = 352; touchRawXRight = 725;
    touchRawXMiddle = (touchRawXLeft + touchRawXRight) / 2;
    touchRawYTop = 712; touchRawYBottom = 290;
    touchRawYMiddle = (touchRawYTop + touchRawYBottom) / 2;
    touchCenterPointValid = false;
    touchCornerMapValid = false;
    if (logStatus) Serial.println("Touch calibration invalid: using built-in defaults");
    return false;
  }
  if (logStatus) {
    Serial.print("Touch calibration X L/M/R: ");
    Serial.print(touchRawXLeft); Serial.print('/'); Serial.print(touchRawXMiddle); Serial.print('/'); Serial.println(touchRawXRight);
    Serial.print("Touch calibration Y T/M/B: ");
    Serial.print(touchRawYTop); Serial.print('/'); Serial.print(touchRawYMiddle); Serial.print('/'); Serial.println(touchRawYBottom);
  }
  return true;
}

static int mapTouchAxis(int raw, int first, int middle, int last,
                        int screenFirst, int screenMiddle, int screenLast) {
  if (first == middle || middle == last) {
    return constrain(map(raw, first, last, screenFirst, screenLast),
                     min(screenFirst, screenLast), max(screenFirst, screenLast));
  }
  int mapped;
  const bool firstHalf = first < last ? raw <= middle : raw >= middle;
  if (firstHalf) mapped = map(raw, first, middle, screenFirst, screenMiddle);
  else mapped = map(raw, middle, last, screenMiddle, screenLast);
  return constrain(mapped, min(screenFirst, screenLast), max(screenFirst, screenLast));
}

static bool invertTouchBilinear(int rawX, int rawY, float& u, float& v) {
  const float ax = touchCornerRawX[1] - touchCornerRawX[0];
  const float ay = touchCornerRawY[1] - touchCornerRawY[0];
  const float bx = touchCornerRawX[2] - touchCornerRawX[0];
  const float by = touchCornerRawY[2] - touchCornerRawY[0];
  const float determinant = ax * by - bx * ay;
  if (fabsf(determinant) < 0.001f) return false;
  u = ((rawX - touchCornerRawX[0]) * by - bx * (rawY - touchCornerRawY[0])) / determinant;
  v = (ax * (rawY - touchCornerRawY[0]) - (rawX - touchCornerRawX[0]) * ay) / determinant;
  for (uint8_t iteration = 0; iteration < 4; ++iteration) {
    const float oneMinusU = 1.0f - u;
    const float oneMinusV = 1.0f - v;
    const float x = oneMinusU * oneMinusV * touchCornerRawX[0] + u * oneMinusV * touchCornerRawX[1] +
                    oneMinusU * v * touchCornerRawX[2] + u * v * touchCornerRawX[3];
    const float y = oneMinusU * oneMinusV * touchCornerRawY[0] + u * oneMinusV * touchCornerRawY[1] +
                    oneMinusU * v * touchCornerRawY[2] + u * v * touchCornerRawY[3];
    const float dxdu = oneMinusV * (touchCornerRawX[1] - touchCornerRawX[0]) +
                       v * (touchCornerRawX[3] - touchCornerRawX[2]);
    const float dxdv = oneMinusU * (touchCornerRawX[2] - touchCornerRawX[0]) +
                       u * (touchCornerRawX[3] - touchCornerRawX[1]);
    const float dydu = oneMinusV * (touchCornerRawY[1] - touchCornerRawY[0]) +
                       v * (touchCornerRawY[3] - touchCornerRawY[2]);
    const float dydv = oneMinusU * (touchCornerRawY[2] - touchCornerRawY[0]) +
                       u * (touchCornerRawY[3] - touchCornerRawY[1]);
    const float jacobian = dxdu * dydv - dxdv * dydu;
    if (fabsf(jacobian) < 0.001f) break;
    const float errorX = x - rawX;
    const float errorY = y - rawY;
    u -= (errorX * dydv - errorY * dxdv) / jacobian;
    v -= (dxdu * errorY - dydu * errorX) / jacobian;
  }
  return true;
}

static void mapTouchCoordinates(int rawX, int rawY, int& screenX, int& screenY) {
  if (touchCornerMapValid) {
    float u = 0.0f, v = 0.0f;
    if (!invertTouchBilinear(rawX, rawY, u, v)) return;
    float mappedX = 15.0f + u * 210.0f;
    float mappedY = 78.0f + v * 214.0f;
    if (touchCenterPointValid) {
      float centerU = 0.0f, centerV = 0.0f;
      if (invertTouchBilinear(touchCenterRawX, touchCenterRawY, centerU, centerV)) {
        const float centerWeight = centerU * (1.0f - centerU) * centerV * (1.0f - centerV);
        const float pointWeight = u * (1.0f - u) * v * (1.0f - v);
        if (centerWeight > 0.0001f) {
          const float correctionWeight = constrain(pointWeight / centerWeight, 0.0f, 2.0f);
          mappedX += (120.0f - (15.0f + centerU * 210.0f)) * correctionWeight;
          mappedY += (185.0f - (78.0f + centerV * 214.0f)) * correctionWeight;
        }
      }
    }
    screenX = constrain(static_cast<int>(lroundf(mappedX)), 0, 239);
    screenY = constrain(static_cast<int>(lroundf(mappedY)), 0, 319);
  } else {
    screenX = mapTouchAxis(rawX, touchRawXLeft, touchRawXMiddle, touchRawXRight, 15, 120, 225);
    screenY = mapTouchAxis(rawY, touchRawYTop, touchRawYMiddle, touchRawYBottom, 78, 185, 292);
  }
  const int px = screenX;
  const int py = screenY;
  if (eclDisplayRotation == 1) { screenX = 319 - py; screenY = px; }
  else if (eclDisplayRotation == 2) { screenX = 239 - px; screenY = 319 - py; }
  else if (eclDisplayRotation == 3) { screenX = py; screenY = 239 - px; }
  screenX = constrain(screenX, 0, display.width() - 1);
  screenY = constrain(screenY, 0, display.height() - 1);
}

static bool readTouch() {
  TSPoint point = touchscreen.getPoint();
  // The resistive touch driver temporarily reconfigures these pins for analog reads.
  pinMode(TOUCH_XM, OUTPUT);
  pinMode(TOUCH_YP, OUTPUT);
  const uint32_t now = millis();
  // Require a firmer contact to press, but allow the signal to fall lower
  // before releasing. This adds hysteresis to the resistive panel input.
  // Press firmly enough to reject contact noise; accept release at the panel's
  // normal threshold (not a lower one), since idle pressure can hover near 250.
  const int threshold = touchscreen.pressureThreshhold + (touchStablePressed ? 0 : 100);
  const int rawXMin = min(touchRawXLeft, touchRawXRight) - TOUCH_RAW_MARGIN;
  const int rawXMax = max(touchRawXLeft, touchRawXRight) + TOUCH_RAW_MARGIN;
  const int rawYMin = min(touchRawYTop, touchRawYBottom) - TOUCH_RAW_MARGIN;
  const int rawYMax = max(touchRawYTop, touchRawYBottom) + TOUCH_RAW_MARGIN;
  const bool plausiblePosition = point.x >= rawXMin && point.x <= rawXMax &&
                                 point.y >= rawYMin && point.y <= rawYMax;
  const bool candidate = point.z > threshold && (touchCalibrationMode || plausiblePosition);
  if (candidate) {
    lastRawTouchX = point.x;
    lastRawTouchY = point.y;
    mapTouchCoordinates(point.x, point.y, lastTouchX, lastTouchY);
  }
  if (candidate != touchCandidatePressed) {
    touchCandidatePressed = candidate;
    touchCandidateSince = now;
  }
  if (touchCandidatePressed != touchStablePressed && now - touchCandidateSince >= 40) {
    touchStablePressed = touchCandidatePressed;
    if (touchStablePressed) {
      touchJustPressedEvent = true;
      touchDownX = lastTouchX;
      touchDownY = lastTouchY;
      touchIsDragging = false;
    } else {
      touchReleasedEvent = true;
      touchIsDragging = false;
      lastTouchX = lastTouchY = lastRawTouchX = lastRawTouchY = -1;
    }
  }
  if (touchStablePressed && !touchIsDragging &&
      (abs(lastTouchX - touchDownX) + abs(lastTouchY - touchDownY) >= 8)) touchIsDragging = true;
  return touchStablePressed;
}

static void refreshTouchOverlay() {
  const uint32_t now = millis();
  if (now - touchOverlayPollAt >= 15) {
    touchOverlayPollAt = now;
    readTouch();
  }
}

static void drawAppHomeButton() {
  if (eclCurrentIsLauncher) return;
  const int x = display.width() - 54;
  display.fillRoundRect(x, 2, 50, 22, 4, 0x2124);
  display.drawRoundRect(x, 2, 50, 22, 4, ILI9341_CYAN);
  display.setTextSize(1);
  display.setTextColor(ILI9341_WHITE);
  display.setCursor(x + 9, 9);
  display.print("HOME");
  eclHomeButtonDrawn = true;
}

static void serviceRuntime() {
  refreshTouchOverlay();
  if (!eclHomeButtonDrawn) drawAppHomeButton();
  if (!touchStablePressed) eclUiButtonWasDown = false;
  if (!eclCurrentIsLauncher && touchStablePressed && lastTouchX >= display.width() - 56 && lastTouchY <= 27) {
    strncpy(nextAppPath, qspiPrimaryApps ? FLASH_START_PATH : START_PATH, sizeof(nextAppPath) - 1);
    nextAppPath[sizeof(nextAppPath) - 1] = '\0';
    appSwitchRequested = true;
  }
}

static bool drawOrReadUiButton(int x, int y, int w, int h, const char* label) {
  if (w < 10 || h < 12 || !label) return false;
  int slot = -1;
  for (int i = 0; i < 12; ++i) {
    if (eclUiButtons[i].valid && eclUiButtons[i].x == x && eclUiButtons[i].y == y &&
        eclUiButtons[i].w == w && eclUiButtons[i].h == h && strcmp(eclUiButtons[i].label, label) == 0) { slot = i; break; }
    if (slot < 0 && !eclUiButtons[i].valid) slot = i;
  }
  if (slot >= 0 && !eclUiButtons[slot].valid) {
    EclUiButtonCache& item = eclUiButtons[slot];
    item.x=x; item.y=y; item.w=w; item.h=h; item.valid=true;
    strncpy(item.label, label, sizeof(item.label)-1); item.label[sizeof(item.label)-1]='\0';
    display.fillRoundRect(x, y, w, h, 4, 0x4208);
    display.drawRoundRect(x, y, w, h, 4, ILI9341_WHITE);
    display.setTextSize(1); display.setTextColor(ILI9341_WHITE);
    display.setCursor(x + 4, y + (h - 8) / 2); display.print(item.label);
  }
  refreshTouchOverlay();
  if (!touchStablePressed || eclUiButtonWasDown) return false;
  const bool hit = lastTouchX >= x && lastTouchX < x + w && lastTouchY >= y && lastTouchY < y + h;
  if (hit) eclUiButtonWasDown = true;
  return hit;
}

static void invalidateUiSliders(int x, int y, int w, int h) {
  if (w <= 0 || h <= 0) return;
  const int right = x + w;
  const int bottom = y + h;
  for (auto& slider : eclUiSliders) {
    if (slider.valid && x < slider.x + slider.w + 4 && right > slider.x - 4 &&
        y < slider.y + 12 && bottom > slider.y - 4) slider.dirty = true;
  }
}

static int drawOrReadUiSlider(int x, int y, int w, int value) {
  value = constrain(value, 0, 1000);
  if (w < 20) return value;
  int slot = -1;
  for (int i = 0; i < 8; ++i) {
    if (eclUiSliders[i].valid && eclUiSliders[i].x == x && eclUiSliders[i].y == y && eclUiSliders[i].w == w) { slot = i; break; }
    if (slot < 0 && !eclUiSliders[i].valid) slot = i;
  }
  refreshTouchOverlay();
  if (!touchStablePressed) eclActiveSlider = -1;
  if (slot >= 0 && touchStablePressed && eclActiveSlider < 0 &&
      touchDownX >= x - 6 && touchDownX <= x + w + 6 && touchDownY >= y - 6 && touchDownY <= y + 14)
    eclActiveSlider = slot;
  if (slot >= 0 && touchStablePressed && eclActiveSlider == slot)
    value = constrain((constrain(lastTouchX, x, x + w) - x) * 1000 / w, 0, 1000);
  if (slot >= 0 && (!eclUiSliders[slot].valid || eclUiSliders[slot].dirty || eclUiSliders[slot].value != value)) {
    EclUiSliderCache& item = eclUiSliders[slot];
    item.x=x; item.y=y; item.w=w; item.value=value; item.valid=true; item.dirty=false;
    display.fillRect(x, y, w, 8, 0x4208);
    display.fillRect(x, y, value * w / 1000, 8, ILI9341_CYAN);
    display.fillCircle(x + value * w / 1000, y + 4, 3, ILI9341_WHITE);
  }
  return value;
}

static void drawKeyboard() {
  static const char* rows[] = {"QWERTYUIOP", "ASDFGHJKL ", "ZXCVBNM<-="};
  const int keyWidth = display.width() / 10;
  const int top = display.height() - 102;
  for (int row = 0; row < 3; ++row) {
    for (int col = 0; col < 10; ++col) {
      const int x = col * keyWidth + 1;
      const int y = top + row * 33;
      display.fillRoundRect(x, y, keyWidth - 2, 30, 3, 0x4208);
      display.drawRoundRect(x, y, keyWidth - 2, 30, 3, ILI9341_WHITE);
      display.setCursor(x + keyWidth / 2 - 3, y + 11);
      if (row == 2 && col == 7) display.print("BS");
      else if (row == 2 && col == 8) display.print("OK");
      else if (row == 2 && col == 9) display.print("EN");
      else display.print(rows[row][col]);
    }
  }
}

static void toggleKeyboard() {
  eclKeyboardVisible = !eclKeyboardVisible;
  if (eclKeyboardVisible) {
    drawKeyboard();
  } else {
    display.fillRect(0, display.height() - 102, display.width(), 102, ILI9341_BLACK);
    eclHomeButtonDrawn = false;
    drawAppHomeButton();
  }
}

static int readKeyboardKey() {
  if (!eclKeyboardVisible) return -1;
  static bool wasDown = false;
  const bool down = touchStablePressed;
  if (!down) { wasDown = false; return -1; }
  if (wasDown) return -1;
  wasDown = true;
  const int top = display.height() - 102;
  if (lastTouchY < top || lastTouchY >= display.height() - 3) return -1;
  const int row = (lastTouchY - top) / 33;
  const int col = constrain(lastTouchX * 10 / display.width(), 0, 9);
  static const char rows[] = "QWERTYUIOPASDFGHJKL ZXCVBNM<-=";
  const char key = rows[row * 10 + col];
  if (key == '<') return 8;
  if (key == '-') return 27;
  if (key == '=') return 13;
  if (key == ' ') return 32;
  return static_cast<unsigned char>(key);
}

static bool syncNtpClock() {
  if (WiFi.status() != WL_CONNECTED) return false;
  const uint32_t now = static_cast<uint32_t>(WiFi.getTime());
  if (now < 1700000000UL) return false;
  eclNtpUtc = now;
  eclNtpSyncedAt = millis();
  return true;
}

static int32_t kolkataEpoch() {
  if (!eclNtpUtc) return -1;
  return static_cast<int32_t>(eclNtpUtc + (millis() - eclNtpSyncedAt) / 1000UL + 19800UL);
}

static bool fetchWebJpeg(const char* requestedHost, const char* requestedPath) {
  eclLastImageError = 0;
  if (WiFi.status() != WL_CONNECTED) { eclLastImageError = 1; Serial.println("ECL HTTPS: Wi-Fi is not connected"); return false; }
  if (!requestedHost || !requestedPath || !requestedHost[0] || requestedHost[0] == '/' ||
      strchr(requestedHost, '\r') || strchr(requestedHost, '\n') ||
      strchr(requestedPath, '\r') || strchr(requestedPath, '\n')) {
    eclLastImageError = 3;
    return false;
  }
  char host[96], path[448];
  if (strlen(requestedHost) >= sizeof(host) || strlen(requestedPath) >= sizeof(path)) {
    eclLastImageError = 3;
    return false;
  }
  strcpy(host, requestedHost);
  strcpy(path, requestedPath);
  if (path[0] != '/') { eclLastImageError = 3; return false; }
  Serial.print("ECL HTTPS: image requested by app: https://"); Serial.print(host); Serial.println(path);
  Serial.print("ECL HTTPS: NINA firmware "); Serial.println(WiFi.firmwareVersion());
  Serial.print("ECL HTTPS: module time "); Serial.println(WiFi.getTime());
  uint32_t received = 0;
  int status = 0;
  bool downloaded = false;
  for (uint8_t redirect = 0; redirect <= 3 && !downloaded; ++redirect) {
    WiFiBearSSLClient client;
    client.setTimeout(7000);
    client.setConnectionTimeout(7000);
    Serial.print("ECL HTTPS: connecting to "); Serial.println(host);
    if (!client.connect(host, 443)) {
      serviceRuntime();
      eclLastImageError = 2;
      Serial.print("ECL HTTPS: TLS connect failed; error code "); Serial.println(client.errorCode());
      client.stop();
      if (appSwitchRequested) eclLastImageError = 7;
      return false;
    }
    serviceRuntime();
    if (appSwitchRequested) { client.stop(); eclLastImageError = 7; return false; }
    client.print("GET "); client.print(path); client.println(" HTTP/1.0");
    client.print("Host: "); client.println(host);
    client.println("User-Agent: ECL-PyPortal/1.0");
    client.println("Accept: image/jpeg");
    client.println("Accept-Encoding: identity");
    client.println("Connection: close"); client.println();
    uint32_t started = millis();
    bool headersDone = false;
    char line[512] = {};
    char location[448] = {};
    size_t lineLength = 0;
    received = 0;
    status = 0;
    while (millis() - started < 12000 && !appSwitchRequested && received < sizeof(bytecode)) {
      serviceRuntime();
      while (client.available()) {
        const int value = client.read();
        if (value < 0) break;
        if (headersDone) {
          bytecode[received++] = static_cast<uint8_t>(value);
        } else if (value == '\n') {
          line[lineLength] = '\0';
          if (lineLength && line[lineLength - 1] == '\r') line[--lineLength] = '\0';
          if (status == 0) {
            if (sscanf(line, "HTTP/%*s %d", &status) != 1) status = -1;
          } else if (lineLength == 0) {
            headersDone = true;
          } else if ((strncasecmp(line, "Location:", 9) == 0) && lineLength > 9) {
            const char* valueStart = line + 9;
            while (*valueStart == ' ' || *valueStart == '\t') ++valueStart;
            strncpy(location, valueStart, sizeof(location) - 1);
          }
          lineLength = 0;
          line[0] = '\0';
        } else if (lineLength + 1 < sizeof(line)) {
          line[lineLength++] = static_cast<char>(value);
        }
      }
      if (!client.connected() && !client.available()) break;
      delay(2);
    }
    client.stop();
    if (appSwitchRequested) { eclLastImageError = 7; return false; }
    if (status == 200) {
      downloaded = true;
      break;
    }
    const bool isRedirect = status == 301 || status == 302 || status == 303 || status == 307 || status == 308;
    if (!isRedirect || !location[0] || redirect == 3) {
      eclLastImageError = status == 0 ? 3 : 4;
      Serial.print("ECL HTTPS: image HTTP status "); Serial.println(status);
      return false;
    }
    if (strncmp(location, "https://", 8) != 0) {
      eclLastImageError = 4;
      Serial.println("ECL HTTPS: only HTTPS image redirects are accepted");
      return false;
    }
    const char* target = location + 8;
    const char* slash = strchr(target, '/');
    const size_t hostLength = slash ? static_cast<size_t>(slash - target) : strlen(target);
    if (!hostLength || hostLength >= sizeof(host) || (slash && strlen(slash) >= sizeof(path))) {
      eclLastImageError = 4;
      return false;
    }
    memcpy(host, target, hostLength); host[hostLength] = '\0';
    if (slash) strcpy(path, slash); else strcpy(path, "/");
    Serial.print("ECL HTTPS: following app request redirect to "); Serial.println(host);
  }
  if (!downloaded) { eclLastImageError = 3; return false; }
  if (received >= sizeof(bytecode)) { eclLastImageError = 5; Serial.println("ECL HTTPS: JPEG exceeded the 24 KiB buffer"); return false; }
  if (received < 4 || bytecode[0] != 0xff || bytecode[1] != 0xd8) {
    eclLastImageError = 6;
    Serial.print("ECL HTTPS: response was not a JPEG; body bytes="); Serial.println(received);
    return false;
  }
  if (JpegDec.decodeArray(bytecode, received) != 1) {
    eclLastImageError = 7;
    Serial.print("ECL HTTPS: JPEG decoder rejected "); Serial.print(received); Serial.println(" bytes");
    return false;
  }
  while (JpegDec.read()) {
    const int x = JpegDec.MCUx * JpegDec.MCUWidth;
    const int y = 42 + JpegDec.MCUy * JpegDec.MCUHeight;
    if (x < 240 && y < display.height()) {
      const int w = min(JpegDec.MCUWidth, JpegDec.width - x);
      const int h = min(JpegDec.MCUHeight, display.height() - y);
      if (w > 0 && h > 0) display.drawRGBBitmap(x, y, JpegDec.pImage, w, h);
    }
    serviceRuntime();
    if (appSwitchRequested) { JpegDec.abort(); return false; }
  }
  refreshTouchOverlay();
  return true;
}

static void drawClippedLine(int x0, int y0, int x1, int y1, uint16_t color) {
  const float xmax = static_cast<float>(display.width() - 1);
  const float ymax = static_cast<float>(display.height() - 1);
  float ax = x0, ay = y0, bx = x1, by = y1;
  auto outCode = [xmax, ymax](float x, float y) {
    int code = 0;
    if (x < 0) code |= 1; else if (x > xmax) code |= 2;
    if (y < 0) code |= 4; else if (y > ymax) code |= 8;
    return code;
  };
  for (int tries = 0; tries < 8; ++tries) {
    const int ca = outCode(ax, ay), cb = outCode(bx, by);
    if (!(ca | cb)) {
      display.drawLine(static_cast<int>(lroundf(ax)), static_cast<int>(lroundf(ay)),
                       static_cast<int>(lroundf(bx)), static_cast<int>(lroundf(by)), color);
      return;
    }
    if (ca & cb) return;
    const int outside = ca ? ca : cb;
    float x = 0, y = 0;
    if (outside & 8) { x = ax + (bx - ax) * (ymax - ay) / (by - ay); y = ymax; }
    else if (outside & 4) { x = ax + (bx - ax) * (0 - ay) / (by - ay); y = 0; }
    else if (outside & 2) { y = ay + (by - ay) * (xmax - ax) / (bx - ax); x = xmax; }
    else { y = ay + (by - ay) * (0 - ax) / (bx - ax); x = 0; }
    if (outside == ca) { ax = x; ay = y; } else { bx = x; by = y; }
  }
}

static void drawClippedRect(int x, int y, int w, int h, uint16_t color) {
  if (w <= 0 || h <= 0) return;
  const int64_t left = x > 0 ? x : 0;
  const int64_t top = y > 0 ? y : 0;
  const int64_t rawRight = static_cast<int64_t>(x) + w;
  const int64_t rawBottom = static_cast<int64_t>(y) + h;
  const int64_t right = rawRight < display.width() ? rawRight : display.width();
  const int64_t bottom = rawBottom < display.height() ? rawBottom : display.height();
  if (right <= left || bottom <= top) return;
  display.fillRect(static_cast<int>(left), static_cast<int>(top), static_cast<int>(right-left), static_cast<int>(bottom-top), color);
}

static void drawClippedCircle(int x, int y, int radius, uint16_t color) {
  if (radius < 0 || radius > 1000) return;
  if (radius == 0) {
    if (x >= 0 && x < display.width() && y >= 0 && y < display.height()) display.drawPixel(x, y, color);
    return;
  }
  const int64_t r = radius;
  if (static_cast<int64_t>(x) + r < 0 || static_cast<int64_t>(y) + r < 0 ||
      static_cast<int64_t>(x) - r >= display.width() || static_cast<int64_t>(y) - r >= display.height()) return;
  display.fillCircle(x, y, radius, color);
}

static bool writeSdText(const char* path, const char* text, int32_t number, bool isNumber, bool append) {
  if (!path || path[0] != '/' || strcmp(path, "/") == 0 || strstr(path, "..") || strchr(path, '\\')) return false;
  const oflag_t flags = O_WRONLY | O_CREAT | (append ? O_APPEND : O_TRUNC);
  File32 file;
  const bool explicitFlash = strncmp(path, "/flash/", 7) == 0;
  const bool fromFlash = explicitFlash || qspiPrimaryApps;
  const char* volumePath = explicitFlash ? path + 7 : path + 1;
  const bool opened = fromFlash ? (qspiReady && file.open(&qspiVolume, volumePath, flags))
                                : (sdReady && file.open(sd.vol(), path, flags));
  if (!opened) {
    Serial.print("ECL file open failed: "); Serial.println(path);
    Serial.println("Check card write protection and free space.");
    return false;
  }
  char numberText[16];
  const char* data = text;
  size_t length = 0;
  if (isNumber) {
    const int written = snprintf(numberText, sizeof(numberText), "%ld\n", static_cast<long>(number));
    if (written <= 0 || static_cast<size_t>(written) >= sizeof(numberText)) { file.close(); return false; }
    data = numberText;
    length = static_cast<size_t>(written);
  } else if (data) {
    length = strlen(data);
  } else {
    file.close();
    return false;
  }
  const size_t written = file.write(data, length);
  const bool synced = file.sync();
  const bool ok = written == length && synced;
  if (!ok) {
    Serial.print("ECL file write failed: "); Serial.println(path);
    Serial.print("wrote "); Serial.print(written); Serial.print(" of "); Serial.println(length);
  }
  file.close();
  return ok;
}
static bool openDataFile(File32& file, const char* path, uint8_t flags) {
  if (!path || path[0] != '/' || strstr(path, "..") || strchr(path, '\\')) return false;
  const bool explicitFlash = strncmp(path, "/flash/", 7) == 0;
  if (explicitFlash || qspiPrimaryApps)
    return qspiReady && file.open(&qspiVolume, explicitFlash ? path + 7 : path + 1, flags);
  return sdReady && file.open(sd.vol(), path, flags);
}
static int32_t dataFileSize(const char* path) {
  File32 file;
  if (!openDataFile(file, path, O_RDONLY)) return -1;
  const uint32_t size = file.fileSize();
  file.close();
  return size > INT32_MAX ? INT32_MAX : static_cast<int32_t>(size);
}
static int32_t dataFileReadByte(const char* path, int32_t index) {
  if (index < 0) return -1;
  File32 file;
  if (!openDataFile(file, path, O_RDONLY)) return -1;
  const bool positioned = file.seekSet(static_cast<uint32_t>(index));
  const int value = positioned ? file.read() : -1;
  file.close();
  return value;
}

static bool loadWifiCredentials() {
  File32 file;
  const bool opened = qspiPrimaryApps ? file.open(&qspiVolume, "wifi.txt", O_RDONLY)
                                     : (sdReady && file.open(sd.vol(), "/wifi.txt", O_RDONLY));
  if (!opened) return false;
  char line[128];
  size_t used = 0;
  while (file.available()) {
    const int value = file.read();
    if (value != '\n' && value >= 0) {
      if (used + 1 < sizeof(line)) line[used++] = static_cast<char>(value);
      continue;
    }
    line[used] = '\0'; used = 0;
    char* start = line;
    while (*start == ' ' || *start == '\t' || *start == '\r') ++start;
    if (!*start || *start == '#') continue;
    char* equals = strchr(start, '=');
    if (!equals) continue;
    *equals++ = '\0';
    char* end = equals + strlen(equals);
    while (end > equals && (end[-1] == ' ' || end[-1] == '\t' || end[-1] == '\r')) *--end = '\0';
    if (strcmp(start, "ssid") == 0 && strlen(equals) < sizeof(wifiSsid)) strcpy(wifiSsid, equals);
    else if (strcmp(start, "password") == 0 && strlen(equals) < sizeof(wifiPassword)) strcpy(wifiPassword, equals);
  }
  file.close();
  return wifiSsid[0] != '\0';
}

static bool connectWifiFromFile() {
  if (!wifiSsid[0] && !loadWifiCredentials()) {
    Serial.println("WiFi: /wifi.txt missing or has no ssid");
    return false;
  }
  if (WiFi.status() == WL_CONNECTED) { eclWifiConnecting = false; return true; }
  if (eclWifiConnecting && millis() - eclWifiConnectStartedAt < 20000) return true;
  eclWifiConnecting = false;
  WiFi.begin(wifiSsid, wifiPassword);
  eclWifiConnecting = true;
  eclWifiConnectStartedAt = millis();
  return true; // Connection completes while the ECL app keeps servicing input.
}

static bool startHttpRequest(const char* method, const char* host, const char* path,
                             const char* body, bool secure) {
  if (eclHttpActive) eclActiveHttpClient->stop();
  eclHttpActive = false;
  lastHttpStatus = -1;
  lastHttpBytes = 0;
  eclHttpFirstLine = true;
  eclHttpStatusLength = 0;
  eclHttpStatusLine[0] = '\0';
  eclHttpBodySize = 0;
  eclHttpBody[0] = '\0';
  eclHttpHeaderTailUsed = 0;
  eclHttpInBody = false;
  if (WiFi.status() != WL_CONNECTED || !host || !path || strchr(host, '\r') || strchr(host, '\n') ||
      strchr(path, '\r') || strchr(path, '\n') || !method ||
      (strcmp(method, "GET") != 0 && strcmp(method, "POST") != 0) ||
      (body && (strlen(body) > 254 || strchr(body, '\r') || strchr(body, '\n')))) return false;
  eclHttpSecure = secure;
  eclActiveHttpClient = secure ? static_cast<WiFiClient*>(&eclHttpsClient) : &eclHttpClient;
  if (secure) {
    eclHttpsClient.setTimeout(7000);
    eclHttpsClient.setConnectionTimeout(7000);
  } else eclHttpClient.setTimeout(7000);
  if (!eclActiveHttpClient->connect(host, secure ? 443 : 80)) return false;
  eclActiveHttpClient->print(method); eclActiveHttpClient->print(" "); eclActiveHttpClient->print(path); eclActiveHttpClient->println(" HTTP/1.0");
  eclActiveHttpClient->print("Host: "); eclActiveHttpClient->println(host);
  if (body) {
    eclActiveHttpClient->println("Content-Type: application/json");
    eclActiveHttpClient->print("Content-Length: "); eclActiveHttpClient->println(strlen(body));
  }
  eclActiveHttpClient->println("Connection: close"); eclActiveHttpClient->println();
  if (body && *body) eclActiveHttpClient->print(body);
  eclHttpStartedAt = millis();
  eclHttpActive = true;
  return true;
}

static bool httpGetStats(const char* host, const char* path, bool secure = false) {
  return startHttpRequest("GET", host, path, nullptr, secure);
}

static const char* jsonValueForKey(const char* key) {
  if (!key || !key[0]) return nullptr;
  char token[256];
  const int written = snprintf(token, sizeof(token), "\"%s\"", key);
  if (written <= 0 || static_cast<size_t>(written) >= sizeof(token)) return nullptr;
  const size_t tokenLength = static_cast<size_t>(written);
  const char* cursor = eclHttpBody;
  while ((cursor = strstr(cursor, token)) != nullptr) {
    const char* value = cursor + tokenLength;
    while (*value == ' ' || *value == '\t' || *value == '\r' || *value == '\n') ++value;
    if (*value++ == ':') {
      while (*value == ' ' || *value == '\t' || *value == '\r' || *value == '\n') ++value;
      return value;
    }
    ++cursor;
  }
  return nullptr;
}

static float jsonNumber(const char* key) {
  const char* value = jsonValueForKey(key);
  if (!value) return NAN;
  char* end = nullptr;
  const float result = strtof(value, &end);
  return end == value || !isfinite(result) ? NAN : result;
}

static int jsonBool(const char* key) {
  const char* value = jsonValueForKey(key);
  if (!value) return -1;
  if (strncmp(value, "true", 4) == 0) return 1;
  if (strncmp(value, "false", 5) == 0) return 0;
  return -1;
}

static const char* jsonStringValue(const char* key) {
  const char* value = jsonValueForKey(key);
  return value && *value == '"' ? value + 1 : nullptr;
}

static int jsonStringLength(const char* key) {
  const char* value = jsonStringValue(key);
  if (!value) return -1;
  int length = 0;
  while (*value && *value != '"') {
    if (*value++ == '\\' && *value) {
      if (*value == 'u') { value += min(5, static_cast<int>(strlen(value))); }
      else ++value;
    }
    ++length;
  }
  return *value == '"' ? length : -1;
}

static int jsonStringByte(const char* key, int index) {
  if (index < 0) return -1;
  const char* value = jsonStringValue(key);
  if (!value) return -1;
  int current = 0;
  while (*value && *value != '"') {
    int decoded = static_cast<uint8_t>(*value++);
    if (decoded == '\\') {
      const char escaped = *value++;
      if (!escaped) return -1;
      switch (escaped) {
        case 'n': decoded = '\n'; break; case 'r': decoded = '\r'; break;
        case 't': decoded = '\t'; break; case 'b': decoded = '\b'; break;
        case 'f': decoded = '\f'; break; case '"': decoded = '"'; break;
        case '\\': decoded = '\\'; break; case '/': decoded = '/'; break;
        case 'u': return -1; // Unicode escapes need more than one UTF-8 byte.
        default: decoded = static_cast<uint8_t>(escaped); break;
      }
    }
    if (current++ == index) return decoded;
  }
  return -1;
}

static void serviceHttpRequest() {
  if (!eclHttpActive) return;
  while (eclActiveHttpClient->available() && lastHttpBytes < 8192) {
    const int value = eclActiveHttpClient->read();
    if (value < 0) break;
    ++lastHttpBytes;
    if (eclHttpFirstLine) {
      if (value == '\n') {
        int status = -1;
        if (sscanf(eclHttpStatusLine, "HTTP/%*s %d", &status) == 1) lastHttpStatus = status;
        eclHttpFirstLine = false;
      } else if (value != '\r' && eclHttpStatusLength + 1 < sizeof(eclHttpStatusLine)) {
        eclHttpStatusLine[eclHttpStatusLength++] = static_cast<char>(value);
        eclHttpStatusLine[eclHttpStatusLength] = '\0';
      }
    }
    if (!eclHttpInBody) {
      if (eclHttpHeaderTailUsed < 4) eclHttpHeaderTail[eclHttpHeaderTailUsed++] = static_cast<char>(value);
      else {
        eclHttpHeaderTail[0] = eclHttpHeaderTail[1]; eclHttpHeaderTail[1] = eclHttpHeaderTail[2];
        eclHttpHeaderTail[2] = eclHttpHeaderTail[3]; eclHttpHeaderTail[3] = static_cast<char>(value);
      }
      if (eclHttpHeaderTailUsed == 4 && eclHttpHeaderTail[0] == '\r' && eclHttpHeaderTail[1] == '\n' &&
          eclHttpHeaderTail[2] == '\r' && eclHttpHeaderTail[3] == '\n') eclHttpInBody = true;
    } else if (eclHttpBodySize + 1 < sizeof(eclHttpBody)) {
      eclHttpBody[eclHttpBodySize++] = static_cast<char>(value);
      eclHttpBody[eclHttpBodySize] = '\0';
    }
  }
  if ((!eclActiveHttpClient->connected() && !eclActiveHttpClient->available()) || lastHttpBytes >= 8192 || millis() - eclHttpStartedAt >= 8000) {
    eclActiveHttpClient->stop();
    eclHttpActive = false;
  }
}

static int readWeatherNumber(const char* key, int missing) {
  const char* current = strstr(eclHttpBody, "\"current\"");
  if (!current) return missing;
  const char* object = strchr(current, '{');
  if (!object) return missing;
  char token[40];
  snprintf(token, sizeof(token), "\"%s\"", key);
  const char* value = strstr(object, token);
  const char* end = strchr(object, '}');
  if (!value || (end && value >= end)) return missing;
  value += strlen(token);
  while (*value == ' ' || *value == '\t' || *value == '\r' || *value == '\n') ++value;
  if (*value++ != ':') return missing;
  while (*value == ' ' || *value == '\t' || *value == '\r' || *value == '\n') ++value;
  char* parsedEnd = nullptr;
  const float number = strtof(value, &parsedEnd);
  if (parsedEnd == value || !isfinite(number)) return missing;
  return static_cast<int>(lroundf(number));
}
static int readWeatherTemperature() {
  const char* current = strstr(eclHttpBody, "\"current\"");
  if (!current) return -99999;
  const char* object = strchr(current, '{');
  if (!object) return -99999;
  const char* value = strstr(object, "\"temperature_2m\"");
  const char* end = strchr(object, '}');
  if (!value || (end && value >= end)) return -99999;
  value += strlen("\"temperature_2m\"");
  while (*value == ' ' || *value == '\t' || *value == '\r' || *value == '\n') ++value;
  if (*value++ != ':') return -99999;
  while (*value == ' ' || *value == '\t' || *value == '\r' || *value == '\n') ++value;
  char* parsedEnd = nullptr;
  const float number = strtof(value, &parsedEnd);
  if (parsedEnd == value || !isfinite(number)) return -99999;
  return static_cast<int>(lroundf(number * 100.0f));
}

static void* openPngFile(const char* path, int32_t* fileSize) {
  const bool explicitFlash = strncmp(path, "/flash/", 7) == 0;
  const bool fromFlash = explicitFlash || qspiPrimaryApps;
  const char* volumePath = explicitFlash ? path + 7 : path + 1;
  const bool opened = fromFlash ? (qspiReady && pngFile.open(&qspiVolume, volumePath, O_RDONLY))
                                : (sdReady && pngFile.open(sd.vol(), path, O_RDONLY));
  if (!opened) return nullptr;
  *fileSize = static_cast<int32_t>(pngFile.fileSize());
  return &pngFile;
}
static void closePngFile(void* handle) { static_cast<File32*>(handle)->close(); }
static int32_t readPngFile(PNGFILE* file, uint8_t* data, int32_t length) {
  const int32_t count = static_cast<int32_t>(static_cast<File32*>(file->fHandle)->read(data, length));
  file->iPos += count;
  return count;
}
static int32_t seekPngFile(PNGFILE* file, int32_t position) {
  if (!static_cast<File32*>(file->fHandle)->seekSet(static_cast<uint32_t>(position))) return -1;
  file->iPos = position;
  return position;
}
struct PngDrawContext { int x; int y; };
static int drawPngLine(PNGDRAW* draw) {
  PngDrawContext* context = static_cast<PngDrawContext*>(draw->pUser);
  if (!context || draw->iWidth > static_cast<int>(sizeof(pngRow) / sizeof(pngRow[0]))) return 0;
  pngDecoder.getLineAsRGB565(draw, pngRow, PNG_RGB565_LITTLE_ENDIAN, ILI9341_BLACK);
  display.drawRGBBitmap(context->x, context->y + draw->y, pngRow, draw->iWidth, 1);
  return 1;
}
static bool displayPng(const char* path, int x, int y) {
  PngDrawContext context{x, y};
  if (pngDecoder.open(path, openPngFile, closePngFile, readPngFile, seekPngFile, drawPngLine) != PNG_SUCCESS) return false;
  const bool validWidth = pngDecoder.getWidth() <= static_cast<int>(sizeof(pngRow) / sizeof(pngRow[0]));
  const bool decoded = validWidth && pngDecoder.decode(&context, 0) == PNG_SUCCESS;
  pngDecoder.close();
  return decoded;
}
static bool displayBmp(const char* path, int x, int y) {
  const bool explicitFlash = strncmp(path, "/flash/", 7) == 0;
  if (explicitFlash || qspiPrimaryApps)
    return qspiImageReader.drawBMP(explicitFlash ? path + 7 : path, display, x, y) == IMAGE_SUCCESS;
  return imageReader.drawBMP(path, display, x, y) == IMAGE_SUCCESS;
}

static void endEclSpi() {
  if (eclSpiSelectedPin >= 0) {
    digitalWrite(eclSpiSelectedPin, HIGH);
    eclSpiSelectedPin = -1;
  }
  if (eclSpiTransactionActive) {
    SPI.endTransaction();
    eclSpiTransactionActive = false;
  }
}

static bool eclBleEnsureStack() {
  if (eclBleStackReady) return true;
  if (!BLE.begin()) {
    Serial.println("ECL BLE: initialization failed; verify NINA BLE firmware and board transport");
    return false;
  }
  BLE.setLocalName("ECL-PyPortal");
  BLE.setDeviceName("ECL-PyPortal");
  eclBleStackReady = true;
  Serial.println("ECL BLE: NINA BLE initialized");
  return true;
}

static bool eclBleStartUartPeripheral() {
  if (!eclBleEnsureStack()) return false;
  if (eclBleScanning) { BLE.stopScan(); eclBleScanning = false; }
  if (!eclBleServiceReady) {
    eclBleUartService.addCharacteristic(eclBleUartTx);
    eclBleUartService.addCharacteristic(eclBleUartRx);
    BLE.setAdvertisedService(eclBleUartService);
    BLE.addService(eclBleUartService);
    eclBleServiceReady = true;
  }
  BLE.setLocalName("ECL-PyPortal");
  return BLE.advertise() == 1;
}

static void eclBlePoll() {
  if (!eclBleStackReady) return;
  BLE.poll();
  if (eclBleUartRx.written()) {
    uint8_t incoming[20];
    const int length = eclBleUartRx.readValue(incoming, sizeof(incoming));
    for (int i = 0; i < length; ++i) {
      const uint8_t next = static_cast<uint8_t>(eclBleRxHead + 1);
      if (next == eclBleRxTail) break;
      eclBleRxRing[eclBleRxHead] = incoming[i];
      eclBleRxHead = next;
    }
  }
  if (eclBleScanning) {
    for (int found = 0; found < 4; ++found) {
      BLEDevice device = BLE.available();
      if (!device) break;
      const String address = device.address();
      int slot = -1;
      for (int i = 0; i < eclBleScanCount; ++i) {
        if (address.equals(eclBleScanEntries[i].address)) { slot = i; break; }
      }
      if (slot < 0 && eclBleScanCount < 8) slot = eclBleScanCount++;
      if (slot < 0) continue;
      const String name = device.hasLocalName() ? device.localName() : String("(unnamed)");
      strlcpy(eclBleScanEntries[slot].address, address.c_str(), sizeof(eclBleScanEntries[slot].address));
      strlcpy(eclBleScanEntries[slot].name, name.c_str(), sizeof(eclBleScanEntries[slot].name));
      eclBleScanEntries[slot].rssi = device.rssi();
      eclBleScanEntries[slot].used = true;
    }
  }
}

static int eclBleReadByte() {
  if (eclBleRxTail == eclBleRxHead) return -1;
  const int value = eclBleRxRing[eclBleRxTail];
  eclBleRxTail = static_cast<uint8_t>(eclBleRxTail + 1);
  return value;
}

static bool eclBleWriteByte(int value) {
  if (!eclBleStackReady || !BLE.connected() || !eclBleUartTx.subscribed() || value < 0 || value > 255) return false;
  return eclBleUartTx.writeValue(static_cast<uint8_t>(value)) == 1;
}

static bool eclBleStartScan() {
  if (!eclBleEnsureStack()) return false;
  BLE.stopAdvertise();
  eclBleScanCount = 0;
  memset(eclBleScanEntries, 0, sizeof(eclBleScanEntries));
  eclBleScanning = BLE.scan() == 1;
  return eclBleScanning;
}

static void eclBleStopScan() {
  if (eclBleScanning) BLE.stopScan();
  eclBleScanning = false;
}

static void eclBleDrawScanEntry(int index, int x, int y) {
  if (index < 0 || index >= eclBleScanCount || !eclBleScanEntries[index].used) return;
  display.fillRect(x, y, max(0, display.width() - x), 18, ILI9341_BLACK);
  display.setCursor(x, y);
  display.setTextColor(ILI9341_WHITE);
  display.print(eclBleScanEntries[index].name);
  display.print(" ");
  display.print(eclBleScanEntries[index].rssi);
  display.print("dBm");
}

void setup() {
  Serial.begin(115200);
  // If the marker exists, hand the QSPI FAT volume exclusively to the USB
  // host. The runtime never mounts it locally while the PC can write it.
  if (qspiFlash.begin()) {
    qspiReady = qspiVolume.begin(&qspiFlash);
    const bool usbModeRequested = qspiReady && qspiVolume.exists(QSPI_USB_MODE_FILE);
    Serial.println(usbModeRequested ? "ECL USB MSC: mode marker found" : "ECL USB MSC: mode marker absent");
    if (usbModeRequested) {
      qspiVolume.end();
      qspiUsbMsc.setID("ECL", "PyPortal Flash", "1.0");
      qspiUsbMsc.setReadWriteCallback(qspiMscRead, qspiMscWrite, qspiMscFlush);
      qspiUsbMsc.setCapacity(qspiFlash.size() / 512, 512);
      qspiUsbMsc.setUnitReady(true);
      qspiUsbMsc.begin();
      TinyUSBDevice.detach();
      delay(20);
      TinyUSBDevice.attach();
      qspiReady = false;
      qspiUsbMassStorageMode = true;
      Serial.println("ECL USB MSC: QSPI exposed as a drive; eject, delete USBMODE.TXT, then reset to return");
      return;
    }
  }
  qspiPrimaryApps = qspiReady && qspiVolume.exists("/start.ecb");
  while (!Serial && millis() < 3000) {}
  Serial.println("ECL PyPortal runtime v0.1");
  pinMode(TFT_BACKLIGHT, OUTPUT);
  analogWrite(TFT_BACKLIGHT, 255);
  Serial.println("ECL boot: backlight ready");
  randomSeed(micros());
  analogReadResolution(10);
  Wire.begin();
  Serial.println("ECL boot: I2C ready");
  SPI.begin();
  Serial.println("ECL boot: SPI ready");
  analogWriteResolution(8);
  // Probe the optional I2C sensor only when an app asks for a reading. A
  // missing device or held I2C bus must not prevent the display/launcher boot.
  temperatureReady = false;
  pinMode(SPEAKER_ENABLE_PIN, OUTPUT);
  digitalWrite(SPEAKER_ENABLE_PIN, LOW);
  Serial.println("ECL boot: speaker ready");
  display.begin();
  Serial.println("ECL boot: display ready");
  display.fillScreen(ILI9341_BLACK);
  display.setTextColor(ILI9341_WHITE);
  display.setTextSize(1);
  display.setTextWrap(false);
  display.setCursor(8, 8);
  display.println("ECL PyPortal runtime");
  Serial.println("ECL boot: display initialized");
  if (qspiPrimaryApps) {
    // When the internal QSPI contains the primary launcher, avoid probing the
    // removable card during boot. Apart from being unnecessary, a failing or
    // damaged SD card can stall the shared SPI bus and prevent the launcher
    // from starting even though the internal app store is healthy.
    Serial.println("ECL boot: QSPI app store selected; skipping SD init");
    sdReady = false;
  } else {
    Serial.println("ECL boot: initializing SD card");
    display.setCursor(8, 40);
    display.println("Checking SD card...");
    sdReady = sd.begin(SdSpiConfig(SD_CS_PIN, SHARED_SPI, SD_SCK_MHZ(25)));
    Serial.print("ECL boot: SD init "); Serial.println(sdReady ? "ok" : "failed");
  }
  if (!sdReady && !qspiPrimaryApps) {
    Serial.println("ECL: SD init failed and no /flash/start.ecb is available");
    display.setCursor(8, 40);
    display.println("No app storage");
    return;
  }
  if (!sdReady) Serial.println("ECL: SD unavailable; using QSPI app store");
  if (qspiPrimaryApps) Serial.println("ECL: using /flash as primary app store");
  // QSPI was mounted before USB enumeration so startup can choose runtime or
  // exclusive USB mass-storage mode without formatting the existing volume.
  Serial.println(qspiReady ? "QSPI data volume mounted at /flash" : "QSPI unavailable or no mountable FAT volume at /flash");
  Serial.println("ECL boot: loading launcher state");
  loadLauncherState();
  Serial.println("ECL boot: launcher state loaded");
  Serial.println("ECL boot: building SD/QSPI app index");
  buildAppIndex();
  Serial.println("ECL boot: app index built");
  Serial.println("ECL boot: loading touch calibration");
  loadTouchCalibration(true);
  Serial.println("ECL boot: preparing runtime");
  ecl::Host host;
  host.gpioMode = [](int pin, int mode) { pinMode(pin, mode ? OUTPUT : INPUT); };
  host.gpioWrite = [](int pin, int value) { digitalWrite(pin, value ? HIGH : LOW); };
  host.gpioRead = [](int pin) { return digitalRead(pin) == HIGH ? 1 : 0; };
  host.waitMs = [](uint32_t ms) {
    const uint32_t started = millis();
    while (millis() - started < ms && !appSwitchRequested) { serviceRuntime(); serviceHttpRequest(); delay(5); }
  };
  host.service = []() { serviceRuntime(); serviceHttpRequest(); eclBlePoll(); };
  host.exitRequested = []() { return appSwitchRequested; };
  host.print = [](int32_t value) { Serial.println(value); };
  host.printFloat = [](float value) { Serial.println(value, 4); };
  host.screenClear = [](int32_t color) {
    display.fillScreen(static_cast<uint16_t>(color));
    for (auto& button : eclUiButtons) button.valid = false;
    for (auto& slider : eclUiSliders) { slider.valid = false; slider.dirty = false; }
    eclActiveSlider = -1;
    eclHomeButtonDrawn = false; drawAppHomeButton();
  };
  host.screenText = [](int x, int y, const char* text) {
    display.setCursor(x, y);
    display.print(text);
    refreshTouchOverlay();
  };
  host.screenNumber = [](int x, int y, int32_t value) {
    display.setCursor(x, y);
    display.print(value);
    refreshTouchOverlay();
  };
  host.screenFloat = [](int x, int y, float value, int decimals) {
    display.setCursor(x, y);
    display.print(value, constrain(decimals, 0, 6));
    refreshTouchOverlay();
  };
  host.screenRect = [](int x, int y, int w, int h, int32_t color) {
    invalidateUiSliders(x, y, w, h);
    drawClippedRect(x, y, w, h, static_cast<uint16_t>(color));
    refreshTouchOverlay();
  };
  host.screenCircle = [](int x, int y, int radius, int32_t color) {
    invalidateUiSliders(x - radius, y - radius, radius * 2 + 1, radius * 2 + 1);
    drawClippedCircle(x, y, radius, static_cast<uint16_t>(color));
    refreshTouchOverlay();
  };
  host.screenLine = [](int x1, int y1, int x2, int y2, int32_t color) {
    invalidateUiSliders(min(x1, x2), min(y1, y2), abs(x2 - x1) + 1, abs(y2 - y1) + 1);
    drawClippedLine(x1, y1, x2, y2, static_cast<uint16_t>(color));
    refreshTouchOverlay();
  };
  host.screenTextColor = [](int32_t color) { display.setTextColor(static_cast<uint16_t>(color)); };
  host.screenTextSize = [](int32_t size) { display.setTextSize(constrain(size, 1, 4)); };
  host.screenBrightness = [](int32_t level) { analogWrite(TFT_BACKLIGHT, constrain(level, 0, 1000) * 255 / 1000); };
  host.screenRotation = [](int rotation) {
    eclDisplayRotation = constrain(rotation, 0, 3);
    display.setRotation(eclDisplayRotation);
    for (auto& button : eclUiButtons) button.valid = false;
    for (auto& slider : eclUiSliders) slider.valid = false;
    eclHomeButtonDrawn = false;
    drawAppHomeButton();
  };
  host.screenChar = [](int x, int y, int value) { display.setCursor(x, y); display.write(static_cast<uint8_t>(value)); };
  host.uiButton = [](int x, int y, int w, int h, const char* label) { return drawOrReadUiButton(x,y,w,h,label); };
  host.uiSlider = [](int x, int y, int w, int value) { return drawOrReadUiSlider(x,y,w,value); };
  host.screenWidth = []() { return display.width(); };
  host.screenHeight = []() { return display.height(); };
  host.keyboardShow = []() { toggleKeyboard(); };
  host.keyboardRead = []() { return readKeyboardKey(); };
  host.usbSerialAvailable = []() { return Serial.available(); };
  host.usbSerialRead = []() { return Serial.available() ? Serial.read() : -1; };
  host.usbSerialWrite = [](int value) {
    if (value < 0 || value > 255) return false;
    Serial.write(static_cast<uint8_t>(value));
    return true;
  };
  host.touchPressed = []() { refreshTouchOverlay(); return touchStablePressed; };
  host.touchJustPressed = []() { refreshTouchOverlay(); const bool event = touchJustPressedEvent; touchJustPressedEvent = false; return event; };
  host.touchDragging = []() { refreshTouchOverlay(); return touchStablePressed && touchIsDragging; };
  host.touchReleased = []() { refreshTouchOverlay(); const bool event = touchReleasedEvent; touchReleasedEvent = false; return event; };
  host.touchX = []() { return lastTouchX; };
  host.touchY = []() { return lastTouchY; };
  host.touchRawX = []() { return lastRawTouchX; };
  host.touchRawY = []() { return lastRawTouchY; };
  host.touchCalibrationReload = []() { return loadTouchCalibration(true); };
  host.randomRange = [](int32_t low, int32_t high) { return static_cast<int32_t>(random(low, high)); };
  host.analogRead = [](int pin) { return analogRead(pin); };
  host.analogWrite = [](int pin, int value) {
    if (value >= 0 && value <= 255) analogWrite(pin, value);
  };
  host.pulseIn = [](int pin, uint32_t level, uint32_t timeout) -> int {
    if (timeout == 0 || timeout > 1000000 || level > 1) return 0;
    return static_cast<int>(::pulseIn(pin, level ? HIGH : LOW, timeout));
  };
  host.i2cRead = [](int address, int reg) -> int {
    if (address < 1 || address > 0x77 || reg < 0 || reg > 255) return -1;
    Wire.beginTransmission(static_cast<uint8_t>(address));
    Wire.write(static_cast<uint8_t>(reg));
    if (Wire.endTransmission(false) != 0) return -1;
    if (Wire.requestFrom(static_cast<uint8_t>(address), static_cast<uint8_t>(1)) != 1) return -1;
    return Wire.read();
  };
  host.i2cWrite = [](int address, int reg, int value) {
    if (address < 1 || address > 0x77 || reg < 0 || reg > 255 || value < 0 || value > 255) return false;
    Wire.beginTransmission(static_cast<uint8_t>(address));
    Wire.write(static_cast<uint8_t>(reg));
    Wire.write(static_cast<uint8_t>(value));
    return Wire.endTransmission() == 0;
  };
  host.i2cProbe = [](int address) {
    if (address < 1 || address > 0x77) return false;
    Wire.beginTransmission(static_cast<uint8_t>(address));
    return Wire.endTransmission() == 0;
  };
  host.serialBegin = [](int baud) {
    if (baud < 1200 || baud > 1000000) return false;
    Serial1.begin(static_cast<unsigned long>(baud));
    return true;
  };
  host.serialAvailable = []() { return Serial1.available(); };
  host.serialRead = []() { return Serial1.available() ? Serial1.read() : -1; };
  host.serialWrite = [](int value) {
    if (value < 0 || value > 255) return false;
    Serial1.write(static_cast<uint8_t>(value));
    return true;
  };
  host.spiBegin = [](int frequency, int mode) {
    if (frequency < 50000 || frequency > 12000000 || mode < 0 || mode > 3) return false;
    endEclSpi();
    SPI.beginTransaction(SPISettings(static_cast<uint32_t>(frequency), MSBFIRST, static_cast<uint8_t>(mode)));
    eclSpiTransactionActive = true;
    return true;
  };
  host.spiSelect = [](int pin, bool active) {
    if (pin < 0 || pin > 50 || pin == 4 || pin == 9 || pin == 10 || pin == 11 ||
        pin == 24 || pin == 25 || pin == 26 || pin == 32 || pin == 34 || pin == 50 ||
        !eclSpiTransactionActive) return false;
    if (active) {
      if (eclSpiSelectedPin >= 0) digitalWrite(eclSpiSelectedPin, HIGH);
      pinMode(pin, OUTPUT);
      digitalWrite(pin, HIGH);
      eclSpiSelectedPin = pin;
      digitalWrite(pin, LOW);
    } else if (eclSpiSelectedPin == pin) {
      digitalWrite(pin, HIGH);
      eclSpiSelectedPin = -1;
    }
    return true;
  };
  host.spiTransfer = [](int value) -> int {
    if (!eclSpiTransactionActive || value < 0 || value > 255) return -1;
    return SPI.transfer(static_cast<uint8_t>(value));
  };
  host.spiEnd = []() { endEclSpi(); };
  host.neoPixelBegin = [](int pin, int count) {
    if ((pin != 2 && pin != 3 && pin != 4) || count < 1 || count > 64) return false;
    pixels.updateLength(static_cast<uint16_t>(count));
    pixels.setPin(pin);
    pixels.begin();
    pixels.clear();
    pixels.show();
    pixelsReady = true;
    return true;
  };
  host.neoPixelSet = [](int index, int red, int green, int blue) {
    if (!pixelsReady || index < 0 || index >= pixels.numPixels() || red < 0 || red > 255 ||
        green < 0 || green > 255 || blue < 0 || blue > 255) return false;
    pixels.setPixelColor(index, pixels.Color(red, green, blue));
    return true;
  };
  host.neoPixelShow = []() { if (pixelsReady) pixels.show(); };
  host.speakerTone = [](int frequency, int duration) {
    if (frequency <= 0 || frequency > 12000) return;
    digitalWrite(SPEAKER_ENABLE_PIN, HIGH);
    tone(SPEAKER_PIN, static_cast<unsigned int>(frequency), static_cast<unsigned long>(duration));
  };
  host.speakerStop = []() { noTone(SPEAKER_PIN); digitalWrite(SPEAKER_ENABLE_PIN, LOW); };
  host.temperatureCentiC = []() -> int32_t {
    if (!temperatureProbeDone) {
      temperatureProbeDone = true;
      temperatureReady = temperatureSensor.begin();
    }
    if (!temperatureReady) return -99999;
    return static_cast<int32_t>(lroundf(temperatureSensor.readTempC() * 100.0f));
  };
  host.wifiConnect = []() { return connectWifiFromFile(); };
  host.wifiConnected = []() { return WiFi.status() == WL_CONNECTED; };
  host.wifiHttpGet = [](const char* host, const char* path) { return httpGetStats(host, path); };
  host.wifiHttpsGet = [](const char* host, const char* path) { return httpGetStats(host, path, true); };
  host.wifiHttpPost = [](const char* host, const char* path, const char* body) {
    return startHttpRequest("POST", host, path, body, false);
  };
  host.wifiHttpsPost = [](const char* host, const char* path, const char* body) {
    return startHttpRequest("POST", host, path, body, true);
  };
  host.wifiImageGet = [](const char* host, const char* path) { return fetchWebJpeg(host, path); };
  host.wifiHttpBodySize = []() { return static_cast<int>(eclHttpBodySize); };
  host.wifiHttpBodyByte = [](int index) {
    return index >= 0 && static_cast<size_t>(index) < eclHttpBodySize
        ? static_cast<uint8_t>(eclHttpBody[index]) : -1;
  };
  host.jsonNumber = [](const char* key) { return jsonNumber(key); };
  host.jsonBool = [](const char* key) { return jsonBool(key); };
  host.jsonStringLength = [](const char* key) { return jsonStringLength(key); };
  host.jsonStringByte = [](const char* key, int index) { return jsonStringByte(key, index); };
  host.wifiHttpStatus = []() { return lastHttpStatus; };
  host.wifiHttpBytes = []() { return lastHttpBytes; };
  host.wifiScan = []() {
    if (WiFi.status() == WL_CONNECTED) WiFi.disconnect();
    eclWifiScanCount = WiFi.scanNetworks();
    if (eclWifiScanCount < 0) eclWifiScanCount = 0;
    return eclWifiScanCount;
  };
  host.wifiNetworkCount = []() { return eclWifiScanCount; };
  host.wifiNetworkDraw = [](int index, int x, int y) {
    if (index < 0 || index >= eclWifiScanCount) return;
    display.setCursor(x, y);
    display.print(WiFi.SSID(index));
    display.print("  ");
    display.print(WiFi.RSSI(index));
    display.print(" dBm");
  };
  host.wifiWeatherGet = []() {
    return httpGetStats("api.open-meteo.com",
      "/v1/forecast?latitude=22.5726&longitude=88.3639&current=temperature_2m,relative_humidity_2m,weather_code&timezone=Asia%2FKolkata", false);
  };
  host.wifiWeatherTemperature = []() { return readWeatherTemperature(); };
  host.wifiWeatherHumidity = []() { return readWeatherNumber("relative_humidity_2m", -1); };
  host.wifiWeatherCode = []() { return readWeatherNumber("weather_code", -1); };
  host.wifiHttpDone = []() { return !eclHttpActive; };
  host.ntpSync = []() { return syncNtpClock(); };
  host.ntpEpoch = []() { return kolkataEpoch(); };
  host.wifiImageError = []() { return eclLastImageError; };
  host.bleBegin = []() { return eclBleStartUartPeripheral(); };
  host.blePoll = []() { eclBlePoll(); };
  host.bleConnected = []() { return eclBleStackReady && BLE.connected(); };
  host.bleAvailable = []() { eclBlePoll(); return static_cast<int>(static_cast<uint8_t>(eclBleRxHead - eclBleRxTail)); };
  host.bleRead = []() { eclBlePoll(); return eclBleReadByte(); };
  host.bleWrite = [](int value) { return eclBleWriteByte(value); };
  host.bleScanStart = []() { return eclBleStartScan(); };
  host.bleScanStop = []() { eclBleStopScan(); };
  host.bleScanCount = []() { eclBlePoll(); return eclBleScanCount; };
  host.bleScanDraw = [](int index, int x, int y) { eclBlePoll(); eclBleDrawScanEntry(index, x, y); };
  host.imageBmp = [](const char* path, int x, int y) {
    const bool ok = displayBmp(path, x, y); refreshTouchOverlay(); return ok;
  };
  host.imagePng = [](const char* path, int x, int y) {
    const bool ok = displayPng(path, x, y); refreshTouchOverlay(); return ok;
  };
  host.fileWrite = [](const char* path, const char* text, int32_t number, bool isNumber, bool append) {
    return writeSdText(path, text, number, isNumber, append);
  };
  host.fileSize = [](const char* path) { return dataFileSize(path); };
  host.fileReadByte = [](const char* path, int32_t index) { return dataFileReadByte(path, index); };
  host.appCount = []() { return countApps(); };
  host.appDraw = [](int index, int x, int y) {
    char name[APP_NAME_CAPACITY];
    if (getAppName(index, name, sizeof(name))) {
      display.setCursor(x, y);
      display.print(name);
    }
  };
  host.appSwitch = [](int index) {
    if (index < 0) {
      if (eclDisplayRotation != 0) { eclDisplayRotation = 0; display.setRotation(0); }
      strncpy(nextAppPath, qspiPrimaryApps ? FLASH_START_PATH : START_PATH, sizeof(nextAppPath) - 1);
    } else if (!getAppPath(index, nextAppPath, sizeof(nextAppPath))) {
      return false;
    }
    appSwitchRequested = true;
    return true;
  };
  host.appFolderCount = [](int parent) { return appFolderChildCount(parent); };
  host.appFolderId = [](int parent, int index) { return appFolderChildId(parent, index); };
  host.appFolderValid = [](int folder) { return appFolders && folder >= 0 && folder < appFolderCount; };
  host.appFolderParent = [](int folder) {
    return appFolders && folder > 0 && folder < appFolderCount ? appFolders[folder].parent : 0;
  };
  host.appFolderDraw = [](int parent, int index, int x, int y) {
    const int folder = appFolderChildId(parent, index);
    if (folder < 1 || folder >= appFolderCount) return;
    display.setCursor(x, y);
    display.print("[DIR] "); display.print(appFolders[folder].name);
  };
  host.appFolderTitle = [](int folder, int x, int y) {
    if (!appFolders || folder < 0 || folder >= appFolderCount) return;
    display.setCursor(x, y);
    if (folder == 0) display.print("/apps");
    else {
      if (appFolders[folder].isFlash) display.print("/flash");
      display.print(appFolders[folder].path);
    }
  };
  host.appsCountInFolder = [](int folder) { return appCountInFolder(folder); };
  host.appsDrawInFolder = [](int folder, int index, int x, int y) {
    const int appId = appIndexInFolder(folder, index);
    if (appId < 0) return;
    display.setCursor(x, y);
    display.print(appIndex[appId].name);
  };
  host.appRunInFolder = [](int folder, int index) {
    if (!appPathInFolder(folder, index, nextAppPath, sizeof(nextAppPath))) {
      Serial.print("ECL app switch: no path for folder="); Serial.print(folder);
      Serial.print(" item="); Serial.println(index);
      return false;
    }
    if (!isValidAppPath(nextAppPath, sizeof(nextAppPath))) {
      Serial.print("ECL app switch rejected: folder="); Serial.print(folder);
      Serial.print(" item="); Serial.print(index); Serial.print(" path=");
      Serial.println(nextAppPath);
      Serial.print("ECL app path bytes:");
      for (size_t i = 0; i < 24 && nextAppPath[i]; ++i) {
        Serial.print(" "); Serial.print(static_cast<uint8_t>(nextAppPath[i]), HEX);
      }
      Serial.println();
      return false;
    }
    Serial.print("ECL app switch: "); Serial.println(nextAppPath);
    appSwitchRequested = true;
    return true;
  };
  host.launcherStateGet = [](int slot) { return slot >= 0 && slot < 2 ? launcherState[slot] : 0; };
  host.launcherStateSet = [](int slot, int value) { saveLauncherState(slot, value); };
  host.timeMs = []() { return millis(); };
  static ecl::VM vm(host);
  std::string error;
  char currentAppPath[APP_PATH_CAPACITY];
  strncpy(currentAppPath, qspiPrimaryApps ? FLASH_START_PATH : START_PATH, sizeof(currentAppPath) - 1);
  currentAppPath[sizeof(currentAppPath) - 1] = '\0';
  bool firstLoad = true;
  while (true) {
    Serial.print("ECL boot: loading "); Serial.println(currentAppPath);
    bool loaded = loadApp(currentAppPath);
    // Keep compatibility with the original single-file app when start.ecb is absent.
    if (!loaded && firstLoad && strcmp(currentAppPath, START_PATH) == 0) {
      loaded = loadApp(LEGACY_APP_PATH);
      if (loaded) strncpy(currentAppPath, LEGACY_APP_PATH, sizeof(currentAppPath) - 1);
    }
    // Accept the common case where the bundle's start app was copied into
    // /apps by a file manager rather than into the card root.
    if (!loaded && firstLoad && strcmp(currentAppPath, START_PATH) == 0) {
      loaded = loadApp("/apps/start.ecb");
      if (loaded) strncpy(currentAppPath, "/apps/start.ecb", sizeof(currentAppPath) - 1);
    }
    if (!loaded) {
      Serial.print("ECL: could not load app "); Serial.print(currentAppPath);
      Serial.print(" ( "); Serial.print(lastAppLoadError); Serial.println(" )");
      printSdRootContents();
      display.setCursor(8, 40);
      display.println("App load failed");
      display.setCursor(8, 58);
      display.println("Check Serial log");
      break;
    }
    if (!vm.load(bytecode, bytecodeSize,
                 codeStorage, sizeof(codeStorage),
                 verifierWorkspace, sizeof(verifierWorkspace), error)) {
      Serial.print("ECL load error: "); Serial.println(error.c_str());
      display.setCursor(8, 40);
      display.println("App load error");
      display.setCursor(8, 58);
      display.println(error.c_str());
      break;
    }
    Serial.print("ECL app started: "); Serial.println(currentAppPath);
    firstLoad = false;
    appSwitchRequested = false;
    eclCurrentIsLauncher = strcmp(currentAppPath, START_PATH) == 0 ||
        strcmp(currentAppPath, FLASH_START_PATH) == 0 || strcmp(currentAppPath, "/apps/start.ecb") == 0;
    eclKeyboardVisible = false;
    eclUiButtonWasDown = false;
    eclHomeButtonDrawn = false;
    if (eclCurrentIsLauncher && eclDisplayRotation != 0) {
      eclDisplayRotation = 0;
      display.setRotation(0);
    }
    touchCalibrationMode = strstr(currentAppPath, "touch-calibrate") != nullptr;
    touchJustPressedEvent = false;
    touchReleasedEvent = false;
    touchIsDragging = false;
    eclActiveSlider = -1;
    display.setTextSize(1);
    display.setTextSize(1);
    display.setTextColor(ILI9341_WHITE);
    display.setTextWrap(false);
    if (!vm.run(error, 0)) {
      Serial.print("ECL runtime error: "); Serial.println(error.c_str());
      endEclSpi();
      break;
    }
    endEclSpi();
    if (!appSwitchRequested) break;
    if (isValidAppPath(nextAppPath, sizeof(nextAppPath))) {
      strncpy(currentAppPath, nextAppPath, sizeof(currentAppPath) - 1);
      currentAppPath[sizeof(currentAppPath) - 1] = '\0';
    } else {
      Serial.println("ECL app switch path was corrupted; returning to launcher");
      strncpy(currentAppPath, qspiPrimaryApps ? FLASH_START_PATH : START_PATH, sizeof(currentAppPath) - 1);
      currentAppPath[sizeof(currentAppPath) - 1] = '\0';
    }
  }
  Serial.println("ECL app stopped");
}
void loop() {
  if (qspiUsbMassStorageMode) delay(10); // TinyUSB task runs through yield().
}
