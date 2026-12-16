#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

REPO="nimah69/Mynumber"
BRANCH="main"

pkg update -y
pkg install -y git gh curl

if ! gh auth status >/dev/null 2>&1; then
    gh auth login
fi

if [ -d ".git" ]; then
    ROOT="$PWD"
else
    ROOT="$HOME/Mynumber"
    if [ -d "$ROOT/.git" ]; then
        git -C "$ROOT" pull --ff-only
    else
        gh repo clone "$REPO" "$ROOT"
    fi
fi

cd "$ROOT"
mkdir -p .github/workflows

cat > main.py <<'PYTHON'
import random

from kivy.app import App
from kivy.core.text import LabelBase
from kivy.metrics import dp
from kivy.uix.boxlayout import BoxLayout
from kivy.uix.button import Button
from kivy.uix.label import Label
from kivy.uix.scrollview import ScrollView


DDD_WEIGHTS = {
    "11": 38.0,
    "21": 14.0,
    "61": 9.0,
    "31": 8.0,
    "71": 7.0,
    "81": 5.0,
    "51": 4.0,
    "85": 4.0,
    "41": 3.5,
    "48": 3.0,
    "62": 2.5,
    "19": 2.5,
    "27": 2.0,
    "12": 2.0,
    "91": 1.5,
    "98": 1.5,
    "47": 1.5,
    "92": 1.0,
    "84": 1.0,
    "79": 1.0,
}


def generate_numbers(count=20):
    """Generate unique Brazilian mobile-format test numbers."""
    if count < 0:
        raise ValueError("count cannot be negative")

    rng = random.SystemRandom()
    ddds = tuple(DDD_WEIGHTS)
    weights = tuple(DDD_WEIGHTS.values())
    numbers = set()

    while len(numbers) < count:
        ddd = rng.choices(ddds, weights=weights, k=1)[0]
        subscriber = f"{rng.randrange(100_000_000):08d}"
        numbers.add(f"+55 {ddd} 9 {subscriber}")

    return sorted(numbers)


class BrazilNumberApp(App):
    def build(self):
        self.title = "Brazil Numbers"

        try:
            LabelBase.register(
                name="PersianFont",
                fn_regular="NotoNaskhArabic-Regular.ttf",
            )
            button_font = "PersianFont"
        except Exception:
            button_font = "Roboto"

        root = BoxLayout(
            orientation="vertical",
            padding=dp(14),
            spacing=dp(10),
        )

        generate_button = Button(
            text="تولید ۲۰ شماره",
            font_name=button_font,
            font_size=dp(21),
            size_hint=(1, None),
            height=dp(58),
            background_normal="",
            background_color=(0.08, 0.48, 0.35, 1),
            color=(1, 1, 1, 1),
        )
        generate_button.bind(on_release=self.on_generate)

        scroll = ScrollView(do_scroll_x=False, bar_width=dp(4))
        self.output_label = Label(
            text="برای تولید شماره‌ها، دکمه را لمس کنید.",
            font_name="Roboto",
            font_size=dp(17),
            halign="center",
            valign="top",
            color=(0.12, 0.12, 0.12, 1),
            size_hint=(1, None),
            padding=(dp(4), dp(12)),
        )
        self.output_label.bind(
            width=self._update_text_width,
            texture_size=self._update_label_height,
        )
        scroll.add_widget(self.output_label)

        root.add_widget(generate_button)
        root.add_widget(scroll)
        return root

    def _update_text_width(self, label, width):
        label.text_size = (max(0, width - dp(8)), None)

    def _update_label_height(self, label, texture_size):
        label.height = texture_size[1] + dp(24)

    def on_generate(self, _button):
        self.output_label.text = "\n".join(generate_numbers(20))


if __name__ == "__main__":
    BrazilNumberApp().run()
PYTHON

cat > buildozer.spec <<'SPEC'
[app]
title = Brazil Numbers
package.name = brazilnumbers
package.domain = org.example
source.dir = .
source.include_exts = py,ttf
version = 0.1
requirements = python3,kivy
orientation = portrait
fullscreen = 0

[buildozer]
log_level = 2
warn_on_root = 1

[android]
android.minapi = 21
android.archs = arm64-v8a, armeabi-v7a
SPEC

cat > .github/workflows/build.yml <<'YAML'
name: Build Brazil Numbers APK

on:
  push:
    branches:
      - main
  workflow_dispatch:

permissions:
  contents: read

jobs:
  build:
    name: Build Android APK
    runs-on: ubuntu-latest
    container:
      image: kivy/buildozer:stable

    steps:
      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Download Persian font
        run: |
          curl -fL \
            "https://raw.githubusercontent.com/google/fonts/main/ofl/notonaskharabic/NotoNaskhArabic%5Bwght%5D.ttf" \
            -o NotoNaskhArabic-Regular.ttf
          test -s NotoNaskhArabic-Regular.ttf

      - name: Build APK
        uses: ArtemSBulgakov/buildozer-action@v1
        id: buildozer
        with:
          buildozer_version: stable

      - name: Upload APK artifact
        uses: actions/upload-artifact@v4
        with:
          name: Brazil-Numbers-APK
          path: bin/*.apk
          if-no-files-found: error
          retention-days: 7
YAML

cat > README.md <<'README'
# Brazil Numbers

اپلیکیشن اندروید مبتنی بر Kivy برای تولید ۲۰ رشته شماره آزمایشی با قالب شماره موبایل برزیل.

## ساخت APK
با هر push به شاخه main یا اجرای دستی workflow، GitHub Actions فایل APK را می‌سازد.
فایل خروجی در بخش Artifacts با نام Brazil-Numbers-APK قرار می‌گیرد.

## قالب
هر خروجی یک خط با قالب `+55 DDD 9 XXXXXXXX` دارد. انتخاب DDD با وزن‌های نسبی تعریف‌شده انجام می‌شود و شماره‌ها در هر نوبت تکراری نیستند.

## هشدار
این مقادیر تصادفی‌اند و بررسی نشده که به مشترک واقعی اختصاص دارند یا نه؛ فقط برای آزمایش قالب و رابط کاربری استفاده شوند.
README

curl -fL \
  "https://raw.githubusercontent.com/google/fonts/main/ofl/notonaskharabic/NotoNaskhArabic%5Bwght%5D.ttf" \
  -o NotoNaskhArabic-Regular.ttf
test -s NotoNaskhArabic-Regular.ttf

git add main.py buildozer.spec .github/workflows/build.yml README.md NotoNaskhArabic-Regular.ttf
if ! git diff --cached --quiet; then
    git commit -m "Add Brazil Numbers Kivy Android app"
    git push origin "$BRANCH"
else
    echo "No changes to commit."
fi

echo "Done. Check: https://github.com/$REPO/actions"
