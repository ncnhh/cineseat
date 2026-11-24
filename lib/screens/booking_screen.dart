import 'package:flutter/material.dart';

import '../controllers/seating_controller.dart';
import '../data/mock_showtime.dart';
import '../layout/seat_layout.dart';
import '../painters/seat_map_painter.dart';
import '../theme/cinema_palette.dart';
import '../widgets/cine_header.dart';
import '../widgets/movie_info_card.dart';
import '../widgets/seat_legend.dart';
import '../widgets/seat_map_view.dart';
import '../widgets/selection_summary_bar.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  // TẠM THỜI (Milestone 3): chọn sẵn để xem trạng thái Selected. Xóa ở M5.
  static const _previewSelection = ['F07', 'F08', 'K07', 'K08', 'C09'];

  // Controller, layout và painter sống trong State: tạo một lần, không bị
  // tạo lại khi build() chạy hoặc khi xoay màn hình.
  late final SeatingController _controller;
  late final SeatLayout _layout;
  late final SeatMapPainter _painter;

  @override
  void initState() {
    super.initState();
    _controller = SeatingController()..applyPreviewSelection(_previewSelection);
    _layout = SeatLayout.build(_controller.seats);
    _painter = SeatMapPainter(layout: _layout, controller: _controller);
  }

  @override
  void dispose() {
    _painter.dispose();
    _controller.dispose();
    super.dispose();
  }

  Widget _canvasCard() {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: CinemaPalette.outline),
        gradient: const RadialGradient(
          center: Alignment(0, -0.85),
          radius: 1.3,
          colors: [Color(0xFF1D2030), Color(0xFF0E0F16)],
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: SeatMapView(painter: _painter),
      ),
    );
  }

  Widget _portrait() {
    return Column(
      children: [
        const CineHeader(),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: MovieInfoCard(showtime: MockShowtime.current),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: _canvasCard(),
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: SeatLegend(),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SelectionSummaryBar(controller: _controller),
        ),
      ],
    );
  }

  Widget _landscape() {
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: _canvasCard(),
          ),
        ),
        SizedBox(
          width: 300,
          child: Column(
            children: [
              const CineHeader(),
              const Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    children: [
                      MovieInfoCard(showtime: MockShowtime.current),
                      SizedBox(height: 10),
                      SeatLegend(),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: SelectionSummaryBar(controller: _controller),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [CinemaPalette.backgroundTop, CinemaPalette.background],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, c) =>
                c.maxWidth > c.maxHeight ? _landscape() : _portrait(),
          ),
        ),
      ),
    );
  }
}
