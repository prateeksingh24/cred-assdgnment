import 'package:equatable/equatable.dart';

abstract class CarouselEvent extends Equatable {
  const CarouselEvent();

  @override
  List<Object?> get props => [];
}

class UpdateCurrentIndex extends CarouselEvent {
  final int currentIndex;

  const UpdateCurrentIndex(this.currentIndex);

  @override
  List<Object?> get props => [currentIndex];
}

