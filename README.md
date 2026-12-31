# mydompetkilat

Aplikasi pencatatan keuangan pribadi berbasis Flutter dengan penyimpanan lokal Hive.

## Startup dan loading

- Android dan iOS menampilkan splash statis bermaskot saat engine mulai berjalan.
  Android 12+ memakai konfigurasi splash sistem. Latar mengikuti mode perangkat.
- Setelah frame Flutter pertama, `AppStartup` menginisialisasi Hive dan membuka
  box transaksi, anggaran, serta preferensi tampilan.
- Selama proses tersebut, `StartupScreen` menampilkan maskot dengan ayunan lembut,
  bayangan, kilauan, dan indikator proses tak tentu. Tidak ada persentase palsu
  maupun waktu tunggu minimum; halaman utama langsung dibuka setelah data siap.
- Animasi memakai aset transparan `assets/images/mascot.png` dan animasi bawaan
  Flutter, bukan video, Rive, atau Lottie. Gambar tidak dideformasi dan bagian
  tubuh tidak dianimasikan terpisah.
- Jika perangkat meminta pengurangan animasi, maskot dan indikator dibuat statis.
  Layar mendukung mode gelap, layar kecil, pembesaran teks, dan pembaca layar.
- Jika penyimpanan gagal dibuka, pengguna dapat menekan **Coba lagi**. Tidak ada
  penghapusan data otomatis. Detail teknis hanya dilaporkan lewat FlutterError.
- Sebelum preferensi Hive terbaca, tema mengikuti perangkat; setelah siap,
  aplikasi kembali memakai preferensi tema yang tersimpan.

### Menjalankan dan menguji

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

Uji startup dengan menutup aplikasi sepenuhnya lalu membukanya kembali; hot reload
tidak mengulang startup. Pada perangkat cepat, animasi loading mungkin hanya
terlihat sebentar. Ini disengaja agar pengguna tidak menunggu animasi selesai.
Perubahan splash native memerlukan build ulang, bukan hanya hot reload.

Tes startup terisolasi:

```sh
flutter test test/startup_test.dart
```

Build Android memerlukan Android SDK yang terkonfigurasi (`flutter doctor -v`).
Build dan verifikasi splash iOS memerlukan macOS dengan Xcode.
