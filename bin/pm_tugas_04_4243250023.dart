import 'package:pm_tugas_04_4243250023/pm_tugas_04_4243250023.dart';

Future<void> main(List<String> arguments) async {
  final parkiran = Parkiran(kapasitas: 3);
  final notifikasi = parkiran.notifikasi.listen(print);
  final daftarKendaraan = <Kendaraan>[
    Motor(plat: 'BK 1234 AB'),
    Mobil(plat: 'BK 88 UN'),
    MobilMember(plat: 'BK 7 MIPA'),
    Truk(plat: 'BK 9001 TR'),
  ];
  final kendaraanTerparkir = <Kendaraan>[];

  print('SIMULASI PARKIR KAMPUS FMIPA');
  print('Kapasitas area: ${parkiran.kapasitas} kendaraan\n');

  for (final kendaraan in daftarKendaraan) {
    try {
      await parkiran.masuk(kendaraan);
      kendaraanTerparkir.add(kendaraan);
    } on ParkirPenuh catch (error) {
      print('Ditolak: $error');
    }
  }

  print('\nProses kendaraan keluar:');
  for (final kendaraan in kendaraanTerparkir) {
    await parkiran.keluar(kendaraan.plat);
  }

  await parkiran.tutup();
  await notifikasi.cancel();

  print('\nPendapatan akhir: ${formatRupiah(parkiran.pendapatan)}');
  print('Slot tersedia kembali: ${parkiran.sisa}/${parkiran.kapasitas}');
}
