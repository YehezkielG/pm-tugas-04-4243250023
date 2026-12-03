# Tugas Rutin 4 — Sistem Parkir Kampus

Aplikasi console untuk simulasi kendaraan masuk dan keluar dari area parkir
kampus FMIPA. Palang masuk/keluar memiliki jeda simulasi, tarif dihitung per
jam, dan kabar peristiwa parkir disiarkan ke listener.

## Identitas
- **Nama:** Yehezkiel Haganta Tarigan
- **NIM:** 4243250023
- **Kelas:** PSIK 24C
- **Mata kuliah:** Pemrograman Mobile

## Diagram Kelas

```mermaid
classDiagram
  Kendaraan <|-- Motor
  Kendaraan <|-- Mobil
  Kendaraan <|-- Truk
  Mobil <|-- MobilMember
  MobilMember ..> DiskonLangganan : memakai mixin
  Parkiran o-- Kendaraan : menyimpan kendaraan aktif

  class Kendaraan {
    +String plat
    +DateTime waktuMasuk
    +String jenis
    +int tarifPerJam
    +biaya(DateTime keluar) int
  }
  class Motor
  class Mobil
  class Truk
  class MobilMember
  class DiskonLangganan
  class Parkiran {
    -Map kendaraanAktif
    -int pendapatan
    +int sisa
    +masuk(Kendaraan) Future
    +keluar(String) Future
    +notifikasi Stream
  }
```