# T-SQL.md

# BÀI TẬP T-SQL — QUẢN LÝ NHÂN SỰ

## 1. Mục tiêu

Bài thực hành được xây dựng trên cơ sở dữ liệu **quản lý nhân sự**, gồm **10 bảng** và các bài tập T-SQL có độ khó tăng dần.

Các nội dung chính:

- Transaction
- Biến cục bộ
- Biến hệ thống
- Toán tử
- `IF...ELSE`
- `IF EXISTS`
- `CASE`
- `WHILE`
- `BREAK`, `CONTINUE`
- `@@ERROR`
- `@@ROWCOUNT`
- `@@TRANCOUNT`
- Cursor
- `@@FETCH_STATUS`

Hệ quản trị cơ sở dữ liệu sử dụng:

```text
Microsoft SQL Server
```

---

# 2. Lược đồ cơ sở dữ liệu quản lý nhân sự

Cơ sở dữ liệu gồm 10 bảng:

| STT | Bảng | Ý nghĩa |
|---:|---|---|
| 1 | `PHONGBAN` | Quản lý phòng ban |
| 2 | `CHUCVU` | Danh mục chức vụ |
| 3 | `NHANVIEN` | Thông tin nhân viên |
| 4 | `HOPDONGLAODONG` | Quản lý hợp đồng lao động |
| 5 | `DUAN` | Quản lý dự án |
| 6 | `PHANCONG` | Phân công nhân viên tham gia dự án |
| 7 | `CHAMCONG` | Theo dõi chấm công |
| 8 | `KHOADAOTAO` | Quản lý khóa đào tạo |
| 9 | `NHANVIEN_DAOTAO` | Theo dõi nhân viên tham gia đào tạo |
| 10 | `BANGLUONG` | Quản lý lương theo tháng |

---

## 2.1. Sơ đồ quan hệ

```mermaid
erDiagram

    PHONGBAN ||--o{ NHANVIEN : "quản lý"
    CHUCVU ||--o{ NHANVIEN : "đảm nhiệm"

    NHANVIEN ||--o{ HOPDONGLAODONG : "có"
    NHANVIEN ||--o{ PHANCONG : "tham gia"
    DUAN ||--o{ PHANCONG : "gồm"

    PHONGBAN ||--o{ DUAN : "phụ trách"

    NHANVIEN ||--o{ CHAMCONG : "chấm công"

    NHANVIEN ||--o{ NHANVIEN_DAOTAO : "tham gia"
    KHOADAOTAO ||--o{ NHANVIEN_DAOTAO : "gồm"

    NHANVIEN ||--o{ BANGLUONG : "nhận"
```

---

# 3. Script tạo cơ sở dữ liệu

```sql
CREATE DATABASE HRM_DB;
GO

USE HRM_DB;
GO
```

---

# 4. Script tạo 10 bảng

## 4.1. Bảng PHONGBAN

```sql
CREATE TABLE PHONGBAN
(
    MaPB        CHAR(5)         PRIMARY KEY,
    TenPB       NVARCHAR(100)   NOT NULL,
    DiaDiem     NVARCHAR(200),
    NgayThanhLap DATE,
    SDT         VARCHAR(15)
);
GO
```

---

## 4.2. Bảng CHUCVU

```sql
CREATE TABLE CHUCVU
(
    MaCV        CHAR(5)         PRIMARY KEY,
    TenCV       NVARCHAR(100)   NOT NULL,
    PhuCap      DECIMAL(15,2)   DEFAULT 0
);
GO
```

---

## 4.3. Bảng NHANVIEN

```sql
CREATE TABLE NHANVIEN
(
    MaNV        CHAR(6)         PRIMARY KEY,
    HoTen       NVARCHAR(100)   NOT NULL,
    NgaySinh    DATE            NOT NULL,

    GioiTinh    NVARCHAR(5)
        CHECK (GioiTinh IN (N'Nam', N'Nữ')),

    DiaChi      NVARCHAR(200),
    SDT         VARCHAR(15),
    Email       VARCHAR(100),

    NgayVaoLam  DATE            NOT NULL,

    LuongCoBan  DECIMAL(15,2)   NOT NULL
        CHECK (LuongCoBan > 0),

    MaPB        CHAR(5)         NOT NULL,
    MaCV        CHAR(5)         NOT NULL,

    CONSTRAINT FK_NV_PB
        FOREIGN KEY (MaPB)
        REFERENCES PHONGBAN(MaPB),

    CONSTRAINT FK_NV_CV
        FOREIGN KEY (MaCV)
        REFERENCES CHUCVU(MaCV)
);
GO
```

---

## 4.4. Bảng HOPDONGLAODONG

```sql
CREATE TABLE HOPDONGLAODONG
(
    MaHD        CHAR(7)         PRIMARY KEY,
    MaNV        CHAR(6)         NOT NULL,

    LoaiHD      NVARCHAR(50)    NOT NULL,

    NgayBatDau  DATE            NOT NULL,
    NgayKetThuc DATE,

    HeSoLuong   DECIMAL(5,2)    DEFAULT 1.0,

    TrangThai   NVARCHAR(30)
        DEFAULT N'Hiệu lực',

    CONSTRAINT FK_HD_NV
        FOREIGN KEY (MaNV)
        REFERENCES NHANVIEN(MaNV),

    CONSTRAINT CK_HD_NGAY
        CHECK
        (
            NgayKetThuc IS NULL
            OR NgayKetThuc >= NgayBatDau
        )
);
GO
```

---

## 4.5. Bảng DUAN

```sql
CREATE TABLE DUAN
(
    MaDA        CHAR(6)         PRIMARY KEY,
    TenDA       NVARCHAR(150)   NOT NULL,

    NgayBatDau  DATE,
    NgayKetThuc DATE,

    KinhPhi     DECIMAL(18,2)
        CHECK (KinhPhi >= 0),

    MaPB        CHAR(5)         NOT NULL,

    CONSTRAINT FK_DA_PB
        FOREIGN KEY (MaPB)
        REFERENCES PHONGBAN(MaPB),

    CONSTRAINT CK_DA_NGAY
        CHECK
        (
            NgayKetThuc IS NULL
            OR NgayKetThuc >= NgayBatDau
        )
);
GO
```

---

## 4.6. Bảng PHANCONG

```sql
CREATE TABLE PHANCONG
(
    MaNV        CHAR(6),
    MaDA        CHAR(6),

    NgayThamGia DATE            NOT NULL,

    SoGio       INT
        DEFAULT 0,

    VaiTro      NVARCHAR(100),

    CONSTRAINT PK_PHANCONG
        PRIMARY KEY (MaNV, MaDA),

    CONSTRAINT FK_PC_NV
        FOREIGN KEY (MaNV)
        REFERENCES NHANVIEN(MaNV),

    CONSTRAINT FK_PC_DA
        FOREIGN KEY (MaDA)
        REFERENCES DUAN(MaDA),

    CONSTRAINT CK_PC_SOGIO
        CHECK (SoGio >= 0)
);
GO
```

---

## 4.7. Bảng CHAMCONG

```sql
CREATE TABLE CHAMCONG
(
    MaCC        INT IDENTITY(1,1) PRIMARY KEY,

    MaNV        CHAR(6)         NOT NULL,

    Ngay        DATE            NOT NULL,

    GioVao      TIME,
    GioRa       TIME,

    TrangThai   NVARCHAR(30)
        DEFAULT N'Đi làm',

    CONSTRAINT FK_CC_NV
        FOREIGN KEY (MaNV)
        REFERENCES NHANVIEN(MaNV),

    CONSTRAINT UQ_CC_NV_NGAY
        UNIQUE (MaNV, Ngay)
);
GO
```

---

## 4.8. Bảng KHOADAOTAO

```sql
CREATE TABLE KHOADAOTAO
(
    MaKhoa      CHAR(6)         PRIMARY KEY,

    TenKhoa     NVARCHAR(150)   NOT NULL,

    NgayBatDau  DATE,
    NgayKetThuc DATE,

    KinhPhi     DECIMAL(15,2)
        DEFAULT 0,

    CONSTRAINT CK_KDT_NGAY
        CHECK
        (
            NgayKetThuc IS NULL
            OR NgayKetThuc >= NgayBatDau
        )
);
GO
```

---

## 4.9. Bảng NHANVIEN_DAOTAO

```sql
CREATE TABLE NHANVIEN_DAOTAO
(
    MaNV        CHAR(6),
    MaKhoa      CHAR(6),

    KetQua      DECIMAL(4,2),

    XepLoai     NVARCHAR(30),

    CONSTRAINT PK_NV_DT
        PRIMARY KEY (MaNV, MaKhoa),

    CONSTRAINT FK_NVDT_NV
        FOREIGN KEY (MaNV)
        REFERENCES NHANVIEN(MaNV),

    CONSTRAINT FK_NVDT_KHOA
        FOREIGN KEY (MaKhoa)
        REFERENCES KHOADAOTAO(MaKhoa),

    CONSTRAINT CK_NVDT_KQ
        CHECK
        (
            KetQua IS NULL
            OR KetQua BETWEEN 0 AND 10
        )
);
GO
```

---

## 4.10. Bảng BANGLUONG

```sql
CREATE TABLE BANGLUONG
(
    MaLuong     INT IDENTITY(1,1) PRIMARY KEY,

    MaNV        CHAR(6)         NOT NULL,

    Thang       INT             NOT NULL
        CHECK (Thang BETWEEN 1 AND 12),

    Nam         INT             NOT NULL
        CHECK (Nam >= 2000),

    LuongCoBan  DECIMAL(15,2)   NOT NULL,

    PhuCap      DECIMAL(15,2)
        DEFAULT 0,

    Thuong      DECIMAL(15,2)
        DEFAULT 0,

    KhauTru     DECIMAL(15,2)
        DEFAULT 0,

    CONSTRAINT FK_BL_NV
        FOREIGN KEY (MaNV)
        REFERENCES NHANVIEN(MaNV),

    CONSTRAINT UQ_BL_NV_THANG_NAM
        UNIQUE (MaNV, Thang, Nam)
);
GO
```

---

# 5. Dữ liệu mẫu

## 5.1. Phòng ban

```sql
INSERT INTO PHONGBAN
VALUES
('PB001', N'Phòng Công nghệ thông tin',
 N'Tầng 3', '2018-01-01', '0281111111'),

('PB002', N'Phòng Nhân sự',
 N'Tầng 2', '2017-05-10', '0282222222'),

('PB003', N'Phòng Kế toán',
 N'Tầng 2', '2019-03-15', '0283333333'),

('PB004', N'Phòng Kinh doanh',
 N'Tầng 4', '2020-06-01', '0284444444');
```

---

## 5.2. Chức vụ

```sql
INSERT INTO CHUCVU
VALUES
('CV001', N'Nhân viên',    500000),
('CV002', N'Trưởng nhóm', 1500000),
('CV003', N'Trưởng phòng',3000000),
('CV004', N'Giám đốc',    5000000);
```

---

## 5.3. Nhân viên

```sql
INSERT INTO NHANVIEN
(
    MaNV,
    HoTen,
    NgaySinh,
    GioiTinh,
    DiaChi,
    SDT,
    Email,
    NgayVaoLam,
    LuongCoBan,
    MaPB,
    MaCV
)
VALUES

(
    'NV0001',
    N'Nguyễn Văn An',
    '1995-05-12',
    N'Nam',
    N'TP.HCM',
    '0901000001',
    'an@company.com',
    '2020-01-10',
    12000000,
    'PB001',
    'CV001'
),

(
    'NV0002',
    N'Trần Thị Bình',
    '1992-08-20',
    N'Nữ',
    N'TP.HCM',
    '0901000002',
    'binh@company.com',
    '2019-03-15',
    15000000,
    'PB001',
    'CV002'
),

(
    'NV0003',
    N'Lê Hoàng Cường',
    '1985-03-11',
    N'Nam',
    N'Đồng Nai',
    '0901000003',
    'cuong@company.com',
    '2017-06-20',
    20000000,
    'PB001',
    'CV003'
),

(
    'NV0004',
    N'Phạm Thị Dung',
    '1998-11-02',
    N'Nữ',
    N'Bình Dương',
    '0901000004',
    'dung@company.com',
    '2022-05-01',
    10000000,
    'PB002',
    'CV001'
),

(
    'NV0005',
    N'Hoàng Minh Đức',
    '1990-02-14',
    N'Nam',
    N'TP.HCM',
    '0901000005',
    'duc@company.com',
    '2018-09-10',
    18000000,
    'PB003',
    'CV002'
),

(
    'NV0006',
    N'Võ Thị Hạnh',
    '1988-07-07',
    N'Nữ',
    N'TP.HCM',
    '0901000006',
    'hanh@company.com',
    '2016-10-10',
    22000000,
    'PB002',
    'CV003'
),

(
    'NV0007',
    N'Đặng Quốc Khánh',
    '2000-09-17',
    N'Nam',
    N'Long An',
    '0901000007',
    'khanh@company.com',
    '2023-02-01',
    9000000,
    'PB004',
    'CV001'
),

(
    'NV0008',
    N'Nguyễn Ngọc Lan',
    '1997-12-25',
    N'Nữ',
    N'TP.HCM',
    '0901000008',
    'lan@company.com',
    '2021-07-15',
    11000000,
    'PB004',
    'CV001'
);
```

---

## 5.4. Hợp đồng lao động

```sql
INSERT INTO HOPDONGLAODONG
VALUES
(
    'HD00001',
    'NV0001',
    N'Không xác định thời hạn',
    '2020-01-10',
    NULL,
    1.5,
    N'Hiệu lực'
),

(
    'HD00002',
    'NV0002',
    N'Không xác định thời hạn',
    '2019-03-15',
    NULL,
    1.8,
    N'Hiệu lực'
),

(
    'HD00003',
    'NV0003',
    N'Không xác định thời hạn',
    '2017-06-20',
    NULL,
    2.5,
    N'Hiệu lực'
),

(
    'HD00004',
    'NV0004',
    N'3 năm',
    '2022-05-01',
    '2027-05-01',
    1.3,
    N'Hiệu lực'
),

(
    'HD00005',
    'NV0005',
    N'Không xác định thời hạn',
    '2018-09-10',
    NULL,
    2.0,
    N'Hiệu lực'
);
```

---

## 5.5. Dự án

```sql
INSERT INTO DUAN
VALUES
(
    'DA0001',
    N'Hệ thống ERP',
    '2026-01-01',
    '2026-12-31',
    1000000000,
    'PB001'
),

(
    'DA0002',
    N'Hệ thống AI tuyển dụng',
    '2026-03-01',
    '2026-10-30',
    700000000,
    'PB002'
),

(
    'DA0003',
    N'Hệ thống bán hàng',
    '2026-02-01',
    '2026-08-31',
    500000000,
    'PB004'
);
```

---

## 5.6. Phân công

```sql
INSERT INTO PHANCONG
VALUES
('NV0001','DA0001','2026-01-01',200,N'Lập trình viên'),
('NV0002','DA0001','2026-01-01',150,N'Trưởng nhóm'),
('NV0003','DA0001','2026-01-01',100,N'Quản lý'),
('NV0004','DA0002','2026-03-01',180,N'Phân tích nghiệp vụ'),
('NV0006','DA0002','2026-03-01',80,N'Quản lý'),
('NV0007','DA0003','2026-02-01',160,N'Nhân viên kinh doanh'),
('NV0008','DA0003','2026-02-01',170,N'Nhân viên kinh doanh');
```

---

## 5.7. Khóa đào tạo

```sql
INSERT INTO KHOADAOTAO
VALUES
(
    'KH0001',
    N'T-SQL nâng cao',
    '2026-04-01',
    '2026-04-15',
    5000000
),

(
    'KH0002',
    N'Kỹ năng quản lý',
    '2026-05-01',
    '2026-05-20',
    8000000
),

(
    'KH0003',
    N'Ứng dụng AI trong doanh nghiệp',
    '2026-06-01',
    '2026-06-15',
    10000000
);
```

---

## 5.8. Nhân viên tham gia đào tạo

```sql
INSERT INTO NHANVIEN_DAOTAO
VALUES
('NV0001','KH0001',8.5,NULL),
('NV0002','KH0001',7.5,NULL),
('NV0003','KH0002',9.0,NULL),
('NV0004','KH0003',6.5,NULL),
('NV0007','KH0003',4.5,NULL);
```

---

## 5.9. Bảng lương

```sql
INSERT INTO BANGLUONG
(
    MaNV,
    Thang,
    Nam,
    LuongCoBan,
    PhuCap,
    Thuong,
    KhauTru
)
VALUES
('NV0001',9,2026,12000000, 500000,1000000,200000),
('NV0002',9,2026,15000000,1500000,2000000,300000),
('NV0003',9,2026,20000000,3000000,3000000,500000),
('NV0004',9,2026,10000000, 500000, 500000,100000),
('NV0005',9,2026,18000000,1500000,1000000,200000),
('NV0006',9,2026,22000000,3000000,2500000,400000),
('NV0007',9,2026, 9000000, 500000, 300000,100000),
('NV0008',9,2026,11000000, 500000, 700000,150000);
```

---

# 6. Bài tập T-SQL

# Câu 1 — Biến và toán tử

**Mức độ:** ★

Cho nhân viên có mã:

```text
NV0001
```

Khai báo các biến:

```sql
@LuongCoBan DECIMAL(15,2)
@PhuCap     DECIMAL(15,2)
@Thuong     DECIMAL(15,2)
@KhauTru    DECIMAL(15,2)
@ThucLinh   DECIMAL(15,2)
```

Lấy dữ liệu bảng `BANGLUONG` của nhân viên `NV0001`, tháng 9 năm 2026 vào các biến trên.

Tính:

```text
Thực lĩnh = Lương cơ bản + Phụ cấp + Thưởng - Khấu trừ
```

In ra:

```text
Lương thực lĩnh của NV0001: ...
```

### Yêu cầu

Phải sử dụng:

```sql
DECLARE
SET
SELECT
PRINT
```

---

# Câu 2 — Biến kết hợp truy vấn

**Mức độ:** ★★

Cho:

```sql
DECLARE @MaNV CHAR(6) = 'NV0002';
```

Viết chương trình lấy các thông tin sau vào biến:

- Họ tên
- Lương cơ bản
- Tên phòng ban

Sau đó in ra:

```text
Nhân viên: Trần Thị Bình
Phòng ban: Phòng Công nghệ thông tin
Lương: ...
```

### Yêu cầu

Không được viết trực tiếp thông tin cố định trong `PRINT`.

Dữ liệu phải được lấy từ bảng.

---

# Câu 3 — IF...ELSE

**Mức độ:** ★★

Cho:

```sql
DECLARE @MaNV CHAR(6) = 'NV0007';
```

Lấy `LuongCoBan` của nhân viên.

Phân loại thu nhập theo quy tắc:

```text
Lương < 10.000.000
    → Thu nhập thấp

10.000.000 <= Lương < 20.000.000
    → Thu nhập trung bình

Lương >= 20.000.000
    → Thu nhập cao
```

In ra:

```text
Nhân viên: ...
Lương: ...
Phân loại: ...
```

### Yêu cầu

Sử dụng:

```sql
IF
ELSE
```

---

# Câu 4 — IF EXISTS

**Mức độ:** ★★★

Cho:

```sql
DECLARE @MaNV CHAR(6) = 'NV0001';
DECLARE @MaDA CHAR(6) = 'DA0003';
```

Viết chương trình thực hiện các bước sau.

## Bước 1

Kiểm tra nhân viên có tồn tại không.

Nếu không tồn tại:

```text
Nhân viên không tồn tại
```

## Bước 2

Kiểm tra dự án có tồn tại không.

Nếu không tồn tại:

```text
Dự án không tồn tại
```

## Bước 3

Kiểm tra nhân viên đã được phân công vào dự án chưa.

Nếu đã có:

```text
Nhân viên đã tham gia dự án
```

Nếu chưa có thì thêm:

```sql
INSERT INTO PHANCONG
...
```

Sau đó thông báo:

```text
Phân công thành công
```

### Yêu cầu

Sử dụng:

```sql
IF EXISTS
IF NOT EXISTS
INSERT
```

---

# Câu 5 — CASE

**Mức độ:** ★★★

Viết truy vấn hiển thị:

```text
MaNV
HoTen
NgaySinh
Tuoi
LuongCoBan
XepLoaiLuong
```

Phân loại lương:

```text
LuongCoBan < 10.000.000
    → Thấp

10.000.000 <= LuongCoBan < 15.000.000
    → Trung bình

15.000.000 <= LuongCoBan < 20.000.000
    → Khá

LuongCoBan >= 20.000.000
    → Cao
```

Ví dụ kết quả:

```text
NV0001 | Nguyễn Văn An    | ... | 31 | 12000000 | Trung bình
NV0003 | Lê Hoàng Cường   | ... | 41 | 20000000 | Cao
```

### Yêu cầu

Bắt buộc sử dụng:

```sql
CASE
```

Có thể tính tuổi bằng:

```sql
DATEDIFF(YEAR, NgaySinh, GETDATE())
```

---

# Câu 6 — CASE kết hợp JOIN và UPDATE

**Mức độ:** ★★★★

Viết truy vấn hiển thị danh sách nhân viên tham gia các khóa đào tạo:

```text
MaNV
HoTen
TenKhoa
KetQua
XepLoai
```

Phân loại:

```text
KetQua < 5
    → Không đạt

5 <= KetQua < 6.5
    → Trung bình

6.5 <= KetQua < 8
    → Khá

8 <= KetQua < 9
    → Giỏi

KetQua >= 9
    → Xuất sắc
```

### Phần A

Chỉ sử dụng `CASE` để hiển thị kết quả phân loại.

Không lấy trực tiếp giá trị từ cột `XepLoai`.

### Phần B

Viết lệnh:

```sql
UPDATE NHANVIEN_DAOTAO
```

để cập nhật cột `XepLoai` theo đúng quy tắc trên.

### Yêu cầu

Sử dụng:

```sql
JOIN
CASE
UPDATE
```

---

# Câu 7 — WHILE, IF và BREAK

**Mức độ:** ★★★★

Công ty thực hiện chính sách tăng lương.

Mỗi vòng lặp:

```text
Tăng LuongCoBan của tất cả nhân viên thêm 5%
```

Tiếp tục tăng cho đến khi:

```text
Lương trung bình >= 18.000.000
```

Tuy nhiên, nếu:

```text
MAX(LuongCoBan) > 40.000.000
```

thì phải dừng vòng lặp ngay.

Sau mỗi vòng phải in:

```text
Lần tăng: ...
Lương trung bình: ...
Lương cao nhất: ...
```

### Yêu cầu

Sử dụng:

```sql
DECLARE
WHILE
IF
BREAK
UPDATE
AVG
MAX
PRINT
```

### Lưu ý

Nên chạy bài này trong Transaction để có thể hoàn tác dữ liệu:

```sql
BEGIN TRAN

-- chương trình

ROLLBACK TRAN
```

---

# Câu 8 — Transaction và @@ROWCOUNT

**Mức độ:** ★★★★★

Thực hiện nghiệp vụ:

```text
Chuyển nhân viên NV0001
từ phòng hiện tại
sang PB004.
```

Toàn bộ nghiệp vụ phải thực hiện trong **một Transaction**.

## Bước 1

Kiểm tra nhân viên `NV0001` tồn tại.

## Bước 2

Kiểm tra phòng `PB004` tồn tại.

## Bước 3

Thực hiện:

```sql
UPDATE NHANVIEN
SET MaPB = 'PB004'
WHERE MaNV = 'NV0001';
```

## Bước 4

Kiểm tra:

```sql
@@ROWCOUNT
```

Nếu đúng 1 dòng được cập nhật:

```sql
COMMIT TRAN
```

và thông báo:

```text
Chuyển phòng thành công
```

Nếu không:

```sql
ROLLBACK TRAN
```

và thông báo:

```text
Chuyển phòng thất bại - Transaction đã Rollback
```

### Yêu cầu

Sử dụng:

```sql
BEGIN TRAN
COMMIT TRAN
ROLLBACK TRAN
@@ROWCOUNT
IF
EXISTS
```

---

# Câu 9 — Transaction xử lý nhiều bảng

**Mức độ:** ★★★★★

Thêm nhân viên mới:

```text
MaNV        = NV0009
HoTen       = Nguyễn Minh Long
NgaySinh    = 1999-05-20
GioiTinh    = Nam
MaPB        = PB001
MaCV        = CV001
LuongCoBan  = 11.000.000
```

Đồng thời tạo hợp đồng:

```text
MaHD       = HD00009
LoaiHD     = 3 năm
HeSoLuong  = 1.4
```

Cả hai thao tác phải nằm trong **cùng một Transaction**.

Logic xử lý:

```text
BEGIN TRAN

    INSERT NHANVIEN

    Nếu lỗi:
        ROLLBACK

    INSERT HOPDONGLAODONG

    Nếu lỗi:
        ROLLBACK

    Nếu tất cả thành công:
        COMMIT
```

### Yêu cầu

Bắt buộc sử dụng:

```sql
BEGIN TRAN
COMMIT TRAN
ROLLBACK TRAN
@@ERROR
@@ROWCOUNT
```

Sau khi thực hiện, kiểm tra:

```sql
SELECT *
FROM NHANVIEN
WHERE MaNV = 'NV0009';

SELECT *
FROM HOPDONGLAODONG
WHERE MaNV = 'NV0009';
```

### Câu hỏi bổ sung

Giải thích vì sao không nên thực hiện hai lệnh `INSERT` trên dưới dạng hai giao dịch độc lập.

---

# Câu 10 — Cursor tổng hợp theo phòng ban

**Mức độ:** ★★★★★★

Viết chương trình sử dụng Cursor để duyệt lần lượt từng phòng ban.

Với mỗi phòng ban, in:

```text
=====================================
Phòng: Phòng Công nghệ thông tin
Số nhân viên: 3
Tổng lương: ...
Lương trung bình: ...

Danh sách:
NV0001 - Nguyễn Văn An - Trung bình
NV0002 - Trần Thị Bình - Khá
NV0003 - Lê Hoàng Cường - Cao
=====================================
```

Quy tắc phân loại:

```text
LuongCoBan < 10.000.000
    → Thấp

10.000.000 <= LuongCoBan < 15.000.000
    → Trung bình

15.000.000 <= LuongCoBan < 20.000.000
    → Khá

LuongCoBan >= 20.000.000
    → Cao
```

### Yêu cầu bắt buộc

Sử dụng:

```sql
DECLARE CURSOR
OPEN
FETCH NEXT
@@FETCH_STATUS
WHILE
CASE hoặc IF
CLOSE
DEALLOCATE
```

---

## 10.1. Yêu cầu nâng cao

Sử dụng **hai Cursor lồng nhau**.

### Cursor 1

Duyệt:

```text
PHONGBAN
```

### Cursor 2

Duyệt:

```text
NHANVIEN thuộc phòng ban hiện tại
```

Cấu trúc gợi ý:

```text
Cursor phòng ban
    |
    +--- PB001
    |       |
    |       +--- Cursor nhân viên
    |              NV0001
    |              NV0002
    |              NV0003
    |
    +--- PB002
    |       |
    |       +--- Cursor nhân viên
    |              NV0004
    |              NV0006
    |
    +--- ...
```

---

# 7. Ma trận kiến thức

| Câu | Nội dung | Mức độ |
|---:|---|:---:|
| 1 | `DECLARE`, `SET`, biến, toán tử | ★ |
| 2 | Biến + `SELECT` + nối chuỗi | ★★ |
| 3 | `IF...ELSE` | ★★ |
| 4 | `IF EXISTS`, `INSERT` | ★★★ |
| 5 | `CASE`, `DATEDIFF` | ★★★ |
| 6 | `CASE`, `JOIN`, `UPDATE` | ★★★★ |
| 7 | `WHILE`, `IF`, `BREAK` | ★★★★ |
| 8 | Transaction + `@@ROWCOUNT` | ★★★★★ |
| 9 | Transaction + `@@ERROR` + nhiều bảng | ★★★★★ |
| 10 | Cursor + `@@FETCH_STATUS` + `WHILE` | ★★★★★★ |

---

# 8. Phân nhóm bài tập

## Nhóm 1 — T-SQL cơ bản

```text
Câu 1
Câu 2
Câu 3
```

Kiến thức:

- Biến
- Gán dữ liệu
- Toán tử
- `SELECT`
- `PRINT`
- `IF...ELSE`

---

## Nhóm 2 — Logic nghiệp vụ

```text
Câu 4
Câu 5
Câu 6
```

Kiến thức:

- `IF EXISTS`
- `CASE`
- `JOIN`
- `UPDATE`
- Phân loại dữ liệu

---

## Nhóm 3 — Lập trình thủ tục

```text
Câu 7
```

Kiến thức:

- `WHILE`
- `BREAK`
- Biến
- Hàm tổng hợp
- Cập nhật dữ liệu lặp

---

## Nhóm 4 — Transaction

```text
Câu 8
Câu 9
```

Kiến thức:

- `BEGIN TRAN`
- `COMMIT`
- `ROLLBACK`
- `@@ERROR`
- `@@ROWCOUNT`
- Đảm bảo tính nguyên tử của giao dịch

---

## Nhóm 5 — Cursor

```text
Câu 10
```

Kiến thức:

- `DECLARE CURSOR`
- `OPEN`
- `FETCH NEXT`
- `@@FETCH_STATUS`
- `WHILE`
- `CLOSE`
- `DEALLOCATE`
- Cursor lồng nhau

---

# 9. Yêu cầu chung khi làm bài

Sinh viên cần:

1. Viết đúng cú pháp T-SQL của Microsoft SQL Server.
2. Không hard-code kết quả nếu đề bài yêu cầu lấy dữ liệu từ bảng.
3. Đặt tên biến có ý nghĩa.
4. Sử dụng `N'...'` đối với chuỗi Unicode tiếng Việt.
5. Với các câu cập nhật nhiều dữ liệu, nên kiểm thử trong Transaction.
6. Luôn đóng và giải phóng Cursor sau khi sử dụng:

```sql
CLOSE TenCursor;
DEALLOCATE TenCursor;
```

7. Với Transaction, cần phân biệt rõ:

```sql
COMMIT TRAN
```

và:

```sql
ROLLBACK TRAN
```

8. Có thể sử dụng:

```sql
@@TRANCOUNT
```

để kiểm tra số Transaction đang hoạt động trên kết nối hiện tại.

---

# 10. Mục tiêu đánh giá

Sau khi hoàn thành 10 câu, sinh viên cần có khả năng:

- Khai báo và sử dụng biến T-SQL.
- Gán kết quả truy vấn vào biến.
- Sử dụng toán tử số học và nối chuỗi.
- Xây dựng logic `IF...ELSE`.
- Kiểm tra dữ liệu với `EXISTS`.
- Phân loại dữ liệu với `CASE`.
- Xây dựng vòng lặp `WHILE`.
- Sử dụng `BREAK` và `CONTINUE`.
- Hiểu cơ chế Transaction.
- Sử dụng `@@ERROR`.
- Sử dụng `@@ROWCOUNT`.
- Sử dụng `@@TRANCOUNT`.
- Xây dựng và duyệt Cursor.
- Kiểm tra trạng thái Cursor với `@@FETCH_STATUS`.
- Kết hợp nhiều cấu trúc T-SQL để xử lý một nghiệp vụ quản lý nhân sự hoàn chỉnh.