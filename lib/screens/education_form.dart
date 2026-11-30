import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class EducationFormPage extends StatefulWidget {
  const EducationFormPage({super.key});

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _institution = TextEditingController();
  final _degree = TextEditingController();
  final _startYear = TextEditingController();
  final _endYear = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _institution.dispose();
    _degree.dispose();
    _startYear.dispose();
    _endYear.dispose();
    super.dispose();
  }

  String? _validateText(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Kolom ini wajib diisi.';
    if (text.length > 255) return 'Maksimal 255 karakter.';
    return null;
  }

  String? _validateYear(String? value, {bool optional = false}) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return optional ? null : 'Tahun mulai wajib diisi.';
    if (!RegExp(r'^[0-9]{4}$').hasMatch(text) || int.parse(text) == 0) {
      return 'Masukkan tahun 4 digit antara 0001 dan 9999.';
    }
    if (optional) {
      final start = int.tryParse(_startYear.text.trim());
      if (start != null && int.parse(text) < start) {
        return 'Tahun selesai tidak boleh sebelum tahun mulai.';
      }
    }
    return null;
  }

  Future<void> _save() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);
    try {
      final loggedIn = await ensureLoggedIn(context);
      if (!mounted || !loggedIn) return;
      final token = context.read<AuthState>().token;
      if (token == null) return;
      final education = await context.read<ApiClient>().createEducation(
        Education(
          institutionName: _institution.text.trim(),
          degree: _degree.text.trim(),
          startYear: int.parse(_startYear.text.trim()),
          endYear: int.tryParse(_endYear.text.trim()),
        ),
        token: token,
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Edukasi berhasil ditambahkan!'),
          content: SingleChildScrollView(
            child: Text(
              'Data sudah tersimpan di server.\n\n'
              'Institusi: ${education.institutionName}\n\n'
              'Gelar / Program studi: ${education.degree}\n\n'
              'Tahun mulai: ${education.startYear}\n\n'
              'Tahun selesai: ${education.endYear ?? "Masih berlangsung"}',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Lihat daftar'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 401) {
        context.read<AuthState>().clearSession();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Sesi berakhir. Login kembali, lalu tekan Simpan untuk mengirim ulang.',
            ),
          ),
        );
        await ensureLoggedIn(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error.statusCode == 403
                  ? 'Akun ini tidak memiliki izin menambahkan edukasi (403). Gunakan akun pemilik portofolio.'
                  : 'Edukasi gagal disimpan (${error.statusCode}). Periksa isian formulir.',
            ),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tidak dapat menghubungi server. Isian formulir tetap tersimpan.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Edukasi'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Riwayat pendidikan',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Isi pendidikanmu. Tahun selesai boleh dikosongkan jika masih berlangsung.',
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _institution,
                      enabled: !_isSubmitting,
                      decoration: const InputDecoration(
                        labelText: 'Nama institusi',
                        border: OutlineInputBorder(),
                      ),
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      validator: _validateText,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _degree,
                      enabled: !_isSubmitting,
                      decoration: const InputDecoration(
                        labelText: 'Gelar / Program studi',
                        border: OutlineInputBorder(),
                      ),
                      textInputAction: TextInputAction.next,
                      validator: _validateText,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _startYear,
                      enabled: !_isSubmitting,
                      decoration: const InputDecoration(
                        labelText: 'Tahun mulai',
                        hintText: '2025',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      validator: (value) => _validateYear(value),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _endYear,
                      enabled: !_isSubmitting,
                      decoration: const InputDecoration(
                        labelText: 'Tahun selesai (opsional)',
                        hintText: '2029',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      validator: (value) =>
                          _validateYear(value, optional: true),
                      onFieldSubmitted: (_) => _save(),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _isSubmitting ? null : _save,
                      icon: const Icon(Icons.save_outlined),
                      label: Text(_isSubmitting ? 'Menyimpan...' : 'Simpan'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
