import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import '../services/download_service.dart';
import '../theme/theme.dart';

class DownloadProgressWidget extends StatelessWidget {
  final DownloadProgress progress;
  final VoidCallback? onCancel;
  final VoidCallback? onRetry;
  final VoidCallback? onInstall;

  const DownloadProgressWidget({
    super.key,
    required this.progress,
    this.onCancel,
    this.onRetry,
    this.onInstall,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.black.withValues(alpha: 0.85)
                : Colors.white.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.grey.withValues(alpha: 0.2),
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.4)
                    : Colors.black.withValues(alpha: 0.1),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildStatusIcon(isDark),
              const SizedBox(height: 20),
              _buildStatusText(context, isDark),
              if (progress.status == DownloadStatus.downloading) ...[
                const SizedBox(height: 24),
                _buildProgressBar(context, isDark),
                const SizedBox(height: 14),
                _buildProgressDetails(context, isDark),
              ],
              const SizedBox(height: 24),
              _buildActions(context, isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIcon(bool isDark) {
    IconData icon;
    Color color;
    bool showProgress = false;

    switch (progress.status) {
      case DownloadStatus.idle:
        icon = Icons.download_rounded;
        color = AppTheme.primaryOrange;
        break;
      case DownloadStatus.checking:
        icon = Icons.wifi_find_rounded;
        color = AppTheme.primaryOrange;
        showProgress = true;
        break;
      case DownloadStatus.downloading:
        icon = Icons.downloading_rounded;
        color = AppTheme.primaryOrange;
        showProgress = true;
        break;
      case DownloadStatus.completed:
        icon = Icons.check_circle_rounded;
        color = Colors.green;
        break;
      case DownloadStatus.installing:
        icon = Icons.install_mobile_rounded;
        color = AppTheme.primaryOrange;
        showProgress = true;
        break;
      case DownloadStatus.failed:
        icon = Icons.error_rounded;
        color = Colors.red;
        break;
      case DownloadStatus.noInternet:
        icon = Icons.wifi_off_rounded;
        color = Colors.red;
        break;
      case DownloadStatus.permissionDenied:
        icon = Icons.block_rounded;
        color = Colors.orange;
        break;
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        if (showProgress)
          SizedBox(
            width: 88,
            height: 88,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(
                AppTheme.primaryOrange.withValues(alpha: 0.3),
              ),
            ),
          ),
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            gradient: color == AppTheme.primaryOrange
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      color.withValues(alpha: 0.15),
                      color.withValues(alpha: 0.08),
                    ],
                  )
                : null,
            color: color != AppTheme.primaryOrange
                ? color.withValues(alpha: 0.12)
                : null,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 34,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusText(BuildContext context, bool isDark) {
    return Column(
      children: [
        Text(
          progress.statusText,
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: isDark ? AppTheme.darkText : AppTheme.lightText,
          ),
          textAlign: TextAlign.center,
        ),
        if (progress.error != null && progress.status == DownloadStatus.failed)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              progress.error!,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: Colors.red.withValues(alpha: 0.9),
              ),
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }

  Widget _buildProgressBar(BuildContext context, bool isDark) {
    return Container(
      height: 10,
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.grey.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          children: [
            FractionallySizedBox(
              widthFactor: progress.progress,
              child: Container(
                decoration: BoxDecoration(
                  gradient: AppTheme.orangeGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressDetails(BuildContext context, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          progress.progressText,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color:
                isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            gradient: AppTheme.orangeGradient,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${(progress.progress * 100).toStringAsFixed(0)}%',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActions(BuildContext context, bool isDark) {
    switch (progress.status) {
      case DownloadStatus.downloading:
      case DownloadStatus.checking:
        return _buildGlassButton(
          icon: Icons.close_rounded,
          label: 'Cancel',
          onPressed: onCancel,
          isOutlined: true,
          color: Colors.red,
          isDark: isDark,
        );

      case DownloadStatus.failed:
      case DownloadStatus.noInternet:
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: 1,
              child: _buildGlassButton(
          icon: Icons.close_rounded,
          label: 'Close',
          onPressed: onCancel,
          isOutlined: true,
          isDark: isDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 1,
              child: _buildGlassButton(
                icon: Icons.refresh_rounded,
                label: 'Retry',
                onPressed: onRetry,
                isDark: isDark,
              ),
            ),
          ],
        );

      case DownloadStatus.completed:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              flex: 1,
              child: _buildGlassButton(
                icon: Icons.close_rounded,
                label: 'Close',
                onPressed: onCancel,
                isOutlined: true,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: _buildGlassButton(
                icon: Icons.install_mobile_rounded,
                label: 'Install',
                onPressed: onInstall,
                isDark: isDark,
              ),
            ),
          ],
        );

      case DownloadStatus.permissionDenied:
        return _buildGlassButton(
          icon: Icons.settings_rounded,
          label: 'Open Settings',
          onPressed: onRetry,
          isDark: isDark,
        );

      case DownloadStatus.installing:
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildGlassButton({
    required IconData icon,
    required String label,
    VoidCallback? onPressed,
    bool isOutlined = false,
    Color? color,
    required bool isDark,
  }) {
    if (isOutlined) {
      return OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(
          label,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: color ?? (isDark ? AppTheme.darkText : AppTheme.lightText),
          side: BorderSide(
            color: color ?? (isDark
                ? Colors.white.withValues(alpha: 0.2)
                : Colors.grey.withValues(alpha: 0.3)),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.orangeGradient,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryOrange.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.white, size: 18),
        label: Text(
          label,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}

// Animated download button with glassmorphism
class DownloadButton extends StatefulWidget {
  final VoidCallback onPressed;
  final bool isDownloading;
  final double progress;
  final String label;

  const DownloadButton({
    super.key,
    required this.onPressed,
    this.isDownloading = false,
    this.progress = 0.0,
    this.label = 'Download',
  });

  @override
  State<DownloadButton> createState() => _DownloadButtonState();
}

class _DownloadButtonState extends State<DownloadButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onPressed();
      },
      onTapCancel: () => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: Container(
          width: double.infinity,
          height: 58,
          decoration: BoxDecoration(
            gradient: AppTheme.orangeGradient,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryOrange.withValues(alpha: 0.45),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Progress overlay
              if (widget.isDownloading)
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: LinearProgressIndicator(
                    value: widget.progress,
                    minHeight: 58,
                    backgroundColor: Colors.transparent,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                ),
              // Button content
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.isDownloading)
                      const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    else
                      const Icon(
                        Icons.download_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    const SizedBox(width: 12),
                    Text(
                      widget.isDownloading
                          ? '${(widget.progress * 100).toStringAsFixed(0)}%'
                          : widget.label,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
