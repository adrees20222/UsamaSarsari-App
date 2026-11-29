# Security Policy

## Reporting a Vulnerability
If you discover a security issue in **UsamaSarsari-App**, please report it responsibly by opening a private security advisory on GitHub or emailing `usamasarsari786@gmail.com`.

## Security Practices
- This app contains **zero hardcoded API tokens or GitHub secrets**.
- In-app updates are routed through a public read-only Cloudflare Worker proxy (`https://app-updater.adrees-saleem20222.workers.dev/?app=usama`).
- Local user data (Hisab Kitab entries, Zambeel chapters, bookmarks) is stored strictly on-device.
