import 'package:dio/dio.dart';
import 'package:package_info_plus/package_info_plus.dart';

class UpdateInfo {
  final String latestVersion;
  final String currentVersion;
  final bool updateAvailable;
  final String downloadUrl;
  final String? changelog;
  final String? releaseName;
  final DateTime? publishedAt;

  UpdateInfo({
    required this.latestVersion,
    required this.currentVersion,
    required this.updateAvailable,
    required this.downloadUrl,
    this.changelog,
    this.releaseName,
    this.publishedAt,
  });
}

class UpdateService {
  static const String _githubApiUrl =
      'https://api.github.com/repos/aarushlohit/ZairokApp/releases/latest';
  static const String _downloadUrl =
      'https://github.com/aarushlohit/ZairokApp/releases/download/Release/zairokapp.apk';

  final Dio _dio = Dio();

  /// Check for updates from GitHub releases
  Future<UpdateInfo?> checkForUpdates() async {
    try {
      // Get current app version
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;

      // Fetch latest release from GitHub
      final response = await _dio.get(
        _githubApiUrl,
        options: Options(
          headers: {
            'Accept': 'application/vnd.github.v3+json',
          },
          receiveTimeout: const Duration(seconds: 10),
          sendTimeout: const Duration(seconds: 10),
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        
        // Extract version from tag_name (remove 'v' prefix if present)
        String latestVersion = data['tag_name'] ?? '1.0.0';
        if (latestVersion.startsWith('v') || latestVersion.startsWith('V')) {
          latestVersion = latestVersion.substring(1);
        }

        // Compare versions
        final isUpdateAvailable = _isNewerVersion(latestVersion, currentVersion);

        // Parse published date
        DateTime? publishedAt;
        if (data['published_at'] != null) {
          publishedAt = DateTime.tryParse(data['published_at']);
        }

        return UpdateInfo(
          latestVersion: latestVersion,
          currentVersion: currentVersion,
          updateAvailable: isUpdateAvailable,
          downloadUrl: _downloadUrl,
          changelog: data['body'],
          releaseName: data['name'],
          publishedAt: publishedAt,
        );
      }

      return null;
    } catch (e) {
      print('Error checking for updates: $e');
      return null;
    }
  }

  /// Compare two version strings
  /// Returns true if latestVersion is newer than currentVersion
  bool _isNewerVersion(String latestVersion, String currentVersion) {
    try {
      final latest = _parseVersion(latestVersion);
      final current = _parseVersion(currentVersion);

      for (int i = 0; i < 3; i++) {
        if (latest[i] > current[i]) return true;
        if (latest[i] < current[i]) return false;
      }

      return false; // Versions are equal
    } catch (e) {
      // If parsing fails, compare as strings
      return latestVersion.compareTo(currentVersion) > 0;
    }
  }

  /// Parse version string into list of integers [major, minor, patch]
  List<int> _parseVersion(String version) {
    // Remove any non-numeric prefix/suffix and split
    final cleanVersion = version.replaceAll(RegExp(r'[^0-9.]'), '');
    final parts = cleanVersion.split('.');
    
    return [
      parts.isNotEmpty ? int.tryParse(parts[0]) ?? 0 : 0,
      parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0,
      parts.length > 2 ? int.tryParse(parts[2]) ?? 0 : 0,
    ];
  }
}
