# STRIDE footwear store

STRIDE is a responsive Flutter storefront for the existing Phnom Penh shoe catalog. Web visitors can browse immediately. New native users can complete or skip the three-step introduction. Returning users open the storefront directly.

## Local preview

Use Flutter 3.47 or later with Dart 3.13 or later. The verified toolchain is Flutter 3.50.1 and Dart 3.14.0.

```powershell
cd D:\year4\own\shoe
flutter pub get
flutter run -d chrome
```

To serve the optimized release with Node.js, run the following commands and open http://127.0.0.1:8432. The preview binds to loopback, sends compressed assets, and serves WebAssembly with its required MIME type.

```powershell
flutter build web --wasm --release --no-web-resources-cdn
node tool/preview.mjs
```

## Catalog and checkout

Release builds start with the eight products in `lib/data/shoe_data.dart`. Supply an absolute catalog API base URL at build or run time to load live inventory.

```powershell
flutter run -d chrome --dart-define=SHOE_API_URL=http://localhost:3000
```

The client reads `GET /shoes` and retains the existing `POST /shoes` integration. A configured API can return bundled image paths or image URLs. Configure the API and image host to allow the storefront origin when serving them from another domain. Debug builds targeting Android default to `http://10.0.2.2:3000`.

Bags, saved pairs, profiles, existing orders and notifications use the original device-local preference keys. A profile stores an email address on the device. Checkout displays the existing shipping charge and order total. Accepting payments and fulfilling orders require a merchant backend and verified payment confirmation.

## Verification

```powershell
flutter analyze
flutter test
flutter build web --wasm --release --no-web-resources-cdn
```

See [the audit and verification report](verification/REPORT.md) for browser checks, screenshots and measured performance.
