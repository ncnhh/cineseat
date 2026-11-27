import 'package:flutter/material.dart';

import '../controllers/map_view_controller.dart';
import '../controllers/seating_controller.dart';
import '../data/mock_showtime.dart';
import '../layout/seat_layout.dart';
import '../painters/seat_map_painter.dart';
import '../theme/cinema_palette.dart';
import '../widgets/cine_header.dart';
import '../widgets/interactive_seat_map.dart';
import '../widgets/movie_info_card.dart';
import '../widgets/reset_view_button.dart';
import '../widgets/seat_legend.dart';
import '../models/selection_item.dart';
import '../widgets/active_filter_banner.dart';
import '../widgets/seat_filter_bar.dart';
import '../widgets/selection_sheet.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen>
    with SingleTickerProviderStateMixin {
  // Controller, layout, painter sống trong State: tạo một lần, không bị tạo
  // lại khi build() chạy hoặc khi xoay màn hình -> ghế đã chọn và góc nhìn được giữ.
  late final SeatingController _seating;
  late final SeatLayout _layout;
  late final MapViewController _view;
  late final SeatMapPainter _painter;

  // Cờ mở/đóng Bottom Sheet nằm ở State của màn hình để xoay màn hình không làm mất.
  final ValueNotifier<bool> _sheetExpanded = ValueNotifier<bool>(false);

  // Ô tìm kiếm cũng nằm ở State: xoay màn hình không làm mất chữ đã gõ.
  final TextEditingController _searchCtl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _seating = SeatingController();
    _layout = SeatLayout.build(_seating.seats);
    _seating.addListener(_collapseWhenEmpty);
    _view = MapViewController(worldSize: _layout.worldSize, vsync: this);
    _painter = SeatMapPainter(
      layout: _layout,
      controller: _seating,
      viewController: _view,
    );
  }

  @override
  void dispose() {
    _seating.removeListener(_collapseWhenEmpty);
    _sheetExpanded.dispose();
    _searchCtl.dispose();
    _painter.dispose();
    _view.dispose();
    _seating.dispose();
    super.dispose();
  }

  void _collapseWhenEmpty() {
    if (_seating.selectedSeats.isEmpty) _sheetExpanded.value = false;
  }

  /// Chạm một mục trong Bottom Sheet: thu gọn sheet và đưa ghế vào giữa khung nhìn.
  void _locate(SelectionItem item) {
    _sheetExpanded.value = false;
    var rect = _layout.rectAt(item.indexes.first);
    for (final i in item.indexes.skip(1)) {
      rect = rect.expandToInclude(_layout.rectAt(i));
    }
    _view.focusOn(rect);
  }

  // ---- Bộ lọc / tìm kiếm ----

  void _onQueryChanged(String q) {
    _seating.setFilter(_seating.filter.copyWith(query: q));
    _revealMatches();
  }

  void _clearQuery() {
    _searchCtl.clear();
    _seating.setFilter(_seating.filter.copyWith(query: ''));
  }

  void _clearAllFilters() {
    _searchCtl.clear();
    _seating.clearFilter();
  }

  /// Tìm theo mã: đưa các ghế khớp vào khung nhìn. Không đụng tới lựa chọn.
  void _revealMatches() {
    if (!_seating.filter.hasQuery) return;
    final idx = _seating.matchIndexes;
    if (idx.isEmpty) return;
    var rect = _layout.rectAt(idx.first);
    for (final i in idx.skip(1)) {
      rect = rect.expandToInclude(_layout.rectAt(i));
    }
    _view.showRect(rect);
  }

  Widget _filterBar() => SeatFilterBar(
        seating: _seating,
        searchController: _searchCtl,
        onQueryChanged: _onQueryChanged,
        onClearQuery: _clearQuery,
        onOpenFilters: () => showSeatFilterSheet(
          context,
          seating: _seating,
          onClearAll: _clearAllFilters,
        ),
      );

  Widget _sheet() => SelectionSheet(
        controller: _seating,
        expanded: _sheetExpanded,
        onLocate: _locate,
      );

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
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveSeatMap(
                painter: _painter,
                layout: _layout,
                seating: _seating,
                view: _view,
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              right: 8,
              child: ActiveFilterBanner(
                seating: _seating,
                onClearQuery: _clearQuery,
                onClearAll: _clearAllFilters,
              ),
            ),
            Positioned(
              right: 8,
              bottom: 8,
              child: ResetViewButton(onPressed: _view.resetView),
            ),
          ],
        ),
      ),
    );
  }

  Widget _portrait() {
    return Stack(
      children: [
        _portraitColumn(),
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: _sheet(),
          ),
        ),
      ],
    );
  }

  Widget _portraitColumn() {
    return Column(
      children: [
        const CineHeader(),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: MovieInfoCard(showtime: MockShowtime.current),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: _filterBar(),
        ),
        const SizedBox(height: 8),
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
        // Chừa chỗ cố định cho sheet thu gọn: Canvas không đổi kích thước khi chọn ghế.
        const SizedBox(height: SelectionSheet.collapsedHeight + 32),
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
          child: Stack(children: [
          Column(
            children: [
              const CineHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    children: [
                      _filterBar(),
                      const SizedBox(height: 10),
                      const MovieInfoCard(showtime: MockShowtime.current),
                      const SizedBox(height: 10),
                      const SeatLegend(),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: SelectionSheet.collapsedHeight + 24),
            ],
          ),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: _sheet(),
            ),
          ),
        ]),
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
