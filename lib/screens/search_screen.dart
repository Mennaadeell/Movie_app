import 'package:flutter/material.dart';

import '../models/movie.dart';
import '../services/movie_service.dart';
import 'movie_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final MovieService movieService = MovieService();
  final TextEditingController searchController = TextEditingController();

  Future<List<Movie>>? searchResults;

  void searchMovie(String query) {
    if (query.trim().isEmpty) return;

    setState(() {
      searchResults = movieService.searchMovies(query.trim());
    });
  }

  void openMovieDetails(Movie movie) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => MovieDetailsScreen(movie: movie)),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Search Movies',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              onSubmitted: searchMovie,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Enter movie name...',
                hintStyle: const TextStyle(color: Colors.white54),
                prefixIcon: const Icon(Icons.search, color: Colors.white70),
                filled: true,
                fillColor: const Color(0xFF252525),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: searchResults == null
                ? const Center(
                    child: Text(
                      'Search for your favorite movies',
                      style: TextStyle(color: Colors.white54),
                    ),
                  )
                : FutureBuilder<List<Movie>>(
                    future: searchResults,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(color: Colors.red),
                        );
                      }

                      if (snapshot.hasError) {
                        return const Center(
                          child: Text(
                            'Something went wrong. Try again.',
                            style: TextStyle(color: Colors.white),
                          ),
                        );
                      }

                      final results = snapshot.data ?? [];

                      if (results.isEmpty) {
                        return const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.search_off,
                                color: Colors.white54,
                                size: 65,
                              ),
                              SizedBox(height: 16),
                              Text(
                                'No Results Found',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Try searching for another movie.',
                                style: TextStyle(color: Colors.white54),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        itemCount: results.length,
                        itemBuilder: (context, index) {
                          final movie = results[index];

                          return ListTile(
                            onTap: () => openMovieDetails(movie),
                            leading: movie.posterPath.isNotEmpty
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: Image.network(
                                      'https://image.tmdb.org/t/p/w200${movie.posterPath}',
                                      width: 65,
                                      height: 90,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : Container(
                                    width: 65,
                                    height: 90,
                                    color: Colors.grey,
                                    child: const Icon(Icons.movie),
                                  ),
                            title: Text(
                              movie.title,
                              style: const TextStyle(color: Colors.white),
                            ),
                            subtitle: Text(
                              movie.releaseDate.isNotEmpty
                                  ? movie.releaseDate
                                  : 'Release date unavailable',
                              style: const TextStyle(color: Colors.white54),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star,
                                  color: Colors.amber,
                                  size: 16,
                                ),
                                Text(
                                  movie.rating.toStringAsFixed(1),
                                  style: const TextStyle(color: Colors.white70),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
