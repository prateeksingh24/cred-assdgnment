import '../entities/card_item.dart';

abstract class CardsRepository {
  Future<List<CardItem>> fetchCards(String url);
}

