# RUSTECH iOS Starter (Flutter)

Starter iOS app para sa **RUSTECH_APP_ESP32**. Ito ay **hiwalay na repo** para hindi maghalo sa Android app mo.

> ⚠️ **Importante:** Ito ay **starter**, hindi 1:1 port ng buong Android app mo. Ang Android repo mo ay ~18,000 lines ng native Kotlin na gumagamit ng CameraX, ML Kit, MediaPipe, at Vosk — hindi 'yon ma-build para sa iOS. Ang starter na ito ay nagbibigay ng **gumaganang base** na pwede mong dagdagan paunti-unti.

## Ano ang kasama

| Feature | Status |
|---|---|
| Konekta sa ESP32 (`/ping`) at status | ✅ |
| D-pad: FORWARD / BACKWARD / LEFT / RIGHT / STOP | ✅ |
| Commands: SPIN, AUTO, DANCE, WAKE, SLEEP | ✅ |
| Servo slider (`dir=SERVO&servo=...`) | ✅ |
| PLAY / SAY / SHAKE | ✅ |
| Camera preview | ✅ |
| Face detection / YOLO / hand tracking | ❌ (next step) |
| Voice (Vosk) / smart home / chess / games | ❌ (next step) |

## Requirements

- GitHub account (libre)
- iPhone na **iOS 16 pataas**
- Windows PC na may **Sideloadly** (meron ka na)
- **iTunes** at **iCloud for Windows** mula sa apple.com (hindi sa Microsoft Store) — para sa drivers
- Libreng **Apple ID** (normal account lang)
- **Walang kailangang Mac** — gagawin ng GitHub Actions ang build

## 1) I-push sa bagong repo

Gumawa ng bagong **public** repo sa GitHub (halimbawa: `RUSTECH_IOS`). Huwag i-init na may README para walang conflict.

Sa folder na ito (`rustech-ios`), patakbuhin:

```bash
git init
git add .
git commit -m "RUSTECH iOS starter"
git branch -M main
git remote add origin https://github.com/<USERNAME>/RUSTECH_IOS.git
git push -u origin main
```

> 💡 **Gawing PUBLIC ang repo** para libre at unlimited ang macOS minutes sa GitHub Actions. Kung private, 10x ang count (2,000 free min/month = ~200 macOS min).

## 2) I-build ang IPA

1. Pumunta sa **Actions** tab ng bagong repo.
2. Piliin ang **Build iOS IPA (unsigned)**.
3. I-click ang **Run workflow** → **Run workflow**.
4. Hintayin matapos (mga 5–15 minuto).
5. Buksan ang finished run → scroll sa **Artifacts** → i-download ang **`rustech-ios-ipa`**.
6. I-extract — makukuha mo ang **`RUSTECH-unsigned.ipa`**.

## 3) I-install sa iPhone gamit ang Sideloadly

1. I-install ang **iTunes** at **iCloud for Windows** mula sa apple.com.
2. I-plug ang iPhone sa PC → **Trust** ang computer.
3. Buksan ang **Sideloadly**.
4. I-drag ang **`RUSTECH-unsigned.ipa`** sa Sideloadly.
5. Ilagay ang **Apple ID** mo (libre). Kung may 2FA, i-enter ang code.
6. Click **Start** at hintayin.
7. Sa iPhone:
   - **Settings → Privacy & Security → Developer Mode → ON** → restart → confirm.
     *(Required ito sa iOS 16+ para tumakbo ang sideloaded app.)*
   - **Settings → General → VPN & Device Management** → i-trust ang developer profile.
8. Buksan ang app. 🎉

## 4) Pag-expire ng app (7 days)

Ang free Apple ID signing ay **7 days lang**. Pag huminto ang app:

1. Buksan ulit ang Sideloadly.
2. I-drag ulit ang parehong `.ipa`.
3. Start ulit.

**Limits ng free Apple ID:**
- 7-day expiry
- Max **3 apps** sa device
- Walang push notifications
- Personal use lang

Kung ayaw mo ng manual weekly, pwede mong gamitin ang **SideStore** (open-source, libre) na nag-a-auto-refresh on-device — pero may one-time setup gamit ang PC.

## 5) Paano idagdag ang natitirang features

| Android feature | iOS/Flutter alternative |
|---|---|
| CameraX | `camera` (naka-setup na) |
| ML Kit Face Detection | `google_mlkit_face_detection` |
| TensorFlow Lite (YOLO, face embedder) | `tflite_flutter` |
| MediaPipe Hand Landmarker | MediaPipe Tasks (may iOS support; i-check ang Flutter package) |
| Vosk speech | `vosk_flutter` / `speech_to_text` |
| OkHttp | `http` (naka-setup na) |
| Custom Android Views | Flutter `CustomPainter` |

## Troubleshooting

**"Hindi maabot ang ESP32"**
- Siguraduhing parehong WiFi ang iPhone at ESP32.
- I-tap ang IP card at ilagay ang tamang IP (hal. `192.168.4.1`).
- Ang iPhone at ESP32 lang ang dapat magkausap; i-off ang cellular data kung kailangan.

**"Untrusted Developer"**
- Settings → General → VPN & Device Management → trust ang profile.

**"Developer Mode" hindi lumalabas**
- I-connect muna ang iPhone sa Xcode/Mac para lumabas ang option. Sa iOS 16+, minsan kailangan may naka-install nang dev-signed app bago lumabas. Kung wala kang Mac, i-search ang "enable developer mode iOS 16 without Mac" — may mga workaround gamit ang tools.

**Build failed sa Actions**
- Tingnan ang logs. Karaniwan: outdated Flutter plugin version. I-update ang `pubspec.yaml` at i-run ulit.

## Notes

- Hindi naka-commit ang `ios/` folder — ginagawa ito ng workflow sa macOS runner. Kaya kung magbabago ka ng permissions, i-edit ang `Add iOS permissions` step sa `.github/workflows/ios.yml`.
- Ang app ay gumagamit ng **HTTP (cleartext)** papuntang ESP32 — pinayagan ito sa Info.plist via `NSAllowsArbitraryLoads`.
- Ang Apple Developer Program ($99/year) ay kailangan lang kung gusto mong ilagay sa **App Store** o **TestFlight**. Para sa personal sideload, libre ang lahat.

---

Ginawa para kay idol — personal use. 🚀
