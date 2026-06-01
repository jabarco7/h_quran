import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/surah.dart';
import '../entities/ayah.dart';

abstract class QuranRepository {
  Future<Either<Failure, List<Surah>>> getSurahs();
  Future<Either<Failure, List<Ayah>>> getAyahs(int surahId);
  Future<Either<Failure, String>> downloadAudio(
      int ayahId, Function(int, int) onProgress);
  Future<bool> isAudioDownloaded(int ayahId);
  Future<String> getAudioPath(int ayahId);
}
