# clover_payments

[![pub.dev](https://img.shields.io/pub/v/clover_payments.svg)](https://pub.dev/packages/clover_payments)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

Flutter plugin for **Clover POS terminals** — credit, debit, and PIX payments, custom image printing, receipt print callbacks, and merchant CNPJ retrieval (Brazil).

> **Disclaimer:** This is an independent, community-maintained open-source project. It is **not affiliated with, endorsed by, or supported by** Clover Network, Fiserv, Caixa Econômica Federal, First Data, or any of their partners or subsidiaries. Use at your own risk.

---

## Platform Support

| Android | iOS |
|---------|-----|
| ✅      | ❌  |

Android only. Clover terminals run Android.

---

## Requirements

- Clover POS device (minSdk 21 / Android 5+)
- [Clover Developer Dashboard](https://sandbox.dev.clover.com) account to obtain a **RAID** (Remote Application ID)
- **SiTef Sales App** installed on the terminal for PIX payments

---

## Installation

```yaml
dependencies:
  clover_payments: ^0.1.0
```

---

## Quick Start

### 1. Retrieve merchant info (no RAID needed)

Call `getBootstrapInfo()` at any time — even before `initialize()`.

```dart
final info = await CloverPayments.instance.getBootstrapInfo();

print(info.cnpj);              // "12345678000199"
print(info.merchant?.name);    // "Minha Loja"
print(info.device?.serial);    // "C123ABC456"
print(info.isComplete);        // true when both merchant and device loaded
```

### 2. Initialize

Call once before processing payments, passing your RAID.

```dart
await CloverPayments.instance.initialize(
  remoteApplicationId: 'YOUR_RAID_HERE',
);
```

### 3. Listen to device events

```dart
CloverPayments.instance.deviceEvents.listen((event) {
  switch (event.type) {
    case DeviceEventType.ready:
      print('Terminal ready');
    case DeviceEventType.disconnected:
      print('Terminal disconnected');
    case DeviceEventType.error:
      print('Error: ${event.message}');
    default:
      break;
  }
});
```

### 4. Process a payment

```dart
try {
  final result = await CloverPayments.instance.sale(
    PaymentRequest(
      type: PaymentType.credit,   // .debit or .pix
      amountCents: 1000,          // R$10,00 in centavos
      externalId: 'your-uuid',    // idempotency key
    ),
  );

  if (result.success) {
    print('Approved! Auth: ${result.cardTransaction?.authCode}');
    print('Last 4: ${result.cardTransaction?.last4}');
  } else {
    print('Declined: ${result.reason}');
  }
} on CloverException catch (e) {
  print('Error (${e.code}): ${e.message}');
}
```

### 5. Print a widget

Render any Flutter widget to PNG bytes and send it to the terminal printer.

```dart
// Wrap the widget you want to print with a GlobalKey
final repaintKey = GlobalKey();

// ...in your widget tree:
// RepaintBoundary(key: repaintKey, child: MyReceiptWidget())

// Capture and print:
final boundary = repaintKey.currentContext!.findRenderObject()
    as RenderRepaintBoundary;
final image = await boundary.toImage(pixelRatio: 2.0);
final byteData = await image.toByteData(format: ImageByteFormat.png);
final bytes = byteData!.buffer.asUint8List();

await CloverPayments.instance.printImage(bytes);
```

### 6. Listen to print events

```dart
CloverPayments.instance.printEvents.listen((event) {
  print('Print: ${event.type} — paymentId: ${event.payment?.paymentId}');
});
```

### 7. Dispose

```dart
await CloverPayments.instance.dispose();
```

---

## API Reference

### `CloverPayments.instance`

| Method / Property | Description |
|---|---|
| `getBootstrapInfo()` | Merchant CNPJ, name, and device serial. Safe before `initialize()`. |
| `initialize({remoteApplicationId})` | Connects the Payment Connector. Required before payments. |
| `sale(PaymentRequest)` | Processes a credit, debit, or PIX payment. |
| `printImage(Uint8List bytes)` | Sends PNG/JPEG bytes to the terminal printer. |
| `deviceEvents` → `Stream<DeviceEvent>` | Terminal lifecycle events. |
| `printEvents` → `Stream<PrintEvent>` | Receipt print callbacks. |
| `dispose()` | Disconnects and releases resources. |

---

### `PaymentRequest`

| Field | Type | Description |
|---|---|---|
| `type` | `PaymentType` | `.credit`, `.debit`, or `.pix` |
| `amountCents` | `int` | Amount in centavos (R$10,00 = `1000`) |
| `externalId` | `String` | Idempotency key — use a UUID |
| `description` | `String?` | Optional description (shown in PIX flow) |

### `PaymentResult`

| Field | Type | Description |
|---|---|---|
| `success` | `bool` | Whether the transaction was approved |
| `reason` | `String?` | `APPROVED`, `DECLINED`, `CANCEL`, etc. |
| `amountCents` | `int?` | Confirmed amount charged |
| `cardTransaction` | `CardTransaction?` | Card details (null for PIX) |

### `BootstrapInfo`

| Field / Getter | Description |
|---|---|
| `cnpj` | Shortcut for `merchant?.taxId` |
| `merchant` | `MerchantInfo` with `name`, `taxId`, `currency`, `phone`, `address` |
| `device` | `DeviceInfo` with `serial`, `uuid`, `model`, `productCategory` |
| `isComplete` | `true` when both merchant and device loaded |

---

## Error Handling

All errors are thrown as `CloverException`:

```dart
} on CloverException catch (e) {
  switch (e.code) {
    case CloverException.notInitialized:
      // Call initialize() first
    case CloverException.deviceNotConnected:
      // Wait for DeviceEventType.ready
    case CloverException.pixIntentNotFound:
      // SiTef Sales App not installed
    case CloverException.invalidAmount:
      // amountCents must be > 0
    case CloverException.bootstrapFailed:
      // Terminal not activated (CloverAccount returns null)
  }
}
```

| Code | Meaning |
|---|---|
| `NOT_INITIALIZED` | `sale()` called before `initialize()` |
| `INVALID_AMOUNT` | `amountCents <= 0` |
| `BOOTSTRAP_FAILED` | Terminal not activated (`CloverAccount` returns null) |
| `DEVICE_NOT_CONNECTED` | Payment Connector not ready |
| `PIX_INTENT_NOT_FOUND` | SiTef Sales App not installed |
| `PAYMENT_FAILED` | Transaction returned `success: false` |
| `PLATFORM_EXCEPTION` | Wrapped `PlatformException` from Android |

---

## PIX Integration

PIX payments are routed through the **SiTef Sales App** via Android Intent (`CloverSiTef_TransacaoAC`, transaction code `122`). The app must be installed on the Clover terminal from the Clover App Market.

Credit and debit payments use the Clover **Payment Connector** directly and do not require SiTef.

---

## Brazil-Specific Notes

- **Amounts** are always in **centavos** (R$10,00 = `1000`)
- **CNPJ** (`taxId`) field location varies by Clover tenant. The plugin tries three known paths automatically: `merchant.taxId` → `federalTaxNumber` → `properties.taxId`
- **RAID** is generated in the [Clover Developer Dashboard](https://docs.clover.com/dev/docs/create-your-remote-app-id)
- The terminal must be **activated by the acquirer** (Caixa, FirstData, etc.) before `getBootstrapInfo()` will return data

---

## Contributing

Contributions are welcome! Please open an issue or pull request on [GitHub](https://github.com/lipecosta00/clover_payments).

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/my-feature`)
3. Run tests (`flutter test`)
4. Submit a pull request

---

## License

MIT — see [LICENSE](LICENSE).
