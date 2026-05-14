# CAP Egitim Teknolojileri

CAP Egitim; kurum sahibi, ogretmen, ogrenci ve veli rolleri icin hazirlanmis Flutter tabanli egitim yonetim uygulamasidir. Proje mobil uygulama, web/PWA metadata ve lokal demo backend'i icerir.

## Ozellikler

- Rol bazli login ve panel deneyimi
- Kurum sahibi icin satis, finans, ekip ve performans paneli
- Ogretmen icin ders, ogrenci, odev, yoklama ve rapor akisi
- Ogrenci icin program, hedef ve deneme analizi
- Veli icin rapor, odeme ve mesaj paneli
- Demo modda ogretmen yoklama bildiriminin veli paneline dusmesi
- Release modda demo hesap kartinin varsayilan kapali olmasi
- Android/iOS icin magazaya uygun paket kimligi ve ikon seti

## Calistirma

```bash
flutter pub get
flutter run
```

Lokal demo backend:

```bash
node backend/server.js
```

Debug modda API adresi varsayilan olarak `http://127.0.0.1:4000` olur. Release modda varsayilan adres `https://api.capegitim.com` olarak ayarlandi; gercek ortam icin dart define kullanin.

```bash
flutter run --dart-define=CAP_API_BASE_URL=https://api.capegitim.com
```

## Demo modu

Debug ve test buildlerinde demo modu aciktir. Release buildlerde varsayilan kapali gelir.

Demo modunu release ic test veya magazaya inceleme build'i icin acmak gerekirse:

```bash
flutter build appbundle --release --dart-define=CAP_API_BASE_URL=https://api.capegitim.com --dart-define=CAP_DEMO_MODE=true
```

Demo hesaplari:

| Rol | Kullanici adi | Sifre |
| --- | --- | --- |
| Kurum Sahibi | sahip@capdemo.com | Sahip2026 |
| Ogretmen | ogretmen@capdemo.com | Ogretmen2026 |
| Ogrenci | ogrenci@capdemo.com | Ogrenci2026 |
| Veli | veli@capdemo.com | Veli2026 |

## Kontrol

```bash
flutter analyze
flutter test
node --test backend/server.test.js
```

## Android release

1. Upload keystore olusturun.
2. `android/key.properties.example` dosyasini `android/key.properties` olarak kopyalayip gercek degerlerle doldurun.
3. Release build alin:

```bash
flutter build appbundle --release --dart-define=CAP_API_BASE_URL=https://api.capegitim.com
```

## iOS release

Xcode'da Apple Developer Team ve provisioning ayarlarini tamamladiktan sonra:

```bash
flutter build ipa --release --dart-define=CAP_API_BASE_URL=https://api.capegitim.com
```

## Magaza dokumanlari

- `docs/store-readiness.md`
- `docs/privacy-policy.md`
- `docs/terms-of-use.md`
- `docs/google-play-data-safety.md`
- `docs/store-listing.md`

## Onemli not

Kod ve build hazirligi yerelde tamamlanabilir; fakat magaza gonderimi icin gercek production API, Apple/Google gelistirici hesabi, imza anahtarlari, gizlilik politikasi URL'i ve calisan review hesabi dis kaynak olarak tamamlanmalidir.
