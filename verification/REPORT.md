# STRIDE storefront audit and verification

26 December 2026 · Windows · Flutter 3.50.1 · Dart 3.14.0 · working tree based on `ac72071`

## Findings and changes

| Area | Finding and change |
| --- | --- |
| Inventory | After a successful empty API response, a subsequent failed refresh used to restore eight demo shoes. The provider now retains its last successful inventory, including an empty list. Retry can repopulate it. |
| Saved pairs | A saved snapshot could offer obsolete sizes after the live catalog removed a shoe. Shoppers can still open the saved product. The size choices and add action now follow current availability, and a restock enables size selection again. |
| Catalog | A genuinely empty collection now offers a refresh. A search with no matches offers to clear filters. A failed request exposes a retry action. |
| Bag and checkout | Opening a product from a bag row now carries its photo through the Hero transition and Back returns to the bag. Multi-quantity rows show the line total. The bag and checkout share one $20.90 shipping rate. Checkout remains an order review with payment-unavailable messaging. |
| Visual design | The charcoal and lime home page has a featured-position indicator. The catalog, details and saved screens use tonal photo surfaces, stronger caption hierarchy and consistent section headings. Saved pairs shows a count. The profile shows whether an email is saved and provides identifiable account destinations. |
| Motion and layout | Product cards respond to press and hover. The bag badge animates when its count changes. Grid entrances travel seven pixels and stagger by 30 ms per column. Empty states use a short entrance and skeletons follow the product tile shape. Large text switches bag and detail columns to a vertical layout. |
| Existing integrations | Reviewed Flutter routes and screens, widgets, data models, state, persistence, HTTP GET/POST, platform runners, web bootstrap, assets and QA tooling. Removed two unused screen callback parameters. The legacy data accessors and image aliases still support the existing data model. |

## Verified shopping behavior

- Flutter analysis passed. All **29 automated tests** passed. A local HTTP server exercised catalog GET/POST, empty inventory, HTTP 503 and a successful retry. An open saved product lost its active size on removal and required a fresh selection after restock.
- Chrome exercised search, combined filters, reset, product zoom, size selection, saving, quantity changes, removal cancellation and confirmation. Reload preserved the saved pair and bag. Two $168.75 pairs plus $20.90 shipping displayed **$358.40**. Flutter tests covered both price sort directions and confirmed that reviewing checkout created no order.
- Profile tests exercised an invalid email, saving a valid address, loading it from device preferences and clearing it. The persistence suite also exercised malformed local records and historical orders and notifications.
- Browser screenshots used a device scale factor of one. Chrome checked horizontal overflow at each size below, and opened the category drawer at 844 × 390 in landscape. Flutter layout tests also covered 375, 1024 and 1920 pixels. A 320-pixel widget test used 200% text through bag and checkout.
- Chrome exercised Tab and Enter, touch navigation, forward/back and laptop hover. The reduced-motion test compared screenshots before and after pointer movement. The Hero widget test checked image bounds during the flight. WebKit 27.2 used the iPhone 13 viewport, touch input and reduced motion for a complete shopping and checkout-reload flow.

## Release and device coverage

The production build passed with `flutter build web --wasm --release --no-web-resources-cdn --no-pub`. The output in `build/web` includes Wasm, the JavaScript fallback and local rendering assets. Browser checks ran against that release with the bundled catalog. API failure and recovery used controlled responses in the Flutter suite.

Flutter Doctor detected Chrome, Edge and Windows. The Android SDK, an attached Android device and an emulator were unavailable. Xcode and the iOS simulator require macOS. Flutter widget tests covered Android system Back, iOS edge-swipe Back and native onboarding. Native binaries, device GPU presentation, TalkBack and VoiceOver still need hardware or simulator verification. Android release packaging still uses the template application ID and debug signing. Payment processing and order fulfilment require a merchant backend.

## Performance and accessibility

Lighthouse ran against the local release in headless Chrome with fresh browser sessions and simulated throttling. Each audit used the same-origin `version.json` as its blank starting page. The reports measure the home page; browser shopping tests waited for Flutter's first frame and usable controls.

| Profile and run | Performance | Accessibility | Best practices | SEO | Speed index | Total blocking time | Layout shift |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Mobile 1 | 76 | 100 | 81 | 100 | 5.3 s | 840 ms | 0 |
| [Mobile 2](lighthouse-mobile.html) | 72 | 100 | 81 | 100 | 5.6 s | 1,110 ms | 0 |
| Desktop 1 | 98 | 100 | 81 | 100 | 1.6 s | 80 ms | 0 |
| [Desktop 2](lighthouse-desktop.html) | 98 | 100 | 81 | 100 | 1.5 s | 20 ms | 0 |

The final-build mobile scores were below the previous report's 95. Startup under simulated mobile throttling remains the main performance gap. The first run transferred 2.85 MB, including 1.54 MB for the Flutter renderer and 0.90 MB for the application Wasm. The reports flag the runtime's use of the deprecated Chromium API `Intl.v8BreakIterator`. The initial HTML can supply Lighthouse's largest contentful paint before the Flutter controls become usable.

During an 800 ms laptop product transition, Chrome recorded 48 frame-clock intervals. The median was 16.66 ms, the 95th percentile was 16.88 ms and none exceeded 50 ms. That sample was close to a 60 Hz frame cadence. Hardware presentation and sustained scrolling on phones require a device trace.

## Screenshots

| Device | Capture |
| --- | --- |
| Small phone | [320 × 568](after/small-phone.png) |
| Mobile | [390 × 844](after/mobile.png) |
| Tablet | [768 × 1024](after/tablet.png) |
| Laptop | [1280 × 720](after/laptop.png) |
| Desktop | [1440 × 900](after/desktop.png) · [checkout](after/checkout.png) |
| Ultrawide | [2560 × 1080](after/ultrawide.png) |

The shopping flow also captured the [catalog on mobile](after/catalog-mobile.png), [product details](after/details.png), [saved pairs](after/saved.png), [bag](after/bag.png) and [profile](after/profile.png).

## Reproduction

Run the following from the project root with the Flutter SDK and dependencies installed.

```powershell
flutter analyze --no-pub
flutter test --no-pub
flutter build web --wasm --release --no-web-resources-cdn --no-pub
node tool/preview.mjs
```

In a second shell, set `CHROME_PATH` to Chrome. The scripts use Puppeteer Core, Playwright Core with its WebKit binary, and Lighthouse. External module entry points can be supplied with `PUPPETEER_ENTRY`, `PLAYWRIGHT_ENTRY` and `LIGHTHOUSE_ENTRY`. The preview defaults to port 8432. This run used port 8453 through `PORT` on the preview and `STRIDE_URL` on the verification scripts.

```powershell
node tool/browser_qa.mjs after
node tool/webkit_qa.mjs
node tool/lighthouse_qa.mjs
```
