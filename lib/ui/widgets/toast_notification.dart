import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ToastType { success, error, warning, info, achievement }

class ToastMessage {
  final String title;
  final String? body;
  final ToastType type;
  final IconData? icon;

  ToastMessage({
    required this.title,
    this.body,
    required this.type,
    this.icon,
  });
}

class ToastService extends Notifier<List<ToastMessage>> {
  @override
  List<ToastMessage> build() {
    return [];
  }

  void showToast(ToastMessage toast) {
    if (state.length >= 3) {
      state = [...state.skip(1), toast];
    } else {
      state = [...state, toast];
    }
    Future.delayed(const Duration(milliseconds: 3000), () {
      removeToast(toast);
    });
  }

  void removeToast(ToastMessage toast) {
    state = state.where((t) => t != toast).toList();
  }
}

final toastServiceProvider =
    NotifierProvider<ToastService, List<ToastMessage>>(() {
  return ToastService();
});

class ToastOverlay extends ConsumerWidget {
  final Widget child;

  const ToastOverlay({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final toasts = ref.watch(toastServiceProvider);

    return Stack(
      children: [
        child,
        if (toasts.isNotEmpty)
          Positioned(
            top: 50,
            right: 16,
            left: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: toasts.map((t) => _ToastWidget(toast: t)).toList(),
            ),
          ),
      ],
    );
  }
}

class _ToastWidget extends ConsumerWidget {
  final ToastMessage toast;

  const _ToastWidget({required this.toast});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Color bgColor;
    IconData defaultIcon;

    switch (toast.type) {
      case ToastType.success:
        bgColor = Colors.green;
        defaultIcon = Icons.check_circle;
        break;
      case ToastType.error:
        bgColor = Colors.red;
        defaultIcon = Icons.error;
        break;
      case ToastType.warning:
        bgColor = Colors.orange;
        defaultIcon = Icons.warning;
        break;
      case ToastType.info:
        bgColor = Colors.blue;
        defaultIcon = Icons.info;
        break;
      case ToastType.achievement:
        bgColor = Colors.amber;
        defaultIcon = Icons.emoji_events;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(toast.icon ?? defaultIcon, color: Colors.white),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  toast.title,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
                if (toast.body != null)
                  Text(
                    toast.body!,
                    style: const TextStyle(color: Colors.white),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white, size: 16),
            onPressed: () {
              ref.read(toastServiceProvider.notifier).removeToast(toast);
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}
