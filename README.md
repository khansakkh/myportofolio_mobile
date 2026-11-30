# MyPortfolio Mobile

Aplikasi portofolio Flutter milik Khansa Khairunnisa Haikal (2506536465), PBP C. Proyek ini melanjutkan Tutorial 08, Tugas 7, dan Tutorial 09 PBP Gasal 2026/2027.

## Menjalankan aplikasi

1. Pasang Flutter SDK dan ekstensi Flutter/Dart pada IDE.
2. Jalankan `flutter doctor` untuk memeriksa lingkungan pengembangan.
3. Pada root proyek, jalankan `flutter pub get`.
4. Jalankan `flutter run -d chrome`, atau pilih emulator/perangkat melalui `flutter devices` dan `flutter run`.

## Progres

- Tutorial 08: memisahkan bootstrap dan tema pada `lib/main.dart` dari halaman `lib/menu.dart`; membuat InfoCard dan ItemCard serta pesan SnackBar.
- Tugas 7: mengganti profil contoh dengan identitas pribadi dan menambahkan atribut `Color` pada ItemHomepage. Lihat Proyek memakai biru, Tambah Proyek hijau, dan Logout merah. Setiap tombol menampilkan `Kamu telah menekan tombol [Nama Tombol]!`.
- Tutorial 09: drawer Home/Add Project, formulir proyek, dialog hasil input, navigasi tombol Tambah Proyek, dan pemisahan halaman dari widget. Tombol Lihat Proyek dan Logout masih menampilkan SnackBar.

## Tutorial 09

Implementasi mengikuti urutan tutorial:

1. Membuat `LeftDrawer` dengan header My Portfolio dan menu Home/Add Project. Kedua menu menggunakan `Navigator.pushReplacement`.
2. Membuat `ProjectFormPage` sebagai `StatefulWidget` dengan `GlobalKey<FormState>`. Field nama dan deskripsi wajib diisi (spasi saja ditolak); kategori memiliki lima pilihan; teknologi dan tautan opsional.
3. Tombol Save memvalidasi formulir dan menampilkan kelima isian dalam `AlertDialog`. Tombol OK menutup dialog dan mengosongkan input, termasuk mengembalikan kategori ke Web Development. Data belum disimpan ke database.
4. Tombol Tambah Proyek tetap menampilkan SnackBar, kemudian membuka form menggunakan `Navigator.push`, sehingga pengguna dapat kembali ke menu sebelumnya.
5. Memindahkan halaman melalui VS Code ke `lib/screens/` dan memisahkan `ItemCard` ke `lib/widgets/project_card.dart`, lalu menyesuaikan impor. Komponen Material diimpor dari paket `material_ui` sesuai PDF.

| Berkas | Peran |
| --- | --- |
| `lib/main.dart` | Konfigurasi tema dan halaman awal |
| `lib/screens/menu.dart` | Halaman utama, kartu identitas, dan model ItemHomepage |
| `lib/screens/project_form.dart` | Form, validasi, dialog, dan reset |
| `lib/widgets/left_drawer.dart` | Drawer navigasi bersama |
| `lib/widgets/project_card.dart` | Kartu aksi dan navigasi Tambah Proyek |

Pemeriksaan akhir Tutorial 09:

- Format Dart dan `git diff --check`: lulus.
- `flutter analyze --no-pub`: **No issues found**.
- `flutter test --no-pub`: **4 tests passed**.
- `flutter build web --no-pub`: berhasil menghasilkan `build/web`.

## Pemeriksaan

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build web
```

Tes widget memeriksa identitas dan aksi menu pada layar 360 x 640, navigasi push/pushReplacement, validasi input kosong/spasi, isi dialog, serta reset semua field dan kategori setelah OK.

### Tugas 7

1. **Widget tree dan hubungan parent-child**

   Widget tree adalah susunan widget secara hierarkis untuk mendeskripsikan antarmuka. Parent membungkus atau menampung child melalui properti seperti `child`, `children`, `home`, atau `body`. Pada aplikasi ini, `MaterialApp` menampung `MyHomePage`, lalu halaman membangun `Scaffold` dengan `AppBar` dan konten. `Column` menyusun kartu profil serta menu secara vertikal, sedangkan `Row` menyusun tiga InfoCard secara horizontal. Parent meneruskan batas ukuran ke child, child menentukan ukuran dalam batas itu, lalu parent menentukan posisinya. Tree juga menentukan cakupan informasi tema dan lokasi ScaffoldMessenger.

2. **Widget yang digunakan dan fungsinya**

   | Widget | Fungsi dalam proyek |
   | --- | --- |
   | MyApp | Widget stateless akar aplikasi yang membangun MaterialApp. |
   | MaterialApp | Menyiapkan aplikasi Material, tema, dan halaman awal. |
   | MyHomePage | Menyusun halaman utama portofolio tanpa state lokal yang berubah. |
   | Scaffold | Struktur halaman dengan app bar dan body. |
   | AppBar | Menampilkan judul di bagian atas. |
   | Text | Menampilkan judul, profil, label menu, dan pesan. |
   | SingleChildScrollView | Memungkinkan konten halaman digulir bila melebihi tinggi layar. |
   | Padding | Memberi ruang di sekitar konten. |
   | Column | Menyusun beberapa widget secara vertikal. |
   | Row | Menyusun kartu profil secara horizontal. |
   | Expanded | Membagi lebar Row secara merata untuk InfoCard. |
   | InfoCard | Komponen buatan sendiri untuk judul dan isi identitas. |
   | Card | Permukaan kartu profil dengan elevation. |
   | SizedBox | Memberikan jarak antarbagian. |
   | GridView.count | Menyusun tiga aksi dalam grid tiga kolom. |
   | ItemCard | Komponen buatan sendiri untuk satu aksi menu. |
   | Material | Permukaan berwarna yang mendukung efek tinta InkWell. |
   | InkWell | Menangani ketukan pada kartu dan menampilkan efek sentuhan. |
   | Icon | Menampilkan simbol folder, tambah, dan logout. |
   | Flexible | Membatasi teks menu dalam ruang Column yang tersedia. |
   | SnackBar | Menampilkan umpan balik sementara setelah tombol ditekan. |

   `ItemHomepage` merupakan model data, bukan widget. `Theme`, `ScaffoldMessenger`, dan `MediaQuery` menyediakan inherited state dalam tree yang disiapkan framework; kode memakai `Theme.of(context)` serta `ScaffoldMessenger.of(context)` untuk mengaksesnya. `Color`, `TextStyle`, dan `EdgeInsets` adalah konfigurasi, bukan widget.

3. **Fungsi MaterialApp**

   MaterialApp menyediakan konfigurasi tingkat aplikasi seperti tema, judul, halaman awal, navigasi, lokalisasi, serta dukungan komponen Material. Pada proyek ini, `home` menunjuk MyHomePage dan `theme` memakai Material 3 dengan warna dasar indigo. MaterialApp lazim menjadi widget utama yang dikembalikan root widget karena halaman di bawahnya dapat memakai tema dan fasilitas navigasi yang konsisten tanpa mengaturnya berulang kali. Pada proyek ini root yang diberikan ke runApp adalah MyApp, yang kemudian membangun MaterialApp.

4. **StatelessWidget dan StatefulWidget**

   StatelessWidget tidak memiliki objek State untuk menyimpan state lokal yang berubah selama widget hidup. Tampilan berasal dari konfigurasi dan informasi di context. Widget ini tetap dapat dibangun ulang ketika parent atau inherited dependency berubah. StatefulWidget memiliki objek State terpisah; perubahan melalui setState menjadwalkan pembangunan ulang. Gunakan StatelessWidget untuk kartu informasi atau halaman yang datanya tetap seperti menu ini. Gunakan StatefulWidget saat perlu state lokal, misalnya penghitung, pilihan filter, atau status password tersembunyi. Menampilkan SnackBar tidak mengharuskan MyHomePage menjadi StatefulWidget karena state tampilan pesan dikelola ScaffoldMessenger.

5. **BuildContext**

   BuildContext adalah referensi lokasi widget dalam tree. Parameter context di `build(BuildContext context)` dapat digunakan untuk mencari informasi atau layanan dari ancestor yang sesuai. `Theme.of(context).colorScheme.primary` mengambil warna tema untuk AppBar. `ScaffoldMessenger.of(context)` menemukan pengelola SnackBar dan menampilkan pesan aksi. Context harus berada dalam cakupan ancestor yang dibutuhkan; context di atas MaterialApp, misalnya, tidak dapat mengakses fasilitas yang baru dibuat di bawah MaterialApp tersebut. Pada operasi asynchronous, periksa `context.mounted` sebelum memakai context setelah await bila widget mungkin sudah dilepas.

6. **Hot reload, hot restart, dan full restart**

   Hot reload memperbarui kode Dart pada sesi debug dan membangun ulang tampilan sambil mempertahankan State yang sudah ada. Ini cocok untuk iterasi widget, teks, warna, dan layout. Hot restart menjalankan ulang aplikasi Dart, sehingga State hilang dan main serta inisialisasi dijalankan kembali. Perubahan initializer variabel global/static atau logika initState dapat membutuhkan hot restart agar inisialisasi baru berlaku. Perubahan struktur tertentu seperti perubahan enum menjadi class juga tidak didukung hot reload. Full restart menghentikan dan menjalankan ulang proses aplikasi; ini diperlukan untuk perubahan kode native Kotlin/Java/Swift/Objective-C atau konfigurasi platform dan plugin yang memerlukan build ulang. Karena itu, hot reload tidak menggantikan semua jenis restart.

## Bantuan AI

ChatGPT (OpenAI) digunakan untuk membaca checklist tugas, membantu perubahan kode profil dan warna menu, menyusun penjelasan reflektif, serta menjalankan pemeriksaan. Bantuan pada Tutorial 08 mencakup implementasi awal dan dokumentasi. Pada Tugas 7, perubahan berada pada `lib/menu.dart`, tes widget, dan README ini.

Ringkasan prompt yang digunakan: mengerjakan Tugas 7 pada proyek yang sudah ada; mencari folder proyek di laptop; membuat commit bertahap dengan pesan perubahan yang deskriptif; memeriksa hasil dan melakukan merge. Kelas PBP C diberikan langsung oleh pengguna. Identitas contoh Burhan diganti dengan identitas pemilik, dan perubahan warna mengikuti atribut model tanpa percabangan berdasarkan nama tombol.

Keterbatasan: keluaran AI perlu diperiksa terhadap instruksi asli dan hasil alat pemeriksaan. Keberhasilan pemeriksaan lokal tidak membuktikan push GitHub berhasil atau hasil sudah dikumpulkan di SCELE.

## Hasil pemeriksaan Tugas 7

- `dart format --output=none --set-exit-if-changed lib test`: lulus, tidak ada perubahan format.
- `flutter analyze --no-pub`: **No issues found**.
- `git diff --check`: lulus.
- `flutter test --no-pub`: belum dapat memuat test suite karena koneksi WebSocket localhost diblokir lingkungan eksekusi (SocketException 10057); hasil ini tidak membuktikan tes aplikasi lulus atau gagal.
- Build web Tugas 7 belum diverifikasi.

## Tutorial 10

Aplikasi mengambil proyek dari Django melalui `/api/v1/projects/`. Daftar dan detail
proyek dapat dibuka tanpa login. Menu Tambah Proyek meminta login terlebih dahulu,
kemudian mengirim data sesuai field serializer: `title`, `description`, `tech_stack`,
`project_url`, dan `project_image_url`.

Token hanya disimpan selama aplikasi berjalan. Logout memanggil endpoint Django
untuk mencabut token, lalu menghapus sesi lokal meskipun permintaan gagal. Jika POST
menghasilkan 401, aplikasi meminta login ulang dan mempertahankan isian formulir.

### Menjalankan

Siapkan backend dari repositori `myportofolio` yang sudah mendukung Tutorial 10:

```sh
pip install -r requirements.txt
python manage.py migrate
python manage.py runserver
```

Di repositori mobile:

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
```

Untuk emulator Android, cukup `flutter run`; alamat bawaan adalah
`http://10.0.2.2:8000`. Untuk backend yang sudah di-deploy, gunakan
`--dart-define=API_BASE_URL=https://domain-backend` ketika menjalankan atau membangun
aplikasi. Backend yang dipilih harus sudah memiliki endpoint token login dan logout.
Gunakan akun superuser Django untuk menambahkan proyek.

### Pemeriksaan dan CI

```sh
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Workflow `.github/workflows/ci.yml` menjalankan pemeriksaan dan generator model.
Job `build_apk` menunggu job pemeriksaan berhasil, membangun APK release, dan
mengunggahnya sebagai artefak `app-release-apk`. Variabel repositori `API_BASE_URL`
dapat diisi dengan URL backend yang sudah di-deploy; nilai kosong memakai alamat
emulator bawaan. Berkas `*.g.dart` dihasilkan ulang dan tidak masuk commit.

Hasil pemeriksaan lokal Tutorial 10:

- Generator JSON berhasil menghasilkan `project.g.dart`.
- `flutter analyze --no-pub`: tidak ada masalah.
- `dart test test/api_client_test.dart`: 6 tes lolos.
- `flutter build web --no-pub --dart-define=API_BASE_URL=http://localhost:8000`: berhasil.
- Backend Django: 37 tes lolos, termasuk login token, POST proyek, logout, dan CORS.
- Tes widget sudah disesuaikan dengan alur API, tetapi pelaksanaannya terhenti sebelum
  suite dimuat karena lingkungan eksekusi memblokir WebSocket localhost (10057).
  Hasil ini belum membuktikan tes widget lolos; jalankan `flutter test` di lingkungan
  tanpa pembatasan tersebut dan periksa hasil GitHub Actions setelah push.

### Tugas 8

Halaman baru **Tambah Edukasi** ada di `lib/screens/education_form.dart` dan mengikuti model `Education` pada Django: `institution_name`, `degree`, `start_year`, dan `end_year` opsional. Nama institusi dan gelar wajib berisi teks setelah `trim()` dan maksimal 255 karakter. Tahun berupa bilangan empat digit; tahun selesai tidak boleh mendahului tahun mulai. Tahun selesai kosong ditampilkan sebagai “Masih berlangsung”. Formulir ini menampilkan ringkasan lokal sesuai tugas, belum mengirim data edukasi ke backend.

1. **Navigasi.** `Navigator.push()` menambahkan halaman ke stack, sehingga `pop()` dapat menutup halaman tersebut dan kembali ke halaman sebelumnya. `pushReplacement()` mengganti halaman teratas, sehingga halaman yang diganti tidak dapat dibuka kembali lewat tombol Back. `pop()` menghapus route teratas; pada dialog, ini menutup dialog. Kartu Tambah Edukasi memakai `push()`. Opsi Home pada drawer menutup drawer dengan `pop()`, lalu memakai `pushAndRemoveUntil(..., (route) => false)` untuk membuka Home dan membersihkan route sebelumnya. Dengan begitu pengguna tidak kembali ke formulir lama setelah memilih Home.

2. **Struktur halaman.** `Scaffold` menyediakan tempat yang sama untuk AppBar, drawer, dan body. `AppBar` memberi judul halaman, sedangkan komponen `LeftDrawer` yang dipakai bersama menjaga opsi Home, Add Project, dan Add Education konsisten. AppBar di halaman utama dan Tambah Edukasi sama-sama mengambil `Theme.of(context).colorScheme.primary`; teks dan ikon menggunakan warna putih agar terbaca di atas warna utama indigo.

3. **Layout formulir.** `Column` menyusun input dari identitas pendidikan sampai periode tahun agar urutan pengisian jelas. `Padding` memberi ruang di tepi, sedangkan `SizedBox` memisahkan input dan tombol. `SingleChildScrollView` memungkinkan input terakhir dan Simpan digulir saat layar pendek atau keyboard muncul. `SafeArea` menghindari area sistem, dan `ConstrainedBox(maxWidth: 600)` membatasi lebar formulir pada desktop. Grid aksi beradaptasi menjadi dua kolom pada layar kecil dan empat kolom pada layar lebar.

4. **Validasi.** `GlobalKey<FormState>` memberi akses ke state Form. Saat Simpan ditekan, `validate()` menjalankan validator semua field dan menampilkan pesan pada input yang bermasalah. Dialog hanya dibuka ketika hasilnya `true`. Contohnya, institusi berisi tiga spasi ditolak setelah `trim()`, dan tahun mulai 2025 dengan tahun selesai 2024 ditolak karena urutannya salah. `TextInputType.number` hanya menyarankan keyboard angka; pengguna masih bisa menempelkan teks atau mengetik karakter lain dari keyboard desktop, sehingga validator tetap dibutuhkan. Tombol Tutup menutup ringkasan tanpa menghapus isian agar dapat diperbaiki.

#### Menjalankan dan memeriksa Tugas 8

Gunakan langkah setup Flutter di atas, lalu `flutter run -d chrome`. Edukasi bisa dibuka tanpa login dari kartu **Tambah Edukasi** maupun drawer **Add Education**. Uji institusi kosong/spasi, teks lebih dari 255 karakter, tahun nonangka, dan tahun selesai sebelum tahun mulai. Setelah mengisi data valid, tekan Simpan, periksa keempat isian di dialog, lalu Tutup. Coba juga tahun selesai kosong, navigasi Home dari drawer, dan layar selebar 360 piksel dengan keyboard tampil.

#### Penggunaan AI pada Tugas 8

ChatGPT/Codex (OpenAI) membantu membaca PDF, memeriksa model Education pada proyek Django, menambahkan formulir dan navigasi Flutter, menyusun tes serta jawaban reflektif, dan menjalankan pemeriksaan yang tersedia. Prompt pengguna: “do hijack my laptop and kerjain tugas 8”, kemudian klarifikasi “hah not inteliij donggg this is vscode”. Pendekatannya memakai proyek yang sudah ada dan mencocokkan field dengan model, lalu memeriksa validasi, navigasi, dan layout. Keterbatasan hasil AI dan lingkungan pemeriksaan dicatat berdasarkan hasil nyata di bawah; pemeriksaan lokal tidak membuktikan pengumpulan SCELE.

#### Hasil pemeriksaan Tugas 8

- Format seluruh 18 berkas Dart di lib dan test: lulus, tidak ada perubahan format tersisa.
- `flutter analyze --no-pub`: **No issues found**.
- `flutter build web --no-pub`: **berhasil**, hasil berada pada `build/web`.
- `git diff --check`: lulus.
- `flutter test --no-pub`: suite tidak dapat dimuat karena WebSocket localhost diblokir (`SocketException` 10057). Tes widget Edukasi sudah disertakan untuk alur kartu, tombol kembali perangkat, drawer/Home, validasi, ringkasan, serta layar 360 x 640 dengan inset keyboard. Hasil ini **belum membuktikan tes widget lulus**; jalankan kembali di terminal lokal tanpa pembatasan tersebut atau lewat CI.

- Tes API Dart (`test/api_client_test.dart`): **6 tes lulus**.
