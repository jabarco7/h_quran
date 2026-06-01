import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_surahs.dart';
import '../../domain/usecases/get_surah_by_id.dart';
import 'surah_event.dart';
import 'surah_state.dart';

class SurahBloc extends Bloc<SurahEvent, SurahState> {
  final GetSurahs getSurahs;
  final GetSurahById getSurahById;

  SurahBloc({
    required this.getSurahs,
    required this.getSurahById,
  }) : super(SurahInitial()) {
    on<LoadSurahs>(_onLoadSurahs);
    on<LoadSurahDetail>(_onLoadSurahDetail);
  }

  Future<void> _onLoadSurahs(LoadSurahs event, Emitter<SurahState> emit) async {
    emit(SurahLoading());
    try {
      final surahs = await getSurahs();
      emit(SurahsLoaded(surahs));
    } catch (e) {
      emit(SurahError(e.toString()));
    }
  }

  Future<void> _onLoadSurahDetail(LoadSurahDetail event, Emitter<SurahState> emit) async {
    emit(SurahLoading());
    try {
      final surah = await getSurahById(event.id);
      emit(SurahDetailLoaded(surah));
    } catch (e) {
      emit(SurahError(e.toString()));
    }
  }
}
