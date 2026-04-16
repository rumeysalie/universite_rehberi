# Universite Rehberi

Flutter ile gelistirilmis, universite ve bolum arama, favori listesi olusturma, program karsilastirma ve YKS odakli tercih planlama deneyimi sunan bir mobil uygulama.

## Ozellikler

- Universite, bolum ve sehir bazli arama
- Program detaylarini inceleme
- Favorilere ekleme ve favori listesini yerel olarak saklama
- Birden fazla programi karsilastirma
- Tercih listesi olusturma akisi
- YKS netlerine gore yaklasik puan ve basari sirasi hesaplama
- Firebase tabanli giris ve kayit altyapisi

## Teknolojiler

- Flutter
- Dart
- Firebase Core
- Firebase Auth
- Cloud Firestore
- Shared Preferences

## Proje Yapisi

- `lib/`: Uygulama ekranlari, servisler, modeller ve repository katmani
- `assets/data/programs.json`: Uygulamanin kullandigi program verisi
- `scripts/`: YOK Atlas export verisini JSON formatina ceviren araclar
- `test/`: Widget ve servis testleri

## Kurulum

1. Flutter bagimliliklarini yukleyin:

```powershell
flutter pub get
```

2. Firebase kullanacaksaniz kendi `google-services.json` dosyanizi ekleyin:

```text
android/app/google-services.json
```

3. Uygulamayi calistirin:

```powershell
flutter run
```

## Firebase Notu

`android/app/google-services.json` dosyasi repoya dahil edilmez. Public repoda kendi Firebase projenize ait dosyayi paylasmamak daha dogrudur. Uygulamayi kendi ortaminda calistiracak kisi bu dosyayi kendi Firebase projesinden uretmelidir.

## Veri Guncelleme

YOK Atlas export dosyasini uygulamanin kullandigi JSON formatina cevirmek icin:

```powershell
& 'C:\Users\rumey\AppData\Local\Programs\Python\Python314\python.exe' .\scripts\yokatlas_to_programs.py --input .\yokatlas_export_sorted.xlsx --output .\assets\data\programs.json
```

Ek bilgiler icin [scripts/README.md](scripts/README.md) dosyasina bakin.

## Gelistirme

Analiz calistirmak icin:

```powershell
flutter analyze
```

Testleri calistirmak icin:

```powershell
flutter test
```
