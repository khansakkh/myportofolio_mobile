import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/education_detail_screen.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

import 'education_api_test.dart' show educationPayload;

Future<http.Response> defaultResponse(http.Request request) async {
  if (request.method == 'GET') {
    return http.Response(jsonEncode([educationPayload]), 200);
  }
  if (request.url.path == '/api/v1/auth/token/') {
    return http.Response('{"token":"new-token"}', 200);
  }
  if (request.url.path == '/api/v1/auth/logout/') {
    return http.Response('', 204);
  }
  return http.Response(
    jsonEncode({
      ...educationPayload,
      ...jsonDecode(request.body) as Map<String, dynamic>,
    }),
    201,
  );
}

Future<void> startApp(
  WidgetTester tester, {
  String? token = 'owner-token',
  Future<http.Response> Function(http.Request)? respond,
}) async {
  final api = ApiClient(client: MockClient(respond ?? defaultResponse));
  addTearDown(api.close);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: api),
        ChangeNotifierProvider(
          create: (_) => AuthState(api, initialToken: token),
        ),
      ],
      child: MaterialApp(home: MyHomePage()),
    ),
  );
}

Future<void> openEducation(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Tambah Edukasi'));
  await tester.tap(find.text('Tambah Edukasi'));
  await tester.pumpAndSettle();
}

Future<void> fillEducation(WidgetTester tester) async {
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), ' Universitas Indonesia ');
  await tester.enterText(fields.at(1), 'Sistem Informasi');
  await tester.enterText(fields.at(2), '2025');
}

Future<void> save(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Simpan'));
  await tester.tap(find.text('Simpan'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('education opens by card and device Back restores Home', (
    tester,
  ) async {
    await startApp(tester);
    await openEducation(tester);
    expect(find.byType(EducationFormPage), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Selamat datang di MyPortfolio Mobile!'), findsOneWidget);
  });

  testWidgets('drawer opens education and Home clears the form route', (
    tester,
  ) async {
    await startApp(tester);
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

  testWidgets('invalid fields never trigger POST', (tester) async {
    var posts = 0;
    await startApp(
      tester,
      respond: (request) async {
        if (request.method == 'POST') posts++;
        return defaultResponse(request);
      },
    );
    await openEducation(tester);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '   ');
    await tester.enterText(fields.at(1), List.filled(256, 'a').join());
    await tester.enterText(fields.at(2), '20xx');
    await save(tester);
    expect(find.text('Kolom ini wajib diisi.'), findsOneWidget);
    expect(find.text('Maksimal 255 karakter.'), findsOneWidget);
    expect(
      find.text('Masukkan tahun 4 digit antara 0001 dan 9999.'),
      findsOneWidget,
    );
    expect(find.byType(AlertDialog), findsNothing);
    await fillEducation(tester);
    await tester.enterText(fields.at(3), '2024');
    await save(tester);
    expect(
      find.text('Tahun selesai tidak boleh sebelum tahun mulai.'),
      findsOneWidget,
    );
    expect(posts, 0);
  });

  testWidgets('POST succeeds on a narrow screen, then the saved list opens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var posted = false;
    await startApp(
      tester,
      respond: (request) async {
        if (request.method == 'POST') {
          posted = true;
          expect(request.headers['authorization'], 'Token owner-token');
          expect(jsonDecode(request.body)['end_year'], isNull);
        }
        return defaultResponse(request);
      },
    );
    await openEducation(tester);
    await fillEducation(tester);
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    await save(tester);
    expect(posted, isTrue);
    expect(find.text('Edukasi berhasil ditambahkan!'), findsOneWidget);
    expect(
      find.textContaining('Institusi: Universitas Indonesia'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Tahun selesai: Masih berlangsung'),
      findsOneWidget,
    );
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lihat daftar'));
    await tester.pumpAndSettle();
    expect(find.byType(EducationListScreen), findsOneWidget);
    expect(find.text('Universitas Indonesia'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'public list and detail work while Add Education requests login',
    (tester) async {
      await startApp(tester, token: null);
      await tester.ensureVisible(find.text('Lihat Edukasi'));
      await tester.tap(find.text('Lihat Edukasi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Universitas Indonesia'));
      await tester.pumpAndSettle();
      expect(find.byType(EducationDetailScreen), findsOneWidget);
      expect(find.text('Tahun mulai: 2025'), findsOneWidget);
      expect(find.text('Jumlah bintang: 2'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tambah Edukasi'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(EducationFormPage), findsNothing);
    },
  );

  testWidgets('list shows loading, Retry, and an empty result after retry', (
    tester,
  ) async {
    final pending = Completer<http.Response>();
    var requests = 0;
    await startApp(
      tester,
      respond: (request) async {
        requests++;
        if (requests == 1) return pending.future;
        return http.Response('[]', 200);
      },
    );
    await tester.ensureVisible(find.text('Lihat Edukasi'));
    await tester.tap(find.text('Lihat Edukasi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    pending.complete(http.Response('Unavailable', 503));
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada riwayat edukasi.'), findsOneWidget);
    expect(requests, 2);
  });

  testWidgets('list reloads after adding education from its action button', (
    tester,
  ) async {
    var stored = false;
    var gets = 0;
    await startApp(
      tester,
      respond: (request) async {
        if (request.method == 'GET') {
          gets++;
          return http.Response(
            jsonEncode(stored ? [educationPayload] : []),
            200,
          );
        }
        stored = true;
        return defaultResponse(request);
      },
    );
    await tester.ensureVisible(find.text('Lihat Edukasi'));
    await tester.tap(find.text('Lihat Edukasi'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada riwayat edukasi.'), findsOneWidget);
    await tester.tap(find.text('Tambah Edukasi'));
    await tester.pumpAndSettle();
    await fillEducation(tester);
    await save(tester);
    await tester.tap(find.text('Lihat daftar'));
    await tester.pumpAndSettle();
    expect(gets, 2);
    expect(find.text('Universitas Indonesia'), findsOneWidget);
  });

  for (final status in [400, 403]) {
    testWidgets('HTTP $status preserves inputs and does not report success', (
      tester,
    ) async {
      await startApp(
        tester,
        respond: (_) async => http.Response('Rejected', status),
      );
      await openEducation(tester);
      await fillEducation(tester);
      await save(tester);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(EducationFormPage), findsOneWidget);
      expect(find.text(' Universitas Indonesia '), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
    });
  }

  testWidgets(
    '401 clears the old session and keeps form values for explicit retry',
    (tester) async {
      var posts = 0;
      await startApp(
        tester,
        respond: (request) async {
          if (request.url.path == '/api/v1/education/' &&
              request.method == 'POST') {
            posts++;
            if (posts == 1) {
              return http.Response('{"detail":"Invalid token"}', 401);
            }
            expect(request.headers['authorization'], 'Token new-token');
          }
          return defaultResponse(request);
        },
      );
      await openEducation(tester);
      await fillEducation(tester);
      await save(tester);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(
        tester.element(find.byType(LoginScreen)).read<AuthState>().token,
        isNull,
      );
      await tester.enterText(find.byType(TextFormField).at(0), 'owner');
      await tester.enterText(find.byType(TextFormField).at(1), 'test-password');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle();
      expect(find.byType(EducationFormPage), findsOneWidget);
      expect(find.text(' Universitas Indonesia '), findsOneWidget);
      expect(posts, 1);
      await save(tester);
      expect(posts, 2);
      expect(find.text('Edukasi berhasil ditambahkan!'), findsOneWidget);
    },
  );
}
