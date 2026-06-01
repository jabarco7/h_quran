
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/surah.dart';
import '../../domain/entities/verse.dart';
import '../../domain/repositories/quran_repository.dart';

// Quran States
abstract class QuranState extends Equatable {
  const QuranState();

  @override
  List<Object?> get props => [];
}

class QuranInitial extends QuranState {}

class SurahsLoading extends QuranState {}

class SurahsLoaded extends QuranState {
  final List<Surah> surahs;

  const SurahsLoaded({required this.surahs});

  @override
  List<Object?> get props => [surahs];
}

class SurahsError extends QuranState {
  final String message;

  const SurahsError({required this.message});

  @override
  List<Object?> get props => [message];
}

class VersesLoading extends QuranState {
  final int surahId;

  const VersesLoading({required this.surahId});

  @override
  List<Object?> get props => [surahId];
}

class VersesLoaded extends QuranState {
  final int surahId;
  final List<Verse> verses;

  const VersesLoaded({
    required this.surahId,
    required this.verses,
  });

  @override
  List<Object?> get props => [surahId, verses];
}

class VersesError extends QuranState {
  final String message;
  final int surahId;

  const VersesError({
    required this.message,
    required this.surahId,
  });

  @override
  List<Object?> get props => [message, surahId];
}

// Quran Events
abstract class QuranEvent extends Equatable {
  const QuranEvent();

  @override
  List<Object?> get props => [];
}

class LoadSurahsEvent extends QuranEvent {}

class LoadVersesEvent extends QuranEvent {
  final int surahId;

  const LoadVersesEvent({required this.surahId});

  @override
  List<Object?> get props => [surahId];
}

// Quran Bloc
class QuranBloc extends Bloc<QuranEvent, QuranState> {
  final QuranRepository _quranRepository;

  QuranBloc(this._quranRepository) : super(QuranInitial()) {
    on<LoadSurahsEvent>(_onLoadSurahs);
    on<LoadVersesEvent>(_onLoadVerses);
  }

  Future<void> _onLoadSurahs(
    LoadSurahsEvent event,
    Emitter<QuranState> emit,
  ) async {
    emit(SurahsLoading());

    try {
      final surahs = await _quranRepository.getSurahs();
      emit(SurahsLoaded(surahs: surahs));
    } catch (e) {
      emit(SurahsError(message: e.toString()));
    }
  }

  Future<void> _onLoadVerses(
    LoadVersesEvent event,
    Emitter<QuranState> emit,
  ) async {
    emit(VersesLoading(surahId: event.surahId));

    try {
      final verses = await _quranRepository.getVersesForSurah(event.surahId);
      emit(VersesLoaded(surahId: event.surahId, verses: verses));
    } catch (e) {
      emit(VersesError(
        message: e.toString(),
        surahId: event.surahId,
      ));
    }
  }
}
