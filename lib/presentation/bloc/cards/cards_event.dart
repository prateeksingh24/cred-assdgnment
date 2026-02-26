import 'package:equatable/equatable.dart';

abstract class CardsEvent extends Equatable {
  const CardsEvent();

  @override
  List<Object?> get props => [];
}

class FetchCardsEvent extends CardsEvent {
  final String url;

  const FetchCardsEvent(this.url);

  @override
  List<Object?> get props => [url];
}

