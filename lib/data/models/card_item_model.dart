import 'package:equatable/equatable.dart';

class CardItemModel extends Equatable {
  final String title;
  final String formattedTitle;
  final String description;
  final String? tag;
  final String? logoUrl;
  final String? paymentAmount;
  final CtaConfig? ctaConfig;
  final FlipperConfig? flipperConfig;
  final String? footerText;

  const CardItemModel({
    required this.title,
    required this.formattedTitle,
    required this.description,
    this.tag,
    this.logoUrl,
    this.paymentAmount,
    this.ctaConfig,
    this.flipperConfig,
    this.footerText,
  });

  factory CardItemModel.fromJson(Map<String, dynamic> json) {
    // Navigate to template_properties.body
    final templateProps = json['template_properties'] as Map<String, dynamic>? ?? {};
    final body = templateProps['body'] as Map<String, dynamic>? ?? {};

    // Extract basic info
    final title = body['title'] as String? ?? '';
    final subTitle = body['sub_title'] as String? ?? '';
    final paymentAmount = body['payment_amount'] as String? ?? '';
    final paymentTag = body['payment_tag'] as String?;
    final footerText = body['footer_text'] as String?;

    // Extract logo URL
    final logo = body['logo'] as Map<String, dynamic>?;
    final logoUrl = logo?['url'] as String?;

    // Parse CTA from ctas.primary
    final ctaConfig = _parseCtaConfig(templateProps);

    // Parse flipper from body.flipper_config
    final flipperConfig = _parseFlipperConfig(body);

    return CardItemModel(
      title: title,
      formattedTitle: title,
      description: subTitle,
      tag: paymentTag,
      logoUrl: logoUrl,
      paymentAmount: paymentAmount,
      ctaConfig: ctaConfig,
      flipperConfig: flipperConfig,
      footerText: footerText,
    );
  }

  static CtaConfig? _parseCtaConfig(Map<String, dynamic> templateProps) {
    final ctas = templateProps['ctas'] as Map<String, dynamic>?;
    if (ctas != null) {
      final primary = ctas['primary'] as Map<String, dynamic>?;
      if (primary != null) {
        return CtaConfig.fromJson(primary);
      }
    }
    return null;
  }

  static FlipperConfig? _parseFlipperConfig(Map<String, dynamic> body) {
    final flipperConfig = body['flipper_config'] as Map<String, dynamic>?;
    if (flipperConfig != null) {
      final items = flipperConfig['items'] as List<dynamic>?;
      if (items != null && items.isNotEmpty) {
        return FlipperConfig.fromJson(flipperConfig);
      }
    }
    return null;
  }

  @override
  List<Object?> get props => [
        title,
        formattedTitle,
        description,
        tag,
        logoUrl,
        paymentAmount,
        ctaConfig,
        flipperConfig,
        footerText,
      ];
}

class CtaConfig extends Equatable {
  final String text;
  final String? bgColor;
  final String? textColor;

  const CtaConfig({
    required this.text,
    this.bgColor,
    this.textColor,
  });

  factory CtaConfig.fromJson(Map<String, dynamic> json) {
    return CtaConfig(
      text: json['title'] as String? ?? '',
      bgColor: json['background_color'] as String?,
      textColor: json['text_color'] as String?,
    );
  }

  @override
  List<Object?> get props => [text, bgColor, textColor];
}

class FlipperConfig extends Equatable {
  final List<String> items;

  const FlipperConfig({required this.items});

  factory FlipperConfig.fromJson(Map<String, dynamic> json) {
    final items = <String>[];

    final itemsList = json['items'] as List<dynamic>?;
    if (itemsList != null) {
      for (var item in itemsList) {
        if (item is Map<String, dynamic>) {
          final text = item['text'] as String?;
          if (text != null && text.isNotEmpty) {
            items.add(text);
          }
        }
      }
    }

    return FlipperConfig(items: items);
  }

  @override
  List<Object?> get props => [items];
}
