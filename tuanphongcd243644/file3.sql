USE QuanLyBanHangOrder_JOK;
GO

CREATE VIEW vw_DonOrderCanCanhBao AS
SELECT
    dh.MaDHCode,
    kh.HoTen AS TenKhachHang,
    ncc.TenNCC,
    dn.NgayDuKienVe,
    dn.TrangThai AS TrangThaiNCC,
    dn.GhiChuSuCo
FROM DonDatNhaCungCap dn
JOIN DonHang dh ON dn.MaDonHang = dh.MaDonHang
JOIN KhachHang kh ON dh.MaKhachHang = kh.MaKhachHang
JOIN NhaCungCap ncc ON dn.MaNCC = ncc.MaNCC
WHERE dn.TrangThai NOT IN (N'Đã hoàn thành', N'Hàng đã về shop')
  AND (dn.NgayDuKienVe < CAST(GETDATE() AS DATE) OR dn.NgayNCCXacNhan IS NULL);
GO

CREATE VIEW vw_BaoCaoDoanhThuLoiNhuan AS
SELECT
    CAST(dh.NgayTao AS DATE) AS Ngay,
    COUNT(DISTINCT dh.MaDonHang) AS SoDonHang,
    SUM(CASE WHEN dh.TrangThaiDonHang = N'Hoàn thành' THEN dh.TongGiaTri ELSE 0 END) AS DoanhThuThucTe,
    SUM(dh.TienDaThanhToan) AS TongTienDaThu,
    ISNULL(cp.TongChiPhi, 0) AS TongChiPhi,
    SUM(CASE WHEN dh.TrangThaiDonHang = N'Hoàn thành' THEN dh.TongGiaTri ELSE 0 END) - ISNULL(cp.TongChiPhi, 0) AS LoiNhuanThucTe
FROM DonHang dh
LEFT JOIN (
    SELECT MaDonHang, SUM(SoTien) AS TongChiPhi
    FROM ChiPhi
    GROUP BY MaDonHang
) cp ON dh.MaDonHang = cp.MaDonHang
GROUP BY CAST(dh.NgayTao AS DATE), cp.TongChiPhi;
GO

CREATE FUNCTION fn_TinhTienCocMacDinh (@TongGiaTri DECIMAL(18,2))
RETURNS DECIMAL(18,2)
AS
BEGIN
    RETURN ROUND(@TongGiaTri * 0.30, 0);
END;
GO

CREATE PROCEDURE sp_TaoDonHangOrder
    @MaDHCode VARCHAR(30),
    @MaKhachHang INT,
    @MaNhanVien INT,
    @KenhTiepNhan NVARCHAR(50),
    @NgayDuKienHangVe DATE,
    @GhiChu NVARCHAR(500),
    @MaDonHangMoi INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO DonHang (MaDHCode, MaKhachHang, MaNhanVien, KenhTiepNhan, NgayDuKienHangVe, GhiChu)
    VALUES (@MaDHCode, @MaKhachHang, @MaNhanVien, @KenhTiepNhan, @NgayDuKienHangVe, @GhiChu);

    SET @MaDonHangMoi = SCOPE_IDENTITY();

    INSERT INTO LichSuThayDoi (TenBang, MaBanGhi, HanhDong, DuLieuTruoc, DuLieuSau, MaNguoiThucHien)
    VALUES ('DonHang', CAST(@MaDonHangMoi AS NVARCHAR(50)), N'THÊM', NULL, N'Tạo đơn mới: ' + @MaDHCode, @MaNhanVien);
END;
GO

CREATE PROCEDURE sp_GhiNhanThanhToan
    @MaDonHang INT,
    @LoaiThanhToan NVARCHAR(30),
    @SoTien DECIMAL(18,2),
    @PhuongThuc NVARCHAR(50),
    @MaNguoiGhiNhan INT,
    @GhiChu NVARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO ThanhToan (MaDonHang, LoaiThanhToan, SoTien, PhuongThuc, MaNguoiGhiNhan, GhiChu)
    VALUES (@MaDonHang, @LoaiThanhToan, @SoTien, @PhuongThuc, @MaNguoiGhiNhan, @GhiChu);
END;
GO

CREATE PROCEDURE sp_ThongKeDoanhThuTheoThoiGian
    @TuNgay DATE,
    @DenNgay DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        COUNT(*) AS TongSoDon,
        SUM(CASE WHEN TrangThaiDonHang = N'Hoàn thành' THEN 1 ELSE 0 END) AS DonHoanThanh,
        SUM(CASE WHEN TrangThaiDonHang = N'Hủy' THEN 1 ELSE 0 END) AS DonHuy,
        SUM(CASE WHEN TrangThaiDonHang NOT IN (N'Hoàn thành', N'Hủy', N'Hoàn tiền') THEN 1 ELSE 0 END) AS DonDangXuLy,
        SUM(CASE WHEN TrangThaiDonHang = N'Hoàn thành' THEN TongGiaTri ELSE 0 END) AS TongDoanhThu
    FROM DonHang
    WHERE CAST(NgayTao AS DATE) BETWEEN @TuNgay AND @DenNgay;
END;
GO

CREATE TRIGGER trg_CapNhatTongTienVaCoc
ON ChiTietDonHang
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dh
    SET
        dh.TongGiaTri = ISNULL(ct.Tong, 0),
        dh.TienCocYeuCau = dbo.fn_TinhTienCocMacDinh(ISNULL(ct.Tong, 0))
    FROM DonHang dh
    INNER JOIN (
        SELECT MaDonHang FROM inserted
        UNION
        SELECT MaDonHang FROM deleted
    ) x ON dh.MaDonHang = x.MaDonHang
    LEFT JOIN (
        SELECT MaDonHang, SUM(ThanhTien) AS Tong
        FROM ChiTietDonHang
        GROUP BY MaDonHang
    ) ct ON dh.MaDonHang = ct.MaDonHang;
END;
GO

CREATE TRIGGER trg_CapNhatThanhToanDonHang
ON ThanhToan
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dh
    SET
        dh.TienDaThanhToan = ISNULL(tt.TongThu, 0),
        dh.TrangThaiDonHang = CASE
            WHEN ISNULL(tt.TongThu, 0) >= dh.TienCocYeuCau AND dh.TrangThaiDonHang IN (N'Chờ xác nhận', N'Chờ đặt cọc')
                THEN N'Đã đặt cọc'
            ELSE dh.TrangThaiDonHang
        END
    FROM DonHang dh
    INNER JOIN (
        SELECT MaDonHang FROM inserted
        UNION
        SELECT MaDonHang FROM deleted
    ) x ON dh.MaDonHang = x.MaDonHang
    LEFT JOIN (
        SELECT
            MaDonHang,
            SUM(CASE WHEN LoaiThanhToan = N'Hoàn tiền' THEN -SoTien ELSE SoTien END) AS TongThu
        FROM ThanhToan
        GROUP BY MaDonHang
    ) tt ON dh.MaDonHang = tt.MaDonHang;
END;
GO
