import 'package:equatable/equatable.dart';

class CarouselState extends Equatable {
  final int currentIndex;
  final int lastIndex;

  const CarouselState({
    required this.currentIndex,
    required this.lastIndex,
  });

  factory CarouselState.initial() {
    return const CarouselState(
      currentIndex: 0,
      lastIndex: 0,
    );
  }

  CarouselState copyWith({
    int? currentIndex,
    int? lastIndex,
  }) {
    return CarouselState(
      currentIndex: currentIndex ?? this.currentIndex,
      lastIndex: lastIndex ?? this.lastIndex,
    );
  }

  @override
  List<Object?> get props => [currentIndex, lastIndex];
}

