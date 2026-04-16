# Veri Donusumu

YOK Atlas Excel exportunu uygulamanin `assets/data/programs.json` formatina cevirmek icin:

```powershell
& 'C:\Users\rumey\AppData\Local\Programs\Python\Python314\python.exe' .\scripts\yokatlas_to_programs.py --input .\yokatlas_export_sorted.xlsx --output .\assets\data\programs.json
```

Notlar:

- Script `Lisans` ve `Onlisans` sayfalarini birlikte okur.
- `TBS (Ek)` alanlarini kullanmaz.
- Excelde puan turu olmadigi icin `field` alani varsayilan olarak `Bilinmiyor` yazilir.
- `Kontenjan 2025` gibi `20+1+0+1+0` formatlari toplanarak tek sayiya cevrilir.
- `Yerlesen 2025` gibi `22(21+0+0+1+0)` formatlarinda distaki toplam sayi kullanilir.
