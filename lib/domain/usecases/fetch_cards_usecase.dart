import '../entities/card_item.dart';
import '../repositories/cards_repository.dart';

class FetchCardsUseCase {
  final CardsRepository repository;

  FetchCardsUseCase({required this.repository});

  Future<List<CardItem>> call(String url) async {
    return await repository.fetchCards(url);
  }
}

