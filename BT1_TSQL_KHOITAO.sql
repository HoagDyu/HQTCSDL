
CREATE DATABASE HRM_DB;
USE HRM_DB;
CREATE TABLE PHONGBAN
(
    MaPB        CHAR(5)         PRIMARY KEY,
    TenPB       NVARCHAR(100)   NOT NULL,
    DiaDiem     NVARCHAR(200),
    NgayThanhLap DATE,
    SDT         VARCHAR(15)
);
GO
CREATE TABLE CHUCVU
(
    MaCV        CHAR(5)         PRIMARY KEY,
    TenCV       NVARCHAR(100)   NOT NULL,
    PhuCap      DECIMAL(15,2)   DEFAULT 0
);
GO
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

-- insert du lieu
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

INSERT INTO CHUCVU
VALUES
('CV001', N'Nhân viên',    500000),
('CV002', N'Trưởng nhóm', 1500000),
('CV003', N'Trưởng phòng',3000000),
('CV004', N'Giám đốc',    5000000);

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

INSERT INTO PHANCONG
VALUES
('NV0001','DA0001','2026-01-01',200,N'Lập trình viên'),
('NV0002','DA0001','2026-01-01',150,N'Trưởng nhóm'),
('NV0003','DA0001','2026-01-01',100,N'Quản lý'),
('NV0004','DA0002','2026-03-01',180,N'Phân tích nghiệp vụ'),
('NV0006','DA0002','2026-03-01',80,N'Quản lý'),
('NV0007','DA0003','2026-02-01',160,N'Nhân viên kinh doanh'),
('NV0008','DA0003','2026-02-01',170,N'Nhân viên kinh doanh');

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

INSERT INTO NHANVIEN_DAOTAO
VALUES
('NV0001','KH0001',8.5,NULL),
('NV0002','KH0001',7.5,NULL),
('NV0003','KH0002',9.0,NULL),
('NV0004','KH0003',6.5,NULL),
('NV0007','KH0003',4.5,NULL);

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

