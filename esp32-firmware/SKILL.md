---
name: esp32-firmware
description: Writes and reviews reliable ESP32 firmware (Arduino core with PlatformIO or ESP-IDF). Use for any ESP32, microcontroller, sensor, relay, Wi-Fi, MQTT, OTA, FreeRTOS, deep sleep, or platformio.ini task.
---

# ESP32 Firmware

Firmware runs unattended on hardware you cannot see. Optimize for stability, recoverability, and safe behavior on failure, not for the shortest code.

## Step 0: Establish the environment

Before changing code, read `platformio.ini` (or `sdkconfig` and `CMakeLists.txt` for ESP-IDF), the main source file, and any README or pinout notes.

- Identify: exact board, framework (Arduino or ESP-IDF), core or IDF version, and libraries with versions.
- Do not switch framework, board definition, or core version without asking.
- If the board or pin assignments are unknown, ask. A wrong pin can damage hardware.
- ESP32 Arduino core 3.x changed several APIs compared with 2.x (for example LEDC PWM and timers). Verify version-specific calls with the `context7-docs` skill before writing them.
- Pin library versions in `lib_deps` (for example `knolleary/PubSubClient@2.8`), not floating ranges.

## Step 1: Design before code

Write a short design note: inputs and outputs (pin table), states and transitions, timing requirements, failure behavior, and what happens at boot, on Wi-Fi loss, and on power loss. Keep a pin table as a comment block or in the README.

## Core rules

### Structure and timing
- Never block the main loop with long `delay()` calls. Use `millis()`-based timers or FreeRTOS tasks.
- Model behavior as an explicit state machine (enum plus switch) for anything with more than two states.
- Keep `loop()` short. Move independent work to FreeRTOS tasks with explicit priorities and stack sizes.
- Check stack usage with `uxTaskGetStackHighWaterMark()` during development and leave at least 20 percent headroom.
- Protect shared data between tasks with mutexes, queues, or task notifications. Mark ISR-shared variables `volatile`.

### Watchdog and recovery
- Keep the task watchdog enabled. Feed it from healthy code paths. Never disable it to hide a hang.
- Every network or sensor operation has a timeout and a failure path.
- On unrecoverable error: log the reason, put outputs in a safe state, then restart with `ESP.restart()` or `esp_restart()`.
- Do not disable the brownout detector. Fix the power supply instead.

### Memory
- Avoid Arduino `String` concatenation in loops and long-lived code. Use fixed `char` buffers with `snprintf`, or `std::string` with reserved size.
- Prefer static allocation. Avoid repeated `malloc` and `new` at runtime.
- Log `ESP.getFreeHeap()` and `ESP.getMinFreeHeap()` periodically in development builds. A falling minimum indicates a leak or fragmentation.
- Be explicit about PSRAM use and confirm the board has it.
- Keep JSON documents sized (for example `JsonDocument` or `StaticJsonDocument<N>` with a calculated N).

### Interrupts
- ISRs are marked `IRAM_ATTR`, are very short, never call `Serial`, `malloc`, `delay`, or blocking APIs, and signal a task using a queue or notification.
- Debounce inputs in software or hardware.

### GPIO and hardware safety
- Check board-specific limits before assigning pins: strapping pins (such as 0, 2, 5, 12, 15) affect boot, pins 34 to 39 are input only, flash pins (6 to 11 on classic ESP32) must never be used, and ADC2 does not work while Wi-Fi is active.
- On boot, set outputs to the safe state first (relays off, motors stopped) before doing anything else.
- Loads such as relays, motors, and solenoids need flyback protection and a separate suitable power path. Never power them from a GPIO.
- If the project switches mains voltage, state clearly that wiring must be reviewed by a qualified person, and keep firmware fail-safe (default off).

### Wi-Fi and networking
- Reconnect without blocking: exponential backoff with a cap, and a maximum time before falling back (retry, restart, or provisioning mode).
- Never hardcode credentials in tracked source files. Use a git-ignored `secrets.h`, NVS (`Preferences`), or a provisioning flow. Provide a `secrets.example.h`.
- TLS: validate certificates (root CA or fingerprint pinning). Do not ship `setInsecure()` outside of a clearly labeled test build.
- Set timeouts on every HTTP request. Handle non-200 responses and JSON parse errors.
- Time: use SNTP (`configTime`) and handle the "time not yet set" case.
- MQTT: set client ID uniquely, enable keepalive, use Last Will and Testament for availability, publish retained state when appropriate, and resubscribe after every reconnect.

### Persistence and OTA
- Store settings in NVS with defaults and validation. Do not write to flash in tight loops (flash wear). Write only on change.
- OTA updates must be authenticated (password or signed images), use HTTPS where remote, and support rollback to the previous image on a failed boot. Report the firmware version at runtime.
- Keep a `FW_VERSION` constant and print it at boot.

### Power
- For deep sleep: define wake sources, keep needed state in RTC memory or NVS, release or hold pins deliberately, and disconnect radios cleanly before sleeping.

### Logging
- Use leveled logging (`ESP_LOGI`, `ESP_LOGW`, `ESP_LOGE`, or a wrapper) with tags. Reduce verbosity in release builds. Never log passwords, tokens, or keys.

## Workflow

1. Read the environment (Step 0) and write the design note.
2. Implement in small, compilable steps.
3. Run the build: `pio run` (or `idf.py build`). Fix all warnings that indicate real problems. Do not claim success without a successful build.
4. You cannot test the hardware. End with a manual test checklist for the user: boot behavior, Wi-Fi loss and recovery, sensor edge values, output safe state at boot and on crash, OTA, and a long-run stability test while watching free heap.
5. State clearly what was compiled and what remains untested on real hardware.

## Do not
- Do not leave `delay(10000)` style blocking waits in production code.
- Do not change baud rate, partition table, or flash settings without asking.
- Do not upgrade libraries or the platform version in the same change as a feature.
- Do not commit credentials, API keys, or Wi-Fi passwords.
