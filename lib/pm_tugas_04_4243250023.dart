import 'dart:async';

abstract class Kendaraan {
  Kendaraan({required String plat, DateTime? waktuMasuk})
    : plat = plat.trim(),
      _waktuMasuk = waktuMasuk ?? DateTime.now() {
    if (this.plat.isEmpty) {
      throw ArgumentError.value(
        plat,
        'plat',
        'Nomor kendaraan tidak boleh kosong.',
      );
    }
  }

  final String plat;
  DateTime _waktuMasuk;

  DateTime get waktuMasuk => _waktuMasuk;
  String get jenis;
  int get tarifPerJam;

  void _catatWaktuMasuk(DateTime waktu) {
    _waktuMasuk = waktu;
  }

  int biaya(DateTime keluar) {
    if (keluar.isBefore(waktuMasuk)) {
      throw ArgumentError.value(
        keluar,
        'keluar',
        'Waktu keluar sebelum waktu masuk.',
      );
    }

    const millisecondsPerHour = 60 * 60 * 1000;
    final durasiMs = keluar.difference(waktuMasuk).inMilliseconds;
    final jumlahJam = durasiMs == 0
        ? 1
        : (durasiMs + millisecondsPerHour - 1) ~/ millisecondsPerHour;
    return jumlahJam * tarifPerJam;
  }
}

class Motor extends Kendaraan {
  Motor({required super.plat, super.waktuMasuk});

  @override
  String get jenis => 'Motor';

  @override
  int get tarifPerJam => 3000;
}

class Mobil extends Kendaraan {
  Mobil({required super.plat, super.waktuMasuk});

  @override
  String get jenis => 'Mobil';

  @override
  int get tarifPerJam => 7500;
}

class Truk extends Kendaraan {
  Truk({required super.plat, super.waktuMasuk});

  @override
  String get jenis => 'Truk';

  @override
  int get tarifPerJam => 12000;
}

mixin DiskonLangganan on Kendaraan {
  @override
  int biaya(DateTime keluar) {
    final biayaNormal = super.biaya(keluar);
    return biayaNormal ~/ 2;
  }
}

class MobilMember extends Mobil with DiskonLangganan {
  MobilMember({required super.plat, super.waktuMasuk});

  @override
  String get jenis => 'Mobil (member)';
}

class ParkirPenuh implements Exception {
  const ParkirPenuh(this.kapasitas);

  final int kapasitas;

  @override
  String toString() => 'Parkiran penuh (kapasitas $kapasitas)';
}

class KendaraanTidakDitemukan implements Exception {
  const KendaraanTidakDitemukan(this.plat);

  final String plat;

  @override
  String toString() => 'Kendaraan dengan plat "$plat" tidak ditemukan.';
}

class Parkiran {
  Parkiran({
    required this.kapasitas,
    this.simulasiPalang = const Duration(milliseconds: 250),
    DateTime Function()? jam,
  }) : _jam = jam ?? DateTime.now {
    if (kapasitas < 1) {
      throw ArgumentError.value(kapasitas, 'kapasitas', 'Kapasitas minimal 1.');
    }
    if (simulasiPalang.isNegative) {
      throw ArgumentError.value(
        simulasiPalang,
        'simulasiPalang',
        'Durasi simulasi tidak boleh negatif.',
      );
    }
  }

  final int kapasitas;
  final Duration simulasiPalang;
  final DateTime Function() _jam;
  final Map<String, Kendaraan> _kendaraanAktif = {};
  final StreamController<String> _notifikasi =
      StreamController<String>.broadcast();
  int _pendapatan = 0;

  Stream<String> get notifikasi => _notifikasi.stream;
  int get sisa => kapasitas - _kendaraanAktif.length;
  int get pendapatan => _pendapatan;

  Future<void> masuk(Kendaraan kendaraan) async {
    _pastikanTerbuka();
    await Future<void>.delayed(simulasiPalang);

    final kunci = _kunciPlat(kendaraan.plat);
    if (_kendaraanAktif.containsKey(kunci)) {
      throw StateError(
        'Kendaraan dengan plat "${kendaraan.plat}" sudah parkir.',
      );
    }
    if (sisa == 0) {
      throw ParkirPenuh(kapasitas);
    }

    kendaraan._catatWaktuMasuk(_jam());
    _kendaraanAktif[kunci] = kendaraan;
    _notifikasi.add('MASUK  ${kendaraan.jenis} ${kendaraan.plat} (sisa $sisa)');
  }

  Future<int> keluar(String plat) async {
    _pastikanTerbuka();
    await Future<void>.delayed(simulasiPalang);

    final kunci = _kunciPlat(plat);
    final kendaraan = _kendaraanAktif[kunci];
    if (kendaraan == null) {
      throw KendaraanTidakDitemukan(plat);
    }

    final biaya = kendaraan.biaya(_jam());
    _kendaraanAktif.remove(kunci);
    _pendapatan += biaya;
    _notifikasi.add(
      'KELUAR ${kendaraan.jenis} ${kendaraan.plat} bayar ${formatRupiah(biaya)}',
    );
    return biaya;
  }

  Future<void> tutup() => _notifikasi.close();

  void _pastikanTerbuka() {
    if (_notifikasi.isClosed) {
      throw StateError('Parkiran sudah ditutup.');
    }
  }

  String _kunciPlat(String plat) => plat.trim().toUpperCase();
}

String formatRupiah(int jumlah) => 'Rp$jumlah';
