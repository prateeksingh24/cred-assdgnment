import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/fetch_cards_usecase.dart';
import 'cards_event.dart';
import 'cards_state.dart';

class CardsBloc extends Bloc<CardsEvent, CardsState> {
  final FetchCardsUseCase fetchCardsUseCase;

  CardsBloc({required this.fetchCardsUseCase}) : super(CardsInitial()) {
    on<FetchCardsEvent>(_onFetchCards);
  }

  Future<void> _onFetchCards(
    FetchCardsEvent event,
    Emitter<CardsState> emit,
  ) async {
    emit(CardsLoading());
    try {
      final cards = await fetchCardsUseCase(event.url);

      if (cards.isEmpty) {
        emit(CardsEmpty());
      } else {
        emit(CardsLoaded(cards));
      }
    } catch (e) {
      emit(CardsError('Failed to load cards. Please check your internet connection and try again.'));
    }
  }
}
