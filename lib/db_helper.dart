import 'package:bcrypt/bcrypt.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DbHelper {
  DbHelper._init();
  static DbHelper instance = DbHelper._init();
  Database? _database;
  String? _customPath;

  Future<void> setDatabasePathForTest(String path) async {
    await closeForTest();
    _customPath = path;
  }

  Future<void> closeForTest() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }

  Future<void> _createDb(Database db) async {
    await db.execute("""
      CREATE TABLE role(
        id INTEGER NOT NULL PRIMARY KEY,
        name TEXT NOT NULL UNIQUE
      )
    """);
    await db.execute("""
      INSERT INTO role(id, name) VALUES
      (1, 'candidate'), (2, 'employer'), (3, 'admin');
    """);

    await db.execute("""
      CREATE TABLE member(
        id TEXT NOT NULL PRIMARY KEY,
        roleId INTEGER NOT NULL REFERENCES role(id),
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        givenName TEXT NOT NULL,
        surname TEXT NOT NULL,
        phone TEXT,
        companyName TEXT,
        headline TEXT,
        skills TEXT,
        bio TEXT,
        createdAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    """);

    await db.execute("""
      CREATE TABLE category(
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        icon TEXT NOT NULL
      )
    """);

    await db.execute("""
      CREATE TABLE subCategory(
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        categoryId INTEGER NOT NULL REFERENCES category(id) ON DELETE CASCADE,
        name TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        imageUrl TEXT NOT NULL
      )
    """);

    await db.execute("""
      CREATE TABLE jobStatus(
        id INTEGER NOT NULL PRIMARY KEY,
        name TEXT NOT NULL
      )
    """);
    await db.execute("""
      INSERT INTO jobStatus(id, name) VALUES
      (0, 'Rejected'), (1, 'Pending'), (2, 'Approved'), (3, 'Closed');
    """);

    await db.execute("""
      CREATE TABLE job(
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        subCategoryId INTEGER NOT NULL REFERENCES subCategory(id),
        employerId TEXT NOT NULL REFERENCES member(id) ON DELETE CASCADE,
        statusId INTEGER NOT NULL REFERENCES jobStatus(id),
        title TEXT NOT NULL,
        companyName TEXT NOT NULL,
        imageUrl TEXT NOT NULL,
        location TEXT NOT NULL,
        jobType TEXT NOT NULL,
        salaryMin REAL NOT NULL,
        salaryMax REAL NOT NULL,
        experience TEXT,
        level TEXT,
        description TEXT NOT NULL,
        requirements TEXT NOT NULL,
        benefits TEXT,
        deadline TEXT NOT NULL,
        createdAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    """);

    await db.execute("""
      CREATE TABLE applicationStatus(
        id INTEGER NOT NULL PRIMARY KEY,
        name TEXT NOT NULL
      )
    """);
    await db.execute("""
      INSERT INTO applicationStatus(id, name) VALUES
      (1, 'Submitted'), (2, 'Reviewing'), (3, 'Interview'), (4, 'Accepted'), (5, 'Rejected'),
      (6, 'InterviewConfirmed'), (7, 'OfferAccepted');
    """);

    await db.execute("""
      CREATE TABLE application(
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        jobId INTEGER NOT NULL REFERENCES job(id) ON DELETE CASCADE,
        candidateId TEXT NOT NULL REFERENCES member(id) ON DELETE CASCADE,
        statusId INTEGER NOT NULL REFERENCES applicationStatus(id),
        cvSummary TEXT NOT NULL,
        coverLetter TEXT,
        employerNote TEXT,
        candidateResponse TEXT,
        appliedAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        UNIQUE(jobId, candidateId)
      )
    """);

    await db.execute("""
      CREATE TABLE savedJob(
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        memberId TEXT NOT NULL REFERENCES member(id) ON DELETE CASCADE,
        jobId INTEGER NOT NULL REFERENCES job(id) ON DELETE CASCADE,
        createdAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        UNIQUE(memberId, jobId)
      )
    """);

    await db.execute("""
      CREATE TABLE appNotification(
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        recipientId TEXT NOT NULL REFERENCES member(id) ON DELETE CASCADE,
        title TEXT NOT NULL,
        message TEXT NOT NULL,
        type TEXT NOT NULL,
        relatedJobId INTEGER REFERENCES job(id) ON DELETE SET NULL,
        relatedApplicationId INTEGER REFERENCES application(id) ON DELETE SET NULL,
        targetRoute TEXT,
        isRead INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    """);

    await _seedData(db);
  }

  Future<void> _seedData(Database db) async {
    // Seed thành viên với mật khẩu được hash bằng BCrypt
    final String adminPass = BCrypt.hashpw('123456', BCrypt.gensalt());
    final String emp1Pass = BCrypt.hashpw('123456', BCrypt.gensalt());
    final String emp2Pass = BCrypt.hashpw('123456', BCrypt.gensalt());
    final String cand1Pass = BCrypt.hashpw('123456', BCrypt.gensalt());
    final String cand2Pass = BCrypt.hashpw('123456', BCrypt.gensalt());

    final List<Map<String, Object?>> seedMembers = [
      {
        'id': 'admin_001',
        'roleId': 3,
        'email': 'admin@jobfinder.vn',
        'password': adminPass,
        'givenName': 'Quản trị',
        'surname': 'Hệ thống',
        'phone': '0901000001',
        'companyName': 'JobFinder VN',
        'headline': 'Quản trị viên nền tảng',
        'skills': 'Quản trị hệ thống, Kiểm duyệt tin',
        'bio': 'Tài khoản quản trị kiểm duyệt tin tuyển dụng và thống kê.',
      },
      {
        'id': 'emp_fpt_01',
        'roleId': 2,
        'email': 'hr@fpt.vn',
        'password': emp1Pass,
        'givenName': 'Minh Thư',
        'surname': 'Lê',
        'phone': '0902000002',
        'companyName': 'FPT Software',
        'headline': 'Talent Acquisition Lead',
        'skills': 'IT Recruitment, Employer Branding',
        'bio': 'Doanh nghiệp công nghệ và xuất khẩu phần mềm hàng đầu Việt Nam.',
      },
      {
        'id': 'emp_vng_02',
        'roleId': 2,
        'email': 'talent@vng.vn',
        'password': emp2Pass,
        'givenName': 'Quốc Huy',
        'surname': 'Phạm',
        'phone': '0903000003',
        'companyName': 'VNG Corporation',
        'headline': 'Senior Tech Recruiter',
        'skills': 'Tech Hiring, Talent Sourcing',
        'bio': 'Tập đoàn công nghệ kiến tạo hệ sinh thái số hàng đầu.',
      },
      {
        'id': 'cand_001',
        'roleId': 1,
        'email': 'ungvien@gmail.com',
        'password': cand1Pass,
        'givenName': 'Minh Anh',
        'surname': 'Nguyễn',
        'phone': '0904000004',
        'companyName': null,
        'headline': 'Flutter & Mobile Developer',
        'skills': 'Flutter, Dart, SQLite, REST API, Git',
        'bio': '1.5 năm kinh nghiệm phát triển ứng dụng di động đa nền tảng.',
      },
      {
        'id': 'cand_002',
        'roleId': 1,
        'email': 'bao.tran@gmail.com',
        'password': cand2Pass,
        'givenName': 'Gia Bảo',
        'surname': 'Trần',
        'phone': '0905000005',
        'companyName': null,
        'headline': 'QA Engineer / Tester',
        'skills': 'Manual Testing, Postman, SQL, Flutter Test',
        'bio': 'Có kinh nghiệm kiểm thử chức năng và hiệu năng ứng dụng.',
      },
    ];
    for (final m in seedMembers) {
      await db.insert('member', m);
    }

    // Seed ngành nghề
    final List<Map<String, Object?>> seedCategories = [
      {
        'id': 1,
        'name': 'CNTT & Phần mềm',
        'title': 'Công nghệ thông tin & Phát triển phần mềm',
        'description': 'Việc làm lập trình viên Mobile, Web, AI/Data và Kiểm thử.',
        'icon': 'it.png',
      },
      {
        'id': 2,
        'name': 'Thiết kế & Sáng tạo',
        'title': 'Thiết kế sản phẩm & Đồ họa số',
        'description': 'UI/UX Designer, Product Designer, Graphic Designer.',
        'icon': 'design.png',
      },
      {
        'id': 3,
        'name': 'Kinh doanh & Marketing',
        'title': 'Tiếp thị số & Phát triển kinh doanh',
        'description': 'Digital Marketing, Content, Sales B2B và Chăm sóc khách hàng.',
        'icon': 'marketing.png',
      },
      {
        'id': 4,
        'name': 'Tài chính & Kế toán',
        'title': 'Tài chính doanh nghiệp & Kế toán',
        'description': 'Kế toán tổng hợp, Kiểm toán và Phân tích tài chính.',
        'icon': 'finance.png',
      },
      {
        'id': 5,
        'name': 'Nhân sự & Vận hành',
        'title': 'Tuyển dụng & Quản trị vận hành',
        'description': 'Chuyên viên tuyển dụng (TA), C&B và Vận hành văn phòng.',
        'icon': 'hr.png',
      },
    ];
    for (final c in seedCategories) {
      await db.insert('category', c);
    }

    // Seed chuyên môn con
    final List<Map<String, Object?>> seedSubCategories = [
      {
        'id': 1,
        'categoryId': 1,
        'name': 'Mobile / Flutter',
        'title': 'Lập trình di động iOS, Android, Flutter',
        'description': 'Phát triển ứng dụng di động đa nền tảng hiệu năng cao.',
        'imageUrl': 'mobile.png',
      },
      {
        'id': 2,
        'categoryId': 1,
        'name': 'Web Fullstack',
        'title': 'Phát triển Web Frontend & Backend',
        'description': 'Xây dựng hệ thống web hiện đại, API và cơ sở dữ liệu.',
        'imageUrl': 'web.png',
      },
      {
        'id': 3,
        'categoryId': 1,
        'name': 'Data & AI',
        'title': 'Khoa học dữ liệu & Trí tuệ nhân tạo',
        'description': 'Phân tích dữ liệu lớn, Machine Learning và AI Engineering.',
        'imageUrl': 'data_ai.png',
      },
      {
        'id': 4,
        'categoryId': 1,
        'name': 'QA / Tester',
        'title': 'Đảm bảo chất lượng phần mềm',
        'description': 'Kiểm thử thủ công và tự động cho Web, Mobile.',
        'imageUrl': 'qa.png',
      },
      {
        'id': 5,
        'categoryId': 2,
        'name': 'UI/UX Design',
        'title': 'Thiết kế giao diện & Trải nghiệm người dùng',
        'description': 'Nghiên cứu người dùng, wireframe và thiết kế Figma.',
        'imageUrl': 'ui_ux.png',
      },
      {
        'id': 6,
        'categoryId': 2,
        'name': 'Graphic Design',
        'title': 'Thiết kế đồ họa & Thương hiệu',
        'description': 'Thiết kế ấn phẩm truyền thông, nhận diện thương hiệu.',
        'imageUrl': 'graphic.png',
      },
      {
        'id': 7,
        'categoryId': 3,
        'name': 'Digital Marketing',
        'title': 'Marketing đa kênh & Tăng trưởng',
        'description': 'SEO, Performance Ads, Social Media và Content.',
        'imageUrl': 'digital_mkt.png',
      },
      {
        'id': 8,
        'categoryId': 3,
        'name': 'Sales / B2B',
        'title': 'Kinh doanh & Tư vấn giải pháp',
        'description': 'Phát triển khách hàng doanh nghiệp và quản lý đối tác.',
        'imageUrl': 'sales.png',
      },
      {
        'id': 9,
        'categoryId': 4,
        'name': 'Kế toán tổng hợp',
        'title': 'Kế toán thuế & Báo cáo tài chính',
        'description': 'Hạch toán sổ sách, kê khai thuế và lập báo cáo.',
        'imageUrl': 'accounting.png',
      },
      {
        'id': 10,
        'categoryId': 4,
        'name': 'Phân tích tài chính',
        'title': 'Phân tích đầu tư & Ngân sách',
        'description': 'Dự báo dòng tiền, kiểm soát chi phí và lập kế hoạch.',
        'imageUrl': 'fin_analysis.png',
      },
      {
        'id': 11,
        'categoryId': 5,
        'name': 'Tuyển dụng (TA)',
        'title': 'Thu hút nhân tài & Phỏng vấn',
        'description': 'Tìm kiếm ứng viên, phỏng vấn và phát triển thương hiệu tuyển dụng.',
        'imageUrl': 'talent_acq.png',
      },
      {
        'id': 12,
        'categoryId': 5,
        'name': 'Vận hành / Admin',
        'title': 'Hành chính & Quản trị vận hành',
        'description': 'Điều phối quy trình nội bộ và hỗ trợ nhân sự.',
        'imageUrl': 'operations.png',
      },
    ];
    for (final sc in seedSubCategories) {
      await db.insert('subCategory', sc);
    }

    // Seed tin tuyển dụng (Approved = 2, Pending = 1, Closed = 3)
    final List<Map<String, Object?>> seedJobs = [
      {
        'id': 1,
        'subCategoryId': 1,
        'employerId': 'emp_fpt_01',
        'statusId': 2,
        'title': 'Lập trình viên Flutter (Middle/Senior)',
        'companyName': 'FPT Software',
        'imageUrl': 'fpt.png',
        'location': 'TP. Hồ Chí Minh',
        'jobType': 'Full-time',
        'salaryMin': 22.0,
        'salaryMax': 35.0,
        'experience': '2-4 năm',
        'level': 'Middle',
        'description':
            'Tham gia phát triển ứng dụng ngân hàng số và thương mại điện tử trên nền tảng Flutter cho khách hàng Nhật Bản và Châu Âu.',
        'requirements':
            '- Thành thạo Dart, Flutter, state management (Bloc/Provider).\n- Có kinh nghiệm làm việc với RESTful API, SQLite.\n- Đọc hiểu tài liệu tiếng Anh tốt.',
        'benefits':
            '- Lương tháng 13, thưởng dự án.\n- Bảo hiểm sức khỏe FPT Care.\n- Hỗ trợ ăn trưa và gửi xe.',
        'deadline': '2026-12-30',
      },
      {
        'id': 2,
        'subCategoryId': 1,
        'employerId': 'emp_vng_02',
        'statusId': 2,
        'title': 'Thực tập sinh Mobile Flutter',
        'companyName': 'VNG Corporation',
        'imageUrl': 'vng.png',
        'location': 'TP. Hồ Chí Minh',
        'jobType': 'Internship',
        'salaryMin': 6.0,
        'salaryMax': 9.0,
        'experience': 'Không yêu cầu',
        'level': 'Intern',
        'description':
            'Thực tập trực tiếp trong team sản phẩm ZaloPay, được mentor 1-1 bởi các kỹ sư Senior.',
        'requirements':
            '- Sinh viên năm 3, năm 4 ngành CNTT.\n- Nắm vững OOP, Flutter cơ bản hoặc Android/iOS.\n- Có sản phẩm cá nhân trên GitHub là điểm cộng.',
        'benefits':
            '- Trợ cấp thực tập hàng tháng.\n- Cơ hội trở thành nhân viên chính thức sau 3 tháng.',
        'deadline': '2026-12-25',
      },
      {
        'id': 3,
        'subCategoryId': 2,
        'employerId': 'emp_vng_02',
        'statusId': 2,
        'title': 'Backend Engineer (Node.js / Go)',
        'companyName': 'VNG Corporation',
        'imageUrl': 'vng.png',
        'location': 'Hà Nội',
        'jobType': 'Full-time',
        'salaryMin': 25.0,
        'salaryMax': 42.0,
        'experience': '2+ năm',
        'level': 'Middle',
        'description':
            'Thiết kế và tối ưu hệ thống microservices chịu tải cao phục vụ hàng triệu người dùng.',
        'requirements':
            '- Kinh nghiệm vững với Node.js hoặc Golang.\n- Thành thạo SQL, Redis, Kafka, Docker.\n- Tư duy tối ưu hiệu năng và bảo mật.',
        'benefits':
            '- Gói thu nhập cạnh tranh 14 tháng lương.\n- Khám sức khỏe định kỳ và team building.',
        'deadline': '2026-12-28',
      },
      {
        'id': 4,
        'subCategoryId': 3,
        'employerId': 'emp_fpt_01',
        'statusId': 2,
        'title': 'AI / Machine Learning Engineer',
        'companyName': 'FPT Software',
        'imageUrl': 'fpt.png',
        'location': 'Đà Nẵng',
        'jobType': 'Remote',
        'salaryMin': 28.0,
        'salaryMax': 50.0,
        'experience': '2-5 năm',
        'level': 'Senior',
        'description':
            'Nghiên cứu và triển khai các mô hình LLM, Computer Vision vào hệ thống tự động hóa doanh nghiệp.',
        'requirements':
            '- Thành thạo Python, PyTorch/TensorFlow.\n- Có kinh nghiệm fine-tune mô hình ngôn ngữ hoặc xử lý ảnh.\n- Biết Docker, FastAPI.',
        'benefits':
            '- Làm việc linh hoạt Remote/Hybrid.\n- Tài trợ chi phí thi chứng chỉ AWS/GCP.',
        'deadline': '2026-12-31',
      },
      {
        'id': 5,
        'subCategoryId': 4,
        'employerId': 'emp_fpt_01',
        'statusId': 2,
        'title': 'QA Automation Engineer',
        'companyName': 'KMS Technology',
        'imageUrl': 'kms.png',
        'location': 'TP. Hồ Chí Minh',
        'jobType': 'Full-time',
        'salaryMin': 16.0,
        'salaryMax': 26.0,
        'experience': '1-3 năm',
        'level': 'Junior',
        'description':
            'Viết kịch bản kiểm thử tự động cho ứng dụng web và mobile, phối hợp chặt chẽ với team Dev trong quy trình Agile.',
        'requirements':
            '- Nắm chắc quy trình kiểm thử phần mềm.\n- Biết Selenium, Appium hoặc Playwright.\n- Sử dụng thành thạo Postman, SQL.',
        'benefits':
            '- 15 ngày phép/năm.\n- Môi trường làm việc quốc tế, cấp MacBook.',
        'deadline': '2026-12-27',
      },
      {
        'id': 6,
        'subCategoryId': 5,
        'employerId': 'emp_vng_02',
        'statusId': 2,
        'title': 'UI/UX Product Designer',
        'companyName': 'MoMo (M_Service)',
        'imageUrl': 'momo.png',
        'location': 'TP. Hồ Chí Minh',
        'jobType': 'Full-time',
        'salaryMin': 18.0,
        'salaryMax': 30.0,
        'experience': '1-3 năm',
        'level': 'Middle',
        'description':
            'Thiết kế trải nghiệm người dùng cho các mini-app tài chính và dịch vụ thanh toán trên siêu ứng dụng.',
        'requirements':
            '- Thành thạo Figma, Design System.\n- Có portfolio dự án Mobile App thực tế.\n- Hiểu về UX research và usability testing.',
        'benefits':
            '- Thưởng hiệu suất 2 lần/năm.\n- Không gian làm việc sáng tạo.',
        'deadline': '2026-12-26',
      },
      {
        'id': 7,
        'subCategoryId': 6,
        'employerId': 'emp_vng_02',
        'statusId': 2,
        'title': 'Senior Graphic Designer',
        'companyName': 'Tiki Corporation',
        'imageUrl': 'tiki.png',
        'location': 'TP. Hồ Chí Minh',
        'jobType': 'Full-time',
        'salaryMin': 15.0,
        'salaryMax': 22.0,
        'experience': '2 năm',
        'level': 'Middle',
        'description':
            'Phụ trách thiết kế key visual cho các chiến dịch Mega Sale và bộ nhận diện truyền thông nội bộ.',
        'requirements':
            '- Thành thạo Photoshop, Illustrator, After Effects cơ bản.\n- Tư duy thẩm mỹ hiện đại, bắt trend nhanh.',
        'benefits':
            '- Voucher mua sắm hàng tháng.\n- Du lịch công ty hằng năm.',
        'deadline': '2026-12-24',
      },
      {
        'id': 8,
        'subCategoryId': 7,
        'employerId': 'emp_fpt_01',
        'statusId': 2,
        'title': 'Chuyên viên Digital Marketing',
        'companyName': 'Shopee Vietnam',
        'imageUrl': 'shopee.png',
        'location': 'Hà Nội',
        'jobType': 'Full-time',
        'salaryMin': 14.0,
        'salaryMax': 22.0,
        'experience': '1-2 năm',
        'level': 'Junior',
        'description':
            'Lập kế hoạch và tối ưu hóa các chiến dịch quảng cáo Google Ads, Facebook Ads, TikTok Ads nhằm tăng trưởng người dùng.',
        'requirements':
            '- Kinh nghiệm chạy chiến dịch Performance Marketing.\n- Biết phân tích số liệu qua Google Analytics.\n- Kỹ năng viết content thu hút.',
        'benefits':
            '- Thưởng KPI hấp dẫn.\n- Bảo hiểm đầy đủ theo luật lao động.',
        'deadline': '2026-12-29',
      },
      {
        'id': 9,
        'subCategoryId': 9,
        'employerId': 'emp_fpt_01',
        'statusId': 2,
        'title': 'Kế toán tổng hợp',
        'companyName': 'Viettel Group',
        'imageUrl': 'viettel.png',
        'location': 'Hà Nội',
        'jobType': 'Full-time',
        'salaryMin': 15.0,
        'salaryMax': 23.0,
        'experience': '2+ năm',
        'level': 'Middle',
        'description':
            'Thực hiện kiểm tra chứng từ, lập báo cáo tài chính định kỳ và phối hợp kiểm toán nội bộ.',
        'requirements':
            '- Tốt nghiệp chuyên ngành Kế toán / Kiểm toán.\n- Thành thạo phần mềm MISA, Excel nâng cao.\n- Cẩn thận, trung thực.',
        'benefits':
            '- Phụ cấp ăn trưa, điện thoại.\n- Chế độ đãi ngộ ổn định lâu dài.',
        'deadline': '2026-12-30',
      },
      {
        'id': 10,
        'subCategoryId': 11,
        'employerId': 'emp_vng_02',
        'statusId': 2,
        'title': 'Chuyên viên Tuyển dụng IT (IT Recruiter)',
        'companyName': 'VNG Corporation',
        'imageUrl': 'vng.png',
        'location': 'TP. Hồ Chí Minh',
        'jobType': 'Full-time',
        'salaryMin': 14.0,
        'salaryMax': 20.0,
        'experience': '1 năm',
        'level': 'Junior',
        'description':
            'Tìm kiếm, sàng lọc CV và điều phối lịch phỏng vấn các vị trí kỹ sư phần mềm, dữ liệu.',
        'requirements':
            '- Có kinh nghiệm tuyển dụng khối công nghệ là lợi thế.\n- Kỹ năng giao tiếp và đàm phán tốt.',
        'benefits':
            '- Thưởng theo mỗi vị trí tuyển thành công.\n- Môi trường trẻ trung, năng động.',
        'deadline': '2026-12-28',
      },
      // 3 tin đang chờ Admin duyệt (statusId = 1)
      {
        'id': 11,
        'subCategoryId': 2,
        'employerId': 'emp_fpt_01',
        'statusId': 1,
        'title': 'Frontend ReactJS / NextJS Developer',
        'companyName': 'FPT Software',
        'imageUrl': 'fpt.png',
        'location': 'Đà Nẵng',
        'jobType': 'Full-time',
        'salaryMin': 18.0,
        'salaryMax': 28.0,
        'experience': '1-3 năm',
        'level': 'Junior',
        'description':
            'Xây dựng giao diện dashboard quản trị doanh nghiệp bằng ReactJS, TypeScript và TailwindCSS.',
        'requirements':
            '- Thành thạo ReactJS, TypeScript.\n- Hiểu biết về tối ưu hiệu năng trình duyệt.',
        'benefits': '- Lương tháng 13, hỗ trợ chuyển chỗ ở.',
        'deadline': '2026-12-31',
      },
      {
        'id': 12,
        'subCategoryId': 8,
        'employerId': 'emp_vng_02',
        'statusId': 1,
        'title': 'Account Executive (Giải pháp Cloud B2B)',
        'companyName': 'VNG Corporation',
        'imageUrl': 'vng.png',
        'location': 'Hà Nội',
        'jobType': 'Full-time',
        'salaryMin': 16.0,
        'salaryMax': 35.0,
        'experience': '2 năm',
        'level': 'Middle',
        'description':
            'Tư vấn giải pháp hạ tầng đám mây cho khách hàng doanh nghiệp vừa và lớn.',
        'requirements':
            '- Kỹ năng trình bày và thuyết phục khách hàng B2B.\n- Có kiến thức cơ bản về dịch vụ công nghệ.',
        'benefits': '- Hoa hồng doanh số không giới hạn.',
        'deadline': '2026-12-29',
      },
      {
        'id': 13,
        'subCategoryId': 12,
        'employerId': 'emp_fpt_01',
        'statusId': 1,
        'title': 'Trợ lý Vận hành Dự án (PMO)',
        'companyName': 'FPT Software',
        'imageUrl': 'fpt.png',
        'location': 'TP. Hồ Chí Minh',
        'jobType': 'Part-time',
        'salaryMin': 8.0,
        'salaryMax': 12.0,
        'experience': 'Dưới 1 năm',
        'level': 'Junior',
        'description':
            'Theo dõi tiến độ sprint, tổng hợp báo cáo tuần và hỗ trợ điều phối tài nguyên dự án.',
        'requirements':
            '- Thành thạo Excel, Jira, giao tiếp tiếng Anh tốt.',
        'benefits': '- Thời gian làm việc linh hoạt.',
        'deadline': '2026-12-22',
      },
      // 1 tin đã đóng (statusId = 3)
      {
        'id': 14,
        'subCategoryId': 10,
        'employerId': 'emp_vng_02',
        'statusId': 3,
        'title': 'Chuyên viên Phân tích Tài chính (FP&A)',
        'companyName': 'VNG Corporation',
        'imageUrl': 'vng.png',
        'location': 'TP. Hồ Chí Minh',
        'jobType': 'Full-time',
        'salaryMin': 20.0,
        'salaryMax': 32.0,
        'experience': '3 năm',
        'level': 'Senior',
        'description':
            'Xây dựng mô hình tài chính, phân tích hiệu quả kinh doanh theo từng đơn vị sản phẩm.',
        'requirements':
            '- Kinh nghiệm phân tích tài chính doanh nghiệp.\n- Thành thạo SQL, PowerBI là lợi thế.',
        'benefits': '- Thưởng cuối năm theo kết quả kinh doanh.',
        'deadline': '2026-11-30',
      },
    ];
    for (final j in seedJobs) {
      await db.insert('job', j);
    }

    // Seed hồ sơ ứng tuyển mẫu
    final List<Map<String, Object?>> seedApps = [
      {
        'id': 1,
        'jobId': 1,
        'candidateId': 'cand_001',
        'statusId': 3, // Interview
        'cvSummary':
            '1.5 năm kinh nghiệm Flutter & Dart, đã phát hành 2 app thương mại trên Play Store, thành thạo SQLite và REST API.',
        'coverLetter':
            'Tôi rất ấn tượng với các dự án mobile tại FPT Software và mong muốn đóng góp kỹ năng Flutter của mình.',
        'employerNote': 'Mời phỏng vấn kỹ thuật lúc 14:00 thứ Sáu qua Google Meet.',
      },
      {
        'id': 2,
        'jobId': 6,
        'candidateId': 'cand_001',
        'statusId': 1, // Submitted
        'cvSummary':
            'Có kiến thức thiết kế UI/UX trên Figma kết hợp kinh nghiệm code Flutter.',
        'coverLetter': 'Mong muốn ứng tuyển để phát triển sản phẩm hướng người dùng.',
        'employerNote': null,
      },
      {
        'id': 3,
        'jobId': 5,
        'candidateId': 'cand_002',
        'statusId': 2, // Reviewing
        'cvSummary':
            '2 năm kinh nghiệm kiểm thử phần mềm Manual & API (Postman, SQL), biết viết test script tự động.',
        'coverLetter': 'Sẵn sàng tham gia đội ngũ QA tại KMS Technology.',
        'employerNote': 'HR đang xem xét hồ sơ chuyên môn.',
      },
      {
        'id': 4,
        'jobId': 2,
        'candidateId': 'cand_002',
        'statusId': 4, // Accepted
        'cvSummary':
            'Đã hoàn thành đồ án Flutter SQLite và có kỹ năng viết unit/widget test tốt.',
        'coverLetter': 'Rất mong có cơ hội thực tập tại VNG.',
        'employerNote': 'Chúc mừng bạn đã trúng tuyển kỳ thực tập!',
      },
    ];
    for (final a in seedApps) {
      await db.insert('application', a);
    }

    // Seed việc đã lưu
    await db.insert('savedJob', {'id': 1, 'memberId': 'cand_001', 'jobId': 2});
    await db.insert('savedJob', {'id': 2, 'memberId': 'cand_001', 'jobId': 3});

    // Seed thông báo mẫu cho Ứng viên và Nhà tuyển dụng
    await db.insert('appNotification', {
      'recipientId': 'cand_001',
      'title': 'Lời mời phỏng vấn mới',
      'message':
          'FPT Software mời bạn phỏng vấn vị trí "Lập trình viên Flutter (Middle/Senior)": Mời phỏng vấn kỹ thuật lúc 14:00 thứ Sáu qua Google Meet.',
      'type': 'interview',
      'relatedJobId': 1,
      'relatedApplicationId': 1,
      'targetRoute': '/my_applications',
      'isRead': 0,
    });
    await db.insert('appNotification', {
      'recipientId': 'emp_fpt_01',
      'title': 'Hồ sơ ứng tuyển đang chờ xử lý',
      'message':
          'Ứng viên Nguyễn Minh Anh đã gửi hồ sơ ứng tuyển vị trí "Lập trình viên Flutter (Middle/Senior)".',
      'type': 'application',
      'relatedJobId': 1,
      'relatedApplicationId': 1,
      'targetRoute': '/employer_applications',
      'isRead': 0,
    });
  }

  Future<Database> _initDb() async {
    final String dbPath = _customPath ?? join(await getDatabasesPath(), 'jobFinder.db');
    return await openDatabase(
      dbPath,
      version: 3,
      onConfigure: (Database db) async {
        await db.execute('PRAGMA foreign_keys = ON;');
      },
      onCreate: (Database db, int version) => _createDb(db),
      onUpgrade: (Database db, int oldVersion, int newVersion) async {
        if (oldVersion < 2) {
          final cols = await db.rawQuery('PRAGMA table_info(application)');
          final hasCol =
              cols.any((c) => c['name'] == 'candidateResponse');
          if (!hasCol) {
            await db.execute(
              'ALTER TABLE application ADD COLUMN candidateResponse TEXT;',
            );
          }
        }
        if (oldVersion < 3) {
          await db.execute("""
            INSERT OR IGNORE INTO applicationStatus(id, name) VALUES
            (6, 'InterviewConfirmed'), (7, 'OfferAccepted');
          """);
          await db.execute("""
            CREATE TABLE IF NOT EXISTS appNotification(
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              recipientId TEXT NOT NULL REFERENCES member(id) ON DELETE CASCADE,
              title TEXT NOT NULL,
              message TEXT NOT NULL,
              type TEXT NOT NULL,
              relatedJobId INTEGER REFERENCES job(id) ON DELETE SET NULL,
              relatedApplicationId INTEGER REFERENCES application(id) ON DELETE SET NULL,
              targetRoute TEXT,
              isRead INTEGER NOT NULL DEFAULT 0,
              createdAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
            )
          """);
        }
      },
    );
  }

  Future<Database> get database async {
    _database ??= await _initDb();
    return _database!;
  }
}
