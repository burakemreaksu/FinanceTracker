# API Specification

Swagger üzerinden api dökümantasyonunu test edebilir ve canlı görebilirsiniz.
Swagger UI: `http://localhost:5005/swagger`


Base URL: `http://localhost:5005`
Auth: `Authorization: Bearer <access_token>`

---

Auth
| Method | Endpoint | Açıklama | Auth |
|---|---|---|---|
| POST | /auth/register | Yeni kullanıcı kaydı | Hayır |
| POST | /auth/login | Kullanıcı girişi | Hayır |
| POST | /auth/refresh | Access token yenileme | Hayır |

Users
| Method | Endpoint | Açıklama | Auth |
|---|---|---|---|
| GET | /users/me | Profil bilgilerini getir | Evet |
| PATCH | /users/me | Ad, para birimi veya şifre güncelle | Evet |

Accounts
| Method | Endpoint | Açıklama | Auth |
|---|---|---|---|
| GET | /accounts | Hesap listesi | Evet |
| POST | /accounts | Hesap oluştur | Evet |
| PATCH | /accounts/{id} | Hesap güncelle | Evet |
| DELETE | /accounts/{id} | Hesap sil (soft delete) | Evet |

Transactions
| Method | Endpoint | Açıklama | Auth |
|---|---|---|---|
| GET | /transactions | İşlem listesi (filtreli, cursor pagination) | Evet |
| POST | /transactions | İşlem oluştur (income/expense) | Evet |
| POST | /transactions/transfer | İki hesap arası transfer | Evet |
| PATCH | /transactions/{id} | İşlem güncelle | Evet |
| DELETE | /transactions/{id} | İşlem sil | Evet |

Categories
| Method | Endpoint | Açıklama | Auth |
|---|---|---|---|
| GET | /categories | Kategori listesi | Evet |
| POST | /categories | Kategori oluştur | Evet |
| PATCH | /categories/{id} | Kategori güncelle | Evet |
| DELETE | /categories/{id} | Kategori sil (sistem kategorileri silinemez) | Evet |

Budgets
| Method | Endpoint | Açıklama | Auth |
|---|---|---|---|
| GET | /budgets | Bütçe listesi | Evet |
| POST | /budgets | Bütçe oluştur | Evet |
| GET | /budgets/{id}/status | Bütçe durumu (harcanan/kalan) | Evet |
| DELETE | /budgets/{id} | Bütçe sil | Evet |

Reports
| Method | Endpoint | Açıklama | Auth |
|---|---|---|---|
| GET | /reports/monthly | Aylık gelir/gider özeti | Evet |
| GET | /reports/category | Kategori bazlı harcama dağılımı | Evet |
| GET | /reports/trend | Aylık harcama trendi | Evet |
