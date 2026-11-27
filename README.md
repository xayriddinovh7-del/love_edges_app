# love_edges

Rasmdan (`assets/love.jpg`) Canny chekkalarini ajratib, ularni tasodifiy tartibda
uchqunlar bilan chizadigan Flutter animatsiyasi. Python/pygame/OpenCV kodining
to'liq Flutter varianti (tashqi paket kerak emas).

## Ishga tushirish

```bash
cd love_edges
flutter create --project-name love_edges .   # android/ios/web papkalarini yaratadi
flutter pub get
flutter run
```

`flutter create .` mavjud `lib/main.dart` va `pubspec.yaml` fayllarini o'zgartirmaydi.
Agar `test/widget_test.dart` paydo bo'lib xato bersa, uni o'chirib tashlang.

## O'z rasmingiz

`assets/love.jpg` ni o'zingiznikiga almashtiring (nomi shunday qolsin).
Hozirgi rasm faqat namuna (yurak).

## Sozlamalar (`lib/main.dart` boshida)

| Nom | Ma'nosi |
| --- | --- |
| `bg` | fon rangi (8, 5, 15) |
| `kWait`, `kDraw`, `kText`, `kFinal` | 3 / 10 / 3 / 3 soniya |
| `kW`, `kH` | virtual maydon 720 x 1280 |
| `kOy` | rasmning yuqoridan joylashuvi (205) |
| `palette` | uchqun ranglari |
| `kQuote` | iqtibos matni |

Canny chegaralari (65 va 150) `_edgePoints` ichida: `low`, `high`.

Ekranga bossangiz, animatsiya boshidan boshlanadi.
