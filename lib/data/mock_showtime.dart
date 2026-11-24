import '../models/showtime.dart';

abstract final class MockShowtime {
  static const Showtime current = Showtime(
    movieTitle: 'Midnight Orbit',
    genre: 'Sci-Fi · Phiêu lưu',
    durationMinutes: 128,
    startLabel: 'Hôm nay · 19:30',
    room: 'Phòng 04',
    format: 'Dolby Atmos',
  );
}
