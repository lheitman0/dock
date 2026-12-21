// Dock firmware for an ESP32-C3 SuperMini.
// Reads the TMAG5273 through the ceramic dish, reports dock state over BLE,
// and fades the orange LED strip when the Dock app requests it.
//
// Tested with Arduino core esp32:esp32 4.0.0 and SparkFun TMAG5273 library 2.0.0.
// Pins: SDA GPIO 7, SCL GPIO 6, LED trigger GPIO 0.
// BLE service 472256CC-947B-4F1E-B1AD-0844A0DED557.
// State FE5D00EA-1D47-47FC-8E40-A8646D8C107D = docked u8 + sequence u32 LE (read/notify).
// Light 6FD17A0F-D6E0-4576-BD3A-0CE52FDFED85 = one byte (write).
// Detection: EMA 0.25; docked above 0.20 mT, lifted below 0.13 mT; change holds 300 ms.
//
// Serial monitor (115200) prints readings four times per second. Commands:
//   c  re-learn and store the empty-dish baseline (lift the phone first)
//   i  scan the I2C bus and look for the TMAG5273 again (after rewiring it)
//   p  list free pins held LOW or HIGH (run a spare wire from a row to pin 10 to see if that row is G or powered)
//   b  check for solder bridges between any two GPIO pins (run with nothing wired to the board)
//   w  find which GPIO the sensor's SDA wire really reaches (SCL on its usual pin)
//   l  toggle the light (to test the strip without the app)

#include <BLE.h>
#include <SparkFun_TMAG5273_Arduino_Library.h>
#include <Preferences.h>
#include <Wire.h>

// Pins. GPIO2/8/9 decide how the chip boots, so they're left alone.
constexpr int LIGHT_PIN = 0, SDA_PIN = 7, SCL_PIN = 6;

constexpr int LIGHT_MAX = 340;         // PWM duty out of 1023: about a third is plenty for a glow
constexpr uint32_t FADE_MS = 1000;     // full fade time
constexpr float DOCK_MT = 0.20;        // smoothed field change from the baseline that counts as docked...
constexpr float UNDOCK_MT = 0.13;      // ...and below which it counts as lifted. In the dish: empty <0.1, phone centred ~0.36, 2 cm off ~0.25
constexpr uint32_t SETTLE_MS = 300;    // a change must hold this long, so a hand passing over doesn't count
constexpr uint32_t TICK_MS = 20;

// Same UUIDs as the iOS app. State: [docked u8][seq u32 LE], notify + read. Light: [on u8], write.
#define SERVICE_UUID "472256CC-947B-4F1E-B1AD-0844A0DED557"
#define STATE_UUID "FE5D00EA-1D47-47FC-8E40-A8646D8C107D"
#define LIGHT_UUID "6FD17A0F-D6E0-4576-BD3A-0CE52FDFED85"

TMAG5273 tmag;
bool tmagOK = false;
float base[3] = {0, 0, 0};       // empty-dish field, mT
float savedBase[3] = {0, 0, 0};  // the copy in flash
Preferences prefs;

BLEServer server;
BLEAdvertising adv;
BLECharacteristic stateChar;
bool connected = false;   // refreshed from the server once a second in loop()
bool docked = false;
uint32_t seq = 0;
bool lightOn = false;
int duty = 0;

bool candidate = false;
uint32_t candidateSince = 0;
float lastDelta = 0;

void publish() {
  uint8_t buf[5] = {uint8_t(docked), uint8_t(seq), uint8_t(seq >> 8), uint8_t(seq >> 16), uint8_t(seq >> 24)};
  stateChar.setValue(buf, sizeof buf);
  if (connected) stateChar.notify();
}

// Vector distance between the current field and the no-phone baseline, in mT.
// While the dish is empty and quiet, the baseline slowly follows the reading (about 10 s), so a laptop or
// lamp moved nearby doesn't creep towards "docked". A phone lands in under a second, far faster than that.
float fieldDelta() {
  if (!tmagOK) return 0;
  float now[3] = {tmag.getXData(), tmag.getYData(), tmag.getZData()};
  float dx = now[0] - base[0], dy = now[1] - base[1], dz = now[2] - base[2];
  float delta = sqrtf(dx * dx + dy * dy + dz * dz);
  if (!docked && delta < UNDOCK_MT) {
    for (int i = 0; i < 3; i++) base[i] += (now[i] - base[i]) * 0.002f;
    float sx = base[0] - savedBase[0], sy = base[1] - savedBase[1], sz = base[2] - savedBase[2];
    if (sx * sx + sy * sy + sz * sz > 0.05f * 0.05f) saveBaseline();  // rare: only after real drift
  }
  return delta;
}

void saveBaseline() {
  prefs.putBytes("base", base, sizeof base);
  memcpy(savedBase, base, sizeof base);
}

// Measures the field with nothing on the dish and stores it, so it survives restarts.
void learnBaseline() {
  if (!tmagOK) return;
  float sum[3] = {0, 0, 0};
  for (int i = 0; i < 32; i++) {
    sum[0] += tmag.getXData();
    sum[1] += tmag.getYData();
    sum[2] += tmag.getZData();
    delay(10);
  }
  for (int i = 0; i < 3; i++) base[i] = sum[i] / 32;
  saveBaseline();
  Serial.printf("baseline %.2f %.2f %.2f mT (learned)\n", base[0], base[1], base[2]);
}

// A restart (power cut, unplug) often happens with the phone on the dish, so the stored empty-dish baseline
// is reused. Only the very first power-up, with nothing stored yet, measures it: the dish must be empty then.
void loadBaseline() {
  if (prefs.getBytes("base", base, sizeof base) != sizeof base) return learnBaseline();
  memcpy(savedBase, base, sizeof base);
  Serial.printf("baseline %.2f %.2f %.2f mT (stored)\n", base[0], base[1], base[2]);
}

// Reports every free GPIO held LOW against its pull-up, then every one held HIGH against its pull-down.
// Run a spare wire from any row to a free pin (10 or 20) to see whether that row is ground or powered.
// The light pin is included: the light module's input pulls GPIO 0 low when its TRIG wire is connected.
void findGroundedPins() {
  const int pins[] = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 20, 21};
  ledcDetach(LIGHT_PIN);
  Serial.print("pins held LOW:");
  for (int pin : pins) {
    pinMode(pin, INPUT_PULLUP);
    delay(2);
    if (digitalRead(pin) == LOW) Serial.printf(" GPIO%d", pin);
  }
  Serial.print("\npins held HIGH:");
  for (int pin : pins) {
    pinMode(pin, INPUT_PULLDOWN);
    delay(2);
    if (digitalRead(pin) == HIGH) Serial.printf(" GPIO%d", pin);
  }
  Serial.println();
  ledcAttach(LIGHT_PIN, 2000, 10);
  ledcWrite(LIGHT_PIN, duty);
  findMagnetometer();
}

// Pulls each GPIO low in turn and reports any other pin that follows it: a solder bridge between the two.
// Only meaningful with nothing wired to the board. Hands the light pin and the I2C bus back afterwards.
void findBridges() {
  const int pins[] = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 20, 21};
  Wire.end();
  ledcDetach(LIGHT_PIN);
  int found = 0;
  for (int drive : pins) {
    for (int p : pins) pinMode(p, INPUT_PULLUP);
    pinMode(drive, OUTPUT);
    digitalWrite(drive, LOW);
    delay(2);
    for (int p : pins)
      if (p > drive && digitalRead(p) == LOW) {
        Serial.printf("GPIO%d and GPIO%d are joined\n", drive, p);
        found++;
      }
  }
  for (int p : pins) pinMode(p, INPUT_PULLUP);
  Serial.printf("bridge check: %d found\n", found);
  ledcAttach(LIGHT_PIN, 2000, 10);
  ledcWrite(LIGHT_PIN, duty);
  findMagnetometer();
}

// Tries the sensor with SDA on every free GPIO in turn (SCL on SCL_PIN): finds where the SDA wire really lands,
// including GPIO 2, 8 and 9, which read high on their own and so hide from the pin check.
void findSdaPin() {
  for (int sda : {1, 2, 3, 4, 5, 7, 8, 9, 10, 20, 21}) {
    Wire.end();
    Wire.begin(sda, SCL_PIN);
    for (uint8_t addr : {0x35, 0x22, 0x78, 0x44}) {
      Wire.beginTransmission(addr);
      if (Wire.endTransmission() == 0) Serial.printf("sensor answers with SDA on GPIO %d (address 0x%02X)\n", sda, addr);
    }
  }
  Serial.println("SDA search done");
  findMagnetometer();
}

// Checks both data lines, then scans the bus with the wires both ways round (a swapped SDA/SCL pair is the
// commonest wiring slip) and takes the TMAG5273 at whichever of its four addresses responds.
void findMagnetometer() {
  Wire.end();
  for (int pin : {SDA_PIN, SCL_PIN}) {
    pinMode(pin, INPUT_PULLUP);
    delay(2);
    if (digitalRead(pin) == LOW) Serial.printf("GPIO %d is held LOW: its wire touches G or a powered-off module\n", pin);
  }
  // Pull SDA low and see whether SCL follows: a solder bridge between the two module pins.
  pinMode(SDA_PIN, OUTPUT);
  digitalWrite(SDA_PIN, LOW);
  delay(2);
  if (digitalRead(SCL_PIN) == LOW) Serial.println("SDA and SCL are joined: solder bridge between those two pins");
  pinMode(SDA_PIN, INPUT_PULLUP);
  for (auto [sda, scl] : {std::pair{SDA_PIN, SCL_PIN}, std::pair{SCL_PIN, SDA_PIN}}) {
    Wire.end();
    Wire.begin(sda, scl);
    Serial.printf("I2C devices (SDA=GPIO %d, SCL=GPIO %d):", sda, scl);
    for (uint8_t a = 1; a < 127; a++) {
      Wire.beginTransmission(a);
      if (Wire.endTransmission() == 0) Serial.printf(" 0x%02X", a);
    }
    Serial.println();
    for (uint8_t addr : {0x35, 0x22, 0x78, 0x44}) {
      Wire.beginTransmission(addr);
      if (Wire.endTransmission() == 0 && tmag.begin(addr, Wire) == 1) {
        tmagOK = true;
        Serial.printf("TMAG5273 at 0x%02X%s\n", addr, sda == SDA_PIN ? "" : " (SDA and SCL wires are swapped; works anyway)");
        loadBaseline();
        return;
      }
    }
  }
  tmagOK = false;
  Serial.println("no TMAG5273 found; dock sensing disabled");
}

void setupBluetooth() {
  BLE.begin("Dock");
  server = BLE.createServer();
  BLEService service = server.createService(BLEUUID(SERVICE_UUID));
  stateChar = service.createCharacteristic(BLEUUID(STATE_UUID), BLEProperty::Read | BLEProperty::Notify, BLEPermission::ReadOpen);
  BLECharacteristic light = service.createCharacteristic(BLEUUID(LIGHT_UUID), BLEProperty::Write | BLEProperty::WriteNR, BLEPermission::WriteOpen);
  light.onWrite([](BLECharacteristic &c, const BLEConnInfo &) {
    size_t len = 0;
    const uint8_t *v = c.getValue(&len);
    if (len > 0) lightOn = v[0] != 0;
  });
  publish();
  server.start();
  adv = BLE.getAdvertising();
  adv.addServiceUUID(BLEUUID(SERVICE_UUID));
  adv.setScanResponse(true);
  adv.start();
}

void setup() {
  Serial.begin(115200);
  ledcAttach(LIGHT_PIN, 2000, 10);
  ledcWrite(LIGHT_PIN, 0);
  prefs.begin("dock");
  findMagnetometer();
  setupBluetooth();
  Serial.println("advertising as Dock");
}

void loop() {
  static uint32_t lastTick = 0, lastPrint = 0;
  uint32_t now = millis();
  if (now - lastTick < TICK_MS) return;
  lastTick = now;

  while (Serial.available()) {
    char c = Serial.read();
    if (c == 'c') learnBaseline();
    if (c == 'i') findMagnetometer();
    if (c == 'p') findGroundedPins();
    if (c == 'b') findBridges();
    if (c == 'w') findSdaPin();
    if (c == 'l') lightOn = !lightOn;
  }

  // A phone can vanish without a clean disconnect (Bluetooth switched off, walked out of range), and
  // advertising doesn't always resume on its own. Once a second, make sure an unconnected dock is findable.
  static uint32_t lastLinkCheck = 0;
  if (now - lastLinkCheck >= 1000) {
    lastLinkCheck = now;
    connected = server.getConnectedCount() > 0;
    if (!connected && !adv.isAdvertising()) {
      adv.start();
      Serial.println("advertising again");
    }
  }

  lastDelta += (fieldDelta() - lastDelta) * 0.25f;  // smooth over ~4 readings so single noise blips don't count
  bool sees = lastDelta > (docked ? UNDOCK_MT : DOCK_MT);
  if (sees != candidate) {
    candidate = sees;
    candidateSince = now;
  }
  if (candidate != docked && now - candidateSince >= SETTLE_MS) {
    docked = candidate;
    seq++;
    publish();
    Serial.printf("#%lu %s\n", (unsigned long)seq, docked ? "docked" : "lifted");
  }

  int target = lightOn ? LIGHT_MAX : 0;
  int step = max(1, int(LIGHT_MAX * TICK_MS / FADE_MS));
  duty = duty < target ? min(target, duty + step) : max(target, duty - step);
  ledcWrite(LIGHT_PIN, duty);

  if (now - lastPrint >= 250) {
    lastPrint = now;
    Serial.printf("field=%.2fmT docked=%d light=%d phone=%s\n", lastDelta, docked, lightOn,
                  connected ? "connected" : "-");
  }
}
