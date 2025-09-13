import 'package:flutter/material.dart';

import '../../domain/entity/movie.dart';
import '../controller/movie.controller.dart';
import '../pages/create_movie_page.dart';

class MovieCard extends StatelessWidget {
  final MovieEntity movie;
  final MovieController controller;
  final VoidCallback refreshPage;

  const MovieCard({
    super.key,
    required this.movie,
    required this.controller,
    required this.refreshPage,
  });
  String getGenresText(List<String> keys, Map<String, String> genresMap) {
    return keys.map((key) => genresMap[key] ?? key).join(', ');
  }

  @override
  Widget build(BuildContext context) {
    // --- محاسبهٔ مقادیر ایمن (null-safe) ---
    final thumbnailUrl = (movie.thumbnailUrl ?? '').trim();
    final isPremium = movie.isPremium ?? false;
    final viewsCount = movie.viewsCount ?? 0;
    final durationMinutes = movie.durationMinutes ?? 0;
    final title = ((movie.title ?? '').trim().isNotEmpty)
        ? movie.title!
        : 'عنوان نامشخص';
    final releaseYear = movie.releaseYear?.toString() ?? '';
    final director = movie.director ?? 'نامشخص';
    final description = movie.description ?? '';

    // --- اصلاح شده: countries به صورت List<String> ---
    final countriesList = movie.countries ?? <String>[];
    final countries = countriesList.isNotEmpty
        ? countriesList.join(', ')
        : 'نامشخص';
    final genreLabels = (movie.genres ?? [])
        .map((key) => controller.genresMap[key] ?? key) // معادل فارسی یا کلید
        .join(', ');
    final actorsLabels = (movie.actors ?? <dynamic>[])
        .map((a) {
          try {
            return (a?.name ?? a?.toString() ?? '');
          } catch (_) {
            return a?.toString() ?? '';
          }
        })
        .where((s) => s.isNotEmpty)
        .join(', ');
    final actorsText = actorsLabels.isNotEmpty ? actorsLabels : 'نامشخص';

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 500; // شرط برای رسپانسیو بودن

        return Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: isNarrow
                ? Column(
                    textDirection: TextDirection.rtl,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildThumbnailAndPremium(thumbnailUrl, isPremium),
                      const SizedBox(height: 12),
                      _buildMovieInfo(
                        genreLabels: genreLabels,
                        actorsLabels: actorsText,
                        context: context,
                        title: title,
                        viewsCount: viewsCount,
                        durationMinutes: durationMinutes,
                        releaseYear: releaseYear,
                        director: director,
                        countries: countries,
                        description: description,
                      ),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    textDirection: TextDirection.rtl,
                    children: [
                      _buildThumbnailAndPremium(thumbnailUrl, isPremium),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildMovieInfo(
                          genreLabels: genreLabels,
                          actorsLabels: actorsText,
                          context: context,
                          title: title,
                          viewsCount: viewsCount,
                          durationMinutes: durationMinutes,
                          releaseYear: releaseYear,
                          director: director,
                          countries: countries,
                          description: description,
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  /// تصویر و برچسب Premium (حالا پارامتر می‌گیره)
  Widget _buildThumbnailAndPremium(String thumbnailUrl, bool isPremium) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 90,
            height: 130,
            child: thumbnailUrl.isNotEmpty
                ? Image.network(
                    thumbnailUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      debugPrint('Image.network error: $error');
                      return Container(
                        color: Colors.grey.shade300,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.broken_image,
                          size: 36,
                          color: Colors.grey,
                        ),
                      );
                    },
                  )
                : Container(
                    color: Colors.grey.shade300,
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.movie,
                      size: 40,
                      color: Colors.grey,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 6),
        if (isPremium)
          const Chip(
            label: Text(
              'Premium',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: Colors.amber,
          ),
      ],
    );
  }

  /// اطلاعات فیلم + دکمه‌های اکشن (پارامترها برای ایمن بودن داده‌ها)
  Widget _buildMovieInfo({
    required String genreLabels,
    required String actorsLabels,
    required BuildContext context,
    required String title,
    required int viewsCount,
    required int durationMinutes,
    required String releaseYear,
    required String director,
    required String countries,
    required String description,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(5.0),
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.circular(16.0)),
                color: Colors.grey.shade200,
              ),
              child: Text('👁 $viewsCount'),
            ),
            const SizedBox(width: 8.0),
            Container(
              padding: const EdgeInsets.all(5.0),
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.circular(16.0)),
                color: Colors.grey.shade200,
              ),
              child: Text.rich(
                TextSpan(
                  children: [
                    const WidgetSpan(
                      child: Icon(
                        Icons.access_time,
                        size: 16,
                        color: Colors.amber,
                      ),
                    ),
                    const WidgetSpan(child: SizedBox(width: 4)),
                    TextSpan(text: '$durationMinutes دقیقه'),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '$genreLabels ${releaseYear.isNotEmpty ? "• $releaseYear" : ""}',
          textDirection: TextDirection.rtl,
          style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
        ),
        const SizedBox(height: 6),
        Text(
          'کارگردان: $director',
          textDirection: TextDirection.rtl,
          style: const TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 6),
        Text(
          'ستارگان: $actorsLabels',
          textDirection: TextDirection.rtl,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 6),
        Text(
          'کشور: $countries',
          textDirection: TextDirection.rtl,
          style: const TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 6),
        Container(
          height: 1,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                Colors.grey.shade400,
                Colors.transparent,
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          description,
          textDirection: TextDirection.rtl,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 13, color: Colors.grey.shade800),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: Colors.blue.shade50,
              child: IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue),
                onPressed: () async {
                  final result = await Navigator.push<bool?>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CreateMoviePage(movie: movie),
                    ),
                  );
                  if (result == true) refreshPage();
                },
              ),
            ),
            const SizedBox(width: 12),
            CircleAvatar(
              backgroundColor: Colors.red.shade50,
              child: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () async {
                  if (movie.id == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'امکان حذف وجود ندارد: شناسهٔ فیلم ناموجود است.',
                        ),
                      ),
                    );
                    return;
                  }

                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('تأیید حذف'),
                      content: Text('آیا از حذف "$title" مطمئن هستید؟'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('انصراف'),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('حذف'),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    final success = await controller.deleteMovie(movie.id!);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          success
                              ? 'فیلم "$title" حذف شد.'
                              : 'حذف فیلم با مشکل مواجه شد.',
                        ),
                      ),
                    );
                    if (success) refreshPage();
                  }
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
