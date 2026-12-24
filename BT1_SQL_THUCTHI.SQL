
USE HRM_DB;
Go


-- C1
-- nv id: NV0001
DECLARE @NVid char(6)
SET @NVid = N'NV0001'
DECLARE @LuongCoBan DECIMAL(15,2), @PhuCap     DECIMAL(15,2), @Thuong     DECIMAL(15,2), @KhauTru    DECIMAL(15,2), @ThucLinh   DECIMAL(15,2);
SELECT @LuongCoBan = "LuongCoBan", @PhuCap = "PhuCap", @Thuong = "Thuong", @KhauTru = "KhauTru" FROM "BANGLUONG" WHERE "MaNV" = @NVid AND "Thang" = 9 AND "Nam" = 2026
SET @ThucLinh =  @LuongCoBan + @PhuCap + @Thuong - @KhauTru
PRINT N'Lương thực lĩnh của NV0001: ' + CAST(@ThucLinh AS NVARCHAR(20));
GO

-- C2
DECLARE @MaNV CHAR(6) = 'NV0002';
DECLARE @HoTen NVarChar(30);
DECLARE @TenPhongBan NvarChar(30);
DECLARE @LuongCoBan DECIMAL(15,2);
DECLARE @MaPB Char(6);

SELECT @HoTen = NV.HoTen, @TenPhongBan = PB.TenPB, @LuongCoBan = NV.LuongCoBan FROM "NHANVIEN" AS NV
LEFT JOIN "PHONGBAN" AS PB
ON NV."MaPB" = PB."MaPB"
WHERE NV."MaNV" = @MaNV
PRINT N'Ho Ten: ' + @HoTen 
    + char(13) + char(10)
    + N'Ten Phong Ban: ' + @TenPhongBan
    + char(13) + char(10)
    + N'Luong Co Ban: ' + Cast(@LuongCoBan AS NVARCHAR(20))
GO

-- C3
DECLARE @MaNV CHAR(6) = 'NV0007';
DECLARE @LuongCoBan DECIMAL(15,2);
DECLARE @HoTen NVarChar(30);
DECLARE @PhanLoai NVARCHAR(20);

SELECT @LuongCoBan = NV.LuongCoBan, @HoTen = NV.HoTen FROM "NHANVIEN" AS NV WHERE "MaNV" = @MaNV

IF @LuongCoBan < 10000000
    BEGIN
        SET @PhanLoai = N'Thu nhập thấp'
    END
Else IF 10000000 <= @LuongCoBan and @LuongCoBan <  20000000
    BEGIN
        SET @PhanLoai = N'Thu nhập trung bình'
    END
ELSE
    BEGIN
        SET @PhanLoai = N'Thu nhập cao'
    END

PRINT N'Ho Ten: ' + @HoTen 
    + char(13) + char(10)
    + N'Phan Loai: ' + @PhanLoai
    + char(13) + char(10)
    + N'Luong Co Ban: ' + Cast(@LuongCoBan AS NVARCHAR(20))
GO

-- C4
DECLARE @MaNV CHAR(6) = 'NV0001';
DECLARE @MaDA CHAR(6) = 'DA0003';

IF NOT EXISTS (SELECT 1 FROM NHANVIEN WHERE MaNV = @MaNV)
BEGIN
    PRINT N'Nhân viên không tồn tại'
END
ELSE IF NOT EXISTS (SELECT 1 FROM DUAN WHERE MaDA = @MaDA)
BEGIN
    PRINT N'Dự án không tồn tại'
END
ELSE IF EXISTS (SELECT 1 FROM PHANCONG WHERE MaNV = @MaNV AND MaDA = @MaDA)
BEGIN
    PRINT N'Nhân viên đã tham gia dự án'
END
ELSE
BEGIN
    INSERT INTO PHANCONG (MaNV, MaDA, NgayThamGia)
    VALUES (@MaNV, @MaDA, CAST(GETDATE() AS DATE));

    PRINT N'Phân công thành công'
END
GO
-- C5

SELECT
    "MaNV",
    "HoTen",
    DATEDIFF(YEAR, NgaySinh, GETDATE()) AS Tuoi,
    "LuongCoBan",
    CASE 
        WHEN LuongCoBan < 10000000 THEN N'Thấp'  
        WHEN 10000000 <= LuongCoBan and LuongCoBan < 15000000 THEN N'Trung bình'  
        WHEN 15000000 <= LuongCoBan and LuongCoBan < 20000000 THEN N'Khá'  
        ELSE N'Cao' 
    END AS XepLoaiLuong
FROM "NHANVIEN"
GO
-- C6

SELECT
    "NVDT"."MaNV",
    "NVDT"."KetQua",
    "NV"."HoTen",
    "KDT"."TenKhoa",
    "NVDT"."KetQua",
    CASE 
        WHEN "NVDT"."KetQua" < 5 THEN N'Khong Dat'
        WHEN 5 <= "NVDT"."KetQua" and "NVDT"."KetQua" < 6.5 THEN N'Trung Binh'
        WHEN 6.5 <= "NVDT"."KetQua" and "NVDT"."KetQua" < 8 THEN N'Kha'
        WHEN 8 <= "NVDT"."KetQua" and "NVDT"."KetQua" < 9 THEN N'Gioi'
        ELSE N'Xuat Sac'
    END AS "XepLoai"
    
FROM "NHANVIEN_DAOTAO" AS "NVDT" 
JOIN "NHANVIEN" AS "NV" 
    ON "NVDT"."MaNV" = "NV"."MaNV" 
JOIN "KHOADAOTAO" AS "KDT"
    ON "NVDT"."MaKhoa" = "KDT"."MaKhoa"
UPDATE NHANVIEN_DAOTAO
SET "XepLoai" = CASE
    WHEN "KetQua" IS NULL THEN NULL
    WHEN "KetQua" < 5 THEN N'Khong Dat'
    WHEN 5 <= "KetQua" and "KetQua" < 6.5 THEN N'Trung Binh'
    WHEN 6.5 <= "KetQua" and "KetQua" < 8 THEN N'Kha'
    WHEN 8 <= "KetQua" and "KetQua" < 9 THEN N'Gioi'
    ELSE N'Xuat Sac'
END;
GO
-- C7
DECLARE @LuongTB DECIMAL(15,2) = 0, @LuongMax DECIMAL(15,2) = 0
DECLARE @SoLanTang INT = 0

SELECT 
        @LuongTB = AVG("LuongCoBan"),
        @LuongMax = MAX("LuongCoBan")
FROM NHANVIEN;

WHILE (@LuongTB < 18000000)
BEGIN
    IF (@LuongMax> 40000000)
        BREAK
    UPDATE "NHANVIEN"
        SET "LuongCoBan" = "LuongCoBan" * 1.05
    SET @SoLanTang += 1
    SELECT 
        @LuongTB = AVG("LuongCoBan"),
        @LuongMax = MAX("LuongCoBan")
    FROM NHANVIEN;
    PRINT N'Lan Tang: ' + Cast(@SoLanTang AS NVARCHAR(20))
    + char(13) + char(10)
    + N'Luong TB: ' + Cast(@LuongTB AS NVARCHAR(20))
    + char(13) + char(10)
    + N'Luong Cao Nhat: ' + Cast(@LuongMax AS NVARCHAR(20))
END
GO

UPDATE NHANVIEN
SET LuongCoBan = CASE MaNV
    WHEN 'NV0001' THEN 12000000
    WHEN 'NV0002' THEN 15000000
    WHEN 'NV0003' THEN 20000000
    WHEN 'NV0004' THEN 10000000
    WHEN 'NV0005' THEN 18000000
    WHEN 'NV0006' THEN 22000000
    WHEN 'NV0007' THEN 9000000
    WHEN 'NV0008' THEN 11000000
    ELSE LuongCoBan
END;
-- C8
BEGIN TRAN
    IF NOT EXISTS (SELECT 1 FROM "NHANVIEN" WHERE "MaNV" = N'NV0001')
        BEGIN
            ROLLBACK TRAN;
        END
    ELSE IF NOT EXISTS (SELECT 1 FROM "PHONGBAN" WHERE "MaPB" = N'PB004')
        BEGIN
            ROLLBACK TRAN;
        END
    ELSE
        BEGIN
            UPDATE NHANVIEN
            SET MaPB = 'PB004'
            WHERE MaNV = 'NV0001';
            IF @@ROWCOUNT <> 1
                BEGIN
                    RAISERROR(N'Số dòng cập nhật khác 1', 16, 1);
                    ROLLBACK TRAN
                END
        END
COMMIT TRAN
PRINT N'Chuyển phòng thành công';
GO

BEGIN TRY
    BEGIN TRAN;

    MERGE NHANVIEN AS target
    USING (
        VALUES
            ('NV0001', N'Nguyễn Văn An',   '1995-05-12', N'Nam', N'TP.HCM',     '0901000001', 'an@company.com',    '2020-01-10', 12000000, 'PB001', 'CV001'),
            ('NV0002', N'Trần Thị Bình',   '1992-08-20', N'Nữ',  N'TP.HCM',     '0901000002', 'binh@company.com',  '2019-03-15', 15000000, 'PB001', 'CV002'),
            ('NV0003', N'Lê Hoàng Cường',  '1985-03-11', N'Nam', N'Đồng Nai',   '0901000003', 'cuong@company.com', '2017-06-20', 20000000, 'PB001', 'CV003'),
            ('NV0004', N'Phạm Thị Dung',   '1998-11-02', N'Nữ',  N'Bình Dương', '0901000004', 'dung@company.com',  '2022-05-01', 10000000, 'PB002', 'CV001'),
            ('NV0005', N'Hoàng Minh Đức',  '1990-02-14', N'Nam', N'TP.HCM',     '0901000005', 'duc@company.com',   '2018-09-10', 18000000, 'PB003', 'CV002'),
            ('NV0006', N'Võ Thị Hạnh',     '1988-07-07', N'Nữ',  N'TP.HCM',     '0901000006', 'hanh@company.com',  '2016-10-10', 22000000, 'PB002', 'CV003'),
            ('NV0007', N'Đặng Quốc Khánh', '2000-09-17', N'Nam', N'Long An',    '0901000007', 'khanh@company.com', '2023-02-01',  9000000, 'PB004', 'CV001'),
            ('NV0008', N'Nguyễn Ngọc Lan', '1997-12-25', N'Nữ',  N'TP.HCM',     '0901000008', 'lan@company.com',   '2021-07-15', 11000000, 'PB004', 'CV001')
    ) AS src (MaNV, HoTen, NgaySinh, GioiTinh, DiaChi, SDT, Email, NgayVaoLam, LuongCoBan, MaPB, MaCV)
    ON target.MaNV = src.MaNV
    WHEN MATCHED THEN
        UPDATE SET
            target.HoTen      = src.HoTen,
            target.NgaySinh   = src.NgaySinh,
            target.GioiTinh   = src.GioiTinh,
            target.DiaChi     = src.DiaChi,
            target.SDT        = src.SDT,
            target.Email      = src.Email,
            target.NgayVaoLam = src.NgayVaoLam,
            target.LuongCoBan = src.LuongCoBan,
            target.MaPB       = src.MaPB,
            target.MaCV       = src.MaCV
    WHEN NOT MATCHED BY TARGET THEN
        INSERT (MaNV, HoTen, NgaySinh, GioiTinh, DiaChi, SDT, Email, NgayVaoLam, LuongCoBan, MaPB, MaCV)
        VALUES (src.MaNV, src.HoTen, src.NgaySinh, src.GioiTinh, src.DiaChi, src.SDT, src.Email, src.NgayVaoLam, src.LuongCoBan, src.MaPB, src.MaCV);

    COMMIT TRAN;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRAN;

    PRINT ERROR_MESSAGE();
END CATCH
GO
-- C9
BEGIN TRAN
    INSERT INTO NHANVIEN (MaNV, HoTen, NgaySinh, GioiTinh, NgayVaoLam, LuongCoBan, MaPB, MaCV)
    VALUES ('NV0009', N'Nguyễn Minh Long', '1999-05-20', N'Nam', CAST(GETDATE() AS DATE), 11000000, 'PB001', 'CV001');
    IF @@ERROR != 0 or @@ROWCOUNT != 1
        ROLLBACK TRAN
    ELSE
        BEGIN
            INSERT INTO HOPDONGLAODONG (MaHD, MaNV, LoaiHD, NgayBatDau, NgayKetThuc, HeSoLuong)
            VALUES ('HD00009', 'NV0009', N'3 năm', CAST(GETDATE() AS DATE), DATEADD(YEAR, 3, CAST(GETDATE() AS DATE)), 1.4);
            IF @@ERROR != 0 or @@ROWCOUNT != 1
                ROLLBACK TRAN
        END
COMMIT TRAN
SELECT *
FROM NHANVIEN
WHERE MaNV = 'NV0009';

SELECT *
FROM HOPDONGLAODONG
WHERE MaNV = 'NV0009';

-- C10
SET NOCOUNT ON;

DECLARE 
    @MaPB      CHAR(5),
    @TenPB     NVARCHAR(100),
    @SoNV      INT,
    @TongLuong DECIMAL(15,2),
    @LuongTB   DECIMAL(15,2),
    @DanhSach  NVARCHAR(MAX);

DECLARE cur_PhongBan CURSOR FOR
    SELECT MaPB, TenPB
    FROM PHONGBAN
    ORDER BY MaPB;

OPEN cur_PhongBan;
FETCH NEXT FROM cur_PhongBan INTO @MaPB, @TenPB;

WHILE @@FETCH_STATUS = 0
BEGIN
    SELECT 
        @SoNV      = COUNT(*),
        @TongLuong = ISNULL(SUM(LuongCoBan), 0),
        @LuongTB   = CAST(ISNULL(AVG(LuongCoBan), 0) AS DECIMAL(15,2)),
        @DanhSach  = STRING_AGG(
                        CAST(
                            RTRIM(MaNV) + N' - ' + HoTen + N' - ' +
                            CASE
                                WHEN LuongCoBan < 10000000 THEN N'Thấp'
                                WHEN LuongCoBan < 15000000 THEN N'Trung bình'
                                WHEN LuongCoBan < 20000000 THEN N'Khá'
                                ELSE N'Cao'
                            END
                        AS NVARCHAR(MAX)),
                        CHAR(13) + CHAR(10)
                     ) WITHIN GROUP (ORDER BY MaNV)
    FROM NHANVIEN
    WHERE MaPB = @MaPB;

    PRINT N'=====================================';
    PRINT N'Phòng: ' + @TenPB;
    PRINT N'Số nhân viên: ' + CAST(@SoNV AS NVARCHAR(10));
    PRINT N'Tổng lương: ' + CAST(@TongLuong AS NVARCHAR(20));
    PRINT N'Lương trung bình: ' + CAST(@LuongTB AS NVARCHAR(20));
    PRINT N'';
    PRINT N'Danh sách:';
    PRINT ISNULL(@DanhSach, N'(Chưa có nhân viên)');
    PRINT N'=====================================';

    FETCH NEXT FROM cur_PhongBan INTO @MaPB, @TenPB;
END

CLOSE cur_PhongBan;
DEALLOCATE cur_PhongBan;

SET NOCOUNT OFF;
GO

-- C10.1
SET NOCOUNT ON;

DECLARE 
    @MaPB      CHAR(5),
    @TenPB     NVARCHAR(100),
    @SoNV      INT,
    @TongLuong DECIMAL(15,2),
    @LuongTB   DECIMAL(15,2),
    @MaNV      CHAR(6),
    @HoTen     NVARCHAR(100),
    @Luong     DECIMAL(15,2),
    @XepLoai   NVARCHAR(20);

-- Cursor 1: Duyệt PHONGBAN
DECLARE cur_PhongBan CURSOR FOR
    SELECT MaPB, TenPB
    FROM PHONGBAN
    ORDER BY MaPB;

OPEN cur_PhongBan;
FETCH NEXT FROM cur_PhongBan INTO @MaPB, @TenPB;

WHILE @@FETCH_STATUS = 0
BEGIN
    SELECT 
        @SoNV      = COUNT(*),
        @TongLuong = ISNULL(SUM(LuongCoBan), 0),
        @LuongTB   = CAST(ISNULL(AVG(LuongCoBan), 0) AS DECIMAL(15,2))
    FROM NHANVIEN
    WHERE MaPB = @MaPB;

    PRINT N'=====================================';
    PRINT N'Phòng: ' + @TenPB;
    PRINT N'Số nhân viên: ' + CAST(@SoNV AS NVARCHAR(10));
    PRINT N'Tổng lương: ' + CAST(@TongLuong AS NVARCHAR(20));
    PRINT N'Lương trung bình: ' + CAST(@LuongTB AS NVARCHAR(20));
    PRINT N'';
    PRINT N'Danh sách:';

    -- Cursor 2: Duyệt NHANVIEN thuộc phòng ban hiện tại
    DECLARE cur_NhanVien CURSOR FOR
        SELECT MaNV, HoTen, LuongCoBan
        FROM NHANVIEN
        WHERE MaPB = @MaPB
        ORDER BY MaNV;

    OPEN cur_NhanVien;
    FETCH NEXT FROM cur_NhanVien INTO @MaNV, @HoTen, @Luong;

    IF @SoNV = 0
        PRINT N'(Chưa có nhân viên)';

    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @XepLoai = CASE
            WHEN @Luong < 10000000 THEN N'Thấp'
            WHEN @Luong < 15000000 THEN N'Trung bình'
            WHEN @Luong < 20000000 THEN N'Khá'
            ELSE N'Cao'
        END;

        PRINT RTRIM(@MaNV) + N' - ' + @HoTen + N' - ' + @XepLoai;

        FETCH NEXT FROM cur_NhanVien INTO @MaNV, @HoTen, @Luong;
    END

    CLOSE cur_NhanVien;
    DEALLOCATE cur_NhanVien;

    PRINT N'=====================================';

    -- Fetch lại Cursor ngoài để reset @@FETCH_STATUS
    FETCH NEXT FROM cur_PhongBan INTO @MaPB, @TenPB;
END

CLOSE cur_PhongBan;
DEALLOCATE cur_PhongBan;

SET NOCOUNT OFF;
GO