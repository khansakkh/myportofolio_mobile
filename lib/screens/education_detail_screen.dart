import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/education.dart';

class EducationDetailScreen extends StatelessWidget {
  const EducationDetailScreen({required this.education, super.key});

  final Education education;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Edukasi')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                education.institutionName,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              SelectableText('Gelar / Program studi: ${education.degree}'),
              const SizedBox(height: 12),
              Text('Tahun mulai: ${education.startYear}'),
              const SizedBox(height: 12),
              Text(
                'Tahun selesai: ${education.endYear ?? "Masih berlangsung"}',
              ),
              const SizedBox(height: 12),
              Text('Jumlah bintang: ${education.starCount}'),
              const SizedBox(height: 12),
              Text(
                'Ditandai akun pembaca: ${education.isStarred ? "Ya" : "Tidak"}',
              ),
              const SizedBox(height: 12),
              SelectableText(
                'Pemberi bintang: ${education.starredByNames.isEmpty ? "Belum ada" : education.starredByNames}',
              ),
              const SizedBox(height: 12),
              SelectableText('ID: ${education.id ?? "Belum tersedia"}'),
            ],
          ),
        ),
      ),
    );
  }
}
