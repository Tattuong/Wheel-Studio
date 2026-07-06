# Wheel Studio

Flutter app for random decision tools: lucky wheel, random color, number, card, name and team splitter.

## Package

- **App name:** Wheel Studio
- **Application ID:** `com.wheelstudiomng.wheelstudio`
- **IAP prefix:** `ws_` (e.g. `ws_pack_1` … `ws_pack_10`, `ws_remove_ads`)
- **Remote IAP config:** https://api2.blwsmartware.net/R224.json

## Features

- Lucky Wheel — custom options, premium Gold/Neon styles
- Random Color, Number, Card, Name, Team
- Star economy — earn by using tools or buy via Google Play
- Shop — themes, backgrounds, panel skins, premium features
- Google Play Billing with remote disable switch

## Build

```bash
flutter pub get
dart run flutter_launcher_icons
flutter build appbundle --release
```

## IAP setup

See `docs/iap_products.json` for Google Play Console product IDs.

## Logo

Regenerate with:

```bash
python tool/generate_logo.py
```

Output: `assets/logo.png` (1024×1024, square)
