import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:movie_app/model/movie.dart';

class ApiService {
  static const String _apiKey = '35882e11';
  static const String _baseUrl = 'https://omdbapi.com/';

  Future<List<Movie>> searchMovies(String query) async {
    try {
      print('Searching for: $query'); // Debug log

      final url = '$_baseUrl?s=$query&apikey=$_apiKey';
      print('API URL: $url'); // Debug log

      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));

      print('Response Status: ${response.statusCode}'); // Debug log
      print('Response Body: ${response.body}'); // Debug log

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['Response'] == 'True') {
          final List results = data['Search'];
          print('Found ${results.length} movies'); // Debug log
          return results.map((json) => Movie.fromJson(json)).toList();
        } else {
          final error = data['Error'] ?? 'No movies found';
          print('API Error: $error'); // Debug log
          throw Exception(error);
        }
      } else {
        throw Exception(
          'Failed to load movies. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Exception: $e'); // Debug log
      throw Exception('Error: $e');
    }
  }

  Future<MovieDetail> getMovieDetail(String imdbID) async {
    try {
      print('═══════════════════════════════════════');
      print('API: Fetching details');
      print('API: IMDB ID = $imdbID');

      final url = '$_baseUrl?i=$imdbID&apikey=$_apiKey';
      print(' API: URL = $url');

      final response = await http
          .get(Uri.parse(url))
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              print('API: Request timeout after 10 seconds');
              throw Exception('Request timeout');
            },
          );

      print('API: Response Status = ${response.statusCode}');
      print(' API: Response Body = ${response.body}');
      print('═══════════════════════════════════════');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['Response'] == 'True') {
          print('API: Success - Creating MovieDetail object');
          final detail = MovieDetail.fromJson(data);
          print('API: MovieDetail created successfully');
          print(' API: Title = ${detail.title}');
          return detail;
        } else {
          final error = data['Error'] ?? 'Movie not found';
          print(' API: Error from OMDB = $error');
          throw Exception(error);
        }
      } else {
        print(' API: HTTP Error ${response.statusCode}');
        throw Exception(
          'Failed to load movie details. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      print(' API: Exception caught = $e');
      throw Exception('Error: $e');
    }
  }
}
