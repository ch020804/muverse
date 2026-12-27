// Proyek Akhir: Aplikasi Mobile MU-VERSE
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const MuVerseApp());
}

const String baseUrl = 'http://192.168.18.64/mu_verse_api';
class MuVerseApp extends StatelessWidget {
  const MuVerseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MU-VERSE',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D47A1),
          secondary: const Color(0xFF2E7D32),
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

Future<void> bukaWhatsApp(
    BuildContext context, String noWa, String pesan) async {
  final encodedPesan = Uri.encodeComponent(pesan);
  final url = Uri.parse('https://wa.me/$noWa?text=$encodedPesan');
  if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Gagal membuka WhatsApp di perangkat ini.')),
      );
    }
  }
}

Widget tampilkanGambar(String dataGambar, {double height = 150}) {
  if (dataGambar.isEmpty) return const SizedBox.shrink();
  try {
    final bytes = base64Decode(dataGambar);
    return Image.memory(
      bytes,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
    );
  } catch (e) {
    return const SizedBox.shrink();
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String selectedCabang = 'Semua Cabang';
  String selectedTab = 'Semua';
  String searchQuery = '';
  bool isLoading = true;

  final daftarCabang = [
    'Semua Cabang',
    'PCP Temanggung',
    'PCP Parakan',
    'PCP Ngadirejo',
    'PCP Kranggan',
    'PCP Kedu',
  ];

  List dataKatalog = [];

  @override
  void initState() {
    super.initState();
    ambilDataDariMySQL();
  }

  Future<void> ambilDataDariMySQL() async {
    setState(() => isLoading = true);
    try {
      final response = await http.get(Uri.parse('$baseUrl/get_katalog.php'));
      if (response.statusCode == 200) {
        final List hasil = jsonDecode(response.body);
        setState(() {
          dataKatalog = hasil;
          isLoading = false;
        });
      }
    } catch (e) {
  setState(() => isLoading = false);
  if (mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Gagal terhubung ke MySQL. Pastikan Apache & MySQL di XAMPP menyala.'),
        duration: const Duration(seconds: 10),
      ),
    );
  }
}
  }

  void bukaHalamanTambah() async {
    final berhasilSimpan = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TambahItemPage(daftarCabang: daftarCabang),
      ),
    );

    if (berhasilSimpan == true) {
      ambilDataDariMySQL();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Postingan & foto berhasil disimpan ke MySQL!'),
            backgroundColor: Color(0xFF2E7D32),
          ),
        );
      }
    }
  }

  void bukaHalamanDetail(Map<String, dynamic> item) async {
    final adaPerubahan = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailPage(item: item),
      ),
    );

    if (adaPerubahan == true) {
      ambilDataDariMySQL();
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredList = dataKatalog.where((item) {
      final matchCabang =
          selectedCabang == 'Semua Cabang' || item['cabang'] == selectedCabang;
      final matchTab = selectedTab == 'Semua' || item['tipe'] == selectedTab;
      final judul = (item['judul'] ?? '').toString().toLowerCase();
      final matchSearch = judul.contains(searchQuery.toLowerCase());
      return matchCabang && matchTab && matchSearch;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('MU-VERSE',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            Text('Commerce & Career Universe Pemuda Muhammadiyah',
                style: TextStyle(fontSize: 11)),
          ],
        ),
        actions: [
          IconButton(
            onPressed: ambilDataDariMySQL,
            tooltip: 'Refresh Data MySQL',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: bukaHalamanTambah,
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Posting Baru'),
      ),
      body: Column(
        children: [
          Container(
            color: const Color(0xFF0D47A1),
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Column(
              children: [
                TextField(
                  onChanged: (val) => setState(() => searchQuery = val),
                  decoration: InputDecoration(
                    hintText:
                        'Cari produk UMKM, jasa freelance, atau loker AUM...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton(
                      value: selectedCabang,
                      isExpanded: true,
                      dropdownColor: const Color(0xFF0D47A1),
                      iconEnabledColor: Colors.white,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      items: daftarCabang.map((cabang) {
                        return DropdownMenuItem(
                            value: cabang, child: Text('Lokasi: $cabang'));
                      }).toList(),
                      onChanged: (val) =>
                          setState(() => selectedCabang = val.toString()),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: ['Semua', 'Produk', 'Jasa', 'Loker'].map((tab) {
                final isSelected = selectedTab == tab;
                return ChoiceChip(
                  label: Text(tab),
                  selected: isSelected,
                  selectedColor: const Color(0xFF2E7D32),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                  onSelected: (_) => setState(() => selectedTab = tab),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredList.isEmpty
                    ? const Center(
                        child: Text('Belum ada data pada kategori/cabang ini.'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 80),
                        itemCount: filteredList.length,
                        itemBuilder: (context, index) {
                          final item = Map<String, dynamic>.from(
                              filteredList[index] as Map);
                          final statusText = (item['status'] ?? '').toString();
                          final isHabis =
                              statusText == 'Habis' || statusText == 'Ditutup';
                          final dataGambar = (item['gambar'] ?? '').toString();

                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            clipBehavior: Clip.antiAlias,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            child: InkWell(
                              onTap: () => bukaHalamanDetail(item),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (dataGambar.isNotEmpty)
                                    tampilkanGambar(dataGambar, height: 150),
                                  Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 8,
                                                      vertical: 3),
                                                  decoration: BoxDecoration(
                                                    color: item['tipe'] ==
                                                            'Loker'
                                                        ? Colors.orange[100]
                                                        : (item['tipe'] ==
                                                                'Jasa'
                                                            ? Colors.blue[100]
                                                            : Colors
                                                                .green[100]),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6),
                                                  ),
                                                  child: Text(
                                                    item['tipe'].toString(),
                                                    style: const TextStyle(
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 8,
                                                      vertical: 3),
                                                  decoration: BoxDecoration(
                                                    color: isHabis
                                                        ? Colors.red[100]
                                                        : Colors.teal[50],
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6),
                                                  ),
                                                  child: Text(
                                                    statusText,
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: isHabis
                                                          ? Colors.red[800]
                                                          : Colors.teal[800],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Text(
                                              item['cabang'].toString(),
                                              style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          item['judul'].toString(),
                                          style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          item['harga'].toString(),
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF2E7D32),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                item['penjual'].toString(),
                                                style: const TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.black54),
                                              ),
                                            ),
                                            ElevatedButton.icon(
                                              onPressed: () =>
                                                  bukaHalamanDetail(item),
                                              icon: Icon(
                                                item['tipe'] == 'Loker'
                                                    ? Icons.assignment_ind
                                                    : Icons.visibility,
                                                size: 16,
                                              ),
                                              label: Text(
                                                  item['tipe'] == 'Loker'
                                                      ? 'Detail & Lamar'
                                                      : 'Lihat Detail'),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    const Color(0xFF2E7D32),
                                                foregroundColor: Colors.white,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 12,
                                                        vertical: 6),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class TambahItemPage extends StatefulWidget {
  final List<String> daftarCabang;

  const TambahItemPage({super.key, required this.daftarCabang});

  @override
  State<TambahItemPage> createState() => _TambahItemPageState();
}

class _TambahItemPageState extends State<TambahItemPage> {
  String tipeTerpilih = 'Produk';
  late String cabangTerpilih;
  bool sedangMenyimpan = false;

  Uint8List? gambarBytes;

  final judulController = TextEditingController();
  final hargaController = TextEditingController();
  final penjualController = TextEditingController();
  final waController = TextEditingController();
  final deskripsiController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cabangTerpilih = widget.daftarCabang.length > 1
        ? widget.daftarCabang[1]
        : 'PCP Temanggung';
  }

  Future<void> pilihGambar() async {
    final picker = ImagePicker();
    final XFile? picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 70,
    );
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        gambarBytes = bytes;
      });
    }
  }

  Future<void> simpanKeMySQL() async {
    final judul = judulController.text.trim();
    final harga = hargaController.text.trim();
    final penjual = penjualController.text.trim();
    final wa = waController.text.trim();
    final deskripsi = deskripsiController.text.trim();

    if (judul.isEmpty || harga.isEmpty || penjual.isEmpty || wa.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('Mohon lengkapi Judul, Harga/Gaji, Nama, dan No. WA.')),
      );
      return;
    }

    String formatWa = wa;
    if (formatWa.startsWith('0')) {
      formatWa = '62${formatWa.substring(1)}';
    }

    final base64Gambar =
        gambarBytes != null ? base64Encode(gambarBytes!) : '';

    setState(() => sedangMenyimpan = true);

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/tambah_katalog.php'),
        body: {
          'tipe': tipeTerpilih,
          'judul': judul,
          'harga': harga,
          'penjual': '$penjual ($cabangTerpilih)',
          'cabang': cabangTerpilih,
          'no_wa': formatWa,
          'status': tipeTerpilih == 'Loker' ? 'Dibuka' : 'Tersedia',
          'deskripsi': deskripsi.isEmpty
              ? 'Informasi resmi yang diposting melalui MU-VERSE $cabangTerpilih.'
              : deskripsi,
          'gambar': base64Gambar,
        },
      );

      if (response.statusCode == 200 && mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() => sedangMenyimpan = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Gagal mengirim data ke server MySQL.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoker = tipeTerpilih == 'Loker';
    final opsiCabang =
        widget.daftarCabang.where((c) => c != 'Semua Cabang').toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
        title: const Text('Posting ke MU-VERSE'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Pilih Kategori Posting:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: ['Produk', 'Jasa', 'Loker'].map((tipe) {
                final aktif = tipeTerpilih == tipe;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(tipe),
                    selected: aktif,
                    selectedColor: const Color(0xFF2E7D32),
                    labelStyle: TextStyle(
                      color: aktif ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (_) => setState(() => tipeTerpilih = tipe),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: pilihGambar,
              child: Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade400),
                ),
                child: gambarBytes != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.memory(gambarBytes!, fit: BoxFit.cover),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.add_a_photo,
                              size: 40, color: Color(0xFF0D47A1)),
                          const SizedBox(height: 6),
                          Text(
                            isLoker
                                ? 'Klik untuk Upload Poster Loker (Opsional)'
                                : 'Klik untuk Upload Foto Produk/Jasa (Opsional)',
                            style: const TextStyle(
                                color: Colors.black54, fontSize: 13),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField(
              initialValue: cabangTerpilih,
              decoration: const InputDecoration(
                labelText: 'Asal Pimpinan Cabang (PCP)',
                border: OutlineInputBorder(),
              ),
              items: opsiCabang.map((c) {
                return DropdownMenuItem(value: c, child: Text(c));
              }).toList(),
              onChanged: (val) =>
                  setState(() => cabangTerpilih = val.toString()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: judulController,
              decoration: InputDecoration(
                labelText: isLoker
                    ? 'Posisi Lowongan (Contoh: Guru TIK / Staf Admin)'
                    : (tipeTerpilih == 'Jasa'
                        ? 'Nama Jasa (Contoh: Jasa Desain Poster)'
                        : 'Nama Produk (Contoh: Madu Hutan Asli 500ml)'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: hargaController,
              decoration: InputDecoration(
                labelText: isLoker
                    ? 'Kisaran Gaji (Contoh: Rp 2.200.000 / UMR)'
                    : 'Harga Paket (Contoh: Rp 25.000)',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: penjualController,
              decoration: InputDecoration(
                labelText: isLoker
                    ? 'Nama Sekolah / AUM / Usaha'
                    : 'Nama Pemuda Penjual / Penyedia Jasa',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: waController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Nomor WhatsApp Aktif (Contoh: 081234567890)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: deskripsiController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: isLoker
                    ? 'Syarat & Kualifikasi Pelamar'
                    : 'Deskripsi Produk / Rincian Layanan Jasa',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: sedangMenyimpan ? null : simpanKeMySQL,
                icon: const Icon(Icons.cloud_upload),
                label: Text(
                  sedangMenyimpan
                      ? 'Menyimpan ke Database...'
                      : 'Simpan ke Database MySQL',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DetailPage extends StatefulWidget {
  final Map<String, dynamic> item;

  const DetailPage({super.key, required this.item});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final namaController = TextEditingController();
  final cabangController = TextEditingController();
  final keahlianController = TextEditingController();

  late String statusSaatIni;
  bool adaPerubahan = false;

  @override
  void initState() {
    super.initState();
    statusSaatIni = (widget.item['status'] ?? '').toString();
  }

  Future<void> ubahStatusMySQL() async {
    final isLoker = widget.item['tipe'] == 'Loker';
    final statusBaru = isLoker
        ? (statusSaatIni == 'Dibuka' ? 'Ditutup' : 'Dibuka')
        : (statusSaatIni == 'Tersedia' ? 'Habis' : 'Tersedia');

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/update_status.php'),
        body: {
          'id_item': widget.item['id_item'].toString(),
          'status': statusBaru,
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          statusSaatIni = statusBaru;
          adaPerubahan = true;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Status diubah menjadi: $statusBaru'),
              backgroundColor: const Color(0xFF0D47A1),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal memperbarui status.')),
        );
      }
    }
  }

  Future<void> konfirmasiHapus() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Postingan?'),
        content: Text(
            'Yakin ingin menghapus "${widget.item['judul']}" secara permanen dari database?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin == true) {
      try {
        final response = await http.post(
          Uri.parse('$baseUrl/hapus_katalog.php'),
          body: {'id_item': widget.item['id_item'].toString()},
        );
        if (response.statusCode == 200 && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Postingan berhasil dihapus.')),
          );
          Navigator.pop(context, true);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Gagal menghapus data.')),
          );
        }
      }
    }
  }

  void tampilkanFormLamaran() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
              16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Formulir Lamaran Cepat AUM',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'Posisi: ${widget.item['judul'] ?? ''}',
                style: const TextStyle(color: Colors.black54, fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap Pelamar',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: cabangController,
                decoration: const InputDecoration(
                  labelText: 'Asal Cabang / Ranting (Contoh: PCP Parakan)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: keahlianController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Pendidikan Terakhir & Ringkasan Keahlian',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    final nama = namaController.text.trim();
                    final cabang = cabangController.text.trim();
                    final keahlian = keahlianController.text.trim();

                    if (nama.isEmpty || cabang.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content:
                                Text('Mohon isi Nama dan Asal Cabang dulu.')),
                      );
                      return;
                    }

                    final pesanLamaran =
                        "Assalamualaikum Admin/HRD ${widget.item['penjual'] ?? ''}.\n\n"
                        "Saya bermaksud melamar posisi *${widget.item['judul'] ?? ''}* melalui aplikasi *MU-VERSE*.\n\n"
                        "- *Nama:* $nama\n"
                        "- *Asal Cabang:* $cabang\n"
                        "- *Kualifikasi:* $keahlian\n\n"
                        "Mohon informasi jadwal pengiriman berkas CV lengkap atau wawancara. Terima kasih.";

                    Navigator.pop(context);
                    bukaWhatsApp(context,
                        (widget.item['no_wa'] ?? '').toString(), pesanLamaran);
                  },
                  icon: const Icon(Icons.send),
                  label: const Text('Kirim Lamaran via WhatsApp HRD'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D47A1),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoker = widget.item['tipe'] == 'Loker';
    final isHabis = statusSaatIni == 'Habis' || statusSaatIni == 'Ditutup';
    final dataGambar = (widget.item['gambar'] ?? '').toString();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pop(context, adaPerubahan);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF0D47A1),
          foregroundColor: Colors.white,
          title: Text('Detail ${widget.item['tipe'] ?? ''}'),
          actions: [
            IconButton(
              onPressed: ubahStatusMySQL,
              tooltip: 'Ubah Status (Tersedia/Habis)',
              icon: const Icon(Icons.sync),
            ),
            IconButton(
              onPressed: konfirmasiHapus,
              tooltip: 'Hapus Postingan',
              icon: const Icon(Icons.delete),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.blueGrey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: dataGambar.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: tampilkanGambar(dataGambar, height: 200),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isLoker
                                ? Icons.business_center
                                : (widget.item['tipe'] == 'Jasa'
                                    ? Icons.handyman
                                    : Icons.shopping_bag),
                            size: 56,
                            color: const Color(0xFF0D47A1),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Foto / Banner ${widget.item['tipe'] ?? ''}',
                            style: const TextStyle(
                                color: Colors.black54, fontSize: 12),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Chip(
                    label: Text((widget.item['cabang'] ?? '').toString()),
                    backgroundColor: Colors.blue[50],
                  ),
                  Text(
                    'Status: $statusSaatIni',
                    style: TextStyle(
                      color: isHabis ? Colors.red[700] : const Color(0xFF2E7D32),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                (widget.item['judul'] ?? '').toString(),
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                (widget.item['harga'] ?? '').toString(),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E7D32),
                ),
              ),
              const Divider(height: 24),
              Text(
                isLoker ? 'Instansi / Pemberi Kerja:' : 'Penyedia / Penjual:',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              Text(
                (widget.item['penjual'] ?? '').toString(),
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              const Text(
                'Deskripsi Lengkap:',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                (widget.item['deskripsi'] ?? '').toString(),
                style: const TextStyle(fontSize: 14, height: 1.5),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: ElevatedButton.icon(
              onPressed: isHabis
                  ? null
                  : () {
                      if (isLoker) {
                        tampilkanFormLamaran();
                      } else {
                        final pesanOrder =
                            "Assalamualaikum ${widget.item['penjual'] ?? ''}.\n"
                            "Saya melihat penawaran *${widget.item['judul'] ?? ''}* (${widget.item['harga'] ?? ''}) di aplikasi *MU-VERSE*.\n"
                            "Apakah masih tersedia untuk dipesan?";
                        bukaWhatsApp(
                            context,
                            (widget.item['no_wa'] ?? '').toString(),
                            pesanOrder);
                      }
                    },
              icon: Icon(isHabis
                  ? Icons.block
                  : (isLoker ? Icons.send : Icons.chat)),
              label: Text(
                isHabis
                    ? (isLoker ? 'Lowongan Sudah Ditutup' : 'Stok Sedang Habis')
                    : (isLoker
                        ? 'Isi Form & Lamar Pekerjaan'
                        : 'Pesan Sekarang via WhatsApp'),
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}