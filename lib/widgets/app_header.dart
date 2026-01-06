import 'package:flutter/material.dart';

class AppHeader extends StatelessWidget {
  final bool showBack;
  final VoidCallback? onCloseTap;

  const AppHeader({
    super.key,
    this.showBack = true,
    this.onCloseTap,
  });

  @override
  Widget build(BuildContext context) {
    final canGoBack = Navigator.of(context).canPop();

    return SafeArea(
      bottom: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        color: Colors.grey.shade300,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                if (showBack && canGoBack)
                  GestureDetector(
                    onTap: onCloseTap ?? () => Navigator.pop(context),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'X',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                if (showBack && canGoBack) const SizedBox(width: 8),
                const Text(
                  'Eventra',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Icon(Icons.menu),
          ],
        ),
      ),
    );
  }
}
