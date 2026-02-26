import '../../domain/entities/card_item.dart';
import '../../domain/repositories/cards_repository.dart';
import '../datasources/cards_remote_datasource.dart';

class CardsRepositoryImpl implements CardsRepository {
  final CardsRemoteDataSource remoteDataSource;

  CardsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<CardItem>> fetchCards(String url) async {
    try {
      final response = await remoteDataSource.fetchCards(url);
      return response.items.map((model) => CardItem.fromModel(model)).toList();
    } catch (e) {
      rethrow;
    }
  }
}

