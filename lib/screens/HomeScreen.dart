import 'package:flutter/material.dart';
import 'package:movie_app/model/movie.dart';
import 'package:movie_app/services/ApiService.dart';
import 'package:movie_app/services/DatabaseHelper.dart';
import 'package:movie_app/widgets/MovieGrid.dart';
import 'package:movie_app/widgets/SearchBar.dart';
import 'package:movie_app/widgets/ShimmerGrid.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  final ApiService apiService = ApiService();
  final DatabaseHelper dbHelper = DatabaseHelper.instance;

  // State variables
  List<Movie> _movies = [];
  bool isLoading = false;
  String errorMessage = '';
  String currentSearch = '';

  @override
  void initState() {
    super.initState();

    // Initialize animation
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    loadLastSearch();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> loadLastSearch() async {
    try {
      final lastQuery = await dbHelper.getLastSearchQuery();
      if (lastQuery != null && lastQuery.isNotEmpty) {
        await searchMovies(lastQuery, fromCache: true);
      }
    } catch (e) {}
  }

  Future<void> searchMovies(String query, {bool fromCache = false}) async {
    if (query.isEmpty) {
      setState(() {
        _movies = [];
        errorMessage = '';
        currentSearch = '';
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = '';
      currentSearch = query;
    });

    try {
      print('Starting search for: $query');

      // Try to get from cache first
      if (!fromCache) {
        final cachedMovies = await dbHelper.getCachedSearchResults(query);

        if (cachedMovies != null && cachedMovies.isNotEmpty) {
          print('Loaded from cache: ${cachedMovies.length} movies');

          setState(() {
            _movies = cachedMovies;
            isLoading = false;
          });

          _animationController.forward();

          // Refresh from API in background
          _refreshSearchInBackground(query);
          return;
        }
      }

      // Fetch from API
      // print('Fetching from API...');
      final movies = await apiService.searchMovies(query);
      print('API returned ${movies.length} movies');

      // Cache the results
      await dbHelper.cacheSearchResults(query, movies);
      // print('Cached results');

      setState(() {
        _movies = movies;
        isLoading = false;
      });

      _animationController.forward();
    } catch (e) {
      print('Search error: $e');

      setState(() {
        errorMessage = e.toString().replaceAll('Exception: ', '');
        _movies = [];
        isLoading = false;
      });
    }
  }

  Future<void> _refreshSearchInBackground(String query) async {
    try {
      final freshMovies = await apiService.searchMovies(query);
      await dbHelper.cacheSearchResults(query, freshMovies);
      if (currentSearch == query && mounted) {
        setState(() {
          _movies = freshMovies;
        });
      }
    } catch (e) {
      print('Background refresh error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      drawer: buildDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            buildHeader(),
            SearchBarWidget(onSearch: searchMovies),
            buildResultsInfo(),
            Expanded(child: buildContent()),
          ],
        ),
      ),
    );
  }

  Widget buildContent() {
    if (isLoading && _movies.isEmpty) {
      return const ShimmerGrid();
    }

    if (errorMessage.isNotEmpty) {
      return buildErrorWidget(errorMessage);
    }

    if (_movies.isEmpty) {
      return buildEmptyState();
    }

    return FadeTransition(
      opacity: _fadeAnimation,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          buildMovieRow('Trending Now', _movies, Colors.red),
          const SizedBox(height: 20),
          buildMovieRow('Popular Movies', _movies, Colors.orange),
          const SizedBox(height: 20),
          buildMovieRow('Recently Added', _movies, Colors.blue),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Browse',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w400,
                  fontSize: 24,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    'Movie',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Row(
            children: [
              Container(
                child: IconButton(
                  icon: const Icon(Icons.menu, color: Colors.white, size: 26),
                  onPressed: () {
                    scaffoldKey.currentState?.openDrawer();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildMovieRow(String title, List<Movie> movies, Color accentColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Container(
                width: 3,
                height: 20,
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: movies.length > 10 ? 10 : movies.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: SizedBox(
                  width: 130,
                  child: MovieGridItem(movie: movies[index], index: index),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget buildResultsInfo() {
    if (_movies.isEmpty || currentSearch.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          Text(
            '${_movies.length} results for "$currentSearch"',
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.1),
                width: 2,
              ),
            ),
            child: Icon(
              Icons.search,
              size: 80,
              color: const Color.fromARGB(255, 255, 255, 255).withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Search for movies',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Start typing to discover amazing films',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white.withOpacity(0.5),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildErrorWidget(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 80,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Oops!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.white.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildDrawer() {
    return Drawer(
      backgroundColor: const Color(0xFF0F0F0F),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color.fromARGB(255, 82, 144, 154),
                    const Color.fromARGB(255, 143, 247, 167).withOpacity(0.7),
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    child: const Icon(
                      Icons.movie_filter,
                      color: Color.fromARGB(255, 47, 111, 110),
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Movie Explorer',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Discover amazing films',
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Version 1.0.0',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.4),
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
