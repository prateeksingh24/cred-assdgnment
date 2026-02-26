import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/card_item.dart';
import '../../utils/responsive_utils.dart';
import '../bloc/cards/cards_bloc.dart';
import '../bloc/cards/cards_event.dart';
import '../bloc/cards/cards_state.dart';
import '../widgets/vertical_card_carousel.dart';
import '../widgets/static_cards_stack.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const String mock1Url = 'https://api.mocklets.com/p26/mock1';
  static const String mock2Url = 'https://api.mocklets.com/p26/mock2';

  String _currentMockUrl = mock2Url;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CardsBloc>().add(FetchCardsEvent(_currentMockUrl));
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = ResponsiveUtils.getScreenWidth(context);
    final screenHeight = ResponsiveUtils.getScreenHeight(context);
    final horizontalMargin = ResponsiveUtils.getHorizontalMargin(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F0F0F),
        elevation: 0,
        title: Text(
          'CRED',
          style: TextStyle(
            color: Colors.white,
            fontSize: ResponsiveUtils.getFontSize(context, 24),
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        centerTitle: false,
        actions: [
          // Toggle button to switch between mock1 and mock2
          Container(
            margin: EdgeInsets.only(right: ResponsiveUtils.getPadding(context, 12)),
            child: Center(
              child: TextButton.icon(
                icon: Icon(
                  Icons.swap_horiz,
                  color: Colors.white70,
                  size: ResponsiveUtils.getIconSize(context, 20),
                ),
                label: Text(
                  _currentMockUrl == mock1Url ? '≤2 items' : '>2 items',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: ResponsiveUtils.getFontSize(context, 12),
                  ),
                ),
                onPressed: _switchMockData,
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: ResponsiveUtils.getMaxCardWidth(context),
          ),
          child: BlocBuilder<CardsBloc, CardsState>(
            builder: (context, state) {
              if (state is CardsLoading) {
                return Center(
                  child: SizedBox(
                    width: ResponsiveUtils.getIconSize(context, 40),
                    height: ResponsiveUtils.getIconSize(context, 40),
                    child: const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      strokeWidth: 3,
                    ),
                  ),
                );
              } else if (state is CardsError) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.all(ResponsiveUtils.getPadding(context, 24)),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: ResponsiveUtils.getIconSize(context, 64),
                        ),
                        SizedBox(height: ResponsiveUtils.getSpacing(context, 16)),
                        Text(
                          'Error Loading Cards',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: ResponsiveUtils.getFontSize(context, 20),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: ResponsiveUtils.getSpacing(context, 8)),
                        Text(
                          state.message,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: ResponsiveUtils.getFontSize(context, 14),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: ResponsiveUtils.getSpacing(context, 24)),
                        ElevatedButton(
                          onPressed: () {
                            context.read<CardsBloc>().add(
                                  FetchCardsEvent(_currentMockUrl),
                                );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            padding: EdgeInsets.symmetric(
                              horizontal: ResponsiveUtils.getPadding(context, 24),
                              vertical: ResponsiveUtils.getPadding(context, 12),
                            ),
                          ),
                          child: Text(
                            'Retry',
                            style: TextStyle(
                              fontSize: ResponsiveUtils.getFontSize(context, 14),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              } else if (state is CardsEmpty) {
                return Center(
                  child: Text(
                    'No cards available',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: ResponsiveUtils.getFontSize(context, 18),
                    ),
                  ),
                );
              } else if (state is CardsLoaded) {
                return _buildCardsView(state.cards);
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCardsView(List<CardItem> cards) {
    // Show static stack for ≤2 items, carousel for >2 items
    if (cards.length <= 2) {
      return StaticCardsStack(cards: cards);
    } else {
      return VerticalCardCarousel(cards: cards);
    }
  }

  void _switchMockData() {
    // Toggle between mock1 (2 items) and mock2 (9+ items)
    setState(() {
      _currentMockUrl = _currentMockUrl == mock1Url ? mock2Url : mock1Url;
    });
    context.read<CardsBloc>().add(FetchCardsEvent(_currentMockUrl));
  }
}
