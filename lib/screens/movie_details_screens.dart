import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/movie_service.dart';

class MovieDetailsScreen extends StatefulWidget {
  final Movie movie;

  const MovieDetailsScreen({
    super.key,
    required this.movie,
  });

  @override
  State<MovieDetailsScreen> createState() => _MovieDetailsScreenState();
}

class _MovieDetailsScreenState extends State<MovieDetailsScreen> {
  final MovieService movieService = MovieService();

  late Future<Map<String, dynamic>> movieDetails;

  @override
  void initState() {
    super.initState();
    movieDetails = movieService.getMovieDetails(widget.movie.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: FutureBuilder<Map<String, dynamic>>(
        future: movieDetails,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Something went wrong',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          final details = snapshot.data!;

          final backdropPath = details['backdrop_path'];
          final posterPath = details['poster_path'];

          final imagePath = backdropPath ?? posterPath;

          final genres = details['genres'] as List? ?? [];

          final runtime = details['runtime'] ?? 0;

          final releaseDate = details['release_date'] ?? '';

          final year = releaseDate.toString().isNotEmpty
              ? releaseDate.toString().split('-')[0]
              : 'Unknown';

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    SizedBox(
                      height: 300,
                      width: double.infinity,
                      child: imagePath != null
                          ? Image.network(
                              'https://image.tmdb.org/t/p/w780$imagePath',
                              fit: BoxFit.cover,
                            )
                          : const Center(
                              child: Icon(
                                Icons.movie,
                                color: Colors.white,
                                size: 80,
                              ),
                            ),
                    ),
                    Positioned(
                      top: 40,
                      left: 16,
                      child: IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        details['title'] ?? widget.movie.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: Colors.amber,
                            size: 20,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '${details['vote_average'] ?? 0}/10',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(width: 20),
                          Text(
                            year,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(width: 20),
                          Text(
                            '$runtime min',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: genres.map((genre) {
                          return Chip(
                            label: Text(genre['name']),
                            backgroundColor: const Color(0xFF252525),
                            labelStyle: const TextStyle(
                              color: Colors.white,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 25),
                      const Text(
                        'Overview',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        details['overview'] ?? 'No description available.',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
