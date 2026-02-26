import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:cred_assignment/data/datasources/cards_remote_datasource.dart';
import 'package:cred_assignment/data/models/cards_response_model.dart';

void main() {
  group('CardsRemoteDataSource', () {
    test('parses successful 200 response', () async {
      final client = MockClient((request) async {
        final body = json.encode({
          'template_properties': {
            'child_list': [
              {
                'template_properties': {
                  'body': {'title': 't', 'sub_title': 'd'},
                },
              },
            ],
          },
        });
        return http.Response(body, 200);
      });

      final ds = CardsRemoteDataSourceImpl(client: client);
      final result = await ds.fetchCards('http://example.com');
      expect(result, isA<CardsResponseModel>());
      expect(result.items, hasLength(1));
      expect(result.items.first.title, 't');
    });

    test('throws on non-200 status code', () {
      final client = MockClient((request) async {
        return http.Response('error', 404);
      });
      final ds = CardsRemoteDataSourceImpl(client: client);

      expect(ds.fetchCards('url'), throwsException);
    });
  });
}
