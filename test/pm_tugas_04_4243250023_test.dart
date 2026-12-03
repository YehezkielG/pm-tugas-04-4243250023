import 'package:pm_tugas_04_4243250023/pm_tugas_04_4243250023.dart';
import 'package:test/test.dart';

void main() {
  test('biaya membulatkan durasi ke atas dan minimal satu jam', () {
    final masuk = DateTime(2026, 12, 1, 8);
    final motor = Motor(plat: 'BK 1234 AB', waktuMasuk: masuk);

    expect(motor.biaya(masuk), 3000);
    expect(motor.biaya(masuk.add(const Duration(hours: 1))), 3000);
    expect(
      motor.biaya(masuk.add(const Duration(minutes: 60, seconds: 1))),
      6000,
    );
  });

  test('MobilMember menerapkan diskon setengah tarif normal', () {
    final masuk = DateTime(2026, 12, 1, 8);
    final member = MobilMember(plat: 'BK 7 MIPA', waktuMasuk: masuk);

    expect(member.biaya(masuk.add(const Duration(hours: 2))), 7500);
  });

  test('Kendaraan menolak waktu keluar sebelum waktu masuk', () {
    final masuk = DateTime(2026, 12, 1, 8);
    final mobil = Mobil(plat: 'BK 88 UN', waktuMasuk: masuk);

    expect(
      () => mobil.biaya(masuk.subtract(const Duration(minutes: 1))),
      throwsArgumentError,
    );
  });

  test(
    'Parkiran membatasi kapasitas, menerima keluar, dan memancarkan event',
    () async {
      final waktuMasuk = DateTime(2026, 12, 1, 8);
      var sekarang = waktuMasuk;
      final parkiran = Parkiran(
        kapasitas: 1,
        simulasiPalang: Duration.zero,
        jam: () => sekarang,
      );
      final events = <String>[];
      final langganan = parkiran.notifikasi.listen(events.add);
      final mobil = Mobil(plat: 'BK 88 UN');

      await parkiran.masuk(mobil);
      expect(parkiran.sisa, 0);
      expect(mobil.waktuMasuk, waktuMasuk);

      await expectLater(
        parkiran.masuk(Motor(plat: 'BK 1234 AB')),
        throwsA(isA<ParkirPenuh>()),
      );
      expect(parkiran.sisa, 0);

      sekarang = waktuMasuk.add(const Duration(hours: 2));
      expect(await parkiran.keluar('bk 88 un'), 15000);
      expect(parkiran.pendapatan, 15000);
      expect(parkiran.sisa, 1);

      await parkiran.tutup();
      await langganan.cancel();

      expect(events, [
        'MASUK  Mobil BK 88 UN (sisa 0)',
        'KELUAR Mobil BK 88 UN bayar Rp15000',
      ]);
    },
  );

  test('keluar melempar error untuk plat yang tidak sedang parkir', () async {
    final parkiran = Parkiran(kapasitas: 2, simulasiPalang: Duration.zero);

    await expectLater(
      parkiran.keluar('BK 0000 XX'),
      throwsA(isA<KendaraanTidakDitemukan>()),
    );
    await parkiran.tutup();
  });

  test(
    'kegagalan hitung biaya tidak menghapus kendaraan dari parkiran',
    () async {
      final masuk = DateTime(2026, 12, 1, 8);
      var sekarang = masuk;
      final parkiran = Parkiran(
        kapasitas: 1,
        simulasiPalang: Duration.zero,
        jam: () => sekarang,
      );
      final langganan = parkiran.notifikasi.listen((_) {});
      await parkiran.masuk(Motor(plat: 'BK 1234 AB'));

      sekarang = masuk.subtract(const Duration(minutes: 1));
      await expectLater(parkiran.keluar('BK 1234 AB'), throwsArgumentError);
      expect(parkiran.sisa, 0);
      expect(parkiran.pendapatan, 0);

      sekarang = masuk.add(const Duration(hours: 1));
      expect(await parkiran.keluar('BK 1234 AB'), 3000);
      await parkiran.tutup();
      await langganan.cancel();
    },
  );

  test('kelas kendaraan dapat dipakai bersama secara polimorfis', () {
    final kendaraan = <Kendaraan>[
      Motor(plat: 'BK 1 A'),
      Mobil(plat: 'BK 2 B'),
      Truk(plat: 'BK 3 C'),
      MobilMember(plat: 'BK 4 D'),
    ];

    expect(kendaraan.map((item) => item.jenis), [
      'Motor',
      'Mobil',
      'Truk',
      'Mobil (member)',
    ]);
    expect(kendaraan.map((item) => item.tarifPerJam), [
      3000,
      7500,
      12000,
      7500,
    ]);
  });

  test('Parkiran membutuhkan kapasitas positif', () {
    expect(() => Parkiran(kapasitas: 0), throwsArgumentError);
  });
}
