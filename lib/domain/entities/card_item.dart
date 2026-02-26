import 'package:equatable/equatable.dart';
import '../../data/models/card_item_model.dart';

class CardItem extends Equatable {
  final String title;
  final String formattedTitle;
  final String description;
  final String? tag;
  final String? logoUrl;
  final String? paymentAmount;
  final CtaInfo? ctaInfo;
  final FlipperInfo? flipperInfo;
  final String? footerText;

  const CardItem({
    required this.title,
    required this.formattedTitle,
    required this.description,
    this.tag,
    this.logoUrl,
    this.paymentAmount,
    this.ctaInfo,
    this.flipperInfo,
    this.footerText,
  });

  factory CardItem.fromModel(CardItemModel model) {
    return CardItem(
      title: model.title,
      formattedTitle: model.formattedTitle,
      description: model.description,
      tag: model.tag,
      logoUrl: model.logoUrl,
      paymentAmount: model.paymentAmount,
      ctaInfo: model.ctaConfig != null
          ? CtaInfo.fromModel(model.ctaConfig!)
          : null,
      flipperInfo: model.flipperConfig != null
          ? FlipperInfo.fromModel(model.flipperConfig!)
          : null,
      footerText: model.footerText,
    );
  }

  @override
  List<Object?> get props => [
        title,
        formattedTitle,
        description,
        tag,
        logoUrl,
        paymentAmount,
        ctaInfo,
        flipperInfo,
        footerText,
      ];
}

class CtaInfo extends Equatable {
  final String text;
  final String? bgColor;
  final String? textColor;

  const CtaInfo({
    required this.text,
    this.bgColor,
    this.textColor,
  });

  factory CtaInfo.fromModel(CtaConfig model) {
    return CtaInfo(
      text: model.text,
      bgColor: model.bgColor,
      textColor: model.textColor,
    );
  }

  @override
  List<Object?> get props => [text, bgColor, textColor];
}

class FlipperInfo extends Equatable {
  final List<String> items;

  const FlipperInfo({required this.items});

  factory FlipperInfo.fromModel(FlipperConfig model) {
    return FlipperInfo(items: model.items);
  }

  @override
  List<Object?> get props => [items];
}
