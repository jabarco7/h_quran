import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/ayah.dart';
import '../../domain/entities/surah.dart';
import '../../domain/repositories/quran_repository.dart';
import '../datasources/quran_local_data_source.dart';
import '../datasources/quran_remote_data_source.dart';

class QuranRepositoryImpl implements QuranRepository {
  final QuranRemoteDataSource remoteDataSource;
  final QuranLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  QuranRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Surah>>> getSurahs() async {
    if (await networkInfo.isConnected) {
      try {
        final remoteSurahs = await remoteDataSource.getSurahs();
        localDataSource.cacheSurahs(remoteSurahs);
        return Right(remoteSurahs);
      } catch (e) {
        return const Left(ServerFailure());
      }
    } else {
      try {
        final localSurahs = await localDataSource.getLastSurahs();
        return Right(localSurahs);
      } catch (e) {
        return const Left(CacheFailure());
      }
    }
  }

  @override
  Future<Either<Failure, List<Ayah>>> getAyahs(int surahId) async {
    if (await networkInfo.isConnected) {
      try {
        final remoteAyahs = await remoteDataSource.getAyahs(surahId);
        return Right(remoteAyahs);
      } catch (e) {
        return const Left(ServerFailure());
      }
    } else {
      return const Left(ServerFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, String>> downloadAudio(
      int ayahId, Function(int, int) onProgress) async {
    final savePath = await localDataSource.getAudioPath(ayahId);
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.downloadAudio(ayahId, savePath, onProgress);
        return Right(savePath);
      } catch (e) {
        return const Left(ServerFailure());
      }
    } else {
      return const Left(ServerFailure('No internet connection'));
    }
  }

  @override
  Future<bool> isAudioDownloaded(int ayahId) {
    return localDataSource.isAudioDownloaded(ayahId);
  }

  @override
  Future<String> getAudioPath(int ayahId) {
    return localDataSource.getAudioPath(ayahId);
  }
}
