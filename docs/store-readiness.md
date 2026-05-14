# CAP Egitim Store Readiness

Son kontrol tarihi: 2026-05-14

## Durum

Uygulama teknik olarak mağaza hazırlığına yaklaştırıldı: paket kimliği, release imza akışı, üretim/demo ayrımı, ikonlar, web metadata ve gizlilik dokümanları eklendi. Kod analiz ve testlerden geçmelidir.

## 2026 mağaza gereksinimi notları

- Google Play yeni uygulama ve güncellemelerde Android 15 / API 35 veya üzerini hedeflemeyi istiyor; Android build `targetSdk = 35` olarak ayarlandı.
- Apple, 28 Nisan 2026 itibarıyla App Store Connect'e yüklenen iOS/iPadOS uygulamalarının Xcode 26 ve iOS/iPadOS 26 SDK veya üzeriyle build edilmesini istiyor. Bu Windows ortamında doğrulanamaz; macOS/Xcode 26 ile ayrıca arşiv doğrulaması yapılmalıdır.

## Kapanan teknik eksikler

- Android `applicationId` ve namespace `com.capegitim.app` olarak değiştirildi.
- iOS bundle id `com.capegitim.app` olarak değiştirildi.
- Android release build debug imza kullanmıyor; `android/key.properties` ile upload key bekliyor.
- Release build için demo hesap kartı varsayılan olarak kapatıldı.
- Üretim API adresi `--dart-define=CAP_API_BASE_URL=...` ile yönetilebilir hale getirildi.
- Android release build'e `INTERNET` izni eklendi ve cleartext trafik kapatıldı.
- Debug/profile buildlerde localhost backend için cleartext açık bırakıldı.
- Varsayılan Flutter ikonları CAP markalı ikonlarla değiştirildi.
- PWA manifest, web title ve app açıklaması ürünleştirildi.
- Gizlilik politikası, kullanım şartları, data safety taslağı ve mağaza listeleme metinleri eklendi.

## Mağazaya göndermeden önce dışarıdan tamamlanması gerekenler

- Gerçek production API URL'i belirlenmeli ve HTTPS sertifikası aktif olmalı.
- Google Play upload keystore üretilmeli ve `android/key.properties` yerelde doldurulmalı.
- Apple Developer Team seçilmeli, signing/provisioning Xcode üzerinden yapılmalı.
- Gizlilik politikası herkese açık bir HTTPS URL'de yayınlanmalı.
- App Store Review / Google Play review için çalışan test hesabı mağaza panelindeki review notes alanına girilmeli.
- Uygulamada ödeme akışı gerçek para alacaksa sağlayıcı, fatura ve iade süreçleri ayrıca hukuki olarak doğrulanmalı.
- CAP marka adı, logo ve içeriklerin kullanım hakları doğrulanmalı.

## Android release komutu

```bash
flutter build appbundle --release --dart-define=CAP_API_BASE_URL=https://api.capegitim.com
```

Demo/review build gerekiyorsa yalnızca iç test veya mağaza inceleme notları için:

```bash
flutter build appbundle --release --dart-define=CAP_API_BASE_URL=https://api.capegitim.com --dart-define=CAP_DEMO_MODE=true
```

## iOS release komutu

```bash
flutter build ipa --release --dart-define=CAP_API_BASE_URL=https://api.capegitim.com
```

## Android imza dosyası

1. `android/key.properties.example` dosyasını `android/key.properties` olarak kopyalayın.
2. `storeFile`, `storePassword`, `keyAlias`, `keyPassword` alanlarını kendi upload key bilgileriyle doldurun.
3. `android/key.properties` ve `.jks/.keystore` dosyalarını repoya koymayın.

## Minimum kalite kapısı

```bash
flutter pub get
flutter analyze
flutter test
node --test backend/server.test.js
flutter build appbundle --release --dart-define=CAP_API_BASE_URL=https://api.capegitim.com
```

## Kalan ürün riskleri

- Mevcut backend demo/mock seviyesinde; production için kimlik doğrulama, yetkilendirme, audit log, yedekleme ve izleme gerekir.
- Uygulama birçok paneli statik/demo veriyle gösteriyor; mağaza açıklamasında demo olmayan özellikler gerçek çalışmıyorsa reddedilme veya kullanıcı güveni riski doğar.
- Öğrenci/veli verileri hassas sayılabileceği için KVKK aydınlatma metni, açık rıza akışı ve kurum sözleşmeleri ayrıca hazırlanmalıdır.
