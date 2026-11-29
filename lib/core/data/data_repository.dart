import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/portal_models.dart';
import '../settings/app_settings.dart';

class DataRepository {
  DataRepository(this._prefs)
      : _dio = Dio(
          BaseOptions(
            baseUrl: 'https://usamasarsari.com',
            connectTimeout: const Duration(seconds: 8),
            receiveTimeout: const Duration(seconds: 12),
          ),
        );

  final SharedPreferences _prefs;
  final Dio _dio;

  Future<String> _loadJsonString({
    required String assetPath,
    required String cacheKey,
    String? remotePath,
    bool forceRefresh = false,
  }) async {
    if (forceRefresh && remotePath != null) {
      try {
        final response = await _dio.get<String>(
          remotePath,
          options: Options(responseType: ResponseType.plain),
        );
        if (response.statusCode == 200 && response.data != null) {
          await _prefs.setString(cacheKey, response.data!);
          return response.data!;
        }
      } catch (_) {}
    }

    final cached = _prefs.getString(cacheKey);
    if (cached != null && cached.isNotEmpty) {
      if (remotePath != null) {
        _refreshInBackground(remotePath, cacheKey);
      }
      return cached;
    }

    final bundled = await rootBundle.loadString(assetPath);
    if (remotePath != null) {
      _refreshInBackground(remotePath, cacheKey);
    }
    return bundled;
  }

  Future<void> _refreshInBackground(String remotePath, String cacheKey) async {
    try {
      final response = await _dio.get<String>(
        remotePath,
        options: Options(responseType: ResponseType.plain),
      );
      if (response.statusCode == 200 && response.data != null) {
        await _prefs.setString(cacheKey, response.data!);
      }
    } catch (_) {}
  }

  Future<List<ProjectSection>> getProjects({bool forceRefresh = false}) async {
    final raw = await _loadJsonString(
      assetPath: 'assets/data/projects.json',
      cacheKey: 'cache_projects',
      remotePath: '/1-pehla-safha/projects.json',
      forceRefresh: forceRefresh,
    );
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => ProjectSection.fromJson(Map<String, dynamic>.from(e as Map)))
        .where((s) => s.items.isNotEmpty)
        .toList();
  }

  Future<Map<String, dynamic>> getGuide() async {
    final raw = await _loadJsonString(
      assetPath: 'assets/data/guide.json',
      cacheKey: 'cache_guide',
      remotePath: '/1-pehla-safha/guide.json',
    );
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  Future<List<QuranWordEntry>> getQuranWords() async {
    final raw = await _loadJsonString(
      assetPath: 'assets/data/lughat-ul-quran.json',
      cacheKey: 'cache_lughat_quran',
      remotePath: '/quran/lughat-ul-quran/lughat-ul-quran.json',
    );
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => QuranWordEntry.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<ChaarLughatEntry>> getChaarLughat() async {
    final raw = await _loadJsonString(
      assetPath: 'assets/data/chaar_lughaat.json',
      cacheKey: 'cache_chaar_lughaat',
      remotePath: '/chaar_lughaat.json',
    );
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => ChaarLughatEntry.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<String>> getQaidaWords() async {
    final raw = await _loadJsonString(
      assetPath: 'assets/data/words.json',
      cacheKey: 'cache_qaida_words',
      remotePath: '/tools/urdu-barqi-qaida/words.json',
    );
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return (map['words'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();
  }

  Future<List<ArabicRootEntry>> getArabicRoots({
    bool forceRefresh = false,
  }) async {
    final raw = await _loadJsonString(
      assetPath: 'assets/data/root-words.json',
      cacheKey: 'cache_arabic_roots',
      remotePath: '/tools/1000-arabic-root-words/root-words.json',
      forceRefresh: forceRefresh,
    );
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => ArabicRootEntry.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<BookEntry>> getBooks({bool forceRefresh = false}) async {
    final raw = await _loadJsonString(
      assetPath: 'assets/data/books.json',
      cacheKey: 'cache_books',
      remotePath: '/books/books.json',
      forceRefresh: forceRefresh,
    );
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => BookEntry.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<PoemEntry>> getPoems({bool forceRefresh = false}) async {
    final raw = await _loadJsonString(
      assetPath: 'assets/data/diwan-e-sarsari.json',
      cacheKey: 'cache_poems',
      remotePath: '/diwan-e-sarsari/diwan-e-sarsari.json',
      forceRefresh: forceRefresh,
    );
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => PoemEntry.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<int> getLikeCount() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/save-likes/count.json',
      );
      if (response.statusCode == 200 && response.data != null) {
        final count = (response.data!['count'] as num?)?.toInt() ?? 3741;
        await _prefs.setInt('cache_like_count', count);
        return count;
      }
    } catch (_) {}
    return _prefs.getInt('cache_like_count') ?? 3741;
  }
}

final dataRepositoryProvider = Provider<DataRepository>((ref) {
  return DataRepository(ref.watch(sharedPreferencesProvider));
});

final projectsProvider = FutureProvider<List<ProjectSection>>((ref) {
  return ref.watch(dataRepositoryProvider).getProjects();
});

final quranWordsProvider = FutureProvider<List<QuranWordEntry>>((ref) {
  return ref.watch(dataRepositoryProvider).getQuranWords();
});

final chaarLughatProvider = FutureProvider<List<ChaarLughatEntry>>((ref) {
  return ref.watch(dataRepositoryProvider).getChaarLughat();
});

final qaidaWordsProvider = FutureProvider<List<String>>((ref) {
  return ref.watch(dataRepositoryProvider).getQaidaWords();
});

final arabicRootsProvider = FutureProvider<List<ArabicRootEntry>>((ref) {
  return ref.watch(dataRepositoryProvider).getArabicRoots();
});

final booksProvider = FutureProvider<List<BookEntry>>((ref) {
  return ref.watch(dataRepositoryProvider).getBooks();
});

final poemsProvider = FutureProvider<List<PoemEntry>>((ref) {
  return ref.watch(dataRepositoryProvider).getPoems();
});

final guideProvider = FutureProvider<Map<String, dynamic>>((ref) {
  return ref.watch(dataRepositoryProvider).getGuide();
});

final likeCountProvider = FutureProvider<int>((ref) {
  return ref.watch(dataRepositoryProvider).getLikeCount();
});
