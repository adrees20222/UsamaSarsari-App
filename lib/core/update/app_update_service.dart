import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

class AppUpdateInfo {
  const AppUpdateInfo({
    required this.tagName,
    required this.name,
    required this.body,
    required this.assetSize,
    required this.downloadUrl,
  });

  final String tagName;
  final String name;
  final String body;
  final int assetSize;
  final String downloadUrl;

  factory AppUpdateInfo.fromJson(Map<String, dynamic> json) {
    return AppUpdateInfo(
      tagName: (json['tag_name'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      body: (json['body'] ?? '').toString(),
      assetSize: (json['asset_size'] as num?)?.toInt() ?? 0,
      downloadUrl: (json['download_url'] ?? '').toString(),
    );
  }
}

class AppUpdateService {
  static const String appCode = 'usama';
  static const String _endpoint =
      'https://app-updater.adrees-saleem20222.workers.dev/?app=$appCode';

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );

  /// Compares two semantic version strings (e.g. "v1.2.0" > "1.0.0").
  static bool isNewerVersion(String remoteTag, String currentVersion) {
    List<int> parse(String v) {
      final clean = v.trim().replaceFirst(RegExp(r'^[vV]'), '').split('+').first.split('-').first;
      return clean.split('.').map((part) => int.tryParse(part) ?? 0).toList();
    }

    final remote = parse(remoteTag);
    final current = parse(currentVersion);
    final maxLen = remote.length > current.length ? remote.length : current.length;

    for (var i = 0; i < maxLen; i++) {
      final r = i < remote.length ? remote[i] : 0;
      final c = i < current.length ? current[i] : 0;
      if (r > c) return true;
      if (r < c) return false;
    }
    return false;
  }

  Future<AppUpdateInfo?> checkForUpdate() async {
    final response = await _dio.get<Map<String, dynamic>>(_endpoint);
    if (response.statusCode != 200 || response.data == null) return null;

    final info = AppUpdateInfo.fromJson(response.data!);
    if (info.tagName.isEmpty || info.downloadUrl.isEmpty) return null;

    final packageInfo = await PackageInfo.fromPlatform();
    if (isNewerVersion(info.tagName, packageInfo.version)) {
      return info;
    }
    return null;
  }

  Future<void> checkAndPrompt(
    BuildContext context, {
    bool silentIfUpToDate = true,
  }) async {
    try {
      final update = await checkForUpdate();
      if (!context.mounted) return;

      if (update == null) {
        if (!silentIfUpToDate) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('آپ کی ایپ پہلے سے تازہ ترین ورژن پر ہے۔')),
          );
        }
        return;
      }

      final sizeMb = update.assetSize > 0
          ? (update.assetSize / (1024 * 1024)).toStringAsFixed(1)
          : '';

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: Text('نیا اپڈیٹ دستیاب ہے (${update.tagName})'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (update.name.isNotEmpty)
                  Text(
                    update.name,
                    style: Theme.of(ctx).textTheme.titleMedium,
                  ),
                if (sizeMb.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text('فائل سائز: $sizeMb MB'),
                ],
                if (update.body.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(update.body),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('بعد میں'),
            ),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                _downloadAndInstall(context, update);
              },
              icon: const Icon(Icons.system_update),
              label: const Text('ابھی اپڈیٹ کریں'),
            ),
          ],
        ),
      );
    } catch (_) {
      if (!silentIfUpToDate && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('اپڈیٹ چیک کرنے میں دشواری پیش آئی۔')),
        );
      }
    }
  }

  Future<void> _downloadAndInstall(
    BuildContext context,
    AppUpdateInfo update,
  ) async {
    double progress = 0;
    double downloadedMb = 0;
    double totalMb = update.assetSize > 0 ? update.assetSize / (1024 * 1024) : 0;
    final cancelToken = CancelToken();

    late StateSetter setDialogState;
    bool dialogOpen = true;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          setDialogState = setState;
          final pct = (progress * 100).clamp(0, 100).toStringAsFixed(0);
          final sizeLabel = totalMb > 0
              ? '${downloadedMb.toStringAsFixed(1)} MB / ${totalMb.toStringAsFixed(1)} MB'
              : '${downloadedMb.toStringAsFixed(1)} MB';

          return AlertDialog(
            title: const Text('اپڈیٹ ڈاؤن لوڈ ہو رہا ہے...'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LinearProgressIndicator(value: progress > 0 ? progress : null),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('$pct%'),
                    Text(sizeLabel),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  cancelToken.cancel();
                  if (dialogOpen) {
                    dialogOpen = false;
                    Navigator.pop(ctx);
                  }
                },
                child: const Text('منسوخ'),
              ),
            ],
          );
        },
      ),
    );

    try {
      final tempDir = await getTemporaryDirectory();
      final apkPath = '${tempDir.path}${Platform.pathSeparator}usama_sarsari_update.apk';
      final file = File(apkPath);
      if (await file.exists()) {
        await file.delete();
      }

      await _dio.download(
        update.downloadUrl,
        apkPath,
        cancelToken: cancelToken,
        onReceiveProgress: (received, total) {
          final effectiveTotal = total > 0 ? total : update.assetSize;
          if (dialogOpen) {
            setDialogState(() {
              downloadedMb = received / (1024 * 1024);
              if (effectiveTotal > 0) {
                totalMb = effectiveTotal / (1024 * 1024);
                progress = received / effectiveTotal;
              }
            });
          }
        },
      );

      if (dialogOpen && context.mounted) {
        dialogOpen = false;
        Navigator.pop(context);
      }

      await OpenFilex.open(
        apkPath,
        type: 'application/vnd.android.package-archive',
      );
    } catch (e) {
      if (dialogOpen && context.mounted) {
        dialogOpen = false;
        Navigator.pop(context);
      }
      if (!CancelToken.isCancel(e as DioException? ?? DioException(requestOptions: RequestOptions())) &&
          context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ڈاؤن لوڈ مکمل نہ ہو سکا۔')),
        );
      }
    }
  }
}
