# Malware Classification from Binary Images — Malimg Dataset

## Project Overview

Đây là đồ án Computational Thinking Project với đề tài **"Malware Classification
from Binary Images"**. Project thực hiện phân loại mã độc (malware) thành 25 họ
(family) khác nhau, dựa trên biểu diễn ảnh grayscale của các file thực thi độc
hại — được tạo bằng cách đọc chuỗi byte của file nhị phân và coi mỗi byte là
một pixel (phương pháp của Nataraj et al., 2011).

Project triển khai và so sánh 2 mô hình:

1. **CNN Baseline** — kiến trúc CNN tự thiết kế, huấn luyện từ đầu.
2. **MobileNetV2** — transfer learning từ trọng số pretrained trên ImageNet.

Kiến trúc, pipeline và các quyết định kỹ thuật được thiết kế đầy đủ trong
Technical Design Document (TDD) của dự án trước khi lập trình.

## Dataset

- **Tên:** Malimg Dataset (file gốc: `malimg_paper_dataset_imgs.zip`, ~1.18 GB)
- **Số lượng ảnh:** ~9.339 ảnh
- **Số lớp:** 25 họ malware (malware families)
- **Định dạng:** Ảnh grayscale, kích thước không đồng nhất (được resize khi
  đưa vào model)
- **Đặc điểm:** Dữ liệu mất cân bằng lớp — một số họ có hàng nghìn mẫu, một số
  họ chỉ có vài chục mẫu. Notebook xử lý vấn đề này bằng `class_weight` khi
  huấn luyện.
- **Nguồn:** Đọc trực tiếp từ **Google Drive cá nhân** (không dùng Kaggle
  API) — xem hướng dẫn chi tiết ở mục "Google Drive Setup" bên dưới. Notebook
  tự động kiểm tra và **dừng lại với thông báo lỗi rõ ràng** (`RuntimeError`)
  nếu phát hiện dataset không đủ 25 lớp hoặc ít hơn 9.000 ảnh — tránh dùng
  nhầm một bản dataset rút gọn (subset).

## Requirements

Xem chi tiết trong [`requirements.txt`](./requirements.txt). Thành phần
chính:

- Python ≥ 3.9
- TensorFlow ≥ 2.15
- scikit-learn, pandas, numpy, matplotlib, seaborn
- OpenCV, Pillow

> **Lưu ý:** Nếu chạy trên Google Colab, toàn bộ thư viện trên đã được cài
> sẵn — không cần cài đặt thêm gì.

## Installation

### Chạy trên Google Colab (khuyến nghị)

Không cần cài đặt gì thêm trên máy cá nhân — xem hướng dẫn ở mục
**"Google Colab Setup"** bên dưới.

### Chạy local (tùy chọn)

```bash
python -m venv venv
source venv/bin/activate        # Windows: venv\Scripts\activate
pip install -r requirements.txt
jupyter notebook malware_classification_malimg.ipynb
```

Lưu ý: chạy local cần có GPU và cài đặt CUDA/cuDNN phù hợp với phiên bản
TensorFlow để huấn luyện trong thời gian hợp lý; nếu không có GPU, khuyến nghị
dùng Google Colab.

## Google Drive Setup

Dataset được đọc trực tiếp từ Google Drive cá nhân của bạn, theo cấu trúc:

```
MyDrive/
└── Malware_Project/
     ├── source/
     │    ├── malware_classification_malimg.ipynb
     │    ├── README.md
     │    ├── notebooks.txt
     │    └── requirements.txt
     │
     └── dataset/
          └── malimg_paper_dataset_imgs.zip
```

**Các bước thực hiện:**

1. Tải file dataset gốc `malimg_paper_dataset_imgs.zip` (nếu chưa có).
2. Upload file đó lên Google Drive, đúng đường dẫn:
   `MyDrive/Malware_Project/dataset/malimg_paper_dataset_imgs.zip`
3. Nếu bạn đặt dataset ở vị trí khác trên Drive, chỉ cần sửa **duy nhất một
   biến** `ZIP_PATH` ở ô **CONFIG** trong Section 4 của notebook — không có
   đường dẫn nào khác bị hardcode ở các cell còn lại.

## Google Colab Setup

1. Upload file `malware_classification_malimg.ipynb` lên Google Colab
   (File > Upload notebook), hoặc mở trực tiếp từ link trong `notebooks.txt`.
2. Vào **Runtime > Change runtime type**, chọn **GPU** (T4 là đủ).
3. Chạy lần lượt từng cell từ trên xuống bằng **Runtime > Run all**.
4. Ở **Section 4 (Mount Google Drive)**, notebook sẽ yêu cầu bạn xác nhận
   quyền truy cập Google Drive qua một cửa sổ popup — bấm **Cho phép**.
5. Dataset chỉ được giải nén **một lần** — nếu bạn chạy lại notebook trong
   cùng phiên Colab (chưa Restart runtime), bước giải nén sẽ tự động được bỏ
   qua để tiết kiệm thời gian.

## How to Run

Chạy toàn bộ notebook theo thứ tự **Runtime > Run all**. Notebook được chia
thành 19 section theo đúng TDD:

| # | Section | Nội dung |
|---|---|---|
| 1 | Project Introduction | Giới thiệu bài toán, dataset, mục tiêu |
| 2 | Import Libraries | Cài đặt & import thư viện, cấu hình đường dẫn |
| 3 | Random Seed | Cố định seed để tái lập kết quả |
| 4 | Mount Google Drive & Config | Mount Drive, khai báo `ZIP_PATH` (nơi duy nhất cần sửa nếu đổi vị trí dataset) |
| 5 | Verify Dataset ZIP | Kiểm tra file zip tồn tại trên Drive, dừng sớm với thông báo rõ ràng nếu thiếu |
| 6 | Extract Dataset | Giải nén (chỉ 1 lần), tự động dò tìm cấu trúc thư mục |
| 7 | Dataset Inspection | Validate dữ liệu, thống kê phân phối lớp, xem ảnh mẫu |
| 8 | Train/Val/Test Split | Chia dữ liệu 70/15/15 (stratified) |
| 9 | Data Pipeline | Xây dựng `tf.data` pipeline (2 bộ: grayscale & RGB) |
| 10 | Data Augmentation | Định nghĩa augmentation nhẹ (rotation, zoom) |
| 11 | CNN Baseline | Xây dựng kiến trúc CNN tự thiết kế |
| 12 | Compile | Compile CNN Baseline (optimizer, loss, metrics) |
| 13 | Training | Huấn luyện CNN Baseline (EarlyStopping, ReduceLROnPlateau, ModelCheckpoint) |
| 14 | Evaluation | Đánh giá CNN Baseline (metrics, confusion matrix) |
| 15 | MobileNetV2 | Xây dựng model transfer learning |
| 16 | Transfer Learning | Compile & huấn luyện MobileNetV2 |
| 17 | Evaluation | Đánh giá MobileNetV2 |
| 18 | Model Comparison | So sánh 2 mô hình, vẽ learning curve |
| 19 | Export Results | Đóng gói kết quả, tải về |

**Thời gian chạy ước tính (Colab GPU T4 free tier):**
- Mount Drive + giải nén dataset (~1.18 GB, chỉ tốn thời gian ở lần chạy đầu
  tiên trong phiên, các lần sau tự động bỏ qua): ~5–10 phút
- Validate + chia train/val/test (~9.339 ảnh): ~3–5 phút
- Huấn luyện CNN Baseline (tối đa 20 epoch, có EarlyStopping): ~15–25 phút
- Huấn luyện MobileNetV2 (tối đa 15 epoch, có EarlyStopping): ~15–20 phút

## Output Files

Sau khi chạy xong, notebook sinh ra các file sau (trong thư mục
`/content/outputs/` trên Colab, và được đóng gói vào `results_for_report.zip`):

| File | Mô tả |
|---|---|
| `model_comparison.csv` | Bảng so sánh Accuracy/Precision/Recall/F1 giữa 2 mô hình |
| `baseline_confusion_matrix.png` | Confusion matrix — CNN Baseline |
| `mobilenetv2_confusion_matrix.png` | Confusion matrix — MobileNetV2 |
| `learning_curves.png` | Biểu đồ loss & accuracy theo epoch của cả 2 mô hình |
| `classification_report_baseline.txt` | Precision/Recall/F1 chi tiết từng lớp — CNN Baseline |
| `classification_report_mobilenetv2.txt` | Precision/Recall/F1 chi tiết từng lớp — MobileNetV2 |
| `class_distribution.png` | Biểu đồ phân phối số lượng ảnh theo từng họ malware |
| `results_for_report.zip` | Gói toàn bộ các file trên, tải trực tiếp về máy |

Model đã huấn luyện (định dạng `.keras`) được lưu tại `/content/models/`:
- `baseline_cnn_best.keras`
- `mobilenetv2_best.keras`

## Project Structure

```
source/
│
├── README.md                              # File này
├── notebooks.txt                          # Link Colab public
├── requirements.txt                       # Danh sách thư viện cần cài
├── malware_classification_malimg.ipynb    # Notebook chính (19 section)
│
├── outputs/                                # (sinh ra sau khi chạy notebook)
│   ├── model_comparison.csv
│   ├── baseline_confusion_matrix.png
│   ├── mobilenetv2_confusion_matrix.png
│   ├── learning_curves.png
│   ├── classification_report_baseline.txt
│   ├── classification_report_mobilenetv2.txt
│   └── class_distribution.png
│
└── models/                                 # (sinh ra sau khi chạy notebook)
    ├── baseline_cnn_best.keras
    └── mobilenetv2_best.keras
```

## Ghi chú kỹ thuật

Các quyết định kỹ thuật dưới đây được áp dụng dựa trên review kỹ thuật trước
khi lập trình, nhằm đảm bảo notebook chạy đúng và ổn định trên Google Colab:

- **Xử lý mất cân bằng lớp:** dùng `class_weight` (tính bằng
  `sklearn.utils.class_weight.compute_class_weight`) khi huấn luyện cả 2 mô
  hình, thay vì chỉ đo lường vấn đề ở bước evaluation.
- **Tương thích input cho MobileNetV2:** dùng `color_mode='rgb'` khi đọc ảnh
  gốc grayscale — TensorFlow tự động nhân bản 1 kênh thành 3 kênh, tránh lỗi
  shape mismatch.
- **`tf.data` thay cho `ImageDataGenerator`:** vì `ImageDataGenerator` là API
  cũ đã deprecated trong các phiên bản Keras hiện hành.
- **Định dạng lưu model `.keras`** thay vì `.h5` (định dạng cũ, không còn
  được khuyến nghị).
- **Không dùng Random Flip** trong augmentation, vì ảnh byte mã hóa thứ tự
  byte liền kề theo hàng — lật ảnh có thể phá vỡ pattern cục bộ quan trọng
  hơn là giúp ích cho việc tổng quát hóa.
- **Validate dữ liệu** trước khi chia tập train/val/test, loại bỏ file lỗi
  hoặc không đọc được, tránh crash giữa chừng khi training trên Colab.
- **Đọc dataset từ Google Drive thay vì Kaggle API:** tránh phụ thuộc vào
  tình trạng hoạt động của các mirror công khai trên Kaggle (dự án từng gặp
  lỗi 403 và vô tình dùng nhầm một bản dataset rút gọn chỉ ~935 ảnh khi dùng
  mirror thay thế).
- **Kiểm tra tính đầy đủ của dataset:** notebook tự động dừng lại bằng
  `RuntimeError` nếu phát hiện số lớp khác 25 hoặc tổng số ảnh nhỏ hơn 9.000
  — đảm bảo không lặp lại sự cố dùng nhầm dataset rút gọn.

## 12. Quyết định thiết kế cần lưu ý

- **Ghế Couple chọn theo cặp (chủ ý):** chọn hoặc bỏ chọn một ghế Couple là chọn hoặc bỏ chọn cả cặp, vì hai ghế là một ghế đôi liền nhau. Đây là hành vi thiết kế, không phải ảnh hưởng ngoài ý muốn lên ghế khác.
- **K15 và L15** là ghế Standard đơn nằm ở cuối hai hàng Couple, nên lọc "Standard" sẽ sáng cả hai ghế này.
- **Lọc theo trạng thái "Còn trống" rồi chọn ghế:** ghế vừa chọn không còn "Còn trống" nên bị làm mờ, nhưng vẫn được giữ, vẫn nằm trong Bottom Sheet và vẫn bỏ chọn được.
