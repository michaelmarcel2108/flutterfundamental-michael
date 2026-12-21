# Course Explorer v2 — Flutter UI & State Management

Proyek praktikum Pemrograman Mobile (TRPL Undiksha) oleh **Michael Marcel Hartono (`2455011003`)**.

## Arsitektur & Arah Dependency (Pertemuan 6)

```text
Screen / Widget → Provider → Repository → Service / Data Source → JSON Asset
```

### Tanggung Jawab Setiap Folder (`lib/`)

| Folder | Tanggung Jawab |
| :--- | :--- |
| `lib/models/` | Model data type-safe (`Course`) lengkap dengan `Course.fromJson()`. |
| `lib/services/` | Akses sumber data (`CourseService` membaca `assets/data/student_data.json` dan `jsonDecode`). Tidak mengimpor widget/UI. |
| `lib/repositories/` | Abstraksi data (`CourseRepository`) antara Provider dan Service agar sumber data mudah diganti ke REST API/DB lokal. |
| `lib/providers/` | State holder berbasis `ChangeNotifier` (`CourseProvider`) untuk state async (`initial`/`loading`/`success`/`error`) dan shared `favorites`. Tidak menyimpan `BuildContext`. |
| `lib/screens/` | Halaman utama **Course Explorer v2** (`HomeScreen`, `CoursesScreen`, `FavoritesScreen`, `CourseDetailScreen`, `CourseExplorerV2Shell`) serta `StateLabScreen` (Tahap 1–7 & Debugging Tahap 15). |
| `lib/widgets/` | Komponen UI reusable (`CourseV2Card`, `IdentityBanner`, `ExplorerCourseCard`, `AppDrawer`). |
| `lib/constants/` | Konstanta identitas mahasiswa dan data fallback. |
| `lib/pages/` | Arsip halaman praktikum pertemuan sebelumnya (Tahap 1–16). |

## Menjalankan Pengujian

```bash
flutter analyze
flutter test
```
