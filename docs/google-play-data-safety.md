# Google Play Data Safety Taslağı

Bu dosya Google Play Console Data safety formunu doldurmak için teknik hazırlık notudur.

## Toplanabilecek veri türleri

- Kişisel bilgiler: ad, e-posta, kullanıcı rolü.
- Eğitim bilgileri: yoklama, ödev, sınav/deneme, hedef ve rapor verileri.
- Finansal bilgiler: ödeme durumu, tutar, ödeme bağlantısı referansı.
- Mesajlar: kurum, öğretmen, veli ve öğrenci iletişim içerikleri.
- Uygulama etkinliği: bildirim, giriş, hata ve güvenlik kayıtları.
- Cihaz veya diğer kimlikler: uygulama sürümü, cihaz tipi, teknik tanılama bilgileri.

## Kullanım amaçları

- Uygulama işlevselliği
- Hesap yönetimi
- Güvenlik ve dolandırıcılık önleme
- Analitik ve performans izleme
- Kurum/veli bilgilendirmesi

## Paylaşım

Veriler; barındırma, ödeme, bildirim, hata izleme ve yasal gereklilik sağlayıcılarıyla hizmetin çalışması için paylaşılabilir. Reklam satışı veya veri satışı varsayılmamıştır.

## Güvenlik uygulamaları

- Üretimde HTTPS API zorunlu.
- Şifre cihazda saklanmaz.
- Hassas öğrenci/veri erişimi role göre sınırlandırılmalıdır.
- Üretim backend tarafında audit log ve erişim kontrolü zorunlu olmalıdır.

## Kullanıcı silme talebi

Mağaza yayını öncesi herkese açık hesap/veri silme talep kanalı eklenmelidir: örnek `https://capegitim.com/account-deletion`.
