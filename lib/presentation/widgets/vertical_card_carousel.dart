import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/card_item.dart';
import '../../utils/responsive_utils.dart';
import '../bloc/carousel/carousel_bloc.dart';
import '../bloc/carousel/carousel_event.dart';
import '../bloc/carousel/carousel_state.dart';
import 'card_widget.dart';

class VerticalCardCarousel extends StatefulWidget {
  final List<CardItem> cards;

  const VerticalCardCarousel({
    super.key,
    required this.cards,
  });

  @override
  State<VerticalCardCarousel> createState() => _VerticalCardCarouselState();
}

class _VerticalCardCarouselState extends State<VerticalCardCarousel>
    with TickerProviderStateMixin {
  late PageController _pageController;
  late ValueNotifier<double> _currentPageNotifier;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 1.0);
    _currentPageNotifier = ValueNotifier<double>(0.0);

    _pageController.addListener(() {
      if (_pageController.hasClients) {
        final newIndex = (_pageController.page ?? 0).round().clamp(0, widget.cards.length - 1);
        context.read<CarouselBloc>().add(UpdateCurrentIndex(newIndex));
        _currentPageNotifier.value = _pageController.page ?? 0;
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _currentPageNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final headerPadding = ResponsiveUtils.getPadding(context, 20);
    final headerTopPadding = ResponsiveUtils.getPadding(context, 20);
    final headerBottomPadding = ResponsiveUtils.getPadding(context, 10);

    return BlocBuilder<CarouselBloc, CarouselState>(
      builder: (context, carouselState) {
        final currentCardIndex = carouselState.currentIndex;
        final int? prevCardIndex = currentCardIndex > 0 ? currentCardIndex - 1 : null;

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
                    'upcoming bills (${widget.cards.length})'.toUpperCase(),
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

            // FEATURED PREVIOUS CARD - Show only if previous card exists
            if (prevCardIndex != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 0),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (Widget child, Animation<double> animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.1),
                          end: Offset.zero,
                        ).animate(CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOutCubic,
                        )),
                        child: child,
                      ),
                    );
                  },
                  child: Container(
                    key: ValueKey<int>(prevCardIndex),
                    child: CardWidget(
                      card: widget.cards[prevCardIndex],
                      isActive: true,
                    ),
                  ),
                ),
              ),

            // Card Stack with PageView
            Expanded(
              child: ValueListenableBuilder<double>(
                valueListenable: _currentPageNotifier,
                builder: (context, currentPage, child) {
                  return Stack(
                    children: [
                      // Render stacked cards
                      for (int i = math.min(widget.cards.length - 1, currentPage.round() + 3);
                          i >= currentPage.round();
                          i--)
                        _buildStackedCard(i, currentPage, context),

                      // Invisible PageView for gesture handling
                      PageView.builder(
                        controller: _pageController,
                        scrollDirection: Axis.vertical,
                        itemCount: widget.cards.length,
                        physics: const BouncingScrollPhysics(),
                        itemBuilder: (context, index) => const SizedBox.shrink(),
                      ),
                    ],
                  );
                },
              ),
            ),

            // Page Indicators
            ValueListenableBuilder<double>(
              valueListenable: _currentPageNotifier,
              builder: (context, currentPage, child) {
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: ResponsiveUtils.getPadding(context, 28),
                    top: ResponsiveUtils.getPadding(context, 8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      widget.cards.length,
                      (index) {
                        double distance = (currentPage - index).abs();
                        bool isActive = distance < 0.5;

                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                          margin: EdgeInsets.symmetric(
                            horizontal: ResponsiveUtils.getSpacing(context, 3),
                          ),
                          width: isActive
                            ? ResponsiveUtils.getSpacing(context, 20)
                            : ResponsiveUtils.getSpacing(context, 6),
                          height: ResponsiveUtils.getSpacing(context, 6),
                          decoration: BoxDecoration(
                            color: isActive
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(
                              ResponsiveUtils.getBorderRadius(context, 3),
                            ),
                          ),
                        );
                      },
                    ),
        ));
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildStackedCard(int index, double currentPage, BuildContext context) {
    final currentIndex = currentPage.round();
    final isCurrentCard = index == currentIndex;
    final stackPosition = index - currentIndex;

    // Calculate scroll progress for smooth transitions
    final scrollProgress = (currentPage - currentIndex).clamp(0.0, 1.0);

    double verticalOffset;
    double scale;
    double opacity;
    double elevation;

    // Get responsive offset values
    final screenHeight = ResponsiveUtils.getScreenHeight(context);
    final baseOffset = ResponsiveUtils.getSpacing(context, 14);
    final swipeDistance = screenHeight * 0.6; // Responsive swipe distance

    if (stackPosition < 0) {
      // Cards already swiped away - hide them completely
      return const SizedBox.shrink();
    } else if (stackPosition == 0) {
      // CURRENT TOP CARD - moves UP and fades out when swiping
      verticalOffset = 0.0 - (scrollProgress * swipeDistance);
      scale = 1.0 - (scrollProgress * 0.15);
      opacity = 1.0 - (scrollProgress * 2.0);
      elevation = 8.0 + (scrollProgress * 6.0);
    } else if (stackPosition == 1) {
      // NEXT CARD - slides UP to become new top card
      verticalOffset = 0.0 + baseOffset - (scrollProgress * baseOffset);
      scale = 0.96 + (scrollProgress * 0.04);
      opacity = 1.0;
      elevation = 4.0 + (scrollProgress * 4.0);
    } else if (stackPosition == 2) {
      // THIRD CARD - visible as hint below
      verticalOffset = 0.0 + (baseOffset * 1.7) - (scrollProgress * (baseOffset * 0.7));
      scale = 0.92 + (scrollProgress * 0.04);
      opacity = 1.0;
      elevation = 2.0;
    } else if (stackPosition == 3) {
      // FOURTH CARD - barely visible hint
      verticalOffset = 0.0 + (baseOffset * 2.3);
      scale = 0.88;
      opacity = 1.0;
      elevation = 1.0;
    } else {
      // DEEPER CARDS - hidden
      return const SizedBox.shrink();
    }

    return Positioned(
      top: verticalOffset,
      left: 0,
      right: 0,
      child: IgnorePointer(
        ignoring: !isCurrentCard,
        child: Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Transform.scale(
            scale: scale,
            child: Material(
              elevation: elevation,
              borderRadius: BorderRadius.circular(
                ResponsiveUtils.getBorderRadius(context, 12),
              ),
              color: Colors.transparent,
              child: RepaintBoundary(
                child: CardWidget(
                  card: widget.cards[index],
                  isActive: isCurrentCard,
                ),
              ),
            ),
          ),
        ),
      ));
  }
}
