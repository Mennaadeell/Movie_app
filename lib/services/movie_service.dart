import 'package:dio/dio.dart';

import '../models/movie.dart';

class MovieService {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.themoviedb.org/3',
      headers: {
        'Authorization': 'Bearer eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiJjOWEwYTk1ZjhlYmVhYmJmMjNjMWJkYThlYzQyN2ZiNSIsIm5iZiI6MTc5NDQyMzA1Mi40MDQsInN1YiI6IjZhZjRiOTBjZjQ3MTJmOTY5MGM1ODY4OSIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.wn4JYxcpl1x4Vu9EMTIXagVYrg2NrQCBrPMUdKZwaKg',
        'accept': 'application/json',
      },
    ),
  );

  Future<List<Movie>> getMovies(String endpoint) async {
    final response = await dio.get(
      endpoint,
      queryParameters: {'language': 'en-US', 'page': 1},
    );

    List results = response.data['results'];

    return results.map((movie) => Movie.fromJson(movie)).toList();
  }

  Future<List<Movie>> searchMovies(String query) async {
    final response = await dio.get(
      '/search/movie',
      queryParameters: {'query': query, 'language': 'en-US', 'page': 1},
    );

    List results = response.data['results'];

    return results.map((movie) => Movie.fromJson(movie)).toList();
  }

  Future<List<List<Movie>>> getHomeMovies() async {
    return await Future.wait([
      getMovies('/movie/now_playing'),
      getMovies('/movie/upcoming'),
      getMovies('/movie/top_rated'),
      getMovies('/movie/popular'),
    ]);
  }

  Future<Map<String, dynamic>> getMovieDetails(int movieId) async {
    final response = await dio.get(
      '/movie/$movieId',
      queryParameters: {'language': 'en-US'},
    );

    return response.data;
  }
}
