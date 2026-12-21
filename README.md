# Course Data Manager — Pertemuan 6 & 7

Proyek praktikum Pemrograman Mobile (TRPL Undiksha) oleh **Michael Marcel Hartono (`2455011003`)**.

Pengembangan dari **Course Explorer v2 (Pertemuan 6)** menjadi **Course Data Manager (Pertemuan 7)** dengan dukungan CRUD terstruktur, `http` REST API client, `supabase_flutter` database client, dan mode simulasi lokal tanpa credential.

## Arsitektur & Arah Dependency

```text
Screen / Widget -> CourseProvider -> CourseRepository -> CourseDataSource
                                                           ├── CourseLocalService (default offline)
                                                           ├── CourseApiService (HTTP REST)
                                                           └── CourseSupabaseService (PostgreSQL Supabase)
```

Pemilihan sumber data aktif dilakukan **hanya di `lib/main.dart`** melalui `--dart-define=DATA_SOURCE=...`.

## Endpoint REST & Struktur JSON (Tahap 1)

| Method | Endpoint | Status Code | Keterangan |
| :--- | :--- | :--- | :--- |
| `GET` | `/courses` | `200 OK` | Membaca daftar seluruh course |
| `POST` | `/courses` | `201 Created` | Membuat resource course baru |
| `PUT` | `/courses/{id}` | `200 OK` | Memperbarui resource course berdasarkan `id` |
| `DELETE` | `/courses/{id}` | `200` / `204` | Menghapus resource course berdasarkan `id` |

Contoh JSON:
```json
{
  "id": 1,
  "code": "MOB01",
  "title": "Git & GitHub",
  "credits": 2,
  "status": "done"
}
```

## Schema Database Supabase (Tahap 11)

SQL lengkap tersedia di [`supabase/schema.sql`](supabase/schema.sql) (tabel `public.courses` dengan kolom `id`, `code`, `title`, `credits`, `status`, `created_at`, `CHECK` constraint status, seed data awal, dan catatan RLS policy untuk lab).

## Cara Menjalankan

```bash
# 1. Default offline / simulasi REST lokal (tanpa credential)
flutter run

# 2. Mode REST API
flutter run --dart-define=DATA_SOURCE=api --dart-define=API_BASE_URL=https://example.com

# 3. Mode Supabase (JANGAN gunakan service_role key!)
flutter run --dart-define=DATA_SOURCE=supabase --dart-define=SUPABASE_URL=https://xxx.supabase.co --dart-define=SUPABASE_ANON_KEY=eyJ...
```

## Tanggung Jawab Folder (`lib/`)

| Folder | Tanggung Jawab |
| :--- | :--- |
| `lib/config/` | Konfigurasi environment `--dart-define` (`AppConfig`) tanpa secret hardcoded. |
| `lib/models/` | Model `Course` (`id`, `code`, `title`, `credits`, `status`) dengan `fromJson()` / `toJson()`. |
| `lib/services/` | Kontrak `CourseDataSource` serta implementasi `CourseApiService`, `CourseSupabaseService`, dan `CourseLocalService`. |
| `lib/repositories/` | Abstraksi `CourseRepository` yang hanya bergantung pada `CourseDataSource`. |
| `lib/providers/` | `CourseProvider` (`ChangeNotifier`) untuk CRUD, state `initial`/`loading`/`success`/`empty`/`error`, `isSaving` lock, dan shared `favorites`. |
| `lib/screens/` | `CourseExplorerV2Shell`, `HomeScreen`, `CoursesScreen`, `FavoritesScreen`, `CourseDetailScreen`, `CourseFormPage`, dan `StateLabScreen`. |
| `lib/widgets/` | Komponen reusable: `CourseV2Card`, `ErrorView`, `IdentityBanner`, dan `AppDrawer`. |

## Catatan Keamanan
- Tidak ada `service_role` key, password, private key, atau `.env` berisi secret di repository.
- Validasi UI bukan pengganti validasi & RLS/authorization di sisi backend.
- Mode default memakai `CourseLocalService` karena project Supabase latihan belum dihubungkan credentialnya.

## Pengujian

```bash
flutter analyze
flutter test
```
