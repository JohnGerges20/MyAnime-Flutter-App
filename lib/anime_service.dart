
import 'package:dio/dio.dart';
import 'package:myanime_1/anime.dart';
import 'package:myanime_1/api_exception.dart';
import 'package:myanime_1/api_client.dart';

class AnimePageResult {
  final List<Anime> animes;
  final bool hasNext;
  final int totalCount;

  const AnimePageResult({
    required this.animes,
    required this.hasNext,
    required this.totalCount,
  });
}

class AnimeService {
  static final Dio _dio = ApiClient().dio;

  static const String _fields =
      'canonicalTitle,description,posterImage,averageRating,episodeCount';

  static Future<AnimePageResult> getAllData({
    int offset = 0,
  }) async {
    try {
      final response = await _dio.get(
        '/anime',
        queryParameters: {
          'filter[status]': 'upcoming',
          'page[limit]': 20,
          'page[offset]': offset,
          'fields[anime]': _fields,
        },
      );

      return _parsePage(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException(
        'Failed to read data from the server.',
      );
    }
  }

  static Future<AnimePageResult> searchAnime({
    required String query,
    int offset = 0,
  }) async {
    try {
      final response = await _dio.get(
        '/anime',
        queryParameters: {
          'filter[text]': query,
          'page[limit]': 20,
          'page[offset]': offset,
          'fields[anime]': _fields,
        },
      );

      return _parsePage(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException(
        'Failed to read data from the server.',
      );
    }
  }

  static Future<List<Anime>> getAnimeByIds(
      List<String> ids,
      ) async {
    if (ids.isEmpty) return [];

    try {
      final response = await _dio.get(
        '/anime',
        queryParameters: {
          'filter[id]': ids.join(','),
          'fields[anime]': _fields,
        },
      );

      final data = response.data;

      if (data is! Map || data['data'] is! List) {
        throw const ApiException(
          'Invalid response from the server.',
        );
      }

      return _parseAnimes(data['data']);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException(
        'Failed to read data from the server.',
      );
    }
  }

  static AnimePageResult _parsePage(dynamic responseData) {
    if (responseData is! Map || responseData['data'] is! List) {
      throw const ApiException(
        'Invalid response from the server.',
      );
    }

    final animes = _parseAnimes(responseData['data']);

    final links = responseData['links'];
    final meta = responseData['meta'];

    final hasNext = links is Map &&
        links['next'] != null &&
        links['next'].toString().isNotEmpty;

    final totalCount = meta is Map && meta['count'] is num
        ? (meta['count'] as num).toInt()
        : animes.length;

    return AnimePageResult(
      animes: animes,
      hasNext: hasNext,
      totalCount: totalCount,
    );
  }

  static List<Anime> _parseAnimes(List data) {
    final List<Anime> animes = [];

    for (final item in data) {
      try {
        if (item is Map<String, dynamic>) {
          animes.add(Anime.fromJson(item));
        }
      } catch (e) {
        continue;
      }
    }

    return animes;
  }
}
