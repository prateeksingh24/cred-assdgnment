import 'package:cred_assignment/domain/repositories/cards_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cred_assignment/presentation/bloc/cards/cards_bloc.dart';
import 'package:cred_assignment/presentation/bloc/cards/cards_event.dart';
import 'package:cred_assignment/presentation/bloc/cards/cards_state.dart';
import 'package:cred_assignment/domain/usecases/fetch_cards_usecase.dart';
import 'package:cred_assignment/domain/entities/card_item.dart';

class _FakeUseCase implements FetchCardsUseCase {
  final Future<List<CardItem>> Function(String url) _handler;

  _FakeUseCase(this._handler);

  @override
  Future<List<CardItem>> call(String url) => _handler(url);

  @override
  // TODO: implement repository
  CardsRepository get repository => throw UnimplementedError();
}

void main() {
  group('CardsBloc', () {
    test('emits [Loading, Loaded] when usecase returns items', () async {
      final cards = [
        const CardItem(title: 'a', formattedTitle: 'a', description: 'desc'),
      ];

      final useCase = _FakeUseCase((_) async => cards);
      final bloc = CardsBloc(fetchCardsUseCase: useCase);

      final states = <CardsState>[];
      final sub = bloc.stream.listen(states.add);

      bloc.add(const FetchCardsEvent('url'));
      // wait for async work
      await Future.delayed(const Duration(milliseconds: 10));

      expect(states.length, 2);
      expect(states[0], isA<CardsLoading>());
      expect(states[1], isA<CardsLoaded>());
      final loaded = states[1] as CardsLoaded;
      expect(loaded.cards, cards);

      await sub.cancel();
      await bloc.close();
    });

    test('emits [Loading, Empty] when usecase returns empty list', () async {
      final useCase = _FakeUseCase((_) async => []);
      final bloc = CardsBloc(fetchCardsUseCase: useCase);

      final states = <CardsState>[];
      final sub = bloc.stream.listen(states.add);

      bloc.add(const FetchCardsEvent('url'));

      await Future.delayed(const Duration(milliseconds: 10));

      expect(states.length, 2);
      expect(states[0], isA<CardsLoading>());
      expect(states[1], isA<CardsEmpty>());

      await sub.cancel();
      await bloc.close();
    });

    test('emits [Loading, Error] when usecase throws', () async {
      final useCase = _FakeUseCase((_) async => throw Exception('oops'));
      final bloc = CardsBloc(fetchCardsUseCase: useCase);

      final states = <CardsState>[];
      final sub = bloc.stream.listen(states.add);

      bloc.add(const FetchCardsEvent('url'));

      await Future.delayed(const Duration(milliseconds: 10));

      expect(states.length, 2);
      expect(states[0], isA<CardsLoading>());
      expect(states[1], isA<CardsError>());

      await sub.cancel();
      await bloc.close();
    });
  });
}
