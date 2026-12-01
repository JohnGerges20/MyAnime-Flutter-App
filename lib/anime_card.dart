
import 'package:flutter/material.dart';
import 'package:myanime_1/anime.dart';
import 'package:myanime_1/favorite_service.dart';

class AnimeCard extends StatefulWidget {
  final Anime anime;
  final VoidCallback? onFavoriteChanged;

  const AnimeCard({
    super.key,
    required this.anime,
    this.onFavoriteChanged,
  });

  @override
  State<AnimeCard> createState() => _AnimeCardState();
}

class _AnimeCardState extends State<AnimeCard> {
  bool isFavorite = false;
  bool isCheckingFavorite = true;

  @override
  void initState() {
    super.initState();
    _loadFavorite();
  }

  Future<void> _loadFavorite() async {
    final result = await FavoriteService.isFavorite(widget.anime.id);

    if (!mounted) return;

    setState(() {
      isFavorite = result;
      isCheckingFavorite = false;
    });
  }

  Future<void> _toggleFavorite() async {
    await FavoriteService.toggleFavorite(widget.anime.id);

    if (!mounted) return;

    setState(() {
      isFavorite = !isFavorite;
    });

    widget.onFavoriteChanged?.call();
  }

  Widget _buildPlaceholder() {
    return Container(
      color: const Color(0xFFEDE7F6),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.movie_outlined,
              size: 42,
              color: Color(0xFF9575CD),
            ),
            SizedBox(height: 8),
            Text(
              'No image',
              style: TextStyle(
                color: Color(0xFF7E6A9E),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final anime = widget.anime;
    final rating =
    anime.rating.trim().isEmpty ? 'N/A' : anime.rating;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE5DCF4),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6A4C93).withValues(alpha: 0.10),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 0.68,
            child: Stack(
              fit: StackFit.expand,
              children: [
                anime.image.isNotEmpty
                    ? Image.network(
                  anime.image,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, trace) {
                    return _buildPlaceholder();
                  },
                )
                    : _buildPlaceholder(),

                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 55,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.35),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),

                // Favorite button
                Positioned(
                  top: 7,
                  left: 7,
                  child: Material(
                    color: Colors.white.withValues(alpha: 0.92),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: isCheckingFavorite ? null : _toggleFavorite,
                      child: Padding(
                        padding: const EdgeInsets.all(7),
                        child: isCheckingFavorite
                            ? const SizedBox(
                          width: 19,
                          height: 19,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF7952B3),
                          ),
                        )
                            : Icon(
                          isFavorite
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: isFavorite
                              ? Colors.redAccent
                              : const Color(0xFF7952B3),
                          size: 19,
                        ),
                      ),
                    ),
                  ),
                ),

                // Rating
                Positioned(
                  top: 7,
                  right: 7,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: Color(0xFFFFB300),
                          size: 15,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          rating,
                          style: const TextStyle(
                            color: Color(0xFF393044),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Anime title
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 9, 8, 3),
            child: Text(
              anime.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF302640),
                fontSize: 13,
                fontWeight: FontWeight.bold,
                height: 1.25,
              ),
            ),
          ),

          // Anime description
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 2, 8, 9),
            child: Text(
              anime.desc,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF81778F),
                fontSize: 10,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
