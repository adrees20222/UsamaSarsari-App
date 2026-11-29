# محمد اسامہ سَرسَری — Usama Sarsari Android App

[![Flutter](https://img.shields.io/badge/Flutter-3.44.9-02569B?logo=flutter)](https://flutter.dev)
[![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android)](https://developer.android.com)
[![Version](https://img.shields.io/badge/Release-v1.0.0-0D9488)](https://github.com/adrees20222/UsamaSarsari-App/releases)

A **tools-first, offline-capable native Android application** built with **Flutter & Material 3** for **[usamasarsari.com](https://usamasarsari.com/)**. Designed for fast, zero-lag Urdu RTL reading and interactive learning without WebView wrappers.

---

## Key Features

### 1. Native Interactive Tools (`ٹولز`)
- **اردو برقی قاعدہ (Urdu Barqi Qaida):** 55 Urdu letters & digraphs across 10 color-coded families, positional filters (`شروع میں`, `درمیان میں`, `آخر میں`, `سب`), 635 word cards, and click audio feedback.
- **ایک ہزار عربی مادے (1,000 Arabic Root Words):** Searchable catalog of 1,000 Arabic trilateral roots & 2,232 derived Urdu words, interactive flashcard mode, one-tap copy, and Almaany dictionary links.
- **حساب کتاب ٹول (Hisab Kitab):** Offline-first ledger (لینے ہیں / دینے ہیں), inventory (سامان), cashbook (نقدی), and automatic 2.5% Zakat calculator with local persistence and summary sharing.
- **زنبیل ٹول (Zambeel):** Multi-chapter Urdu/Arabic writing studio with local auto-save, live Nastaliq preview (`:` heading highlighting), word/character counter, and export/share.

### 2. Complete Portal & Native Reader (`ہوم`, `کتب و دیوان`, `مزید`)
- **Daily Highlights:** Quranic Word of the Day (`لغت القرآن`) and Urdu/4-Language Word of the Day (`چار لغات`).
- **Library & Reader:** 80 books (`تصانیفِ سَرسَری`), 133 poems (`دیوانِ سَرسَری`), 497 Quranic entries, and 1,424 four-language entries with a native Urdu Reader (live font-size slider, Light/Sepia/Dark themes, bookmarking, and Share).
- **Zero-Lag Typography:** Bundled `Jameel Noori Nastaleeq`, `Mehr Nastaliq`, and `Al-Qalam` `.ttf` fonts with offline-first JSON caching and silent background sync.
- **In-App Updates:** Semantic version update checker backed by the central Cloudflare Worker proxy (`?app=usama`) with progress bar download and in-place Android Package Installer launch.

---

## Tech Stack

- **Framework:** Flutter (Dart 3.12+) & Material 3
- **State Management:** `flutter_riverpod`
- **Networking & Storage:** `dio`, `shared_preferences`
- **System & Media:** `audioplayers`, `share_plus`, `url_launcher`, `package_info_plus`, `path_provider`, `open_filex`

---

## Getting Started

```bash
git clone https://github.com/adrees20222/UsamaSarsari-App.git
cd UsamaSarsari-App
flutter pub get
flutter test
flutter build apk --release
```

---

## Content Attribution

All educational, literary, and Islamic content belongs to **Muhammad Usama Sarsari** ([usamasarsari.com](https://usamasarsari.com/)) and is presented under the site's open non-altered republication permission with attribution.
