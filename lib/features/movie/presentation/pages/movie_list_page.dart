import 'package:charsoo_movie_admin/features/movie/domain/entity/movie_filter_entity.dart';
import 'package:charsoo_movie_admin/features/movie/domain/entity/paginated_movie_response_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controller/movie.controller.dart';
import '../widgets/movie_bottom_bar.dart';
import '../widgets/movie_card.dart';
import '../widgets/movie_filters.dart';
import 'create_movie_page.dart';

class MovieListPage extends ConsumerStatefulWidget {
  const MovieListPage({super.key});

  @override
  ConsumerState<MovieListPage> createState() => _MovieListPageState();
}

class _MovieListPageState extends ConsumerState<MovieListPage> {
  int selectedLimit = 10;
  int currentPage = 1;

  String? titleFilter;
  String? genreFilter;
  String? yearFilter;
  String? directorFilter;
  String? actorFilter;

  final ScrollController _scrollController = ScrollController();
  bool _showFilterCard = true;

  int totalRecords = 0;
  int totalPages = 1;

  @override
  void initState() {
    super.initState();
    _fetchCurrentPage();

    _scrollController.addListener(() {
      if (_scrollController.position.userScrollDirection ==
          ScrollDirection.reverse) {
        if (_showFilterCard) setState(() => _showFilterCard = false);
      } else if (_scrollController.position.userScrollDirection ==
          ScrollDirection.forward) {
        if (!_showFilterCard) setState(() => _showFilterCard = true);
      }
    });
  }

  void _fetchCurrentPage() {
    final controller = ref.read(movieControllerProvider.notifier);
    controller
        .fetchMovies(
          MovieFilterEntity(
            page: currentPage,
            limit: selectedLimit,
            search: titleFilter,
            genre: genreFilter,
            year: yearFilter != null ? int.tryParse(yearFilter!) : null,
            director: directorFilter,
            actor: actorFilter,
          ),
        )
        .then((_) {
          final state = ref.read(movieControllerProvider);
          state.whenData((data) {
            setState(() {
              totalRecords = data.total;
              totalPages = (totalRecords / selectedLimit).ceil();
            });
          });
        });
  }

  void _applyFilters() {
    setState(() {
      currentPage = 1;
    });
    _fetchCurrentPage();
  }

  @override
  Widget build(BuildContext context) {
    final moviesState = ref.watch(movieControllerProvider);
    final controller = ref.read(movieControllerProvider.notifier);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 700;

        return Scaffold(
          floatingActionButton: isMobile
              ? null
              : FloatingActionButton.extended(
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CreateMoviePage(),
                      ),
                    );
                    if (result == true) _fetchCurrentPage();
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('افزودن فیلم'),
                ),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          bottomNavigationBar: isMobile
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CreateMoviePage(),
                          ),
                        );
                        if (result == true) _fetchCurrentPage();
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('افزودن فیلم'),
                    ),
                  ),
                )
              : null,
          body: SafeArea(
            child: Column(
              children: [
                // کارت فیلتر
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 300),
                  opacity: _showFilterCard ? 1 : 0,
                  child: _showFilterCard
                      ? Padding(
                          padding: const EdgeInsets.all(16),
                          child: MovieFilters(
                            isMobile: isMobile,
                            controller: controller,
                            applyFilters: _applyFilters,
                            titleFilter: titleFilter,
                            yearFilter: yearFilter,
                            directorFilter: directorFilter,
                            actorFilter: actorFilter,
                            onTitleChanged: (val) => titleFilter = val,
                            onYearChanged: (val) => yearFilter = val,
                            onDirectorChanged: (val) => directorFilter = val,
                            onActorChanged: (val) => actorFilter = val,
                            genreFilter: genreFilter,
                            onGenreChanged: (val) => genreFilter = val,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),

                // لیست فیلم‌ها
                Expanded(
                  child: moviesState.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, _) => Center(child: Text('خطا:')),
                    data: (PaginatedMovieResponseEntity data) {
                      if (data.data.isEmpty) {
                        return const Center(child: Text('فیلمی یافت نشد.'));
                      }

                      return SingleChildScrollView(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: isMobile ? 1 : 2,
                                    childAspectRatio: isMobile
                                        ? 3 / 1.3
                                        : 3 / 1.2,
                                    crossAxisSpacing: 16,
                                    mainAxisSpacing: 16,
                                  ),
                              itemCount: data.data.length,
                              itemBuilder: (context, index) {
                                return MovieCard(
                                  movie: data.data[index],
                                  controller: controller,
                                  refreshPage: _fetchCurrentPage,
                                );
                              },
                            ),

                            const SizedBox(height: 16),

                            // نوار پایین
                            MovieBottomBar(
                              selectedLimit: selectedLimit,
                              currentPage: currentPage,
                              totalPages: totalPages,
                              onPageChanged: (page) {
                                setState(() {
                                  currentPage = page;
                                  _fetchCurrentPage();
                                });
                              },
                              onLimitChanged: (limit) {
                                setState(() {
                                  selectedLimit = limit;
                                  currentPage = 1;
                                  _fetchCurrentPage();
                                });
                              },
                            ),
                            const SizedBox(height: 80), // فاصله برای FAB
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
