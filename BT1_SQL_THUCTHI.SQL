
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

DECLARE @MaNV_is_exist 

