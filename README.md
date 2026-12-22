# FoodFinder — Project UTS Pemrograman Mobile

Aplikasi mobile Flutter untuk eksplorasi katalog kuliner menggunakan **REST API TheMealDB** dan penyimpanan daftar kuliner favorit, rating, serta catatan pribadi ke **Supabase PostgreSQL**.

- **Nama**: Michael Marcel Hartono
- **NIM**: 2455011003
- **Kelas**: TRPL
- **Tema Project UTS**: FoodFinder (Kuliner & Catatan Resep)
- **Repository GitHub**: https://github.com/michaelmarcel2108/flutterfundamental-michael

## Fitur Utama
1. **Home / Dashboard (`FoodHomeScreen`)**: Ringkasan jumlah katalog API, kuliner tersimpan, wishlist, dan sudah dicoba, pencarian cepat, chip kategori populer, serta rekomendasi kuliner.
2. **Katalog Kuliner (`FoodCatalogScreen`)**: Mengambil data dari REST API TheMealDB (`GET`), mendukung pencarian kata kunci, filter kategori, `ListView` (layar compact `< 600dp`) dan `GridView` (layar medium/expanded `>= 600dp`), serta loading, empty, dan error + retry state.
3. **Detail Kuliner (`FoodDetailScreen`)**: Menampilkan foto, nama, kategori, asal negara, daftar bahan, dan instruksi memasak melalui passing data constructor, lengkap dengan tombol simpan/edit favorit.
4. **Kuliner Tersimpan (`SavedFoodListScreen`)**: Menampilkan daftar kuliner tersimpan dari database Supabase dengan filter status (`Semua`, `Wishlist`, `Sudah Dicoba`).
5. **Detail Tersimpan (`SavedFoodDetailScreen`)**: Menampilkan rating bintang, status, dan catatan pribadi serta tombol **Edit** dan **Hapus** (dengan `AlertDialog` konfirmasi).
6. **Form Create / Edit (`SavedFoodFormScreen`)**: Form penyimpanan dan pembaruan catatan kuliner dengan validasi input, pilihan status (`wishlist` / `tried`), rating 1–5 bintang, guard `isSaving` anti-submit ganda, dan `SnackBar` feedback.
7. **Profil & Info (`FoodProfileScreen`)**: Identitas mahasiswa, informasi REST API, backend database aktif, dan ringkasan arsitektur aplikasi.

## Tech Stack
- **Flutter & Dart** (Material 3)
- **State Management**: `provider` (`ChangeNotifier`)
- **REST API Client**: `http` (`TheMealDB API`: `https://www.themealdb.com/api/json/v1/1`)
- **Backend & Database**: `supabase_flutter` (PostgreSQL `public.saved_meals` + Row Level Security)

## Struktur Arsitektur
```text
UI (Screens & Reusable Widgets)
  -> FoodProvider (ChangeNotifier)
    -> FoodRepository
      ├── MealApiService (REST API TheMealDB)
      └── SavedMealDataSource
            ├── SavedMealSupabaseService (Supabase PostgreSQL)
            └── SavedMealLocalService (Simulasi in-memory untuk testing)
```

Folder `lib/`:
- `lib/config/` — Konfigurasi environment `--dart-define` (`AppConfig`).
- `lib/models/` — Model `Meal`, `MealCategory`, dan `SavedMeal`.
- `lib/services/` — `MealApiService`, `SavedMealDataSource`, `SavedMealSupabaseService`, `SavedMealLocalService`.
- `lib/repositories/` — `FoodRepository`.
- `lib/providers/` — `FoodProvider`.
- `lib/screens/` — `FoodFinderShell`, `FoodHomeScreen`, `FoodCatalogScreen`, `FoodDetailScreen`, `SavedFoodListScreen`, `SavedFoodDetailScreen`, `SavedFoodFormScreen`, `FoodProfileScreen`.
- `lib/widgets/` — `MealCard`, `SavedMealCard`, `EmptyStateView`, `ErrorView`, `IdentityBanner`.

## Schema Database Supabase
Jalankan [`supabase/uts_foodfinder_schema.sql`](supabase/uts_foodfinder_schema.sql) di SQL Editor Supabase untuk membuat tabel `public.saved_meals`, seed data awal, dan RLS policy praktikum.

## Cara Menjalankan
```bash
flutter pub get

# Menjalankan dengan Supabase default (sesuai AppConfig)
flutter run

# Menjalankan dengan mode simulasi lokal (tanpa koneksi Supabase)
flutter run --dart-define=DATA_SOURCE=local
```

## Pengujian
```bash
flutter analyze
flutter test test/food_finder_test.dart test/widget_test.dart
```
