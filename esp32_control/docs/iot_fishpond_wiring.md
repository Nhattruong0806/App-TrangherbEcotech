# He thong IoT dieu khien ao ca va tuoi cay

Thiet ke nay dung app Flutter hien co de ghi len Firebase Realtime Database. ESP32-S3 doc Firebase, dieu khien 4 relay bom 12V va 1 servo MG996R cho ca an.

## 1. Linh kien dung trong ban thiet ke

- ESP32-S3
- Relay 4 kenh kich muc thap: `LOW = ON`, `HIGH = OFF`
- 4 bom ap luc 12V
- Servo MG996R lam co cau quay xa thuc an
- Nguon to ong 12V
- Mach ha ap DC-DC 12V xuong 5V, nen dat 5.1V neu day dai

## 2. Chan ESP32-S3 de xuat

Ban co the doi lai trong `firmware/esp32_s3_fishpond_controller/esp32_s3_fishpond_controller.ino`.

| Thiet bi | Chan ESP32-S3 | Ghi chu |
| --- | --- | --- |
| Relay IN1 | GPIO4 | Bom ao 1 |
| Relay IN2 | GPIO5 | Bom ao 2 |
| Relay IN3 | GPIO6 | Phun suong 1 |
| Relay IN4 | GPIO7 | Phun suong 2 |
| Servo signal | GPIO17 | Tin hieu PWM servo MG996R |
| GND | GND chung | Bat buoc noi chung GND |
| 5V/VIN ESP32 | 5V DC-DC | Tuy board, co the la chan `5V`, `VIN`, hoac qua USB-C |

Neu board ESP32-S3 cua ban khong dua cac GPIO nay ra header, doi sang cac GPIO trong firmware. Tranh dung cac chan boot/USB neu board cua ban ghi chu dac biet.

## 3. Dau noi nguon

### Nguon 12V

- `+12V nguon to ong` cap vao cuc duong cua 4 may bom qua tiep diem relay.
- `GND nguon to ong` noi ve cuc am cua 4 may bom.
- `+12V nguon to ong` cap vao dau vao `IN+` cua mach ha ap DC-DC.
- `GND nguon to ong` cap vao dau vao `IN-` cua mach ha ap DC-DC.

### Nguon 5V

- Chinh DC-DC ra 5.0V den 5.2V truoc khi cam ESP32/relay/servo.
- `OUT+ 5V DC-DC` cap cho:
  - VCC relay 4 kenh
  - 5V/VIN ESP32-S3
  - day do servo MG996R
- `OUT- GND DC-DC` noi cho:
  - GND relay
  - GND ESP32-S3
  - day nau/den servo
  - GND nguon 12V

Tat ca GND phai noi chung. Neu khong chung GND, relay/servo co the nhay lung tung.

## 4. Dau noi relay voi bom 12V

Moi kenh relay dau theo kieu cat duong duong 12V:

```text
+12V nguon -> COM relay
NO relay -> day duong may bom
day am may bom -> GND nguon 12V
```

Dung chan `NO` de khi ESP32 mat dien thi bom mac dinh tat. Khong dung `NC` neu khong co ly do an toan rieng.

Bang dau noi:

| Relay | Tai |
| --- | --- |
| K1 / IN1 | Bom ao 1 |
| K2 / IN2 | Bom ao 2 |
| K3 / IN3 | Bom phun suong 1 |
| K4 / IN4 | Bom phun suong 2 |

Nen gan diode flyback hoac module chong nhieu cho moi bom DC neu bom gay reset ESP32. Relay cach ly tiep diem, nhung tia lua va sut ap khi bom khoi dong van co the lam nhieu nguon.

## 5. Dau noi servo MG996R

| Day servo | Noi den |
| --- | --- |
| Do | 5V DC-DC |
| Nau/den | GND chung |
| Vang/cam | GPIO17 ESP32-S3 |

Khong cap servo tu chan 5V yeu cua ESP32 neu servo keo tai nang. MG996R co the hut dong lon luc khoi dong, nen mach DC-DC nen co du dong, toi thieu khoang 3A neu servo va relay dung chung nguon 5V.

## 6. Thu vien Arduino can cai

Trong Arduino IDE:

1. Cai board ESP32 by Espressif.
2. Chon dung board ESP32-S3 cua ban.
3. Library Manager cai:
   - `Firebase ESP Client` by Mobizt
   - `ESP32Servo`

Mo file:

```text
firmware/esp32_s3_fishpond_controller/esp32_s3_fishpond_controller.ino
```

Sua:

```cpp
#define WIFI_SSID "YOUR_WIFI_NAME"
#define WIFI_PASSWORD "YOUR_WIFI_PASSWORD"
```

## 7. Firebase can cau hinh

Firmware dung Anonymous Authentication. Trong Firebase Console:

1. Authentication -> Sign-in method -> bat `Anonymous`.
2. Realtime Database -> Rules, khi test co the dung:

```json
{
  "rules": {
    ".read": true,
    ".write": true
  }
}
```

Khi lam that, nen doi rules chat hon. Ban test xong hay khoa lai, vi rules tren la mo cong khai.

## 8. Cau truc du lieu Firebase

App Flutter va firmware dung cac path sau:

```json
{
  "device": {
    "online": true,
    "lastSeen": 1710000000,
    "ip": "192.168.1.20"
  },
  "pumps": {
    "pond_1": { "desired": false, "state": false },
    "pond_2": { "desired": false, "state": false },
    "mist_1": { "desired": false, "state": false },
    "mist_2": { "desired": false, "state": false }
  },
  "timers": {
    "pond_1": { "enabled": false, "onMinutes": 5, "offMinutes": 30 },
    "pond_2": { "enabled": false, "onMinutes": 5, "offMinutes": 30 },
    "mist_1": { "enabled": false, "onMinutes": 5, "offMinutes": 30 },
    "mist_2": { "enabled": false, "onMinutes": 5, "offMinutes": 30 }
  },
  "feeder": {
    "config": { "runMs": 5000 },
    "command": { "feedNowId": 0 },
    "state": { "running": false },
    "schedules": {
      "morning": { "enabled": true, "hour": 7, "minute": 0 },
      "afternoon": { "enabled": true, "hour": 16, "minute": 0 }
    }
  }
}
```

## 9. Logic hoat dong

- App bat/tat bom bang `pumps/<id>/desired`.
- ESP32 cap nhat trang thai that ve `pumps/<id>/state`.
- Neu timer cua bom bat, ESP32 uu tien timer thay cho lenh thu cong.
- Nut `Cho an ngay` tang `feeder/command/feedNowId`, ESP32 thay ID moi thi quay servo.
- Lich cho an sang/chieu chay theo gio Viet Nam UTC+7 lay tu NTP.

## 10. Thu tu test an toan

1. Chua cam bom, chi cam ESP32 + relay + nguon 5V.
2. Nap firmware, mo Serial Monitor 115200.
3. Mo app Flutter, bat/tat tung bom va nghe relay dong/ngat.
4. Test servo bang nut `Cho an ngay`.
5. Sau khi relay dung kenh, moi dau 4 bom 12V.
6. Test tung bom rieng, khong bat ca 4 bom ngay lan dau.

