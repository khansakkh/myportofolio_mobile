import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

Future<void> openEducation(WidgetTester tester) async {
  final api = ApiClient();
  addTearDown(api.close);
  await tester.pumpWidget(MyApp(apiClient: api));
  await tester.ensureVisible(find.text('Tambah Edukasi'));
  await tester.tap(find.text('Tambah Edukasi'));
  await tester.pumpAndSettle();
}

Future<void> save(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Simpan'));
  await tester.tap(find.text('Simpan'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('education opens by card and Back restores Home', (tester) async {
    await openEducation(tester);
    expect(find.byType(EducationFormPage), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Selamat datang di MyPortfolio Mobile!'), findsOneWidget);
  });

  testWidgets('drawer opens education and Home clears the form route', (
    tester,
  ) async {
    final api = ApiClient();
    addTearDown(api.close);
    await tester.pumpWidget(MyApp(apiClient: api));
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Education'));
    await tester.pumpAndSettle();
    expect(find.byType(EducationFormPage), findsOneWidget);
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.byType(EducationFormPage), findsNothing);
    expect(
      Navigator.of(tester.element(find.text('MyPortfolio'))).canPop(),
      isFalse,
    );
  });

  testWidgets(
    'rejects whitespace, excessive text, malformed and reversed years',
    (tester) async {
      await openEducation(tester);
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), '   ');
      await tester.enterText(fields.at(1), List.filled(256, 'a').join());
      await tester.enterText(fields.at(2), '20xx');
      await save(tester);
      expect(find.text('Kolom ini wajib diisi.'), findsOneWidget);
      expect(find.text('Maksimal 255 karakter.'), findsOneWidget);
      expect(find.text('Masukkan tahun 4 digit (0001–9999).'), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      await tester.enterText(fields.at(0), 'Universitas Indonesia');
      await tester.enterText(fields.at(1), 'Sistem Informasi');
      await tester.enterText(fields.at(2), '2025');
      await tester.enterText(fields.at(3), '2024');
      await save(tester);
      expect(
        find.text('Tahun selesai tidak boleh sebelum tahun mulai.'),
        findsOneWidget,
      );
      expect(find.byType(AlertDialog), findsNothing);
    },
  );

  testWidgets(
    'valid summary and optional end year remain editable on a narrow screen',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await openEducation(tester);
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), ' Universitas Indonesia ');
      await tester.enterText(fields.at(1), 'Sistem Informasi');
      await tester.enterText(fields.at(2), '2025');
      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      await save(tester);
      expect(find.text('Ringkasan Edukasi'), findsOneWidget);
      expect(
        find.textContaining('Institusi: Universitas Indonesia'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Gelar / Program studi: Sistem Informasi'),
        findsOneWidget,
      );
      expect(find.textContaining('Tahun mulai: 2025'), findsOneWidget);
      expect(
        find.textContaining('Tahun selesai: Masih berlangsung'),
        findsOneWidget,
      );
      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();
      await tester.enterText(fields.at(3), '2029');
      await save(tester);
      expect(find.textContaining('Tahun selesai: 2029'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
