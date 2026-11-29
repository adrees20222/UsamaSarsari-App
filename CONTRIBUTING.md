# Contributing to UsamaSarsari-App

Thank you for your interest in improving the **محمد اسامہ سَرسَری** Android app!

## Development Setup
1. Install **Flutter 3.44+** and **Android Studio**.
2. Clone the repository and install dependencies:
   ```bash
   git clone https://github.com/adrees20222/UsamaSarsari-App.git
   cd UsamaSarsari-App
   flutter pub get
   ```
3. Verify code quality and tests before submitting a Pull Request:
   ```bash
   flutter analyze
   flutter test
   ```

## Guidelines
- Keep **RTL Urdu layout** and Nastaliq line-height (`1.8`–`2.05`) intact so diacritics do not clip.
- Never commit API keys, tokens, or `.jks` keystore files.
- Use `flutter_riverpod` for shared state and keep features modular under `lib/features/`.
