<p align="center">
  <img src="assets/icon/app_icon.png" width="110" alt="Usama Sarsari App Icon" />
</p>

<h1 align="center">محمد اسامہ سَرسَری — Usama Sarsari Android App</h1>

<p align="center">
  <a href="https://github.com/adrees20222/UsamaSarsari-App/actions/workflows/ci.yml"><img src="https://github.com/adrees20222/UsamaSarsari-App/actions/workflows/ci.yml/badge.svg" alt="Flutter CI" /></a>
  <a href="https://github.com/adrees20222/UsamaSarsari-App/releases"><img src="https://img.shields.io/github/v/release/adrees20222/UsamaSarsari-App?color=0D9488" alt="Latest Release" /></a>
  <img src="https://img.shields.io/badge/Flutter-3.44.9-02569B?logo=flutter" alt="Flutter" />
  <img src="https://img.shields.io/badge/Platform-Android-3DDC84?logo=android" alt="Android" />
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="License: MIT" /></a>
</p>

A **tools-first, offline-capable native Android application** built with **Flutter & Material 3** for **[usamasarsari.com](https://usamasarsari.com/)**. Designed for fast, zero-lag Urdu RTL reading and interactive Arabic/Urdu learning without WebView wrappers for core features.

---

## Key Features

### 1. Native Interactive Tools (`ٹولز`)
- **علم الصرف ٹول (Sarf Tool):** Full Arabic morphology engine with 35 gardans, 45 abwab, 13 haft aqsaam, diacritic (`اعراب`) toggle, 29 offline Sarf rules, and Sigha finder (`صیغہ پوچھیں`).
- **اردو برقی قاعدہ (Urdu Barqi Qaida):** 55 Urdu letters & digraphs across 10 color-coded families, positional filters (`شروع میں`, `درمیان میں`, `آخر میں`, `سب`), 635 word cards, and click audio feedback.
- **ایک ہزار عربی مادے (1,000 Arabic Root Words):** Searchable catalog of 1,000 Arabic trilateral roots & 2,232 derived Urdu words, interactive flashcard mode, one-tap copy, and Almaany dictionary links.
- **حساب کتاب ٹول (Hisab Kitab):** Offline-first ledger (لینے ہیں / دینے ہیں), inventory (سامان), cashbook (نقدی), and automatic 2.5% Zakat calculator with local persistence and summary sharing.
- **زنبیل ٹول (Zambeel):** Multi-chapter Urdu/Arabic writing studio with local auto-save, live Nastaliq preview (`:` heading highlighting), word/character counter, and export/share.

### 2. Complete Portal & Native Reader (`ہوم`, `کتب و دیوان`, `مزید`)
- **Daily Highlights:** Quranic Word of the Day (`لغت القرآن`) and Urdu/4-Language Word of the Day (`چار لغات`).
- **Library & Reader:** 80 books (`تصانیفِ سَرسَری`), 133 poems (`دیوانِ سَرسَری`), 497 Quranic entries, and 1,424 four-language entries with a native Urdu Reader (live font-size slider, Light/Sepia/Dark themes, bookmarking, and Share).
- **100% In-App Experience:** Native **تعارف** (About), **تعاون** (Donate with one-tap copy), and **پرائیویسی پالیسی** (Bilingual Policies), plus an embedded in-app viewer (`InAppWebScreen`) for authenticated/dynamic pages.
- **Zero-Lag Typography:** Bundled `Jameel Noori Nastaleeq`, `Mehr Nastaliq`, and `Al-Qalam` `.ttf` fonts with offline-first JSON caching and silent background sync.
- **In-App OTA Updates:** Semantic version checker via the central Cloudflare Worker proxy (`?app=usama`) with progress bar download and `open_filex` package installer launch.

---

## Project Structure

```text
lib/
├── core/
│   ├── data/        # Offline-first repository (bundled JSON + Dio background sync)
│   ├── models/      # Typed models (Books, Poems, Roots, Quran/4-Language dicts)
│   ├── settings/    # Riverpod + SharedPreferences (Theme, Font, Bookmarks)
│   ├── theme/       # Material 3 Light / Dark / Sepia + Nastaliq typography
│   ├── update/      # Cloudflare Worker OTA updater + progress dialog
│   └── widgets/     # InAppWebScreen for dynamic/authenticated web pages
└── features/
    ├── home/        # Word of the Day, quick tools, guided wizard, portal sections
    ├── library/     # Books, Diwan-e-Sarsari, Lughat-ul-Quran, Chaar Lughaat, Reader
    ├── more/        # Settings, About, Donate, Policies, Likes
    ├── search/      # Unified global search across tools, roots, books, poems
    └── tools/       # Sarf Tool, Urdu Barqi Qaida, Arabic Roots, Hisab Kitab, Zambeel
```

---

## Getting Started

```bash
git clone https://github.com/adrees20222/UsamaSarsari-App.git
cd UsamaSarsari-App
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

---

## Contributing & License

- See [CONTRIBUTING.md](CONTRIBUTING.md) for setup and PR guidelines, and [SECURITY.md](SECURITY.md) for vulnerability reporting.
- App source code is licensed under the [MIT License](LICENSE). All educational and literary content belongs to **Muhammad Usama Sarsari** ([usamasarsari.com](https://usamasarsari.com/)).
