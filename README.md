# Taskio

Android ve iOS için Flutter ile yazılmış bir görev / yapılacaklar uygulaması. Liste, tablo (sürükle-bırak) ve takvim görünümü, Türkçe ve İngilizce dil desteği, karanlık mod ve yerel bildirimler içerir.

## Ne yapıyor?

- **Ana ekran:** Görevleri liste halinde gösterir. Üstte toplam / tamamlanan / bekleyen / gecikmiş sayıları, hemen altında hızlı ekle alanı ve arama çubuğu var.
- **Görünüm seçenekleri:** Liste (sekme ile Tümü / Bekleyen / Devam eden / Tamamlanan), Günüm (bugüne tarih atanmış görevler), Tablo (Bekleyen – Devam eden – Tamamlanan sütunları, sürükle-bırak), Takvim (ay görünümü, güne tıklayınca o günün görevleri).
- **Görev detayı:** Başlık, açıklama, kategori, etiketler, öncelik (Yüksek / Orta / Düşük), bitiş tarihi/saati, tekrarlayan görev ve tahmini süre. Düzenleme ve silme ekrandan yapılabiliyor.
- **Hızlı ekle:** Ana ekrandaki alana “başlık, tarih, #etiket” gibi yazıp Enter ile görev eklenebiliyor; basit bir metin ayrıştırıcı var.
- **Dil:** Uygulama dili Ayarlar’dan Türkçe veya İngilizce seçilebiliyor. Arayüz metinleri, örnek kategoriler (İş, Kişisel, Sağlık) ve etiketler bu dillere göre gösteriliyor. Takvim ay ve gün adları da seçilen dile göre (Türkçe için intl ile).
- **Tema:** Açık ve koyu tema; tercih ayarlarda saklanıyor.
- **Bildirimler:** Bitiş tarihi ve saati olan görevler için yerel hatırlatma zamanlanıyor (flutter_local_notifications).
- **Veri:** Tüm veri cihazda SharedPreferences ile tutuluyor. Ayarlardan JSON yedek alıp geri yükleme (içe aktar) var; tamamen çevrimdışı çalışır.

## Proje yapısı

```
lib/
├── constants/       # app_colors, app_theme
├── l10n/             # app_strings (TR/EN metinler)
├── models/           # task.dart (görev modeli)
├── providers/        # task_provider (state, filtreler, CRUD, örnek veri)
├── screens/          # home_screen, add_task_screen, task_details_screen, settings_screen, splash_screen
├── services/         # notification_service
├── utils/            # adaptive_ui, page_transitions, task_parser, neumorphism
├── widgets/          # task_card, stats_card, search_bar, filter_chip, app_icon
└── main.dart
```

- **State:** Provider + ChangeNotifier. TaskProvider görev listesi, arama, durum filtresi, tema ve dil tercihini yönetiyor.
- **Takvim:** table_calendar; locale için intl ile `initializeDateFormatting('tr_TR')` ve `'en'` main’de çağrılıyor.
- **Liste animasyonları:** flutter_staggered_animations. Kaydırılabilir satırlarda tamamla/sil için flutter_slidable kullanılıyor.

## Gereksinimler ve çalıştırma

- Flutter SDK (ör. 3.8+), Dart 3.8+
- Android için: Android SDK; iOS için: Xcode ve simulator/cihaz

```bash
git clone <repo-url>
cd taskio
flutter pub get
flutter run
```

Release APK: `flutter build apk --release`  
Release iOS: `flutter build ios --release`

## Kullanılan paketler (özet)

- provider (state)
- shared_preferences (yerel saklama)
- table_calendar, intl (takvim ve tarih yerelleştirme)
- flutter_local_notifications, timezone (bildirimler)
- flutter_slidable (liste satırında aksiyonlar)
- flutter_staggered_animations (liste giriş animasyonları)
- share_plus, path_provider, file_picker (yedekleme / paylaşım)
- confetti, shimmer (tamamlandığında konfeti, boş liste shimmer)

## Lisans

MIT (veya projede belirtilen lisans dosyasına göre).
