import 'package:flutter/material.dart';
import '../../domain/entities/card_item.dart';
import '../../utils/responsive_utils.dart';
import 'mode2_card_widget.dart';

class StaticCardsStack extends StatelessWidget {
  final List<CardItem> cards;

  const StaticCardsStack({
    super.key,
    required this.cards,
  });

  @override
  Widget build(BuildContext context) {
    final headerPadding = ResponsiveUtils.getPadding(context, 20);
    final headerTopPadding = ResponsiveUtils.getPadding(context, 20);
    final headerBottomPadding = ResponsiveUtils.getPadding(context, 16);

    return Column(
      children: [
        // Header
        Padding(
          padding: EdgeInsets.fromLTRB(
            headerPadding,
            headerTopPadding,
            headerPadding,
            headerBottomPadding,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'upcoming bills (${cards.length})'.toUpperCase(),
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: ResponsiveUtils.getFontSize(context, 11),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.8,
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: Row(
                  children: [
                    Text(
                      'view all',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: ResponsiveUtils.getFontSize(context, 12),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(width: ResponsiveUtils.getSpacing(context, 4)),
                    Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.grey.shade500,
                      size: ResponsiveUtils.getIconSize(context, 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Cards in a vertical list for ≤2 items (no carousel, just stacked)
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: ResponsiveUtils.getPadding(context, 20),
            ),
            child: Column(
              children: cards.asMap().entries.map((entry) {
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: ResponsiveUtils.getSpacing(context, 12),
                  ),
                  child: RepaintBoundary(
                    child: Mode2CardWidget(
                      card: entry.value,
                      isActive: true,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}
