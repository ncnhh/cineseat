# Nhật ký sử dụng AI Agent

> Ghi đúng thực tế. Sửa lại cho khớp những gì bạn thực sự làm.

## Milestone 1-2: Khởi tạo project, model, mock data
- **AI sử dụng:** Claude (viết code), GPT (hỗ trợ viết prompt/định hướng).
- **Nhiệm vụ giao:** thiết kế cây thư mục, model Seat/SeatType/SeatStatus,
  sinh 180 ghế mock, bảng giá, unit test.
- **Code do AI sinh:** toàn bộ file trong `lib/models`, `lib/data`, `test/`.
- **Hạn chế:** AI không chạy được flutter analyze/test; tôi tự chạy.
- **Cách kiểm tra/điều chỉnh:** (điền kết quả `flutter test` thực tế)

## Milestone 3: Canvas, bố cục 180 ghế, BookingScreen
- **AI sử dụng:** Claude (viết code).
- **Nhiệm vụ giao:** tích hợp thành project Flutter hoàn chỉnh (pubspec, analysis_options),
  thiết kế `SeatLayout` (hình học world), `SeatShape`/`SeatRenderer`/`SeatMapPainter`
  (vẽ 180 ghế trên một CustomPaint), `BookingScreen` dọc/ngang, Legend, test.
- **Code do AI sinh:** `lib/layout`, `lib/painters`, `lib/widgets`, `lib/screens`,
  `lib/theme`, `lib/utils`, `lib/controllers`, các file test mới.
- **Giữ nguyên:** `lib/models/seat*.dart`, `lib/data/mock_seat_data.dart`, `ticket_prices.dart`.
- **Hạn chế đã biết:** AI không có Flutter SDK nên chưa chạy analyze/test/emulator;
  `applyPreviewSelection` là code tạm để xem trạng thái Selected (xóa ở M5);
  chưa có Pan/Zoom/hit-testing (M4).
- **Cách kiểm tra/điều chỉnh:** (điền kết quả `flutter analyze`, `flutter test`,
  chụp màn hình dọc/ngang thực tế)

### Kết quả kiểm tra thực tế (Milestone 3, chạy trên máy cá nhân, 25/11/2026)
- `flutter analyze`: 14 issues, mức info. 13 dòng cảnh báo `package:flutter/material.dart` deprecated (Flutter 3.50.1) và 1 dòng thừa dấu `{}` trong chuỗi ở `money_format.dart`. Không có error, không có warning.
- `flutter test`: 32 test pass (gồm test Canvas vẽ đúng 180 ghế, test layout không chồng ghế, test màn dọc/ngang và xoay màn hình giữ ghế đã chọn).
- Chạy thử bằng `flutter run -d chrome`: hiển thị đúng 12 hàng x 15 ghế, màn hình chiếu, lối đi, 3 khu Standard/VIP/Couple, đủ 4 trạng thái; bố cục dọc và ngang đều không lỗi.
- Chưa kiểm tra: emulator Android và iOS (máy chưa cài Android Studio/Xcode).
- Nhận xét của tôi: ghế còn nhỏ ở mức zoom mặc định trên màn dọc, sẽ xử lý bằng Pan/Zoom ở Milestone 4. Ghế Booked hơi chìm vào nền tối.

## Milestone 4: Pan, Pinch-to-Zoom, Hit-testing
- **AI sử dụng:** Claude (viết code và test).
- **Nhiệm vụ giao:** tự viết `ViewTransform` (scale + offset, world = (screen - offset) / scale),
  `MapViewController` (pan/zoom quanh tiêu điểm, giới hạn biên và scale, Reset View có animation),
  `SeatHitTester` (hit-test trên tọa độ world, vùng đệm khi chạm), `InteractiveSeatMap` (gesture),
  `toggleSeat` tối thiểu (ghế Couple chọn theo cặp) để thấy kết quả hit-test.
- **Code do AI sinh:** `lib/utils/view_transform.dart`, `lib/utils/seat_hit_tester.dart`,
  `lib/controllers/map_view_controller.dart`, `lib/widgets/interactive_seat_map.dart`,
  `lib/widgets/reset_view_button.dart`; sửa `seat_map_painter.dart`, `seating_controller.dart`,
  `booking_screen.dart`; test mới và test cập nhật.
- **Không dùng** `InteractiveViewer`/package zoom.
- **Hạn chế đã biết:** AI không chạy được Flutter nên chưa tự kiểm tra; pinch bằng 2 ngón
  chưa thử trên thiết bị cảm ứng thật (chỉ thử bằng chuột/trackpad trên Chrome).
- **Kết quả kiểm tra thực tế (máy cá nhân):** `flutter analyze`: 13 issues mức info (12 cảnh báo `material.dart` deprecated + 1 import thừa, import thừa đã xóa sau đó), không có error hay warning. `flutter test`: 68 test pass. Thử tay trên Chrome bằng chuột/trackpad: chạm chọn/bỏ chọn, ghế Couple chọn theo cặp, kéo, lăn chuột để zoom, Reset View đều chạy đúng. Chưa thử pinch bằng cảm ứng thật và chưa chạy trên emulator hoặc thiết bị Android/iOS.
