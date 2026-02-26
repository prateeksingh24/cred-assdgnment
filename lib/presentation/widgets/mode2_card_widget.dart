import 'package:flutter/material.dart';
import 'dart:async';
import '../../domain/entities/card_item.dart';
import '../../utils/responsive_utils.dart';

class Mode2CardWidget extends StatefulWidget {
  final CardItem card;
  final bool isActive;

  const Mode2CardWidget({super.key, required this.card, this.isActive = false});

  @override
  State<Mode2CardWidget> createState() => _Mode2CardWidgetState();
}

class _Mode2CardWidgetState extends State<Mode2CardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _flipController;
  Timer? _flipTimer;
  int _currentFlipIndex = 0;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    if (widget.isActive &&
        widget.card.flipperInfo != null &&
        widget.card.flipperInfo!.items.isNotEmpty) {
      _startFlipping();
    }
  }

  @override
  void didUpdateWidget(Mode2CardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isActive &&
        !oldWidget.isActive &&
        widget.card.flipperInfo != null &&
        widget.card.flipperInfo!.items.isNotEmpty) {
      _startFlipping();
    } else if (!widget.isActive && oldWidget.isActive) {
      _stopFlipping();
    }

    // ensure we don't keep flipping when data disappears while active
    if (widget.isActive &&
        (widget.card.flipperInfo == null ||
            widget.card.flipperInfo!.items.isEmpty)) {
      _stopFlipping();
    }

    // start if we were active and new flip items appear
    if (widget.isActive &&
        !(oldWidget.card.flipperInfo?.items.isNotEmpty ?? false) &&
        (widget.card.flipperInfo?.items.isNotEmpty ?? false)) {
      _startFlipping();
    }
  }

  void _startFlipping() {
    _flipTimer?.cancel();

    _flipTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!mounted || !widget.isActive) return;

      final flipperInfo = widget.card.flipperInfo;
      final items = flipperInfo?.items;
      if (items == null || items.isEmpty) {
        _stopFlipping();
        return;
      }

      _flipController.forward().then((_) {
        if (mounted) {
          setState(() {
            _currentFlipIndex = (_currentFlipIndex + 1) % items.length;
          });
          _flipController.reverse();
        }
      });
    });
  }

  void _stopFlipping() {
    _flipTimer?.cancel();
    _flipController.reset();
  }

  @override
  void dispose() {
    _flipTimer?.cancel();
    _flipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cardPadding = ResponsiveUtils.getPadding(context, 20);
    final horizontalMargin = ResponsiveUtils.getPadding(context, 20);
    final verticalMargin = ResponsiveUtils.getPadding(context, 6);
    final borderRadius = ResponsiveUtils.getBorderRadius(context, 12);

    return RepaintBoundary(
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: horizontalMargin,
          vertical: verticalMargin,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
              spreadRadius: 0,
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 4,
              offset: const Offset(0, 2),
              spreadRadius: 0,
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(cardPadding),
          child: Row(
            children: [
              // Logo - Circular
              if (widget.card.logoUrl != null) ...[
                Container(
                  width: ResponsiveUtils.getIconSize(context, 48),
                  height: ResponsiveUtils.getIconSize(context, 48),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.grey, width: 1),
                  ),
                  child: ClipOval(
                    child: Padding(
                      padding: EdgeInsets.all(
                        ResponsiveUtils.getPadding(context, 8),
                      ),
                      child: Image.network(
                        widget.card.logoUrl!,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.account_balance,
                            color: Colors.grey.shade400,
                            size: ResponsiveUtils.getIconSize(context, 24),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                SizedBox(width: ResponsiveUtils.getSpacing(context, 14)),
              ],

              // Title, Description & Status
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Title
                    Text(
                      widget.card.title,
                      style: TextStyle(
                        fontSize: ResponsiveUtils.getFontSize(context, 17),
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1A1A1A),
                        height: 1.2,
                        letterSpacing: -0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // Description
                    if (widget.card.description.isNotEmpty) ...[
                      SizedBox(height: ResponsiveUtils.getSpacing(context, 4)),
                      Text(
                        widget.card.description,
                        style: TextStyle(
                          fontSize: ResponsiveUtils.getFontSize(context, 13),
                          color: Colors.grey.shade600,
                          height: 1.3,
                          letterSpacing: -0.1,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],

                    // Flipper or Footer text (Due status)
                    SizedBox(height: ResponsiveUtils.getSpacing(context, 6)),
                    if (widget.card.flipperInfo != null &&
                        widget.card.flipperInfo!.items.isNotEmpty)
                      _buildFlipperText(context)
                    else if (widget.card.footerText != null)
                      _buildFooterText(context),
                  ],
                ),
              ),

              SizedBox(width: ResponsiveUtils.getSpacing(context, 16)),

              // Payment Amount Button
              _buildPaymentButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentButton(BuildContext context) {
    final amount = widget.card.paymentAmount ?? '₹0';
    final subtitle = widget.card.footerText;

    return Column(
      children: [
        Container(
          width: ResponsiveUtils.getIconSize(context, 120),
          padding: EdgeInsets.symmetric(
            horizontal: ResponsiveUtils.getPadding(context, 14),
            vertical: ResponsiveUtils.getPadding(context, 10),
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.getBorderRadius(context, 8),
            ),
            border: Border.all(color: Colors.grey.shade400, width: 1.2),
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Autopay icon
                Container(
                  width: ResponsiveUtils.getIconSize(context, 22),
                  height: ResponsiveUtils.getIconSize(context, 22),
                  decoration: const BoxDecoration(
                    color: Color(0xFFE6F4EA),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.autorenew,
                    size: ResponsiveUtils.getIconSize(context, 14),
                    color: const Color(0xFF1E8E3E),
                  ),
                ),
                SizedBox(width: ResponsiveUtils.getSpacing(context, 6)),

                // Amount
                Text(
                  amount,
                  style: TextStyle(
                    fontSize: ResponsiveUtils.getFontSize(context, 16),
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1A1A1A),
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (subtitle != null && subtitle.isNotEmpty) ...[
          SizedBox(height: ResponsiveUtils.getSpacing(context, 4)),
          Text(
            subtitle.toUpperCase(),
            style: TextStyle(
              fontSize: ResponsiveUtils.getFontSize(context, 11),
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E8E3E),
              letterSpacing: 0.6,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFlipperText(BuildContext context) {
    final flipper = widget.card.flipperInfo!;

    return SizedBox(
      height: ResponsiveUtils.getFontSize(context, 16),
      child: AnimatedBuilder(
        animation: _flipController,
        builder: (context, child) {
          final angle = _flipController.value * 3.14159;
          final isHalfway = _flipController.value >= 0.5;

          return Transform(
            alignment: Alignment.centerLeft,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.002)
              ..rotateX(angle),
            child: isHalfway
                ? Transform(
                    alignment: Alignment.centerLeft,
                    transform: Matrix4.identity()..rotateX(3.14159),
                    child: _buildFlipperTextContent(
                      context,
                      flipper.items[_currentFlipIndex],
                    ),
                  )
                : _buildFlipperTextContent(
                    context,
                    flipper.items[_currentFlipIndex],
                  ),
          );
        },
      ),
    );
  }

  Widget _buildFlipperTextContent(BuildContext context, String text) {
    Color textColor = const Color(0xFFE68A00);
    String upperText = text.toUpperCase();

    if (upperText.contains('OVERDUE')) {
      textColor = const Color(0xFFD32F2F);
    } else if (upperText.contains('DUE TODAY')) {
      textColor = const Color(0xFFE68A00);
    } else if (upperText.contains('DUE')) {
      textColor = const Color(0xFFE68A00);
    }

    return Text(
      upperText,
      style: TextStyle(
        fontSize: ResponsiveUtils.getFontSize(context, 11),
        color: textColor,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildFooterText(BuildContext context) {
    final text = widget.card.footerText!;
    final upperText = text.toUpperCase();

    Color textColor = const Color(0xFFE68A00);
    if (upperText.contains('OVERDUE')) {
      textColor = const Color(0xFFD32F2F);
    } else if (upperText.contains('DUE TODAY')) {
      textColor = const Color(0xFFE68A00);
    }

    return Text(
      upperText,
      style: TextStyle(
        fontSize: ResponsiveUtils.getFontSize(context, 11),
        color: textColor,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
