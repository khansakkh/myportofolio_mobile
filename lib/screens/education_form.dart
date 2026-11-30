import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';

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
      return 'Masukkan tahun 4 digit (0001–9999).';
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
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ringkasan Edukasi'),
        content: SingleChildScrollView(
          child: Text(
            'Institusi: ${_institution.text.trim()}\n\n'
            'Gelar / Program studi: ${_degree.text.trim()}\n\n'
            'Tahun mulai: ${_startYear.text.trim()}\n\n'
            'Tahun selesai: ${_endYear.text.trim().isEmpty ? "Masih berlangsung" : _endYear.text.trim()}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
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
                      onPressed: _save,
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Simpan'),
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
