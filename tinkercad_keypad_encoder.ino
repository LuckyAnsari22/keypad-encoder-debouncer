// Keypad priority encoder + software debouncer
// For Tinkercad Circuits (Arduino Uno)
// Buttons: pins 2..11 (button 0 -> pin 2, button 9 -> pin 11)
// Outputs: A0..A3 -> BCD Y0 (LSB) .. Y3 (MSB)
// Debounce: 50 ms
// Priority: button 9 highest, button 0 lowest

const int buttonPins[10] = {2, 3, 4, 5, 6, 7, 8, 9, 10, 11};
const int outputPins[4]  = {A0, A1, A2, A3}; // Y0 (LSB) ... Y3 (MSB)

unsigned long lastDebounceTime[10];
int lastReading[10];
int debouncedState[10];
const unsigned long debounceDelay = 50UL; // ms

String bcdToBinString(int val) {
  if (val < 0) return "----";
  String s = "";
  for (int b = 3; b >= 0; --b) {
    s += ((val >> b) & 1) ? '1' : '0';
  }
  return s;
}

void setup() {
  for (int i = 0; i < 10; ++i) {
    pinMode(buttonPins[i], INPUT);
    lastReading[i] = digitalRead(buttonPins[i]);
    debouncedState[i] = lastReading[i];
    lastDebounceTime[i] = 0;
  }

  for (int b = 0; b < 4; ++b) {
    pinMode(outputPins[b], OUTPUT);
    digitalWrite(outputPins[b], LOW);
  }

  Serial.begin(115200);
  while (!Serial) { ; }
  Serial.println(F("Keypad Priority Encoder + Debouncer (Tinkercad)"));
  Serial.println(F("Buttons pins 2..11, outputs A0..A3, debounce 50 ms"));
}

void loop() {
  unsigned long now = millis();
  bool changed = false;

  for (int i = 0; i < 10; ++i) {
    int raw = digitalRead(buttonPins[i]);
    if (raw != lastReading[i]) {
      lastDebounceTime[i] = now;
      lastReading[i] = raw;
    }
    if ((now - lastDebounceTime[i]) > debounceDelay) {
      if (debouncedState[i] != raw) {
        debouncedState[i] = raw;
        changed = true;
      }
    }
  }

  int highest = -1;
  for (int i = 9; i >= 0; --i) {
    if (debouncedState[i] == HIGH) {
      highest = i;
      break;
    }
  }

  outputBCD(highest);

  static unsigned long lastPrint = 0;
  if (changed || (now - lastPrint) >= 500) {
    lastPrint = now;
    Serial.print(now);
    Serial.print(F(" ms  | highest: "));
    if (highest >= 0) {
      Serial.print(highest);
      Serial.print(F("  BCD: "));
      Serial.println(bcdToBinString(highest));
    } else {
      Serial.println(F("none  BCD: ----"));
    }
    Serial.print(F("debounced: "));
    for (int i = 9; i >= 0; --i) {
      Serial.print(debouncedState[i] ? '1' : '0');
    }
    Serial.println();
  }

  delay(5);
}

void outputBCD(int val) {
  if (val < 0) {
    for (int b = 0; b < 4; ++b) digitalWrite(outputPins[b], LOW);
    return;
  }
  for (int b = 0; b < 4; ++b) {
    int bit = (val >> b) & 1;
    digitalWrite(outputPins[b], bit ? HIGH : LOW);
  }
}
