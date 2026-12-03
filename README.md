# Tugas Rutin 4 — Sistem Parkir Kampus

Aplikasi Dart berbasis console yang mensimulasikan sistem parkir kampus FMIPA.
Kendaraan melewati palang masuk dan keluar secara asynchronous, biaya parkir
dihitung berdasarkan jenis kendaraan dan lama parkir, sedangkan setiap
perubahan status dikirimkan sebagai notifikasi stream.

## Identitas Mahasiswa

| Keterangan | Data |
|---|---|
| Nama | Yehezkiel Haganta Tarigan |
| NIM | 4243250023 |
| Kelas | PSIK 24C |
| Mata kuliah | Pemrograman Mobile |
| Tugas | Tugas Rutin 4 — Sistem Parkir Kampus |

## Fitur

- Kapasitas parkir dapat ditentukan ketika objek `Parkiran` dibuat.
- Mendukung kendaraan `Motor`, `Mobil`, `Truk`, serta `MobilMember`.
- Kendaraan dikenai biaya per jam; durasi sebagian jam dibulatkan ke atas dan
  biaya minimum adalah satu jam.
- Pemilik mobil member mendapatkan diskon 50% melalui mixin.
- Kendaraan yang masuk saat parkiran penuh ditolak dengan exception
  `ParkirPenuh`.
- Operasi masuk dan keluar menunggu simulasi palang menggunakan
  `Future.delayed`.
- Peristiwa masuk dan keluar dikirim melalui broadcast stream untuk ditampilkan
  oleh listener.
- Pendapatan parkir dan jumlah slot yang tersedia ditampilkan pada akhir
  simulasi.

## Diagram Kelas

![diagram](images/diagram.png)

`MobilMember` adalah turunan dari `Mobil` dan menggunakan mixin
`DiskonLangganan`. Simbol `o--` menunjukkan `Parkiran` menyimpan kendaraan
aktif, sedangkan `*--` menunjukkan controller notifikasi dimiliki dan dikelola
oleh `Parkiran`. Daftar `List<Kendaraan>` di program utama memungkinkan
polimorfisme saat beberapa jenis kendaraan diproses dengan operasi yang sama.

## Tarif dan Perhitungan

| Jenis kendaraan | Tarif per jam |
|---|---:|
| Motor | Rp3.000 |
| Mobil | Rp7.500 |
| Truk | Rp12.000 |
| Mobil member | 50% dari tarif mobil |

Lama parkir dihitung dari selisih `waktuMasuk` dan waktu keluar. Jika durasi
tidak tepat dalam jam penuh, sisa waktunya dihitung sebagai satu jam tambahan.
Durasi nol pun tetap dikenai biaya minimal satu jam. Contohnya, mobil biasa yang
parkir selama dua jam membayar Rp15.000, sedangkan mobil member membayar
Rp7.500.

## Contoh Hasil Eksekusi

Berikut tangkapan layar program setelah dijalankan:

![Tangkapan layar simulasi Sistem Parkir Kampus](images/screenShoot_program.png)

Program menggunakan kapasitas tiga kendaraan. Kendaraan keempat ditolak karena
area sudah penuh. Tiga kendaraan yang berhasil parkir kemudian keluar, sehingga
slot kembali tersedia dan pendapatan akhir ditampilkan.

## Struktur Proyek

```text
pm_tugas_04_4243250023/
├── bin/
│   └── pm_tugas_04_4243250023.dart
├── lib/
│   └── pm_tugas_04_4243250023.dart
├── test/
│   └── pm_tugas_04_4243250023_test.dart
├── images/
│   └── screenShoot_program.png
├── pubspec.yaml
└── README.md
```

- `lib/` berisi model kendaraan, aturan tarif, mixin diskon, exception, dan
  layanan parkir.
- `bin/` berisi simulasi yang menjalankan kendaraan masuk dan keluar serta
  mendengarkan notifikasi.
- `test/` menguji tarif, pembulatan durasi, kapasitas, stream, diskon, dan
  penanganan kasus kendaraan yang tidak terdaftar.

## Cara Menjalankan

Pastikan Dart SDK sudah terpasang, lalu jalankan dari folder proyek:

```bash
dart pub get
dart run
```

Untuk memeriksa kualitas kode dan menjalankan pengujian:

```bash
dart analyze
dart test
```

## Penjelasan Konsep OOP dan Asynchronous (100–200 kata)

Enkapsulasi diterapkan pada `Parkiran` melalui koleksi kendaraan aktif,
pendapatan, dan stream controller yang bersifat privat. Bagian lain program
mengakses informasi yang diperlukan lewat getter seperti `sisa`, `pendapatan`,
dan `notifikasi`, atau menjalankan operasi melalui `masuk` dan `keluar`.
`Kendaraan` merupakan kelas abstrak yang menetapkan data dan perilaku umum.
`Motor`, `Mobil`, dan `Truk` mewarisi kelas tersebut dengan tarif masing-masing.
Program utama menyimpan objek-objek itu dalam `List<Kendaraan>`, lalu
memanggil operasi yang sama; ini menunjukkan polimorfisme. `MobilMember`
mewarisi `Mobil` dan memakai mixin `DiskonLangganan` untuk mengubah perhitungan
biayanya.

Operasi gerbang parkir menggunakan `Future<void>` atau `Future<int>` dan
`async`/`await`. `Future.delayed` memberi jeda untuk meniru proses palang
otomatis. Setelah kendaraan berhasil masuk atau keluar, `Parkiran` mengirim
pesan ke `StreamController.broadcast()`. Listener pada program utama menerima
dan mencetak pesan tersebut secara asynchronous, terpisah dari perhitungan
pendapatan. Kapasitas penuh dan plat yang tidak tercatat ditangani dengan
exception khusus agar kegagalan operasi dapat dijelaskan kepada pemanggil.

## Pernyataan Penggunaan AI

AI digunakan sebagai pendamping untuk memahami spesifikasi tugas, melakukan validasi, serta membantu menyiapkan dokumentasi.