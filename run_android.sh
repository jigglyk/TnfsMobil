#!/usr/bin/env bash
# ZX.TR Flutter uygulamasını Android emülatöründe çalıştırır.
#
# Kullanım:
#   ./run_android.sh              # emülatörü açar (gerekirse) ve debug modda çalıştırır
#   ./run_android.sh --release    # release modda derleyip çalıştırır
#   ./run_android.sh --apk        # sadece APK üretir (build/app/outputs/flutter-apk/)
#   AVD_NAME=baska_avd ./run_android.sh   # belirli bir emülatörü kullanır
#
# Hiç AVD yoksa, kurulu ilk system image ile "MobilFinal_Pixel" adında bir tane oluşturur.
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

# ---- Android SDK ve Flutter yolları -------------------------------------
export ANDROID_HOME="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Library/Android/sdk}}"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
if [[ -z "${JAVA_HOME:-}" ]] && [[ -x /usr/libexec/java_home ]]; then
  JAVA_HOME="$(/usr/libexec/java_home -v 17+ 2>/dev/null || true)"
  [[ -n "$JAVA_HOME" ]] && export JAVA_HOME
fi
CMDLINE_BIN="$(ls -d "$ANDROID_HOME"/cmdline-tools/*/bin 2>/dev/null | sort -r | head -1 || true)"
export PATH="$ANDROID_HOME/emulator:$ANDROID_HOME/platform-tools:${CMDLINE_BIN:+$CMDLINE_BIN:}$HOME/flutter/bin:$PATH"

need() { command -v "$1" >/dev/null 2>&1 || { echo "HATA: '$1' bulunamadı. $2" >&2; exit 1; }; }
need flutter "Flutter SDK'yı kurup PATH'e ekleyin."
need adb "Android SDK platform-tools kurulu olmalı ($ANDROID_HOME)."
need emulator "Android SDK emulator paketi kurulu olmalı ($ANDROID_HOME)."

MODE="debug"
case "${1:-}" in
  --release) MODE="release" ;;
  --apk)
    flutter pub get
    flutter build apk --release
    echo "APK: $PROJECT_DIR/build/app/outputs/flutter-apk/app-release.apk"
    exit 0 ;;
  "" ) ;;
  *) echo "Bilinmeyen seçenek: $1 (--release | --apk)" >&2; exit 1 ;;
esac

# ---- Çalışan bir emülatör var mı? -----------------------------------------
running_emulator() { adb devices | awk 'NR>1 && $1 ~ /^emulator-/ && $2=="device" {print $1; exit}'; }

adb start-server >/dev/null 2>&1 || true
SERIAL="$(running_emulator || true)"

if [[ -z "$SERIAL" ]]; then
  AVD="${AVD_NAME:-}"
  if [[ -z "$AVD" ]]; then
    AVD="$(emulator -list-avds 2>/dev/null | grep -v '^INFO' | head -1 || true)"
  fi

  # Hiç AVD yoksa oluştur.
  if [[ -z "$AVD" ]]; then
    need avdmanager "AVD oluşturmak için Android SDK cmdline-tools gerekli."
    IMAGE_DIR="$(ls -d "$ANDROID_HOME"/system-images/*/*/* 2>/dev/null | sort -r | head -1 || true)"
    if [[ -z "$IMAGE_DIR" ]]; then
      echo "HATA: Kurulu bir Android system image yok. Android Studio > Device Manager'dan bir tane indirin." >&2
      exit 1
    fi
    IMAGE="system-images;$(echo "${IMAGE_DIR#"$ANDROID_HOME"/system-images/}" | tr '/' ';')"
    AVD="MobilFinal_Pixel"
    echo ">> '$AVD' AVD'si oluşturuluyor ($IMAGE)..."
    echo "no" | avdmanager create avd -n "$AVD" -k "$IMAGE" -d pixel_7 --force
  fi

  echo ">> Emülatör başlatılıyor: $AVD"
  nohup emulator -avd "$AVD" -netdelay none -netspeed full >/tmp/mobilfinal-emulator.log 2>&1 &

  echo ">> Emülatörün bağlanması bekleniyor..."
  for _ in $(seq 1 120); do
    SERIAL="$(running_emulator || true)"
    [[ -n "$SERIAL" ]] && break
    sleep 2
  done
  if [[ -z "$SERIAL" ]]; then
    echo "HATA: Emülatör başlamadı. Log: /tmp/mobilfinal-emulator.log" >&2
    exit 1
  fi

  echo ">> Android açılışı bekleniyor ($SERIAL)..."
  for _ in $(seq 1 180); do
    [[ "$(adb -s "$SERIAL" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" == "1" ]] && break
    sleep 2
  done
  adb -s "$SERIAL" shell input keyevent 82 >/dev/null 2>&1 || true   # kilit ekranını aç
else
  echo ">> Zaten çalışan emülatör kullanılıyor: $SERIAL"
fi

# ---- Uygulamayı derle ve çalıştır -----------------------------------------
flutter pub get
echo ">> ZX.TR uygulaması $SERIAL üzerinde $MODE modda çalıştırılıyor..."
exec flutter run -d "$SERIAL" --"$MODE"
