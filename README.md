# Job Finder App – Ứng dụng Hỗ trợ Tuyển dụng & Tìm Việc Làm

Đồ án cuối kỳ môn **Công nghệ Lập trình Đa nền tảng (`12CNMP2`)** — Xây dựng bằng **Flutter** & **SQLite**, tuân thủ cấu trúc thư mục phẳng và quy chuẩn lập trình của dự án mẫu `trek_bikes_app`.

## Thành viên nhóm (4 thành viên)
- `1250080125` – Hoàng Nhật
- `MSSV2` – Thành viên 2
- `MSSV3` – Thành viên 3
- `MSSV4` – Thành viên 4

## Chức năng chính theo vai trò
1. **Khách (Chưa đăng nhập):** Xem danh sách tin tuyển dụng đã duyệt, tìm kiếm theo từ khóa, lọc 2 tầng theo Ngành nghề / Chuyên môn, lọc theo Địa điểm & Hình thức làm việc, xem chi tiết tin và việc làm liên quan.
2. **Ứng viên (`candidate`):** Đăng ký/đăng nhập, cập nhật hồ sơ & kỹ năng, lưu việc làm yêu thích, nộp hồ sơ ứng tuyển (CV tóm tắt + Cover Letter), theo dõi trạng thái hồ sơ (`Đã nộp`, `Đang xem xét`, `Mời phỏng vấn`, `Trúng tuyển`, `Từ chối`), xem ghi chú từ nhà tuyển dụng và rút hồ sơ.
3. **Nhà tuyển dụng (`employer`):** Đăng tin tuyển dụng mới (trạng thái `Chờ duyệt`), chỉnh sửa/đóng/mở lại/xóa tin đã đăng, xem danh sách ứng viên ứng tuyển vào từng tin và cập nhật trạng thái kèm lịch phỏng vấn/ghi chú.
4. **Quản trị viên (`admin`):** Bảng điều khiển thống kê tổng hợp (thành viên theo vai trò, tin tuyển dụng theo trạng thái & ngành nghề, hồ sơ ứng tuyển), kiểm duyệt tin (`Duyệt` / `Từ chối` / `Đóng` / `Xóa`), thêm ngành nghề mới, quản lý danh sách thành viên và vai trò.

## Kiến trúc & Bảo mật
- **Cấu trúc `lib/` phẳng (36 file):**
  - `main.dart`, `db_helper.dart`, `session_helper.dart`, `helper.dart`
  - **9 Models:** `role.dart`, `member.dart`, `category.dart`, `sub_category.dart`, `job_status.dart`, `job.dart`, `application_status.dart`, `application.dart`, `saved_job.dart`
  - **9 Repositories (`static Future`):** `*_repository.dart` tương ứng từng bảng
  - **14 Pages (`StatefulWidget` + `initState`/`setState` + Named Routes):** `home_page.dart`, `job_detail_page.dart`, `post_job_page.dart`, `login_page.dart`, `register_page.dart`, `profile_page.dart`, `saved_jobs_page.dart`, `my_applications_page.dart`, `employer_jobs_page.dart`, `employer_applications_page.dart`, `admin_dashboard_page.dart`, `admin_jobs_page.dart`, `member_page.dart`, `role_page.dart`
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
