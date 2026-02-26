import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/cards_response_model.dart';

abstract class CardsRemoteDataSource {
  Future<CardsResponseModel> fetchCards(String url);
}

class CardsRemoteDataSourceImpl implements CardsRemoteDataSource {
  final http.Client client;

  CardsRemoteDataSourceImpl({required this.client});

  @override
  Future<CardsResponseModel> fetchCards(String url) async {
    try {
      final response = await client.get(
        Uri.parse(url),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        return CardsResponseModel.fromJson(jsonData);
      } else {
        throw Exception('Failed to load cards: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }
}
