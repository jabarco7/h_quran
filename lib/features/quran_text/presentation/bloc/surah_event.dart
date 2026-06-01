import 'package:equatable/equatable.dart';

abstract class SurahEvent extends Equatable {
  const SurahEvent();

  @override
  List<Object?> get props => [];
}

class LoadSurahs extends SurahEvent {}

class LoadSurahDetail extends SurahEvent {
  final int id;
  const LoadSurahDetail(this.id);

  @override
  List<Object?> get props => [id];
}
