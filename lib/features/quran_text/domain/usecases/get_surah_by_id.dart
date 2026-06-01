import '../entities/surah.dart';
import '../repositories/quran_repository.dart';

class GetSurahById {
  final QuranRepository repository;

  GetSurahById(this.repository);

  Future<Surah> call(int id) async {
    return await repository.getSurahById(id);
  }
}
