import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'main.dart';
import 'dashboard_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  String _role = 'siswa';
  final _identifierCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  List<Map<String, dynamic>> _demoAccounts = [];
  String? _selectedDemo;

  @override
  void initState() {
    super.initState();
    _loadDemoAccounts();
  }

  Color get _primaryColor {
    if (_role == 'guru') return const Color(0xFF10B981);
    if (_role == 'admin') return const Color(0xFF6366F1);
    return const Color(0xFF3B82F6);
  }

  Color get _bgColor {
    if (_role == 'guru') return const Color(0xFFECFDF5);
    if (_role == 'admin') return const Color(0xFFEEF2FF);
    return const Color(0xFFEFF6FF);
  }

  Future<void> _loadDemoAccounts() async {
    setState(() {
      _demoAccounts = [];
      _selectedDemo = null;
    });
    try {
      List<dynamic> data = [];
      if (_role == 'siswa') {
        data = await supabase.from('siswa').select('nama, email').order('id');
      } else if (_role == 'guru') {
        data = await supabase.from('guru').select('nama_guru, jabatan').order('id');
      } else {
        data = await supabase.from('admin').select('username').order('id');
      }
      setState(() {
        _demoAccounts = List<Map<String, dynamic>>.from(data);
      });
    } catch (_) {}
  }

  Future<void> _handleLogin() async {
    final idText = _identifierCtrl.text.trim();
    final pass = _passwordCtrl.text;
    if (idText.isEmpty || pass.isEmpty) return;

    setState(() => _loading = true);
    try {
      Map<String, dynamic>? record;
      if (_role == 'siswa') {
        record = await supabase
            .from('siswa')
            .select()
            .or('nama.ilike.$idText,email.ilike.$idText')
            .maybeSingle();
      } else if (_role == 'guru') {
        record = await supabase
            .from('guru')
            .select()
            .or('nama_guru.ilike.$idText,email.ilike.$idText')
            .maybeSingle();
      } else {
        record = await supabase
            .from('admin')
            .select()
            .ilike('username', idText)
            .maybeSingle();
      }

      if (record == null || record['password'] != pass) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Akun tidak ditemukan atau sandi salah!')),
        );
        return;
      }

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => DashboardPage(
            role: _role,
            userName: record!['nama'] ?? record['nama_guru'] ?? record['username'],
            nis: record['NIS']?.toString(),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: _primaryColor.withOpacity(0.2)),
                boxShadow: [
                  BoxShadow(
                    color: _primaryColor.withOpacity(0.12),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text(
                        'Pixerplone.',
                        style: GoogleFonts.outfit(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: _primaryColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _bgColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'RPL',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: _primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Sistem Piket Digital Kelas Exerplone',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  const SizedBox(height: 20),

                  // Role Selector
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'siswa', label: Text('Siswa')),
                      ButtonSegment(value: 'guru', label: Text('Guru')),
                      ButtonSegment(value: 'admin', label: Text('Admin')),
                    ],
                    selected: {_role},
                    onSelectionChanged: (val) {
                      setState(() => _role = val.first);
                      _loadDemoAccounts();
                    },
                  ),
                  const SizedBox(height: 16),

                  // Demo Account Dropdown
                  DropdownButtonFormField<String>(
                    value: _selectedDemo,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Pilih Akun Demo',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                    items: _demoAccounts.map((acc) {
                      final name = acc['nama'] ?? acc['nama_guru'] ?? acc['username'] ?? '';
                      return DropdownMenuItem<String>(
                        value: name.toString(),
                        child: Text(name.toString(), overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedDemo = val;
                          _identifierCtrl.text = val;
                          _passwordCtrl.text = 'piket 123';
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 14),

                  TextField(
                    controller: _identifierCtrl,
                    decoration: InputDecoration(
                      labelText: 'Nama Lengkap / Email',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  const SizedBox(height: 14),

                  TextField(
                    controller: _passwordCtrl,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      labelText: 'Kata Sandi (Default: piket 123)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      suffixIcon: IconButton(
                        icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: _loading ? null : _handleLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: _loading
                        ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('Masuk & Mulai Piket', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
