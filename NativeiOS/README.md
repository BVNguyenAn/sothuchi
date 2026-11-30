# Ứng Dụng Sổ Thu Chi (Native iOS - SwiftUI & SwiftData)

Mã nguồn ứng dụng iOS thuần (Native iOS) sử dụng **SwiftUI** và cơ sở dữ liệu **SwiftData** (Apple Framework mới nhất cho iOS 17+), chuẩn giao diện **Dark Mode Non-AI Design**.

## 📁 Cấu trúc mã nguồn

Thư mục: `NativeiOS/SoThuChi/`

* **[SoThuChiApp.swift](file:///d:/thuchi/NativeiOS/SoThuChi/SoThuChiApp.swift):** Điểm khởi chạy của ứng dụng iOS, cấu hình `ModelContainer` của SwiftData.
* **[Models/Models.swift](file:///d:/thuchi/NativeiOS/SoThuChi/Models/Models.swift):** Định nghĩa cơ sở dữ liệu SwiftData: `TransactionItem` (giao dịch) và `CategoryItem` (danh mục).
* **[Utils/Theme.swift](file:///d:/thuchi/NativeiOS/SoThuChi/Utils/Theme.swift):** Bảng màu Dark Mode chuẩn `#07080C`, tiện ích định dạng tiền tệ `VNĐ`.
* **[ContentView.swift](file:///d:/thuchi/NativeiOS/SoThuChi/ContentView.swift):** Thanh điều hướng Bottom Bar 4 tab & hàm nạp dữ liệu danh mục mặc định.
* **[Views/LedgerView.swift](file:///d:/thuchi/NativeiOS/SoThuChi/Views/LedgerView.swift):** Màn hình Sổ cái kế toán, gom nhóm giao dịch theo ngày, modal chọn tháng/năm.
* **[Views/EntryView.swift](file:///d:/thuchi/NativeiOS/SoThuChi/Views/EntryView.swift):** Màn hình Nhập nhanh với bàn phím số POS tích hợp sẵn (`1-9`, `000`, `⌫`).
* **[Views/AnalyticsView.swift](file:///d:/thuchi/NativeiOS/SoThuChi/Views/AnalyticsView.swift):** Báo cáo phân bổ chi tiêu tỷ lệ %, trung bình/ngày, dự báo cuối tháng.
* **[Views/CategoriesView.swift](file:///d:/thuchi/NativeiOS/SoThuChi/Views/CategoriesView.swift):** Quản lý danh mục thêm, sửa, xóa khoản thu/chi.

## 💻 Cách biên dịch và chạy trên máy Mac / Xcode

1. Tải thư mục `NativeiOS/SoThuChi` sang máy Mac.
2. Mở **Xcode** > Chọn **File** > **New** > **Project** > **iOS App** (Interface: **SwiftUI**, Storage: **SwiftData**), đặt tên là `SoThuChi`.
3. Kéo toàn bộ các file trong thư mục `NativeiOS/SoThuChi` vào project trong Xcode.
4. Chọn thiết bị iPhone (hoặc máy ảo Simulator) và bấm **Run (Cmd + R)** để build và cài vào máy!
