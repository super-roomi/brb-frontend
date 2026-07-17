import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme.dart';

class RatingStars extends StatelessWidget {
  final double rating;
  final int count;
  final double size;

  const RatingStars({
    super.key,
    required this.rating,
    this.count = -1,
    this.size = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: size + 2, color: Palette.gold),
        const SizedBox(width: 4),
        Text(
          rating > 0 ? rating.toStringAsFixed(1) : AppLocalizations.of(context).ratingNew,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontSize: size * 0.9),
        ),
        if (count >= 0) ...[
          const SizedBox(width: 4),
          Text(
            '($count)',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: size * 0.75),
          ),
        ],
      ],
    );
  }
}

/// Tappable star row used when composing a review.
class RatingInput extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const RatingInput({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (i) {
        final filled = i < value;
        return IconButton(
          onPressed: () => onChanged(i + 1),
          iconSize: 40,
          icon: Icon(
            filled ? Icons.star_rounded : Icons.star_outline_rounded,
            color: filled ? Palette.gold : Palette.borderStrong,
          ),
          tooltip: '${i + 1} star${i == 0 ? '' : 's'}',
        );
      }),
    );
  }
}
