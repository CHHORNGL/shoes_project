# STRIDE storefront audit and verification

Verified on 25 December 2026 with Flutter 3.50.1 and Dart 3.14.0 on Windows. Work continued from commit `0e61604`. The production web build uses local rendering assets, the bundled eight-shoe catalog and device-local preferences.

## Findings and fixes

- A live catalog refresh could remove the selected size while leaving the add-to-bag action enabled. Product details now clear the invalid selection. A regression test replaces the inventory while the page is open.
- Desktop Lighthouse detected a clipped 12-pixel target on product captions. Each card now has one product action spanning its image and caption, with the category and price exposed to assistive technology. Saving a pair remains a separate action.
- Pointer movement used to rebuild the entire featured shoe widget tree. Only the parallax offset now listens to pointer updates. The initial lift settles, and the carousel waits for shopper input.
- The local release preview now negotiates Brotli or gzip, shares in-flight compression across requests, and revalidates unchanged assets with ETags. HTTP checks covered both encodings, identity transfer and 304 responses.
- The existing architecture separates catalog API access, catalog state, persisted shopping state and presentation. The earlier upgrade updated HTTP and Provider, retained the shared-preferences keys and replaced local order confirmation with an order review. This pass added no application dependencies.

## Shopping, input and layout

| Check | Evidence |
| --- | --- |
| Discovery | Search and category navigation, combined size filters, empty results and reset in Chrome. Flutter tests verified ascending and descending price order. |
| Product and bag | Chrome opened a featured shoe, zoomed and reset the image, selected size 40, saved the pair, added it, changed quantity, and tested both cancel and confirm on removal. |
| Checkout | Two Nike Air Max pairs at $168.75 plus $20.90 shipping displayed **$358.40**. Reload retained the quantity and saved pair. The checkout showed payment unavailable. Existing order history remained readable. |
| Keyboard and touch | Tab reached the collection action and Enter opened it. Keyboard search and touch drawer navigation passed in portrait and landscape. |
| Responsive layout | Browser checks used 390 × 844, 768 × 1024, 1280 × 720, 1440 × 900 and 844 × 390. Flutter layout tests covered widths from 320 to 1920 pixels, including a 320-pixel phone at 200% text size. |
| Motion | Widget tests checked the intermediate product-image flight and its final bounds. A laptop browser check compared the hero image before and after pointer movement. Parallax changed its pixels under normal motion and left them identical under reduced motion. Both settings supported forward and back navigation. |

## Build and platform verification

- WebKit 27.2 on Windows passed a touch shopping flow using its iPhone 13 viewport and reduced-motion setting. The test opened a running shoe, verified that adding it required a size, saved the pair, added it to the bag, opened checkout and reloaded with the bag count intact.
- During one 800 ms laptop product-navigation sample in headless Chrome, the browser frame clock produced 191 intervals. The median was 4.16 ms, the 95th percentile was 4.37 ms, and none exceeded 50 ms. This measures browser scheduling during that interaction. Device GPU presentation requires hardware profiling.
- Flutter static analysis and the complete 24-test suite passed. The suite includes request and response handling against a local HTTP test server, stored-record recovery, native onboarding, iOS edge-swipe back and Android system back.
- The release build passed with `flutter build web --wasm --release --no-web-resources-cdn --no-pub`. The output in `build/web` includes WebAssembly and JavaScript fallback builds.
- `flutter build apk --release --no-pub` stopped because the Android SDK is missing. No Android device or emulator was attached. Windows has no Xcode or iOS simulator. Native binary execution, device GPU frame pacing, VoiceOver and TalkBack remain unverified. Android release packaging also still uses the template application ID and debug signing configuration.
- Payment capture and fulfilment require a merchant backend. No payment transaction or live merchant endpoint was exercised.

## Lighthouse

Lighthouse 13.8.0 audited the home page in Chrome 159 using its mobile and desktop presets with simulated throttling. The preview served the production build on loopback. The same-origin `version.json` document was the blank starting page so Chrome could record the navigation across the storefront's isolation boundary.

| Profile | Performance | Accessibility | Best practices | SEO | Speed index | Total blocking time | Layout shift |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| [Mobile audit](lighthouse-mobile.html) | 95 | 100 | 81 | 100 | 5.0 s | 120 ms | 0 |
| [Desktop audit](lighthouse-desktop.html) | 99 | 100 | 81 | 100 | 1.2 s | 0 ms | 0 |

Both final runs passed the touch-target audit. The remaining best-practices finding is the Flutter web runtime's use of Chromium's deprecated `Intl.v8BreakIterator`. Mobile loaded approximately 2.7 MiB. Its largest-contentful-paint reading includes the HTML startup surface, so the browser tests waited for Flutter's own first-frame marker and usable shopping controls. Two earlier mobile runs on the preceding build scored 76 and 79 for performance. These are local lab measurements and startup timing varied across runs.

## Visual evidence

| View | Before | After |
| --- | --- | --- |
| Desktop | [1440 × 900](before/desktop.png) | [1440 × 900](after/desktop.png) |
| Tablet | [768 × 1024](before/tablet.png) | [768 × 1024](after/tablet.png) |
| Mobile | [390 × 844](before/mobile.png) | [390 × 844](after/mobile.png) |
| Laptop | | [1280 × 720](after/laptop.png) |
| Checkout | | [Desktop order review](after/checkout.png) |

The paired home screenshots use the same viewport and a device scale factor of one. The baseline was captured from `3ead890`.

## Reproduction

Serve the release with `node tool/preview.mjs`. Run `node tool/browser_qa.mjs after` with `CHROME_PATH` set to Chrome. The script accepts an existing Puppeteer module via `PUPPETEER_ENTRY`. The WebKit check uses `node tool/webkit_qa.mjs` and accepts an existing Playwright module via `PLAYWRIGHT_ENTRY`.
