# Nhật ký sử dụng AI Agent

## Milestone 1-2: Khởi tạo project, model, mock data
- **AI sử dụng:** Claude (viết code), GPT (hỗ trợ viết prompt/định hướng).
- **Nhiệm vụ giao:** thiết kế cây thư mục, model Seat/SeatType/SeatStatus,
  sinh 180 ghế mock, bảng giá, unit test.
- **Code do AI sinh:** toàn bộ file trong `lib/models`, `lib/data`, `test/`.
- **Hạn chế:** AI không chạy được flutter analyze/test; tôi tự chạy.
- **Cách kiểm tra/điều chỉnh:** chạy `flutter test` trên máy cá nhân; test dữ liệu của milestone này pass (xem kết quả 32 test ở Milestone 3).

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
- **Cách kiểm tra/điều chỉnh:** chạy `flutter analyze`, `flutter test` và chụp màn hình dọc/ngang thực tế (kết quả ở mục bên dưới).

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

### Kết quả kiểm tra thực tế (bổ sung test hit-test, 27/11/2026)
- **Nhiệm vụ giao:** viết test hit-test cho cả 180 ghế qua gesture thật (`test/hit_test_sweep_test.dart`).
- **Lỗi của AI:** lần đầu file test không biên dịch (nhầm `Size` với `Offset`); sau đó 4 test fail vì dùng lại tọa độ chạm cũ khi khung Canvas đổi kích thước sau lần chọn đầu tiên, và 1 test fail vì điểm chạm bỏ chọn nằm ngoài khung.
- **Cách kiểm tra/điều chỉnh:** tôi chạy `flutter test`, dán log lỗi cho AI, AI sửa test (tính lại tọa độ trước mỗi lần chạm). Kết quả cuối: 75 test pass.

## Milestone 5a: Expandable Bottom Sheet
- **AI sử dụng:** Claude (viết code và test).
- **Nhiệm vụ giao:** Bottom Sheet thu gọn/mở rộng, danh sách mục chọn (Couple gộp 1 dòng), xóa từng mục, chạm để định vị ghế, đồng bộ hai chiều với Canvas, giữ trạng thái khi xoay màn hình.
- **Code do AI sinh:** `lib/models/selection_item.dart`, `lib/widgets/selection_sheet.dart`; sửa `seating_controller.dart`, `map_view_controller.dart` (`focusOn`), `booking_screen.dart`; `test/selection_items_test.dart`, `test/selection_sheet_test.dart`. Xóa `selection_summary_bar.dart` (thay bằng sheet).
- **Lỗi của AI:** header cao 68px trong khung có viền 1px nên tràn 2px; chữ "N ghế đã chọn" bị xuống dòng ở panel ngang 300px (tràn 19px). Hai lỗi làm 20 test fail cùng lúc (cả test cũ vì chúng kiểm tra "không lỗi layout").
- **Cách kiểm tra/điều chỉnh:** đọc log `RenderFlex overflowed`, nhờ AI sửa (giảm chiều cao 2px, ép chữ một dòng). Kết quả: 85 test pass. Đã commit `080eadf`.
- **Hạn chế:** chạm một mục chỉ trượt/phóng tới ghế, chưa viền nổi bật ghế đó.

## Milestone 5b: Bộ lọc và tìm kiếm
- **AI sử dụng:** Claude (viết code và test).
- **Nhiệm vụ giao:** tìm theo mã ghế, lọc theo loại ghế/trạng thái, làm mờ ghế không khớp, chip điều kiện + xóa lọc, thông báo không có kết quả, ghế đang chọn bị mờ vẫn giữ nguyên, Reset View không xóa bộ lọc.
- **Code do AI sinh:** `lib/models/seat_filter.dart`, `lib/widgets/seat_filter_bar.dart`, `lib/widgets/active_filter_banner.dart`; sửa `seating_controller.dart`, `seat_map_painter.dart`, `map_view_controller.dart` (`showRect`), `booking_screen.dart`; `test/seat_filter_test.dart`, `test/filter_widget_test.dart`.
- **Quyết định thiết kế:** ghế Couple khớp theo cặp; ghế mờ không chọn thêm được nhưng ghế đang chọn bị mờ vẫn bỏ chọn được; chip điều kiện đặt chồng lên Canvas để không làm Canvas đổi kích thước.
- **Kết quả kiểm tra thực tế:** `flutter analyze`: 19 issues, toàn bộ mức info (17 cảnh báo `material.dart` deprecated và 2 cảnh báo `prefer_const_declarations` trong test), không có error hay warning. `flutter test`: 109 test pass. `flutter build apk --debug` thành công. Đã chạy ứng dụng trên Android emulator Pixel 10 (Android 17, API 37).
