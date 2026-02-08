import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'permission_service.dart';

enum DownloadStatus {
  idle,
  checking,
  downloading,
  completed,
  installing,
  failed,
  noInternet,
  permissionDenied,
}

class DownloadProgress {
  final int received;
  final int total;
  final double progress;
  final DownloadStatus status;
  final String? error;
  final String? filePath;

  DownloadProgress({
    this.received = 0,
    this.total = 0,
    this.progress = 0.0,
    this.status = DownloadStatus.idle,
    this.error,
    this.filePath,
  });

  DownloadProgress copyWith({
    int? received,
    int? total,
    double? progress,
    DownloadStatus? status,
    String? error,
    String? filePath,
  }) {
    return DownloadProgress(
      received: received ?? this.received,
      total: total ?? this.total,
      progress: progress ?? this.progress,
      status: status ?? this.status,
      error: error ?? this.error,
      filePath: filePath ?? this.filePath,
    );
  }

  String get progressText {
    if (total > 0) {
      final receivedMB = (received / 1024 / 1024).toStringAsFixed(1);
      final totalMB = (total / 1024 / 1024).toStringAsFixed(1);
      return '$receivedMB MB / $totalMB MB';
    }
    return 'Calculating...';
  }

  String get statusText {
    switch (status) {
      case DownloadStatus.idle:
        return 'Ready to download';
      case DownloadStatus.checking:
        return 'Checking connection...';
      case DownloadStatus.downloading:
        return 'Downloading...';
      case DownloadStatus.completed:
        return 'Download completed';
      case DownloadStatus.installing:
        return 'Opening installer...';
      case DownloadStatus.failed:
        return error ?? 'Download failed';
      case DownloadStatus.noInternet:
        return 'No internet connection';
      case DownloadStatus.permissionDenied:
        return 'Permission denied';
    }
  }
}

class DownloadService {
  static final DownloadService _instance = DownloadService._();

  factory DownloadService() => _instance;

  DownloadService._();

  final Dio _dio = Dio();
  final PermissionService _permissionService = PermissionService();
  CancelToken? _cancelToken;

  // Check internet connectivity
  Future<bool> hasInternetConnection() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return !connectivityResult.contains(ConnectivityResult.none);
  }

  // Get download directory
  Future<Directory> _getDownloadDirectory() async {
    if (Platform.isAndroid) {
      // Use app's external storage directory for downloads
      final directory = await getExternalStorageDirectory();
      if (directory != null) {
        final downloadDir = Directory('${directory.path}/Downloads');
        if (!await downloadDir.exists()) {
          await downloadDir.create(recursive: true);
        }
        return downloadDir;
      }
    }
    // Fallback to temp directory
    return await getTemporaryDirectory();
  }

  // Download APK with progress
  Future<DownloadProgress> downloadApk({
    required String url,
    required String fileName,
    required Function(DownloadProgress) onProgress,
  }) async {
    DownloadProgress progress =
        DownloadProgress(status: DownloadStatus.checking);
    onProgress(progress);

    // Check internet connection
    if (!await hasInternetConnection()) {
      progress = progress.copyWith(
        status: DownloadStatus.noInternet,
        error: 'No internet connection. Please check your network.',
      );
      onProgress(progress);
      return progress;
    }

    // Check/request storage permission
    final hasPermission = await _permissionService.hasStoragePermission();
    if (!hasPermission) {
      final result = await _permissionService.requestStoragePermission();
      if (result != PermissionResult.granted) {
        progress = progress.copyWith(
          status: DownloadStatus.permissionDenied,
          error: _permissionService.getPermissionMessage(result),
        );
        onProgress(progress);
        return progress;
      }
    }

    try {
      final downloadDir = await _getDownloadDirectory();
      final filePath = '${downloadDir.path}/$fileName';

      // Delete existing file if exists
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }

      _cancelToken = CancelToken();

      progress = progress.copyWith(status: DownloadStatus.downloading);
      onProgress(progress);

      await _dio.download(
        url,
        filePath,
        cancelToken: _cancelToken,
        onReceiveProgress: (received, total) {
          final downloadProgress = total > 0 ? received / total : 0.0;
          progress = progress.copyWith(
            received: received,
            total: total,
            progress: downloadProgress,
            status: DownloadStatus.downloading,
            filePath: filePath,
          );
          onProgress(progress);
        },
        options: Options(
          responseType: ResponseType.bytes,
          followRedirects: true,
          receiveTimeout: const Duration(minutes: 10),
        ),
      );

      // Verify file exists and has content
      final downloadedFile = File(filePath);
      if (await downloadedFile.exists() && await downloadedFile.length() > 0) {
        progress = progress.copyWith(
          status: DownloadStatus.completed,
          progress: 1.0,
          filePath: filePath,
        );
        onProgress(progress);
        return progress;
      } else {
        throw Exception('Downloaded file is empty or corrupted');
      }
    } on DioException catch (e) {
      String errorMessage;
      if (e.type == DioExceptionType.cancel) {
        errorMessage = 'Download cancelled';
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        errorMessage = 'Connection timed out. Please try again.';
      } else if (e.type == DioExceptionType.connectionError) {
        errorMessage = 'Connection error. Please check your internet.';
      } else {
        errorMessage = 'Download failed: ${e.message}';
      }

      progress = progress.copyWith(
        status: DownloadStatus.failed,
        error: errorMessage,
      );
      onProgress(progress);
      return progress;
    } catch (e) {
      progress = progress.copyWith(
        status: DownloadStatus.failed,
        error: 'Download failed: ${e.toString()}',
      );
      onProgress(progress);
      return progress;
    }
  }

  // Cancel ongoing download
  void cancelDownload() {
    _cancelToken?.cancel('Download cancelled by user');
    _cancelToken = null;
  }

  // Install APK
  Future<bool> installApk(String filePath) async {
    try {
      // Check install permission
      final canInstall = await _permissionService.canInstallPackages();
      if (!canInstall) {
        final result =
            await _permissionService.requestInstallPackagesPermission();
        if (result != PermissionResult.granted) {
          return false;
        }
      }

      // Verify file exists
      final file = File(filePath);
      if (!await file.exists()) {
        return false;
      }

      // Open the APK file
      final result = await OpenFilex.open(filePath);
      return result.type == ResultType.done;
    } catch (e) {
      return false;
    }
  }

  // Delete downloaded file
  Future<bool> deleteDownloadedFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Get downloaded file size
  Future<int> getFileSize(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        return await file.length();
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }

  // Check if file exists
  Future<bool> isFileDownloaded(String filePath) async {
    try {
      final file = File(filePath);
      return await file.exists() && await file.length() > 0;
    } catch (e) {
      return false;
    }
  }
}
