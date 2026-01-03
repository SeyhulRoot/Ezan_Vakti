# 🕌 Ezan Vakti Pro - Flutter & AI

![Flutter](https://img.shields.io/badge/Flutter-3.10.4%2B-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.0%2B-0175C2?logo=dart)
![Riverpod](https://img.shields.io/badge/State_Management-Riverpod-purple)
![Gemini AI](https://img.shields.io/badge/AI-Gemini-8E75B2)

**Ezan Vakti Pro**, modern tasarımı yapay zeka teknolojisiyle birleştiren, kullanıcı dostu bir dini asistan uygulamasıdır. Klasik namaz vakti uygulamalarının ötesine geçerek, kullanıcılara dini konularda yapay zeka destekli soru-cevap imkanı ve interaktif bilgi yarışmaları sunar.

## 📱 Ekran Görüntüleri

| Ana Ekran (Vakitler) | Bilgi Yarışması (AI) | Soru & Cevap (AI Chat) |
|:--------------------:|:--------------------:|:----------------------:|
| <img src="Home.png" width="250" /> | <img src="quiz.png" width="250" /> | <img src="Ai.png" width="250" /> |
## ✨ Özellikler

* **📍 Otomatik Konum Algılama:** Bulunduğunuz şehri `geolocator` ile otomatik tespit eder.
* **⏳ Geri Sayım Sayacı:** Bir sonraki vakte kalan süreyi şık ve animasyonlu bir arayüzle gösterir.
* **🧠 Yapay Zeka Destekli Yarışma:** Google Gemini API kullanılarak her seferinde benzersiz dini bilgi soruları üretilir.
* **💬 Dini Soru-Cevap Botu:** Merak ettiğiniz dini soruları sorabileceğiniz AI destekli sohbet ekranı.
* **📖 Günün İçeriği:** Her gün değişen Ayet ve Hadis kartları.
* **🎨 Modern Tasarım:** "Emerald" renk paleti, Karanlık/Aydınlık mod desteği ve akıcı animasyonlar (`flutter_animate`).
* **⚡ Performanslı:** `Flutter Riverpod` ile güçlü durum yönetimi.

## 🛠 Kullanılan Teknolojiler

Bu proje aşağıdaki paketler ve teknolojiler kullanılarak geliştirilmiştir:

* **[Flutter](https://flutter.dev/):** Cross-platform UI Toolkit.
* **[Flutter Riverpod](https://riverpod.dev/):** State Management (Durum Yönetimi).
* **[Google Generative AI](https://pub.dev/packages/google_generative_ai):** Gemini API entegrasyonu (Soru-Cevap ve Quiz için).
* **[Geolocator](https://pub.dev/packages/geolocator):** Konum servisleri.
* **[Shared Preferences](https://pub.dev/packages/shared_preferences):** Yerel veri saklama.
* **[Flutter Animate](https://pub.dev/packages/flutter_animate):** UI animasyonları.
* **[Google Fonts](https://pub.dev/packages/google_fonts):** Tipografi (Outfit font ailesi).

## 🚀 Kurulum ve Çalıştırma

Projeyi yerel ortamınızda çalıştırmak için aşağıdaki adımları izleyin.

### 1. Projeyi Klonlayın
```bash
git clone [https://github.com/KULLANICI_ADINIZ/ezan_vakti_flutter.git](https://github.com/KULLANICI_ADINIZ/ezan_vakti_flutter.git)
cd ezan_vakti_flutter