
## Architecture Genel Yapı

Bu projede daha önce de çalıştığım katmanlı mimariyi (Layered Architecture) tercih ettim.

```
Controller → Service → Repository → EF Core → PostgreSQL
```


- Controller: HTTP'yi parse eder, servis çağırır, HTTP yanıtı döner. İş mantığı içermez.
- Service: İş mantığını barındırır; yetkilendirme kontrolleri, veri doğrulama ve işlem koordinasyonu burada yapılır.
- Repository: Veritabanı erişim katmanı; EF Core sorgularını izole eder.

Bu yaklaşım sayesinde servisler birbirinden bağımsız test edilebilir ve repository implementasyonu değiştirilebilir. Finans uygulamalarında iş kuralları (bakiye tutarlılığı, yetkilendirme kontrolleri, transfer atomikliği) karmaşıklaşıyor. Bu kuralları Service katmanında toplamak hem test edilebilirliği artırıyor hem de Controller'ı şişirmiyor.

Ayrıca 10 günlük kısıtlı sürede Clean Architecture gibi mimarilerin getirdiği ekstra soyutlama katmanları (Use Cases, Domain Events vb.) 
geliştirme hızını düşürürdü.

Birde daha önce deneyimlediğim  bir yapıda
ilerlemek, kısıtlı sürede mimari kararlar yerine iş mantığına odaklanmamı sağladı.


