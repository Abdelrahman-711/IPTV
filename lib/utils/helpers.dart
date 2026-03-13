import 'package:flutter/material.dart';
import 'dart:io';

String formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  final seconds = duration.inSeconds.remainder(60);

  if (hours > 0) {
    return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
  }
  return '${minutes}:${seconds.toString().padLeft(2, '0')}';
}

String formatDurationSeconds(double seconds) {
  return formatDuration(Duration(seconds: seconds.toInt()));
}

String formatTimeAgo(DateTime dateTime) {
  final diff = DateTime.now().difference(dateTime);
  if (diff.inDays > 365) {
    return '${diff.inDays ~/ 365}y ago';
  } else if (diff.inDays > 30) {
    return '${diff.inDays ~/ 30}mo ago';
  } else if (diff.inDays > 0) {
    return '${diff.inDays}d ago';
  } else if (diff.inHours > 0) {
    return '${diff.inHours}h ago';
  } else if (diff.inMinutes > 0) {
    return '${diff.inMinutes}m ago';
  }
  return 'Just now';
}

String truncateText(String text, int maxLength) {
  if (text.length <= maxLength) return text;
  return '${text.substring(0, maxLength)}...';
}

bool isValidUrl(String url) {
  try {
    final uri = Uri.parse(url);
    return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
  } catch (_) {
    return false;
  }
}

String sanitizeUrl(String url) {
  url = url.trim();
  if (!url.startsWith('http://') && !url.startsWith('https://')) {
    url = 'http://$url';
  }
  if (url.endsWith('/')) {
    url = url.substring(0, url.length - 1);
  }
  return url;
}

bool get isTvDevice {
  if (Platform.isAndroid) {
    return false; // Will be overridden at runtime by checking for leanback
  }
  return false;
}

void showErrorSnackBar(BuildContext context, String message) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: Colors.red.shade800,
      duration: const Duration(seconds: 3),
      action: SnackBarAction(
        label: 'Dismiss',
        textColor: Colors.white,
        onPressed: () {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
        },
      ),
    ),
  );
}

void showSuccessSnackBar(BuildContext context, String message) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: Colors.green.shade800,
      duration: const Duration(seconds: 2),
    ),
  );
}

String getRatingStars(double rating, {double maxRating = 10.0}) {
  final normalized = (rating / maxRating * 5).clamp(0.0, 5.0);
  final fullStars = normalized.floor();
  final hasHalf = (normalized - fullStars) >= 0.5;
  final emptyStars = 5 - fullStars - (hasHalf ? 1 : 0);

  return '${'★' * fullStars}${hasHalf ? '½' : ''}${'☆' * emptyStars}';
}

Color getRatingColor(double rating) {
  if (rating >= 7) return Colors.green;
  if (rating >= 5) return Colors.orange;
  return Colors.red;
}
