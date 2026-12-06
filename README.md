# Job Finder App – Ứng dụng Hỗ trợ Tuyển dụng & Tìm Việc Làm

Đồ án cuối kỳ môn **Công nghệ Lập trình Đa nền tảng (`12CNPM2`)** — Xây dựng bằng **Flutter** & **SQLite**, tuân thủ cấu trúc thư mục phẳng và quy chuẩn lập trình của dự án mẫu `trek_bikes_app`.

## Thành viên nhóm (4 thành viên)
- `1250080125` – Hoàng Nhật
- `MSSV2` – Thành viên 2
- `MSSV3` – Thành viên 3
- `MSSV4` – Thành viên 4

## Chức năng chính theo vai trò
1. **Khách (Chưa đăng nhập):** Xem danh sách tin tuyển dụng đã duyệt, tìm kiếm theo từ khóa, lọc 2 tầng theo Ngành nghề / Chuyên môn, lọc theo Địa điểm, Hình thức làm việc & Mức lương tối thiểu, sắp xếp theo thời gian/lương/hạn nộp, xem chi tiết tin (kèm thông tin liên hệ HR & sao chép tóm tắt tin) và việc làm liên quan.
2. **Tài khoản, Bảo mật & Thông báo chung:** Đăng ký tài khoản kèm xác nhận mật khẩu, Đăng nhập kèm ghi nhớ email, **Quên mật khẩu với mã OTP 6 số** để đặt lại mật khẩu, xem và cập nhật Hồ sơ cá nhân, **Đổi mật khẩu** ngay trong hồ sơ (BCrypt), và **Trung tâm Thông báo đa vai trò (`NotificationsPage`)** kèm biểu tượng Chuông & badge đếm thông báo chưa đọc trên `HomePage`.
3. **Ứng viên (`candidate`):** Lưu việc làm yêu thích nhanh trên danh sách hoặc trang chi tiết, nộp hồ sơ ứng tuyển (CV tóm tắt + Cover Letter), theo dõi và lọc **7 trạng thái hồ sơ** (`Đã nộp`, `Đang xem xét`, `Mời phỏng vấn`, `Đã xác nhận PV`, `Trúng tuyển`, `Đã nhận việc`, `Từ chối`), chỉnh sửa CV khi còn ở trạng thái `Đã nộp`, **phản hồi 2 chiều lời mời phỏng vấn / trúng tuyển (`Đồng ý tham gia` / `Xác nhận nhận việc`, `Đề xuất đổi lịch`, `Từ chối`)** với tự động chuyển trạng thái, khóa lựa chọn sau khi chốt và gửi thông báo về Nhà tuyển dụng & Quản trị viên, và rút hồ sơ.
4. **Nhà tuyển dụng (`employer`):** Đăng tin tuyển dụng mới (trạng thái `Chờ duyệt` kèm thông báo Admin), chỉnh sửa/đóng/mở lại/xóa tin đã đăng, xem danh sách ứng viên ứng tuyển vào từng tin, **bấm nút nhanh `Mời phỏng vấn`** hoặc cập nhật 7 trạng thái kèm lịch phỏng vấn/ghi chú (gửi thông báo tới Ứng viên) và theo dõi phản hồi trực tiếp từ ứng viên.
5. **Quản trị viên (`admin`):** Bảng điều khiển thống kê tổng hợp (thành viên theo vai trò, tin tuyển dụng theo trạng thái & ngành nghề, hồ sơ ứng tuyển), kiểm duyệt tin (`Duyệt` / `Từ chối` / `Đóng` / `Xóa` kèm thông báo tới Nhà tuyển dụng), thêm/xóa ngành nghề và thêm chuyên môn, tìm kiếm/lọc/phân quyền/xóa thành viên và xem danh sách vai trò.

## Kiến trúc & Bảo mật
- **Cấu trúc `lib/` phẳng (40 file, SQLite schema v3 - 10 bảng):**
  - `main.dart`, `db_helper.dart`, `session_helper.dart`, `helper.dart`
  - **10 Models:** `role.dart`, `member.dart`, `category.dart`, `sub_category.dart`, `job_status.dart`, `job.dart`, `application_status.dart`, `application.dart`, `saved_job.dart`, `notification_item.dart`
  - **10 Repositories (`static Future`):** `*_repository.dart` tương ứng từng bảng (bao gồm `notification_repository.dart`)
  - **16 Pages (`StatefulWidget` + `initState`/`setState` + Named Routes):** `home_page.dart`, `job_detail_page.dart`, `post_job_page.dart`, `login_page.dart`, `register_page.dart`, `forgot_password_page.dart`, `profile_page.dart`, `notifications_page.dart`, `saved_jobs_page.dart`, `my_applications_page.dart`, `employer_jobs_page.dart`, `employer_applications_page.dart`, `admin_dashboard_page.dart`, `admin_jobs_page.dart`, `member_page.dart`, `role_page.dart`
- **Bảo mật:** Mật khẩu người dùng (kể cả dữ liệu seed) được băm bằng **BCrypt** (`bcrypt`); toàn bộ truy vấn SQLite sử dụng tham số hóa `?` (`whereArgs` / `rawQuery`), không nối chuỗi SQL; kiểm tra phân quyền theo vai trò và quyền sở hữu tin tuyển dụng.

## Tài khoản mẫu (Mật khẩu chung: `123456`)
| Vai trò | Email | Mô tả |
|---|---|---|
| Quản trị viên (`admin`) | `admin@jobfinder.vn` | Duyệt tin, xem thống kê, quản lý thành viên |
| Nhà tuyển dụng (`employer`) | `hr@fpt.vn` | FPT Software |
| Nhà tuyển dụng (`employer`) | `talent@vng.vn` | VNG Corporation |
| Ứng viên (`candidate`) | `ungvien@gmail.com` | Nguyễn Minh Anh (Flutter Developer) |
| Ứng viên (`candidate`) | `bao.tran@gmail.com` | Trần Gia Bảo (QA Engineer) |

## Hướng dẫn cài đặt & chạy
```bash
flutter pub get
flutter analyze
flutter test
flutter run -d windows   # hoặc chọn thiết bị Android / Emulator
```
