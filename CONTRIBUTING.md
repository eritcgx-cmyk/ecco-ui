# Contributing to Ecco UI

Thank you for your interest in contributing! Since Ecco UI is a protected library, public contributions are focused on theme customization and issue reports.

---

## 🐛 Reporting Bugs & Feature Requests

- Please use the GitHub Issues page to report bugs or request features.
- Provide a clear, minimal Luau script showing how to reproduce the issue.
- Mention your executor and environment setup (e.g. Volt, Wave, Delta).

---

## 🎨 Creating & Submitting Themes

Ecco UI supports dynamic JSON themes. To contribute a theme:
1. Create a JSON file in the `/themes` format:
   ```json
   {
     "Background": [R, G, B],
     "Surface": [R, G, B],
     "SurfaceLight": [R, G, B],
     "SurfaceLighter": [R, G, B],
     "Text": [R, G, B],
     "SubText": [R, G, B],
     "Stroke": [R, G, B],
     "Success": [R, G, B],
     "Warning": [R, G, B],
     "Error": [R, G, B],
     "ShadowTransparency": 0.5
   }
   ```
2. Submit a Pull Request adding your theme to the `/themes` directory.

---

## 💻 Code Style & Development

For developers working on core modules:
- Keep all widgets and styles decoupled under `/src`.
- Ensure all reserved layouts (Home, Movement, Settings) remain strictly protected by read-only proxies and parentage guards.
- Run `node build.js` to compile the single-file distribution, followed by `node obfuscate.js` to build the protected payload.
