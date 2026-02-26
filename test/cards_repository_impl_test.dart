import 'package:flutter_test/flutter_test.dart';
import 'package:cred_assignment/data/repositories/cards_repository_impl.dart';
import 'package:cred_assignment/data/datasources/cards_remote_datasource.dart';
import 'package:cred_assignment/data/models/cards_response_model.dart';
import 'package:cred_assignment/data/models/card_item_model.dart';
import 'package:cred_assignment/domain/entities/card_item.dart';

class _FakeRemote implements CardsRemoteDataSource {
  final Future<CardsResponseModel> Function(String url) _handler;
  _FakeRemote(this._handler);
  @override
  Future<CardsResponseModel> fetchCards(String url) => _handler(url);
}

void main() {
  group('CardsRepositoryImpl', () {
    test('converts models to entities', () async {
      final model = CardItemModel(
        title: 't',
        formattedTitle: 't',
        description: 'd',
        tag: null,
        logoUrl: null,
        paymentAmount: null,
        ctaConfig: null,
        flipperConfig: null,
        footerText: 'foot',
      );
      final response = CardsResponseModel(items: [model]);

      final repo = CardsRepositoryImpl(
        remoteDataSource: _FakeRemote((_) async => response),
      );

      final result = await repo.fetchCards('url');
      expect(result, hasLength(1));
      expect(
        result.first,
        const CardItem(
          title: 't',
          formattedTitle: 't',
          description: 'd',
          footerText: 'foot',
        ),
      );
    });

    test('propagates error from remote source', () async {
      final repo = CardsRepositoryImpl(
        remoteDataSource: _FakeRemote((_) async => throw Exception('fail')),
      );

      expect(repo.fetchCards('url'), throwsException);
    });
  });
}
