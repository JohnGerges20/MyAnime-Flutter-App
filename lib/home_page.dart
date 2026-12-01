
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myanime_1/anime.dart';
import 'package:myanime_1/anime_card.dart';
import 'package:myanime_1/anime_service.dart';
import 'package:myanime_1/api_exception.dart';
import 'package:myanime_1/auth_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  final List<Anime> animes = [];

  int offset = 0;
  int totalCount = 0;

  bool isLoading = false;
  bool hasNext = true;

  String errorMessage = '';
  String searchQuery = '';

  Future<void> _getData({bool refresh = false}) async {
    if (isLoading) return;
    if (!hasNext && !refresh) return;

    if (refresh) {
      offset = 0;
      hasNext = true;

      setState(() {
        animes.clear();
        totalCount = 0;
        errorMessage = '';
      });
    }

    final isFirstPage = offset == 0;

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final result = searchQuery.isEmpty
          ? await AnimeService.getAllData(offset: offset)
          : await AnimeService.searchAnime(
        query: searchQuery,
        offset: offset,
      );

      if (!mounted) return;

      setState(() {
        final existingIds = animes.map((anime) => anime.id).toSet();

        for (final anime in result.animes) {
          if (existingIds.add(anime.id)) {
            animes.add(anime);
          }
        }

        totalCount = result.totalCount;
        hasNext = result.hasNext;
        offset += 20;
        isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.message;
      });

      if (!isFirstPage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            action: SnackBarAction(
              label: 'Retry',
              onPressed: _getData,
            ),
          ),
        );
      }
    }
  }

  void _search() {
    final query = _searchController.text.trim();

    if (query == searchQuery) return;

    setState(() {
      searchQuery = query;
    });

    _getData(refresh: true);
  }

  void _clearSearch() {
    _searchController.clear();

    setState(() {
      searchQuery = '';
    });

    _getData(refresh: true);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.pixels + 200 >=
        _scrollController.position.maxScrollExtent) {
      _getData();
    }
  }

  Future<void> _logout() async {
    Navigator.pop(context);

    await AuthService.logout();

    if (!mounted) return;

    context.go('/login');
  }

  @override
  void initState() {
    super.initState();

    debugPrint('Home: initState');

    _getData();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MyAnime'),
        centerTitle: true,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.deepPurple,
              ),
              child: Center(
                child: Text(
                  'MyAnime',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () {
                Navigator.pop(context);
                context.go('/home');
              },
            ),
            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Favorites'),
              onTap: () {
                Navigator.pop(context);
                context.go('/fav');
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: _logout,
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: 'Search anime...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: _clearSearch,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: animes.isEmpty
                ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isLoading)
                    const CircularProgressIndicator()
                  else ...[
                    Text(
                      errorMessage.isNotEmpty
                          ? errorMessage
                          : searchQuery.isNotEmpty && totalCount == 0
                          ? 'No results for "$searchQuery"'
                          : 'No data available.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 15),
                    if (errorMessage.isNotEmpty || searchQuery.isEmpty)
                      ElevatedButton(
                        onPressed: () => _getData(refresh: true),
                        child: const Text('Retry'),
                      ),
                  ],
                ],
              ),
            )
                : RefreshIndicator(
              onRefresh: () => _getData(refresh: true),
              child: GridView.builder(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(8),
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisExtent: 270,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: animes.length + (isLoading ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == animes.length) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  return AnimeCard(anime: animes[index]);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
