# BTVG:Core branding — v1.0.011

- Product name: **BTVG:Core**
- Publisher label: **BTVG95**
- Primary look: deep blue gradient with cyan highlights and white text.
- Typography: **Inter** throughout the app and setup wizard.
- Full-screen welcome/loading view: supported by the UI design; it must not trap keyboard users.
- Signing: code signing is optional for this trial. Without a trusted certificate, Windows may show an unsigned-app warning.

## Shared stylesheet

Use `btvg-core-theme.css` as the shared theme for the app and installer wizard. It defines Inter-first typography, palette tokens, cards, buttons and focus styling.

The stylesheet currently loads Inter from Google Fonts. For offline installers and reproducible builds, bundle the Inter font files in the application resources and replace the remote font import with local `@font-face` declarations. Keep the font license alongside the bundled files.

## Integration note

This repository's current README describes a native C++ Windows shell and a planned cross-platform roadmap. This branding folder supplies shared styling tokens; it does not by itself integrate a stylesheet into a native C++ window or create platform installers. The UI code must load/use these tokens in its actual toolkit.
