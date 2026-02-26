import 'package:equatable/equatable.dart';
import 'card_item_model.dart';

class CardsResponseModel extends Equatable {
  final List<CardItemModel> items;

  const CardsResponseModel({required this.items});

  factory CardsResponseModel.fromJson(dynamic json) {
    List<CardItemModel> items = [];

    try {
      if (json is Map<String, dynamic>) {
        // Navigate to template_properties.child_list
        final templateProps = json['template_properties'] as Map<String, dynamic>?;
        if (templateProps != null) {
          final childList = templateProps['child_list'] as List<dynamic>?;
          if (childList != null) {
            items = childList
                .where((item) => item is Map<String, dynamic>)
                .map((item) => CardItemModel.fromJson(item as Map<String, dynamic>))
                .toList();
          }
        }
      }
    } catch (e) {
      // Silent catch - return empty list on error
    }

    return CardsResponseModel(items: items);
  }

  @override
  List<Object?> get props => [items];
}
