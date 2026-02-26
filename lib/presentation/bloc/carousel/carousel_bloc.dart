import 'package:flutter_bloc/flutter_bloc.dart';
import 'carousel_event.dart';
import 'carousel_state.dart';

class CarouselBloc extends Bloc<CarouselEvent, CarouselState> {
  CarouselBloc() : super(CarouselState.initial()) {
    on<UpdateCurrentIndex>(_onUpdateCurrentIndex);
  }

  void _onUpdateCurrentIndex(
    UpdateCurrentIndex event,
    Emitter<CarouselState> emit,
  ) {
    emit(state.copyWith(
      lastIndex: state.currentIndex,
      currentIndex: event.currentIndex,
    ));
  }
}

