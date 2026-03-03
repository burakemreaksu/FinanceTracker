# Finance Tracker

Finasn & Harcama takip uygulaması. ASP.NET Core 8 Web API ve Flutter ile geliştirilmiştir.







## Kurulum ve Çalıştırma

### Gereksinimler

- .NET 8 SDK
- PostgreSQL 15
- Flutter 3.x

---

### Backend (API)

1. **Yapılandırma dosyasını oluşturun:**

   `FinanceTracker.API/` dizininde `appsettings.json` dosyasını `appsettings.Example.json`'dan kopyalayın ve kendi değerlerinizi girin:

   ```json
   {
     "ConnectionStrings": {
       "DefaultConnection": "Host=localhost;Port=5432;Database=financetracker;Username=postgres;Password=YOUR_PASSWORD"
     },
     "Jwt": {
       "SecretKey": "EN_AZ_32_KARAKTER_GIZLI_ANAHTAR",
       "Issuer": "FinanceTracker",
       "Audience": "FinanceTrackerUsers",
       "AccessTokenMinutes": 15,
       "RefreshTokenDays": 7
     }
   }
   ```

2. **Veritabanını oluşturun ve migration uygulayın:**

   ```bash
   cd FinanceTracker.API
   dotnet ef database update
   ```

3. **API'yi çalıştırın:**

   ```bash
   dotnet run
   ```

   API varsayılan olarak `http://localhost:5005` adresinde çalışır.
   Swagger UI: `http://localhost:5005/swagger`

---

### Flutter Uygulaması

1. **Bağımlılıkları yükleyin:**

   ```bash
   cd finance_tracker_app
   flutter pub get
   ```

2. **Sunucu adresini yapılandırın:**

   `lib/core/constants.dart` dosyasındaki `baseUrl` değerini ortamınıza göre ayarlayın:

   ```dart
   // Android emülatör için:
   static const String baseUrl = "http://10.0.2.2:5005";

   // Fiziksel cihaz için (bilgisayarınızın yerel IP'si):
   static const String baseUrl = "http://192.168.x.x:5005";
   ```

3. **Uygulamayı çalıştırın:**

   ```bash
   flutter run
   ```

---



## Mimari Kararlar

Proje, katmanlı bir mimari (Layered Architecture) üzerine inşa edilmiştir:

```
Controller → Service → Repository → EF Core → PostgreSQL
```

- Controller: HTTP'yi parse eder, servis çağırır, HTTP yanıtı döner. İş mantığı içermez.
- Service: İş mantığını barındırır; yetkilendirme kontrolleri, veri doğrulama ve işlem koordinasyonu burada yapılır.
- Repository: Veritabanı erişim katmanı; EF Core sorgularını izole eder.

Bu yaklaşım sayesinde servisler birbirinden bağımsız test edilebilir ve repository implementasyonu değiştirilebilir. 

Flutter tarafında Riverpod state management tercih edilmiştir. `FutureProvider.autoDispose.family` sayesinde ekran kapatıldığında provider temizlenir; bu, raporlar ve bütçe durumu gibi verilerin ekrana her dönüşte güncel gelmesini sağlar.

---

## Neden DB Transaction?
Para transferi iki hesabın bakiyesini ve iki işlem kaydını (transfer_out / transfer_in) aynı anda günceller.
Bakiye düşüldükten sonra bir hata oluşursa diğer hesap güncellenmez ve para kaybolur.
DB transaction atomicity garantisi verir.


## Bakiye Tutarsızlığı Riski

İşlem silindiğinde: Gelir ise bakiyeden düşülür, gider ise bakiyeye eklenir. Transfer silindiğinde yalnızca tek kayıt silmek yetmez; çift kayıt birlikte silinmeli ve her iki hesabın bakiyesi aynı anda geri alınmalıdır. Bu da tek bir DB transaction içinde yapılır. Böylece silme işlemi de atomik olur, hiç gerçekleşmemiş gibi davranır.

İşlem güncellendiğinde: Önce eski etkisi tersine uygulanır. Sonra yeni tutar uygulanır. Yine aynı transaction içinde yapılır.

---

## En Zor Teknik Karar

1. Transfer Silme — IsOutgoing Flag
Transfer iki ayrı DB kaydı oluşturuyor. Birini silince bakiye tutarsız kalıyor. Önce note içindeki → ve ← karakterine bakarak çözdüm ama bu kırılgandı. IsOutgoing flag'i ekleyerek yön bilgisini güvenilir şekilde sakladım.

2. İşlem Güncelleme — Bakiye Geri Alma
Güncelleme sırasında sadece yeni değeri uygulamak yetmiyor.
Önce eski etkiyi geri almak, sonra yeni etkiyi uygulamak gerekiyor.
İkisi de aynı DB transaction'ında olmalı.

3. Flutter Interceptor — Sonsuz Döngü Önlemi
401 alınca refresh endpoint'ini çağırıp aynı isteği tekrarlayan
interceptor yazdım. Refresh isteğini de ana Dio instance'ı ile
gönderirsem sonsuz döngüye girer. Ayrı Dio() instance'ı ile çözdüm.

Ve dahası...

## Daha Fazla Zamanla Yapılacaklar



1. Profil güncelleme ve benzeri Flutter eksiklikleri: Backend `/users/me` PATCH endpoint'i hazır; mobil tarafta profil ekranı eklenebilirdi. Ayrıyeten zamanımın yetmediği bi kaç düzenleme ve daha kullanışlı göze hitap eden bir uygulama arayüzü


2. Birim ve entegrasyon testleri: Service katmanı için xUnit testleri, Flutter tarafı için widget testleri yazılabilirdi.

3. Push bildirimleri: Bütçe limit aşımında bildirim gönderme özelliği eklenebilirdi.

4. Docker Compose ile tam deployment yapılabilir, projeye uygun bir admin paneli kurgulanabilir ve ayrıca bir admin paneli yazmak..

Ve dahası...



