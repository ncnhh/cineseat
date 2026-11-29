# CineSeat: sơ đồ phòng chiếu phim tương tác (Flutter + Canvas)

Bài thi giữa kỳ môn **Phát triển phần mềm cho thiết bị di động**, đề tài 2: *Sơ đồ phòng chiếu rạp phim*.

- Sinh viên: Nguyễn Đắc Nhất, MSSV: 24120011, lớp: LỚP_THẬT
- Repository: https://github.com/ncnhh/cineseat
- Video minh họa: https://drive.google.com/file/d/1TAAfyC4zZUR9BDbzAYPwzoDNZ-AReYTc/view?usp=sharing

## 1. Mô tả đề tài

CineSeat là ứng dụng đặt vé xem phim có màn hình chính là **sơ đồ phòng chiếu tự vẽ trên một Canvas duy nhất** (`CustomPaint` + `CustomPainter`). Người dùng kéo để di chuyển, chụm hai ngón để thu phóng, chạm vào từng ghế để chọn hoặc bỏ chọn, tìm và lọc ghế, xem giỏ vé ở Bottom Sheet. Dữ liệu là dữ liệu giả lập (mock), không dùng API hay cơ sở dữ liệu.

- **180 ghế** xếp 12 hàng (A-L) × 15 cột, có lối đi dọc, màn hình chiếu, nhãn hàng và nhãn phân khu.
- **3 loại ghế:** Standard (hàng A-E, 77 ghế), VIP (hàng F-J, 75 ghế), Couple (hàng K-L, 28 ghế). Ghế Couple xếp thành 14 cặp (cột 1-2, 3-4, ..., 13-14); cột 15 là ghế đơn.
- **4 trạng thái:** Còn trống, Đang chọn, Đã đặt, Bị khóa. Phân biệt bằng màu, viền, độ đặc, biểu tượng (tick, X, gạch chéo) chứ không chỉ bằng màu.
- **Giá vé giả lập:** Standard 80.000đ, VIP 120.000đ, Couple 110.000đ mỗi ghế (220.000đ mỗi cặp).

### Chức năng

| Nhóm | Chức năng |
|---|---|
| Bản đồ | Pan có giới hạn biên; Pinch-to-Zoom đúng tâm hai ngón, có giới hạn tỷ lệ; lăn chuột/trackpad để zoom trên desktop và web |
| Chọn ghế | Chạm để chọn/bỏ chọn; ghế Couple chọn và bỏ chọn cả cặp; ghế Đã đặt/Bị khóa không chọn được |
| Legend | Bảng chú thích loại ghế (kèm giá) và trạng thái, dùng chính hàm vẽ của Canvas nên luôn giống nhau |
| Tìm kiếm | Theo mã ghế: `A01`, `b5`, `H12` (không phân biệt hoa/thường); chỉ một chữ cái (ví dụ `F`) là cả hàng. Sơ đồ tự trượt tới các ghế tìm thấy và viền vàng quanh ghế khớp |
| Bộ lọc | Theo loại ghế và theo trạng thái. Ghế không khớp bị làm mờ (không bị ẩn) |
| Kết quả lọc | Chip hiển thị từng điều kiện đang áp dụng (có nút xóa), nút "Xóa tất cả", số ghế phù hợp, thông báo rõ khi không có kết quả |
| Reset View | Đưa góc nhìn về mặc định bằng animation; **không** xóa bộ lọc hay ghế đã chọn |
| Bottom Sheet | Thu gọn: số ghế, mã ghế, tổng tiền. Mở rộng: danh sách cuộn được, xóa từng mục, chạm một mục để định vị ghế trên Canvas |
| Đồng bộ | Canvas, bộ lọc và Bottom Sheet cùng đọc một nguồn dữ liệu; thao tác ở bên nào cũng cập nhật bên kia ngay |
| Xoay màn hình | Bố cục dọc và ngang; giữ nguyên ghế đã chọn, bộ lọc, chữ đã gõ, mức zoom tương đối và trạng thái mở của Bottom Sheet |

## 2. Hướng dẫn chạy

Yêu cầu: Flutter SDK (Dart >= 3.4).

```bash
git clone https://github.com/ncnhh/cineseat.git
cd cineseat
flutter pub get
flutter run                 # chọn thiết bị khi được hỏi
flutter run -d chrome       # chạy nhanh trên trình duyệt
```

Nếu thiếu các thư mục nền tảng (`android/`, `ios/`), chạy một lần: `flutter create . --platforms=android,ios` (lệnh này không ghi đè `lib/`, `test/`, `pubspec.yaml`).

Chạy kiểm thử và phân tích mã:

```bash
flutter analyze
flutter test
```

## 3. Kiến trúc mã nguồn

Dữ liệu, trạng thái và lớp vẽ tách riêng. Lớp vẽ **chỉ đọc**, không chứa nghiệp vụ.

```
lib/
├── models/        Dữ liệu thuần: Seat, SeatType, SeatStatus, SeatFilter, SelectionItem
├── data/          Dữ liệu giả lập: sinh 180 ghế, bảng giá, suất chiếu
├── layout/        SeatLayout: hình học (Rect, world coordinates) của toàn phòng chiếu
├── utils/         ViewTransform (screen <-> world), SeatHitTester, ViewFit, định dạng tiền
├── controllers/   SeatingController (dữ liệu ghế + bộ lọc), MapViewController (góc nhìn)
├── painters/      SeatMapPainter, SeatRenderer, SeatShape: vẽ trên Canvas
├── widgets/       InteractiveSeatMap (gesture), SelectionSheet, SeatFilterBar,
│                  ActiveFilterBanner, SeatLegend, ResetViewButton, ...
├── screens/       BookingScreen: ghép các phần, bố cục dọc/ngang
└── theme/         Bảng màu và theme dark cinema
test/              109 test (thuần dữ liệu, controller, painter, widget)
docs/AI_LOG.md     Nhật ký sử dụng AI chi tiết theo từng milestone
```

Luồng dữ liệu: `gesture -> InteractiveSeatMap -> (MapViewController | SeatingController) -> notifyListeners -> SeatMapPainter.repaint -> Canvas`.

## 4. Cách tổ chức dữ liệu

- `Seat` chỉ chứa dữ liệu: `id`, `rowLabel`, `number`, `type`, `status`, `pairId`. Không có tọa độ và không có logic.
- 180 ghế = 180 đối tượng `Seat`, mỗi ghế một ô. Hai ghế của một cặp Couple có cùng `pairId`; chọn một ghế thì chọn cả cặp (atomic).
- `SeatLayout` tính một lần danh sách `Rect` (world coordinates) của từng ghế, nhãn hàng, nhãn khu, lối đi. Hình học này dùng chung cho vẽ và hit-testing.
- Danh sách ghế bất biến: mỗi lần đổi trạng thái tạo danh sách mới, ghế cũ không bị sửa tại chỗ.
- `SelectionItem` là một dòng trong Bottom Sheet (ghế đơn, hoặc cả cặp Couple), nên không bao giờ có mục trùng lặp.
- Dữ liệu cố định, không random, nên test và video lặp lại được.

## 5. Công thức chuyển đổi tọa độ

Toàn bộ phép biến đổi được **tự viết** trong `ViewTransform` (không dùng `InteractiveViewer`, `TransformationController` hay package zoom/pan). Gồm hai số: `scale` và `offset`.

```
screen = world * scale + offset
world  = (screen - offset) / scale
```

**Zoom quanh tâm hai ngón** (giữ nguyên điểm world đang nằm dưới tâm):

```
w       = screenToWorld(focal)
offset' = focal - w * newScale
```

Khi bắt đầu cử chỉ, lưu `ViewTransform` ban đầu và điểm world dưới tiêu điểm. Mỗi lần cập nhật, với `scale` là hệ số tích lũy từ lúc bắt đầu:

```
s       = clamp(startScale * scale, minScale, maxScale)
offset  = focalScreenHienTai - worldFocalBanDau * s
```

Nhờ cùng một công thức nên kéo (pan) và thu phóng (zoom) diễn ra đồng thời, chỉ cần **một** bộ handler `onScaleStart/Update`.

**Giới hạn tỷ lệ:** `minScale` = mức vừa khít toàn sơ đồ; `maxScale` = 4,5 × `minScale`.

**Giới hạn pan:** với mỗi trục, `d = viewport - content` (content = kích thước sơ đồ × scale), `offset` bị kẹp trong `[min(0, d) - slack, max(0, d) + slack]` với `slack = 40`. Sơ đồ lớn hơn khung thì biên chỉ được lấn vào trong tối đa 40px; sơ đồ nhỏ hơn khung thì chỉ được trượt ra ngoài tối đa 40px. Sơ đồ không bao giờ rời hẳn khỏi màn hình.

## 6. Phương pháp hit-testing

Hit-test chạy trên **tọa độ world**, nên luôn đúng sau Pan và Zoom:

1. Đổi điểm chạm sang world: `world = (screen - offset) / scale`.
2. Nếu điểm nằm **trong** `Rect` của một ghế thì chọn ghế đó.
3. Nếu không trúng ghế nào nhưng nằm trong vùng đệm (`slop`) quanh một hay nhiều ghế thì chọn ghế có **tâm gần nhất** (xử lý chạm sát biên hoặc giữa hai ghế).
4. Còn lại (lối đi, khoảng cách giữa các khu, ngoài sơ đồ): không làm gì, không đổi trạng thái.

Vùng đệm là 6px **màn hình**, đổi sang world bằng `6 / scale` (zoom nhỏ thì vùng đệm world lớn hơn, vẫn dễ chạm) và bị chặn trên bởi khoảng cách giữa hai ghế để không chạm nhầm ghế xa. `SeatHitTester` và `ViewTransform` là hàm thuần Dart, không phụ thuộc Widget, nên kiểm thử được bằng unit test.

## 7. Quản lý trạng thái

- `SeatingController` (`ChangeNotifier`): nguồn dữ liệu duy nhất cho Canvas, bộ lọc và Bottom Sheet (ghế, trạng thái chọn, tổng tiền, danh sách mục, bộ lọc).
- `MapViewController` (`ChangeNotifier` + `AnimationController`): góc nhìn (scale, offset), Reset View và các animation định vị. Không biết gì về ghế.
- Không dùng package quản lý trạng thái nào thêm.
- **Giữ trạng thái khi xoay màn hình:** các controller, `TextEditingController` của ô tìm kiếm và cờ mở/đóng Bottom Sheet đều nằm trong `State` của `BookingScreen` (tạo một lần ở `initState`, không tạo trong `build()`). Khi xoay, `MapViewController.updateViewport` giữ điểm đang ở giữa và mức zoom tương đối.
- **Bộ lọc và lựa chọn:** lọc không bao giờ đổi trạng thái chọn. Ghế đang chọn bị mờ vẫn nằm trong Bottom Sheet và vẫn bỏ chọn được; ghế bị mờ không chọn thêm được. Ghế Couple khớp bộ lọc theo cặp.

## 8. Tối ưu hiệu năng

- `Paint`, `Path`, `RRect`, `TextPainter` được tạo **một lần** (khi khởi tạo painter); không tạo mới trong `paint()`.
- Hình học vẽ của từng ghế (`SeatShape`) tính một lần; `SeatRenderer` dùng bảng style dựng sẵn theo (loại ghế, trạng thái).
- **Chỉ vẽ ghế nằm trong vùng nhìn thấy** (culling theo `visibleWorldRect`).
- Painter dùng `repaint: Listenable.merge([...])`: chỉ vẽ lại khi dữ liệu hoặc góc nhìn đổi, không rebuild widget cây.
- Làm mờ ghế bằng tham số độ trong suốt của màu, không dùng `saveLayer`.
- Chọn ghế không làm Canvas đổi kích thước (Bottom Sheet thu gọn có chiều cao cố định, thanh tìm kiếm cao cố định; chip điều kiện đặt chồng lên Canvas).
- Một Canvas duy nhất cho 180 ghế; không có widget riêng cho từng ghế.

## 9. Kiểm thử

`flutter test`: **109 test pass** (kết quả chạy trên máy cá nhân ngày 27/11/2026), gồm:

- Dữ liệu: đúng 180 ghế, id duy nhất, số ghế theo loại, mỗi cặp Couple liền kề.
- Hình học: 180 `Rect` không chồng nhau, thẳng hàng/cột, lối đi rộng hơn khoảng cách thường.
- `ViewTransform`: screen <-> world nghịch đảo của nhau; zoom giữ nguyên điểm dưới tiêu điểm; giới hạn scale và pan.
- Hit-test: cả 180 ghế ở nhiều mức Pan/Zoom, chạm sát biên và khe giữa hai ghế.
- Widget: tap qua cả đường gesture thật (Pan, Pinch hai ngón, lăn chuột), Reset View giữ ghế và bộ lọc, xoay màn hình giữ trạng thái, Bottom Sheet đồng bộ hai chiều, tìm kiếm/lọc/xóa lọc/không có kết quả.

## 10. Nhật ký sử dụng AI Agent

Chi tiết từng milestone (nhiệm vụ giao, phần mã được sinh, lỗi của AI, cách tôi kiểm tra và điều chỉnh) nằm ở [`docs/AI_LOG.md`](docs/AI_LOG.md). Tóm tắt:

| Công cụ | Vai trò |
|---|---|
| Claude (Anthropic) | Viết mã nguồn và test theo từng milestone, giải thích mã, sửa lỗi dựa trên log tôi dán lại |
| GPT (OpenAI) | Đọc đề, so sánh các đề tài, hỗ trợ viết prompt giao việc |

Cách làm việc: tôi giao từng milestone một, tự chạy `flutter analyze`, `flutter test` và chạy thử ứng dụng, rồi dán kết quả (kể cả lỗi) cho AI để sửa. AI không có Flutter SDK trong môi trường của nó nên không tự chạy được mã; mọi kết quả kiểm thử trong tài liệu này là do tôi chạy trên máy của mình.

Một số lỗi của AI được phát hiện qua kiểm thử: file test đầu tiên không biên dịch được (nhầm kiểu `Size` với `Offset`); test hit-test dùng lại tọa độ cũ nên chạm nhầm khi khung Canvas đổi kích thước; Bottom Sheet tràn 2px do viền và chữ bị xuống dòng ở panel ngang. Cả ba đã được sửa và có test bảo vệ.

## 11. Hạn chế đã biết

- Đã chạy thử trên Android emulator (Pixel 10, Android 17, API 37) và build APK debug thành công. Chưa thử Pinch-to-Zoom bằng cảm ứng **thật** trên điện thoại; Pinch được kiểm thử bằng test mô phỏng hai ngón và bằng chuột/trackpad trên Chrome.
- Cảnh báo `deprecated_member_use` của `package:flutter/material.dart` (mức info) do phiên bản Flutter mới, không phải lỗi.
- Dữ liệu ghế là giả lập; chưa có luồng thanh toán hay lưu vé.
