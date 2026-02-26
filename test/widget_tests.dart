import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cred_assignment/presentation/screens/home_screen.dart';
import 'package:cred_assignment/presentation/bloc/cards/cards_bloc.dart';
import 'package:cred_assignment/domain/entities/card_item.dart';
import 'package:cred_assignment/domain/repositories/cards_repository.dart';
import 'package:cred_assignment/domain/usecases/fetch_cards_usecase.dart';
import 'package:cred_assignment/presentation/widgets/card_widget.dart';

// simple fake repository and usecase for widget tests
class _FakeRepo implements CardsRepository {
  final List<CardItem> cards;
  _FakeRepo(this.cards);
  @override
  Future<List<CardItem>> fetchCards(String url) async => cards;
}

class _FakeUseCase extends FetchCardsUseCase {
  _FakeUseCase(List<CardItem> cards) : super(repository: _FakeRepo(cards));
}

void main() {
  group('HomeScreen widget', () {
    testWidgets('shows static stack when 2 items or fewer', (tester) async {
      final cards = List.generate(
        2,
        (i) =>
            CardItem(title: 't$i', formattedTitle: 't$i', description: 'desc'),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<CardsBloc>(
            create: (_) => CardsBloc(fetchCardsUseCase: _FakeUseCase(cards)),
            child: const HomeScreen(),
          ),
        ),
      );

      // allow initState fetch to trigger
      await tester.pumpAndSettle();

      expect(find.textContaining('UPCOMING BILLS'), findsOneWidget);
      // static stack should not contain PageView
      expect(find.byType(PageView), findsNothing);
    });

    testWidgets('shows carousel when more than 2 items', (tester) async {
      final cards = List.generate(
        5,
        (i) =>
            CardItem(title: 't$i', formattedTitle: 't$i', description: 'desc'),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<CardsBloc>(
            create: (_) => CardsBloc(fetchCardsUseCase: _FakeUseCase(cards)),
            child: const HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(PageView), findsOneWidget);
      expect(find.text('>2 items'), findsOneWidget);
    });
  });

  group('CardWidget flipping', () {
    testWidgets('displays footer text when flipperInfo null', (tester) async {
      final item = CardItem(
        title: 't',
        formattedTitle: 't',
        description: 'd',
        footerText: 'FOO',
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: CardWidget(card: item, isActive: true)),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('FOO'), findsOneWidget);
    });

    testWidgets('flips between items when flipperInfo present', (tester) async {
      final item = CardItem(
        title: 't',
        formattedTitle: 't',
        description: 'd',
        flipperInfo: const FlipperInfo(items: ['ONE', 'TWO']),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: CardWidget(card: item, isActive: true)),
        ),
      );

      // initial text
      expect(find.text('ONE'), findsOneWidget);

      // wait 3 seconds to trigger flip
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(find.text('TWO'), findsOneWidget);
    });
  });

  group('carousel performance smoke', () {
    testWidgets('swipe does not throw and completes animation', (tester) async {
      final cards = List.generate(
        10,
        (i) =>
            CardItem(title: 't$i', formattedTitle: 't$i', description: 'desc'),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<CardsBloc>(
            create: (_) => CardsBloc(fetchCardsUseCase: _FakeUseCase(cards)),
            child: const HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // perform a fast swipe up on the carousel
      final pageFinder = find.byType(PageView);
      expect(pageFinder, findsOneWidget);

      await tester.fling(pageFinder, const Offset(0, -300), 1000);
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // ensure no exceptions were thrown during animation
      expect(tester.takeException(), isNull);
    });
  });
}
