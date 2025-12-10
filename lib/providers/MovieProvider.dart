import 'package:flutter/material.dart';
import 'package:movie_app/model/movie.dart';
import 'package:movie_app/services/ApiService.dart';
import 'package:movie_app/services/DatabaseHelper.dart';

class MovieProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<Movie> _movies = [];
  bool _isLoading = false;
  String _errorMessage = '';
  String _currentSearch = '';

  List<Movie> get movies => _movies;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  String get currentSearch => _currentSearch;

  Future<void> loadLastSearch() async {
    try {
      final lastQuery = await _dbHelper.getLastSearchQuery();
      if (lastQuery != null && lastQuery.isNotEmpty) {
        await searchMovies(lastQuery, fromCache: true);
      }
    } catch (e) {
      debugPrint('Error loading last search: $e');
    }
  }

  Future<void> searchMovies(String query, {bool fromCache = false}) async {
    if (query.isEmpty) {
      _movies = [];
      _errorMessage = '';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = '';
    _currentSearch = query;
    notifyListeners();

    try {
      print('🔄 Starting search for: $query'); // Debug log

      // Try to get from cache first
      if (!fromCache) {
        final cachedMovies = await _dbHelper.getCachedSearchResults(query);

        if (cachedMovies != null && cachedMovies.isNotEmpty) {
          print('Loaded from cache: ${cachedMovies.length} movies'); // Debug
          _movies = cachedMovies;
          _isLoading = false;
          notifyListeners();

          // Refresh from API in background
          _refreshSearchInBackground(query);
          return;
        }
      }

      // Fetch from API
      print(' Fetching from API...'); // Debug log
      _movies = await _apiService.searchMovies(query);
      print('API returned ${_movies.length} movies'); // Debug log

      // Cache the results
      await _dbHelper.cacheSearchResults(query, _movies);
      print('Cached results'); // Debug log

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print(' Search error: $e'); // Debug log
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _movies = [];
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _refreshSearchInBackground(String query) async {
    try {
      final freshMovies = await _apiService.searchMovies(query);
      await _dbHelper.cacheSearchResults(query, freshMovies);

      // Update if still on same search
      if (_currentSearch == query) {
        _movies = freshMovies;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Background refresh error: $e');
    }
  }

  Future<MovieDetail> getMovieDetail(String imdbID) async {
    try {
      print('🎬 Getting movie detail for: $imdbID'); // Debug log

      // Try to get from local database first
      final cachedDetail = await _dbHelper.getMovieDetail(imdbID);
      if (cachedDetail != null) {
        print('Loaded from local DB'); // Debug log
        return cachedDetail;
      }

      print('Fetching from API...'); // Debug log
      // Fetch from API
      final detail = await _apiService.getMovieDetail(imdbID);
      print('Got details from API'); // Debug log

      // Save to database
      await _dbHelper.insertMovieDetail(detail);
      print('Saved to local DB'); // Debug log

      return detail;
    } catch (e) {
      print('Error getting movie detail: $e'); // Debug log
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }
}
