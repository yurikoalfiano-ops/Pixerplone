import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'main.dart';
import 'login_page.dart';

class DashboardPage extends StatefulWidget {
  final String role;
  final String userName;
  final String? nis;

  const DashboardPage({
    super.key,
    required this.role,
    required this.userName,
    this.nis,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List<Map<String, dynamic>> _kegiatan = [];
  bool _loading = true;

  final _catatanCtrl = TextEditingController();
  String? _selectedTugas;
  File? _selectedPhoto;

  final List<String> _tugasList = [
    'Menyapu Lantai Kelas',
    'Mengepel Lantai Kelas',
    'Menghapus Papan Tulis',
    'Membuang Sampah Kelas',
    'Merapikan Meja & Kursi',
    'Membersihkan Kaca Jendela',
    'Mengelap Meja Guru',
    'Membersihkan Teras / Lorong Depan',
    'Menyiram Tanaman Depan Kelas',
    'Merapikan Lemari & Alat Kebersihan',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final data = await supabase
          .from('kegiatan')
          .select()
          .order('id', ascending: false);
      setState(() => _kegiatan = List<Map<String, dynamic>>.from(data));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 80);
    if (picked != null) {
      setState(() => _selectedPhoto = File(picked.path));
    }
  }

  Future<void> _submitLaporan() async {
    if (_selectedTugas == null || _catatanCtrl.text.trim().isEmpty) return;
    try {
      String? fotoUrl;
      if (_selectedPhoto != null) {
        final fileName = 'bukti_${DateTime.now().millisecondsSinceEpoch}.jpg';
        await supabase.storage.from('foto_kegiatan').upload(fileName, _selectedPhoto!);
        fotoUrl = supabase.storage.from('foto_kegiatan').getPublicUrl(fileName);
      }

      await supabase.from('kegiatan').insert({
        'pilih_tugas': _selectedTugas,
        'catatan': _catatanCtrl.text.trim(),
        'nama_siswa': widget.userName,
        'nis': widget.nis,
        'foto': fotoUrl,
        'status': 'Menunggu Verifikasi',
        'verifikasi_guru': false,
      });

      _catatanCtrl.clear();
      setState(() {
        _selectedTugas = null;
        _selectedPhoto = null;
      });
      _loadData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Laporan piket berhasil dikirim!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _updateVerifikasi(int id, bool verified, String status) async {
    await supabase.from('kegiatan').update({
      'verifikasi_guru': verified,
      'status': status,
      'catatan_guru': '$status (Oleh: ${widget.userName})',
    }).eq('id', id);
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final isSiswa = widget.role == 'siswa';
    final isGuru = widget.role == 'guru';

    return Scaffold(
      backgroundColor: const Color(0xFFEFF6FF),
      appBar: AppBar(
        title: Text('Pixerplone • ${widget.role.toUpperCase()}'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LoginPage()),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (isSiswa) ...[
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text('Laporkan Kegiatan Piket', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            value: _selectedTugas,
                            isExpanded: true,
                            decoration: const InputDecoration(labelText: 'Pilih Tugas Kebersihan', border: OutlineInputBorder()),
                            items: _tugasList.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                            onChanged: (v) => setState(() => _selectedTugas = v),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _catatanCtrl,
                            decoration: const InputDecoration(labelText: 'Catatan Kegiatan', border: OutlineInputBorder()),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => _pickPhoto(ImageSource.camera),
                                  icon: const Icon(Icons.camera_alt),
                                  label: const Text('Kamera'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => _pickPhoto(ImageSource.gallery),
                                  icon: const Icon(Icons.photo),
                                  label: const Text('Galeri'),
                                ),
                              ),
                            ],
                          ),
                          if (_selectedPhoto != null) ...[
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(_selectedPhoto!, height: 160, fit: BoxFit.cover),
                            ),
                          ],
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: _submitLaporan,
                            child: const Text('Kirim Laporan Piket'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                const Text('Laporan Kegiatan Piket', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ..._kegiatan.map((k) {
                  final verified = k['verifikasi_guru'] == true;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      title: Text('${k['nama_siswa'] ?? '-'} • ${k['pilih_tugas'] ?? '-'}'),
                      subtitle: Text('Status: ${k['status'] ?? '-'}\nCatatan: ${k['catatan'] ?? '-'}'),
                      isThreeLine: true,
                      trailing: isGuru
                          ? PopupMenuButton<String>(
                              onSelected: (val) {
                                if (val == 'ok') _updateVerifikasi(k['id'], true, 'Terverifikasi Bersih');
                                if (val == 'fix') _updateVerifikasi(k['id'], false, 'Perlu Diperbaiki');
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(value: 'ok', child: Text('✓ Terverifikasi Bersih')),
                                PopupMenuItem(value: 'fix', child: Text('⚠ Perlu Diperbaiki')),
                              ],
                            )
                          : Icon(verified ? Icons.check_circle : Icons.hourglass_top, color: verified ? Colors.green : Colors.orange),
                    ),
                  );
                }),
              ],
            ),
    );
  }
}
