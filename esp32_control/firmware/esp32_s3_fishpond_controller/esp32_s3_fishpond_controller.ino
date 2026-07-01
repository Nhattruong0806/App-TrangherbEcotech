#include <Arduino.h>
#include <WiFi.h>
#include <Firebase_ESP_Client.h>
#include <DHT.h>
#include <OneWire.h>
#include <DallasTemperature.h>
#include <ESP32Servo.h>
#include <time.h>

#include <addons/TokenHelper.h>
#include <addons/RTDBHelper.h>

// ==========================================
// 1. CÀI ĐẶT WI-FI & THỜI GIAN (NTP SERVER)
// ==========================================
const char* ssid = "TEN_WIFI_CUA_BAN";
const char* password = "MAT_KHAU_WIFI";

// ==========================================
// 2. CẤU HÌNH FIREBASE REALTIME DATABASE
// ==========================================
#define API_KEY "AIzaSyDcR_L_r8-GgbrU1dIXwv5nJeHA9ldaLuU"
#define DATABASE_URL "https://exe402-esp32-flutter-iot-default-rtdb.asia-southeast1.firebasedatabase.app"
#define DEVICE_ID "device_1"

const char* ntpServer = "pool.ntp.org";
const long  gmtOffset_sec = 7 * 3600; // Múi giờ Việt Nam (GMT+7)
const int   daylightOffset_sec = 0;

// Set up thời gian mặc định cho cá ăn
const int FEED_HOUR_1 = 8;  // Sáng: 08:00
const int FEED_MIN_1  = 0;
const int FEED_HOUR_2 = 16; // Chiều: 16:00
const int FEED_MIN_2  = 0;

bool hasFed1 = false; 
bool hasFed2 = false; 

// ==========================================
// 3. ĐỊNH NGHĨA CÁC CHÂN KẾT NỐI (PINOUT)
// ==========================================
// --- Nhóm Cảm biến ---
#define DHTPIN 4                 // Cảm biến không khí DHT22
#define DHTTYPE DHT22            
#define WATER_TEMP_PIN 14        // Cảm biến nhiệt độ nước DS18B20
#define SOIL_MOISTURE_PIN 32     // Cảm biến độ ẩm giá thể
#define WATER_LEVEL_PIN 27       // Cảm biến mực nước (Phao điện từ trong bể cá)

// --- Nhóm Cơ cấu chấp hành ---
#define SERVO_FEEDER_PIN 19      // Động cơ Servo cho cá ăn
#define RELAY_PUMP_RIVER 5       // Bơm 1: Từ Sông lên Bể cá (Cấp nước)
#define RELAY_PUMP_FILTER 18     // Bơm 2: Từ Bể cá lên Bể lọc (Tuần hoàn)
#define RELAY_PUMP_MIST 21       // Bơm 3: Bơm mạnh tưới Phun sương cho rau

// ==========================================
// 4. THÔNG SỐ VÀ NGƯỠNG MẶC ĐỊNH
// ==========================================
const int DRY_VALUE = 3500;      
const int WET_VALUE = 1200;      
const int MOISTURE_THRESHOLD = 50; // Dưới 50% -> Bật bơm phun sương

// Chu kỳ Bơm 2 (Bể cá -> Bể lọc): Chạy 30 phút, Nghỉ 30 phút
unsigned long prevFilterTime = 0;
unsigned long filterOnMs = 1800000;   // 30 phút (ms)
unsigned long filterOffMs = 1800000;  // 30 phút (ms)
bool isFilterPumpRunning = false;

// Khởi tạo các đối tượng điều khiển
DHT dht(DHTPIN, DHTTYPE);
OneWire oneWire(WATER_TEMP_PIN);
DallasTemperature waterSensors(&oneWire);
Servo feederServo;

// Đối tượng Firebase
FirebaseData fbdo;
FirebaseAuth auth;
FirebaseConfig config;

// Biến lưu trữ cấu hình đồng bộ từ Firebase
bool riverAutoMode = true;
bool riverDesired = false;

bool filterTimerEnabled = true;
bool filterDesired = false;

bool mistAutoMode = true;
bool mistDesired = false;
int mistThreshold = MOISTURE_THRESHOLD;

int feedDurationMs = 1000; // Thời gian quay xả thức ăn (ms)
int64_t lastFeedNowId = 0;

bool morningEnabled = true;
int morningHour = FEED_HOUR_1;
int morningMin = FEED_MIN_1;

bool afternoonEnabled = true;
int afternoonHour = FEED_HOUR_2;
int afternoonMin = FEED_MIN_2;

unsigned long lastFirebasePushAt = 0;
unsigned long lastFirebasePollAt = 0;

// Tạo đường dẫn trong Realtime Database theo DEVICE_ID
String devicePath(const String &path) {
  return "/" + String(DEVICE_ID) + path;
}

// Hàm bổ trợ đọc dữ liệu từ Firebase
bool fbGetBool(const String &path, bool fallback) {
  if (!Firebase.RTDB.getBool(&fbdo, path)) return fallback;
  return fbdo.boolData();
}

int fbGetInt(const String &path, int fallback) {
  if (!Firebase.RTDB.getInt(&fbdo, path)) return fallback;
  return fbdo.intData();
}

int64_t fbGetInt64(const String &path, int64_t fallback) {
  if (!Firebase.RTDB.getInt(&fbdo, path)) return fallback;
  return fbdo.intData();
}

void setupFirebase() {
  config.api_key = API_KEY;
  config.database_url = DATABASE_URL;

  if (Firebase.signUp(&config, &auth, "", "")) {
    Serial.println("Firebase anonymous sign-in OK");
  } else {
    Serial.printf("Firebase sign-in failed: %s\n", config.signer.signupError.message.c_str());
  }

  config.token_status_callback = tokenStatusCallback;
  Firebase.begin(&config, &auth);
  Firebase.reconnectWiFi(true);
}

void pollFirebaseConfig() {
  // Cấu hình Bơm 1: River
  riverAutoMode = fbGetBool(devicePath("/pumps/river/autoMode"), riverAutoMode);
  riverDesired = fbGetBool(devicePath("/pumps/river/desired"), riverDesired);

  // Cấu hình Bơm 2: Filter
  filterTimerEnabled = fbGetBool(devicePath("/pumps/filter/timerEnabled"), filterTimerEnabled);
  filterDesired = fbGetBool(devicePath("/pumps/filter/desired"), filterDesired);
  int onMin = fbGetInt(devicePath("/pumps/filter/onMinutes"), filterOnMs / 60000UL);
  int offMin = fbGetInt(devicePath("/pumps/filter/offMinutes"), filterOffMs / 60000UL);
  filterOnMs = constrain(onMin, 1, 360) * 60UL * 1000UL;
  filterOffMs = constrain(offMin, 1, 360) * 60UL * 1000UL;

  // Cấu hình Bơm 3: Mist
  mistAutoMode = fbGetBool(devicePath("/pumps/mist/autoMode"), mistAutoMode);
  mistDesired = fbGetBool(devicePath("/pumps/mist/desired"), mistDesired);
  mistThreshold = constrain(fbGetInt(devicePath("/pumps/mist/threshold"), mistThreshold), 10, 90);

  // Lệnh cho cá ăn thủ công lập tức từ App
  int64_t feedNowId = fbGetInt64(devicePath("/feeder/command/feedNowId"), lastFeedNowId);
  if (feedNowId != lastFeedNowId) {
    lastFeedNowId = feedNowId;
    feederServo.write(90);
    Firebase.RTDB.setBool(&fbdo, devicePath("/feeder/state/running"), true);
    delay(feedDurationMs);
    feederServo.write(0);
    Firebase.RTDB.setBool(&fbdo, devicePath("/feeder/state/running"), false);
  }

  // Cài đặt hẹn giờ cho cá ăn từ App
  feedDurationMs = constrain(fbGetInt(devicePath("/feeder/config/runMs"), 1000), 1000, 30000);
  
  morningEnabled = fbGetBool(devicePath("/feeder/schedules/morning/enabled"), morningEnabled);
  morningHour = fbGetInt(devicePath("/feeder/schedules/morning/hour"), morningHour);
  morningMin = fbGetInt(devicePath("/feeder/schedules/morning/minute"), morningMin);

  afternoonEnabled = fbGetBool(devicePath("/feeder/schedules/afternoon/enabled"), afternoonEnabled);
  afternoonHour = fbGetInt(devicePath("/feeder/schedules/afternoon/hour"), afternoonHour);
  afternoonMin = fbGetInt(devicePath("/feeder/schedules/afternoon/minute"), afternoonMin);
}

void setup() {
  Serial.begin(115200);
  
  // Khởi tạo các chân I/O
  pinMode(SOIL_MOISTURE_PIN, INPUT);
  pinMode(WATER_LEVEL_PIN, INPUT_PULLUP); // Phao thường dùng Pull-up
  pinMode(RELAY_PUMP_RIVER, OUTPUT);
  pinMode(RELAY_PUMP_FILTER, OUTPUT);
  pinMode(RELAY_PUMP_MIST, OUTPUT);
  
  // Mặc định tắt tất cả các bơm khi mới bật điện
  digitalWrite(RELAY_PUMP_RIVER, LOW);
  digitalWrite(RELAY_PUMP_FILTER, LOW);
  digitalWrite(RELAY_PUMP_MIST, LOW);

  // Khởi động Cảm biến & Servo
  dht.begin();
  waterSensors.begin();
  feederServo.setPeriodHertz(50); 
  feederServo.attach(SERVO_FEEDER_PIN, 500, 2400);
  feederServo.write(0); // Đảm bảo van thức ăn đang đóng
  
  // Kết nối Wi-Fi & Đồng bộ thời gian thực
  Serial.print("Đang kết nối WiFi để đồng bộ giờ");
  WiFi.begin(ssid, password);
  while (WiFi.status() != WL_CONNECTED) {
    delay(500); Serial.print(".");
  }
  Serial.println("\nWiFi Connected!");
  configTime(gmtOffset_sec, daylightOffset_sec, ntpServer);
  
  // Khởi động Firebase
  setupFirebase();

  Serial.println("==================================================");
  Serial.println(" MEKONG SILT: HỆ THỐNG 3 BƠM ĐÃ SẴN SÀNG ");
  Serial.println("==================================================");
}

void loop() {
  unsigned long currentMillis = millis();
  struct tm timeinfo;
  getLocalTime(&timeinfo); // Cập nhật giờ hiện tại

  // ---------------------------------------------------------
  // KHỐI 1: THU THẬP DỮ LIỆU CẢM BIẾN
  // ---------------------------------------------------------
  float airHum = dht.readHumidity();
  float airTemp = dht.readTemperature();
  waterSensors.requestTemperatures(); 
  float waterTemp = waterSensors.getTempCByIndex(0);
  
  int rawMoisture = analogRead(SOIL_MOISTURE_PIN);
  int moisturePercent = map(rawMoisture, DRY_VALUE, WET_VALUE, 0, 100);
  moisturePercent = constrain(moisturePercent, 0, 100);
  
  // Đọc phao mực nước (Giả định: Mức LOW = Có nước, Mức HIGH = Cạn nước)
  int waterLevelState = digitalRead(WATER_LEVEL_PIN); 

  // Đồng bộ cấu hình từ Firebase mỗi 1.5 giây để không làm nghẽn vi điều khiển
  if (Firebase.ready() && currentMillis - lastFirebasePollAt >= 1500) {
    lastFirebasePollAt = currentMillis;
    pollFirebaseConfig();
  }

  // ---------------------------------------------------------
  // KHỐI 2: ĐIỀU KHIỂN BƠM 3 (TƯỚI PHUN SƯƠNG RAU)
  // ---------------------------------------------------------
  bool mistState = false;
  if (mistAutoMode) {
    mistState = (moisturePercent < mistThreshold);
  } else {
    mistState = mistDesired;
  }
  digitalWrite(RELAY_PUMP_MIST, mistState ? HIGH : LOW);

  // ---------------------------------------------------------
  // KHỐI 3: ĐIỀU KHIỂN BƠM 1 (CẤP NƯỚC TỪ SÔNG -> BỂ CÁ)
  // ---------------------------------------------------------
  bool riverState = false;
  if (riverAutoMode) {
    riverState = (waterLevelState == HIGH); // Bể cá báo cạn nước (HIGH) -> Bật bơm
  } else {
    riverState = riverDesired;
  }
  digitalWrite(RELAY_PUMP_RIVER, riverState ? HIGH : LOW);

  // ---------------------------------------------------------
  // KHỐI 4: ĐIỀU KHIỂN BƠM 2 (TUẦN HOÀN BỂ CÁ -> BỂ LỌC)
  // ---------------------------------------------------------
  bool filterState = false;
  if (filterTimerEnabled) {
    unsigned long duration = isFilterPumpRunning ? filterOnMs : filterOffMs;
    if (currentMillis - prevFilterTime >= duration) {
      isFilterPumpRunning = !isFilterPumpRunning;
      prevFilterTime = currentMillis;
    }
    filterState = isFilterPumpRunning;
  } else {
    filterState = filterDesired;
    prevFilterTime = currentMillis; // reset mốc thời gian chu kỳ khi tắt tự động
  }
  digitalWrite(RELAY_PUMP_FILTER, filterState ? HIGH : LOW);

  // ---------------------------------------------------------
  // KHỐI 5: HỆ THỐNG CHO CÁ ĂN TỰ ĐỘNG (THEO NTP)
  // ---------------------------------------------------------
  // Cử 1: Sáng
  if (timeinfo.tm_hour == morningHour && timeinfo.tm_min == morningMin) {
    if (morningEnabled && !hasFed1) {
      feederServo.write(90); 
      if (Firebase.ready()) Firebase.RTDB.setBool(&fbdo, devicePath("/feeder/state/running"), true);
      delay(feedDurationMs); 
      feederServo.write(0);
      if (Firebase.ready()) Firebase.RTDB.setBool(&fbdo, devicePath("/feeder/state/running"), false);
      hasFed1 = true;
    }
  } else {
    hasFed1 = false; 
  }

  // Cử 2: Chiều
  if (timeinfo.tm_hour == afternoonHour && timeinfo.tm_min == afternoonMin) {
    if (afternoonEnabled && !hasFed2) {
      feederServo.write(90); 
      if (Firebase.ready()) Firebase.RTDB.setBool(&fbdo, devicePath("/feeder/state/running"), true);
      delay(feedDurationMs); 
      feederServo.write(0);
      if (Firebase.ready()) Firebase.RTDB.setBool(&fbdo, devicePath("/feeder/state/running"), false);
      hasFed2 = true;
    }
  } else {
    hasFed2 = false; 
  }

  // ---------------------------------------------------------
  // KHỐI 6: ĐẨY DỮ LIỆU CẢM BIẾN & TRẠNG THÁI LÊN FIREBASE (10 GIÂY MỘT LẦN)
  // ---------------------------------------------------------
  if (Firebase.ready() && currentMillis - lastFirebasePushAt >= 10000) {
    lastFirebasePushAt = currentMillis;
    
    // Đẩy trạng thái cảm biến
    Firebase.RTDB.setInt(&fbdo, devicePath("/sensors/moisturePercent"), moisturePercent);
    Firebase.RTDB.setBool(&fbdo, devicePath("/sensors/waterLevel"), (waterLevelState == LOW)); // waterLevelOk: true nếu có nước
    if (!isnan(airHum)) {
      Firebase.RTDB.setFloat(&fbdo, devicePath("/sensors/airHumidity"), airHum);
    }
    if (!isnan(airTemp)) {
      Firebase.RTDB.setFloat(&fbdo, devicePath("/sensors/airTemperature"), airTemp);
    }
    if (waterTemp > -100 && waterTemp < 100) {
      Firebase.RTDB.setFloat(&fbdo, devicePath("/sensors/waterTemperature"), waterTemp);
    }
    
    // Đẩy trạng thái bơm thực tế
    Firebase.RTDB.setBool(&fbdo, devicePath("/pumps/river/state"), riverState);
    Firebase.RTDB.setBool(&fbdo, devicePath("/pumps/filter/state"), filterState);
    Firebase.RTDB.setBool(&fbdo, devicePath("/pumps/mist/state"), mistState);
    
    // Trạng thái hoạt động của thiết bị (Presence)
    Firebase.RTDB.setBool(&fbdo, devicePath("/device/online"), true);
    Firebase.RTDB.setInt(&fbdo, devicePath("/device/lastSeen"), time(nullptr));
    Firebase.RTDB.setString(&fbdo, devicePath("/device/ip"), WiFi.localIP().toString());
  }

  delay(200); // Giãn cách nhẹ vòng lặp (không block quá lâu để wifi/firebase hoạt động tốt)
}
