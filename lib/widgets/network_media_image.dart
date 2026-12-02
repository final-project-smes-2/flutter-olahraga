import 'package:flutter/material.dart';

import 'liquid_glass.dart';

class NetworkMediaImage extends StatelessWidget {
  const NetworkMediaImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.borderRadius = 14,
    this.isCircle = false,
    this.fit = BoxFit.cover,
    this.fallbackIcon = Icons.image_outlined,
    this.overlayGradient = false,
    this.overlayChild,
    this.borderColor,
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final double borderRadius;
  final bool isCircle;
  final BoxFit fit;
  final IconData fallbackIcon;
  final bool overlayGradient;
  final Widget? overlayChild;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final trimmedUrl = imageUrl.trim();
    final content = Stack(
      fit: StackFit.expand,
      children: [
        if (trimmedUrl.isEmpty)
          _FallbackPlaceholder(icon: fallbackIcon)
        else
          Image.network(
            trimmedUrl,
            width: width,
            height: height,
            fit: fit,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              final expectedBytes = loadingProgress.expectedTotalBytes;
              final progress = expectedBytes != null && expectedBytes > 0
                  ? loadingProgress.cumulativeBytesLoaded / expectedBytes
                  : null;
              return _LoadingPlaceholder(
                icon: fallbackIcon,
                progress: progress,
              );
            },
            errorBuilder: (context, error, stackTrace) =>
                _FallbackPlaceholder(icon: fallbackIcon),
          ),
        if (overlayGradient)
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x18090507),
                  Color(0x55090507),
                  Color(0xCC090507),
                ],
              ),
            ),
          ),
        ?overlayChild,
      ],
    );

    final effectiveBorder =
        borderColor ?? Colors.white.withValues(alpha: 0.16);

    if (isCircle) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: effectiveBorder, width: 1.5),
        ),
        child: ClipOval(child: content),
      );
    }

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: effectiveBorder),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius - 1),
        child: content,
      ),
    );
  }
}

class _LoadingPlaceholder extends StatelessWidget {
  const _LoadingPlaceholder({required this.icon, this.progress});

  final IconData icon;
  final double? progress;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF281219), Color(0xFF140A0E)],
      ),
    ),
    child: Center(
      child: SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          value: progress,
          strokeWidth: 2,
          color: maxRepRose.withValues(alpha: 0.8),
        ),
      ),
    ),
  );
}

class _FallbackPlaceholder extends StatelessWidget {
  const _FallbackPlaceholder({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF33141E), Color(0xFF160B10)],
      ),
    ),
    child: Center(
      child: Icon(icon, color: maxRepRose.withValues(alpha: 0.85), size: 22),
    ),
  );
}
