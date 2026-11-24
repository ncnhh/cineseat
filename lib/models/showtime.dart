/// Thông tin suất chiếu (mock).
class Showtime {
  const Showtime({
    required this.movieTitle,
    required this.genre,
    required this.durationMinutes,
    required this.startLabel,
    required this.room,
    required this.format,
  });

  final String movieTitle;
  final String genre;
  final int durationMinutes;
  final String startLabel;
  final String room;
  final String format;
}
