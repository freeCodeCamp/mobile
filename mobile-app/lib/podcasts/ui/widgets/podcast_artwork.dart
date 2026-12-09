import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freecodecamp/podcasts/controllers/library_controller.dart';
import 'package:freecodecamp/podcasts/models/podcast_model.dart';

// Reuses downloaded artwork so the listening screens also work offline.
class PodcastArtwork extends ConsumerWidget {
  const PodcastArtwork({
    super.key,
    required this.podcast,
    this.size = 64,
    this.radius = 12,
    this.artwork,
    this.borderColor,
  });

  final Podcast podcast;
  final double size;
  final double radius;
  final File? artwork;
  final Color? borderColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final local =
        artwork ??
        ref.watch(
          podcastLibraryProvider.select(
            (state) => state.value?.artworkByPodcastId[podcast.id],
          ),
        );
    final fallback = ColoredBox(
      color: colors.surfaceContainer,
      child: Center(
        child: Icon(
          Icons.podcasts_rounded,
          size: size * .4,
          color: colors.onSurfaceVariant,
        ),
      ),
    );

    return SizedBox(
      width: size,
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: borderColor ?? colors.outlineVariant),
          ),
          child: local != null
              ? Image.file(
                  local,
                  width: size,
                  height: size,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => fallback,
                )
              : podcast.imageLink.isEmpty
              ? fallback
              : CachedNetworkImage(
                  imageUrl: podcast.imageLink,
                  width: size,
                  height: size,
                  fit: BoxFit.contain,
                  placeholder: (_, _) => fallback,
                  errorWidget: (_, _, _) => fallback,
                ),
        ),
      ),
    );
  }
}
