import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';

class AppSettingsState {
  const AppSettingsState({
    this.themeMode = AppThemeMode.light,
    this.fontFamily = UrduFontFamily.jameelNoori,
    this.fontScale = 1.0,
    this.bookmarkedIds = const [],
    this.hasLikedSite = false,
  });

  final AppThemeMode themeMode;
  final UrduFontFamily fontFamily;
  final double fontScale;
  final List<String> bookmarkedIds;
  final bool hasLikedSite;

  AppSettingsState copyWith({
    AppThemeMode? themeMode,
    UrduFontFamily? fontFamily,
    double? fontScale,
    List<String>? bookmarkedIds,
    bool? hasLikedSite,
  }) {
    return AppSettingsState(
      themeMode: themeMode ?? this.themeMode,
      fontFamily: fontFamily ?? this.fontFamily,
      fontScale: fontScale ?? this.fontScale,
      bookmarkedIds: bookmarkedIds ?? this.bookmarkedIds,
      hasLikedSite: hasLikedSite ?? this.hasLikedSite,
    );
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden in main');
});

class AppSettingsNotifier extends Notifier<AppSettingsState> {
  static const _themeKey = 'app_theme_mode';
  static const _fontKey = 'app_font_family';
  static const _scaleKey = 'app_font_scale';
  static const _bookmarksKey = 'app_bookmarks';
  static const _likedKey = 'app_liked_site';

  @override
  AppSettingsState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final themeIndex = prefs.getInt(_themeKey) ?? 0;
    final fontIndex = prefs.getInt(_fontKey) ?? 0;
    final scale = prefs.getDouble(_scaleKey) ?? 1.0;
    final bookmarks = prefs.getStringList(_bookmarksKey) ?? const [];
    final liked = prefs.getBool(_likedKey) ?? false;

    return AppSettingsState(
      themeMode: AppThemeMode.values[themeIndex.clamp(0, 2)],
      fontFamily: UrduFontFamily.values[fontIndex.clamp(0, 2)],
      fontScale: scale.clamp(0.85, 1.5),
      bookmarkedIds: bookmarks,
      hasLikedSite: liked,
    );
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await ref.read(sharedPreferencesProvider).setInt(_themeKey, mode.index);
  }

  Future<void> setFontFamily(UrduFontFamily family) async {
    state = state.copyWith(fontFamily: family);
    await ref.read(sharedPreferencesProvider).setInt(_fontKey, family.index);
  }

  Future<void> setFontScale(double scale) async {
    final clamped = scale.clamp(0.85, 1.5);
    state = state.copyWith(fontScale: clamped);
    await ref.read(sharedPreferencesProvider).setDouble(_scaleKey, clamped);
  }

  Future<void> toggleBookmark(String id) async {
    final current = List<String>.from(state.bookmarkedIds);
    if (current.contains(id)) {
      current.remove(id);
    } else {
      current.add(id);
    }
    state = state.copyWith(bookmarkedIds: current);
    await ref.read(sharedPreferencesProvider).setStringList(_bookmarksKey, current);
  }

  Future<void> markLiked() async {
    state = state.copyWith(hasLikedSite: true);
    await ref.read(sharedPreferencesProvider).setBool(_likedKey, true);
  }
}

final appSettingsProvider =
    NotifierProvider<AppSettingsNotifier, AppSettingsState>(
  AppSettingsNotifier.new,
);
