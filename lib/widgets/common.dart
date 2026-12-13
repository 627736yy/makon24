import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../services/app_state.dart';

/// Tarmoqdan rasm: yuklanayotganda progress, topilmasa aniq placeholder.
/// Noto'g'ri URL ilovani qulatmaydi.
class NetworkImageBox extends StatelessWidget {
  final String? url;
  final double? height;
  final double? width;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final double iconSize;

  const NetworkImageBox({
    super.key,
    required this.url,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.iconSize = 42,
  });

  @override
  Widget build(BuildContext context) {
    final placeholder = _Placeholder(
      height: height,
      width: width,
      iconSize: iconSize,
      label: url == null ? 'Rasm yoʻq' : 'Rasm ochilmadi',
    );
    Widget child;
    if (url == null || url!.isEmpty) {
      child = placeholder;
    } else {
      child = CachedNetworkImage(
        imageUrl: url!,
        height: height,
        width: width,
        fit: fit,
        fadeInDuration: const Duration(milliseconds: 150),
        progressIndicatorBuilder: (context, _, progress) => Container(
          height: height,
          width: width,
          color: AppColors.placeholder,
          alignment: Alignment.center,
          child: SizedBox(
            width: 26,
            height: 26,
            child: CircularProgressIndicator(strokeWidth: 2.4, value: progress.progress),
          ),
        ),
        errorWidget: (context, _, _) => placeholder,
      );
    }
    return borderRadius == null ? child : ClipRRect(borderRadius: borderRadius!, child: child);
  }
}

class _Placeholder extends StatelessWidget {
  final double? height;
  final double? width;
  final double iconSize;
  final String label;

  const _Placeholder({this.height, this.width, required this.iconSize, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      color: AppColors.placeholder,
      alignment: Alignment.center,
      child: LayoutBuilder(builder: (context, constraints) {
        final showLabel = constraints.maxHeight > iconSize + 30;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.home_work_outlined, size: iconSize, color: AppColors.textSubtle),
            if (showLabel) ...[
              const SizedBox(height: 6),
              Text(label, style: const TextStyle(color: AppColors.textSubtle, fontSize: 12)),
            ],
          ],
        );
      }),
    );
  }
}

class LoadingView extends StatelessWidget {
  final String? message;

  const LoadingView({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            if (message != null) ...[
              const SizedBox(height: 14),
              Text(message!, style: const TextStyle(color: AppColors.textMuted)),
            ],
          ],
        ),
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyView({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: const Color(0xFFB0B8B2)),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(subtitle!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textMuted)),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 18),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorView({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 60, color: AppColors.textSubtle),
            const SizedBox(height: 14),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15)),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Qayta urinish'),
            ),
          ],
        ),
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  final String label;
  final Color color;

  const StatusChip({super.key, required this.label, required this.color});

  factory StatusChip.property(String status, String label) {
    final color = switch (status) {
      'ACTIVE' => AppColors.primary,
      'SOLD' => AppColors.info,
      _ => AppColors.warning,
    };
    return StatusChip(label: label, color: color);
  }

  factory StatusChip.inquiry(String status, String label) {
    final color = switch (status) {
      'NEW' => AppColors.danger,
      'IN_PROGRESS' => AppColors.warning,
      'ANSWERED' => AppColors.primary,
      _ => AppColors.textMuted,
    };
    return StatusChip(label: label, color: color);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}

/// Sevimli tugmasi — server bilan sinxron (FavoritesController).
class FavoriteButton extends StatelessWidget {
  final int propertyId;
  final bool filledBackground;

  const FavoriteButton({super.key, required this.propertyId, this.filledBackground = true});

  @override
  Widget build(BuildContext context) {
    final controller = FavoritesController.instance;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final isFavorite = controller.isFavorite(propertyId);
        final button = IconButton(
          tooltip: isFavorite ? 'Sevimlilardan olib tashlash' : 'Sevimlilarga qoʻshish',
          onPressed: controller.isPending(propertyId)
              ? null
              : () async {
                  final error = await controller.toggle(propertyId);
                  if (error != null && context.mounted) showMessage(context, error);
                },
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite ? Colors.red : AppColors.primary,
          ),
        );
        if (!filledBackground) return button;
        return Container(
          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          child: button,
        );
      },
    );
  }
}

void showMessage(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Ha',
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Bekor qilish'),
        ),
        FilledButton(
          style: destructive ? FilledButton.styleFrom(backgroundColor: AppColors.danger) : null,
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result == true;
}
