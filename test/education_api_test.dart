import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:test/test.dart';

const educationPayload = {
  'id': 7,
  'institution_name': 'Universitas Indonesia',
  'degree': 'Sistem Informasi',
  'start_year': 2025,
  'end_year': null,
  'star_count': 2,
  'is_starred': false,
  'starred_by_names': 'reader, visitor',
};

void main() {
  test(
    'Education uses integer IDs, nullable end years and safe optional defaults',
    () {
      final json = Map<String, dynamic>.from(educationPayload)
        ..remove('end_year')
        ..remove('star_count')
        ..remove('is_starred')
        ..remove('starred_by_names');
      final education = Education.fromJson(json);
      expect(education.id, 7);
      expect(education.institutionName, 'Universitas Indonesia');
      expect(education.endYear, isNull);
      expect(education.starCount, 0);
      expect(education.isStarred, isFalse);
      expect(education.starredByNames, '');
      expect(education.period, '2025 - Sekarang');
    },
  );

  test('Education sends only writable snake_case serializer fields', () {
    expect(Education.fromJson(educationPayload).toJson(), {
      'institution_name': 'Universitas Indonesia',
      'degree': 'Sistem Informasi',
      'start_year': 2025,
      'end_year': null,
    });
  });

  test('GET education is public and parses all detail fields', () async {
    final api = ApiClient(
      baseUrl: 'https://portfolio.example/',
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(
          request.url.toString(),
          'https://portfolio.example/api/v1/education/',
        );
        expect(request.headers.containsKey('authorization'), isFalse);
        return http.Response(jsonEncode([educationPayload]), 200);
      }),
    );
    addTearDown(api.close);
    final education = (await api.getEducations()).single;
    expect(education.degree, 'Sistem Informasi');
    expect(education.starCount, 2);
    expect(education.starredByNames, 'reader, visitor');
  });

  test('POST education authenticates and preserves integer years', () async {
    final api = ApiClient(
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/v1/education/');
        expect(request.headers['authorization'], 'Token owner-token');
        expect(request.headers['content-type'], contains('application/json'));
        expect(jsonDecode(request.body), {
          'institution_name': 'Universitas Indonesia',
          'degree': 'Sistem Informasi',
          'start_year': 2025,
          'end_year': 2029,
        });
        return http.Response(
          jsonEncode({...educationPayload, 'end_year': 2029}),
          201,
        );
      }),
    );
    addTearDown(api.close);
    final created = await api.createEducation(
      const Education(
        institutionName: 'Universitas Indonesia',
        degree: 'Sistem Informasi',
        startYear: 2025,
        endYear: 2029,
      ),
      token: 'owner-token',
    );
    expect(created.id, 7);
    expect(created.endYear, 2029);
    expect(created.period, '2025 - 2029');
  });

  test('an empty education response is a valid empty list', () async {
    final api = ApiClient(
      client: MockClient((_) async => http.Response('[]', 200)),
    );
    addTearDown(api.close);
    expect(await api.getEducations(), isEmpty);
  });

  for (final status in [400, 401, 403, 500]) {
    test('POST preserves HTTP $status in ApiException', () async {
      final api = ApiClient(
        client: MockClient(
          (_) async => http.Response('{"detail":"Rejected"}', status),
        ),
      );
      addTearDown(api.close);
      await expectLater(
        api.createEducation(
          Education.fromJson(educationPayload),
          token: 'token',
        ),
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'status',
            status,
          ),
        ),
      );
    });
  }

  test('GET failures throw instead of masquerading as an empty list', () async {
    final api = ApiClient(
      client: MockClient((_) async => http.Response('Unavailable', 503)),
    );
    addTearDown(api.close);
    await expectLater(
      api.getEducations(),
      throwsA(
        isA<ApiException>().having((error) => error.statusCode, 'status', 503),
      ),
    );
  });
}
