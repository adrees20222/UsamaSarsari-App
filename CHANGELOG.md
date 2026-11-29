# Changelog

All notable changes to this project are documented in this file.

## [1.0.2] - 2026-11-29
### Fixed
- Fixed `علم الصرف ٹول` (Sarf Tool) `get_templates` parsing to handle the server's `Map` response keyed by gardan name.
- Improved `صیغہ پوچھیں` (`search_sigha`) results formatting with `word_ar`, `sigha_name`, `gardan`, `bab`, `root`, and `meaning`.

## [1.0.1] - 2026-11-29
### Added
- Native **علم الصرف ٹول** (35 gardans, 45 abwab, 13 haft aqsaam, 29 offline rules, Sigha search).
- Custom teal-to-indigo book & qalam Android adaptive launcher icon.
- Native **تعارف** (About), **تعاون** (Donate), and **پرائیویسی پالیسی** (Policies) screens.
- In-app `InAppWebScreen` (`webview_flutter`) so all remaining dynamic/authenticated links open inside the app.

## [1.0.0] - 2026-11-29
### Added
- Initial native Flutter Android app for `usamasarsari.com`.
- Tools-first hub (`اردو برقی قاعدہ`, `ایک ہزار عربی مادے`, `حساب کتاب ٹول`, `زنبیل ٹول`).
- Complete portal (`ہوم`, `کتب و دیوان`, `مزید`, Global Search) with bundled Nastaliq fonts and offline-first JSON caching.
- Semantic version in-app updater via Cloudflare Worker (`?app=usama`) and `open_filex`.
