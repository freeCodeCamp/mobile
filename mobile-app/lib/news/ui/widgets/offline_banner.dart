import 'package:flutter/material.dart';
import 'package:freecodecamp/fcc_theme.dart';

class NewsOfflineBanner extends StatelessWidget {
  const NewsOfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final design = FccDesignColors.of(context);
    // Reading a saved copy is information, not a success.
    final foreground = design.onInfoContainer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: design.infoContainer,
        border: Border.all(color: design.infoBorder),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.download_rounded, size: 20, color: foreground),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Saved articles can be read offline',
              style: TextStyle(
                color: foreground,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
