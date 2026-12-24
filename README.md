# Ứng dụng Lịch Âm Việt Nam v2 (Flutter)

## Tính năng chính
- **2 chế độ giao diện:** Dark Glassmorphism (nền đêm sao/cực quang/ảnh cá nhân) & Light Mode tối giản.
- **Đổi hình nền:** Nhấn icon bức ảnh trên thanh tiêu đề để chọn ảnh nền có sẵn hoặc chọn ảnh bất kỳ từ thư viện máy.
- **Lịch Âm chuẩn Hồ Ngọc Đức (GMT+7):** Hiển thị Can Chi, ngày Mùng 1/Rằm, tháng nhuận, viền vàng ngày đặc biệt và lịch trình sự kiện theo ngày.
- **5 Tab đầy đủ chức năng:** `Lịch`, `Công việc` (To-do list), `Thống kê` (đếm ngược Tết & ngày lễ), `Thông báo` (Local Notification nhắc sự kiện & Mùng 1/Rằm), `Cá nhân`.
- **3 loại Widget màn hình chính Android:** Nhỏ (2x2), Vừa (4x2), Lớn (4x3) — có thể cài trực tiếp trong tab `Cá nhân`.

## Cách build file APK bằng GitHub Actions
1. Tạo repo GitHub mới và đẩy toàn bộ nội dung bên trong thư mục `lich_am/` lên nhánh `main` (bao gồm cả `.github/` và `android_overlay/`).
2. Vào tab **Actions** trên GitHub, đợi khoảng 3–5 phút.
3. Tải artifact **`lich-am-apk`** (`app-release.apk`) về điện thoại Android và cài đặt.
