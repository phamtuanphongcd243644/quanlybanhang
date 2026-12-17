CREATE DATABASE QuanLyBanHangOrder_JOK;
GO
USE QuanLyBanHangOrder_JOK;
GO

CREATE TABLE VaiTro (
    MaVaiTro INT IDENTITY(1,1) PRIMARY KEY,
    TenVaiTro NVARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE NguoiDung (
    MaNguoiDung INT IDENTITY(1,1) PRIMARY KEY,
    TenDangNhap VARCHAR(50) NOT NULL UNIQUE,
    MatKhauHash VARCHAR(255) NOT NULL,
    HoTen NVARCHAR(100) NOT NULL,
    SoDienThoai VARCHAR(15) NOT NULL UNIQUE,
    Email VARCHAR(100) NULL,
    MaVaiTro INT NOT NULL,
    TrangThai NVARCHAR(20) NOT NULL DEFAULT N'Hoạt động',
    NgayTao DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_NguoiDung_VaiTro FOREIGN KEY (MaVaiTro) REFERENCES VaiTro(MaVaiTro),
    CONSTRAINT CK_NguoiDung_TrangThai CHECK (TrangThai IN (N'Hoạt động', N'Khóa'))
);

CREATE TABLE KhachHang (
    MaKhachHang INT IDENTITY(1,1) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    SoDienThoai VARCHAR(15) NOT NULL UNIQUE,
    DiaChiNhanHang NVARCHAR(255) NULL,
    ChieuCao DECIMAL(5,2) NULL,
    CanNang DECIMAL(5,2) NULL,
    SoDo NVARCHAR(100) NULL,
    SizeThuongDung VARCHAR(20) NULL,
    GhiChuSoThich NVARCHAR(500) NULL,
    NgayTao DATETIME NOT NULL DEFAULT GETDATE()
);

CREATE TABLE NhaCungCap (
    MaNCC INT IDENTITY(1,1) PRIMARY KEY,
    TenNCC NVARCHAR(150) NOT NULL,
    SoDienThoai VARCHAR(20) NULL,
    ThongTinLienHe NVARCHAR(255) NULL,
    DiaChi NVARCHAR(255) NULL
);

CREATE TABLE DanhMuc (
    MaDanhMuc INT IDENTITY(1,1) PRIMARY KEY,
    TenDanhMuc NVARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE SanPham (
    MaSanPham INT IDENTITY(1,1) PRIMARY KEY,
    MaSPCode VARCHAR(30) NOT NULL UNIQUE,
    TenSanPham NVARCHAR(200) NOT NULL,
    ThuongHieu NVARCHAR(100) NULL,
    MaDanhMuc INT NOT NULL,
    MaNCC INT NULL,
    DuongDanThamKhao NVARCHAR(500) NULL,
    MauSac NVARCHAR(50) NULL,
    KichThuoc VARCHAR(20) NULL,
    BangSize NVARCHAR(500) NULL,
    GiaNhapDuKien DECIMAL(18,2) NOT NULL DEFAULT 0,
    GiaBan DECIMAL(18,2) NOT NULL DEFAULT 0,
    SoLuongTon INT NOT NULL DEFAULT 0,
    TinhTrang NVARCHAR(30) NOT NULL DEFAULT N'Hàng đặt trước',
    CONSTRAINT FK_SanPham_DanhMuc FOREIGN KEY (MaDanhMuc) REFERENCES DanhMuc(MaDanhMuc),
    CONSTRAINT FK_SanPham_NCC FOREIGN KEY (MaNCC) REFERENCES NhaCungCap(MaNCC),
    CONSTRAINT CK_SanPham_Gia CHECK (GiaNhapDuKien >= 0 AND GiaBan >= 0),
    CONSTRAINT CK_SanPham_SoLuong CHECK (SoLuongTon >= 0),
    CONSTRAINT CK_SanPham_TinhTrang CHECK (TinhTrang IN (N'Còn hàng', N'Hết hàng', N'Hàng đặt trước'))
);

CREATE TABLE DonHang (
    MaDonHang INT IDENTITY(1,1) PRIMARY KEY,
    MaDHCode VARCHAR(30) NOT NULL UNIQUE,
    MaKhachHang INT NOT NULL,
    MaNhanVien INT NOT NULL,
    KenhTiepNhan NVARCHAR(50) NULL,
    NgayTao DATETIME NOT NULL DEFAULT GETDATE(),
    NgayDuKienHangVe DATE NULL,
    TongGiaTri DECIMAL(18,2) NOT NULL DEFAULT 0,
    TienCocYeuCau DECIMAL(18,2) NOT NULL DEFAULT 0,
    TienDaThanhToan DECIMAL(18,2) NOT NULL DEFAULT 0,
    TienConPhaiThu AS (TongGiaTri - TienDaThanhToan) PERSISTED,
    TrangThaiDonHang NVARCHAR(50) NOT NULL DEFAULT N'Chờ xác nhận',
    GhiChu NVARCHAR(500) NULL,
    CONSTRAINT FK_DonHang_KhachHang FOREIGN KEY (MaKhachHang) REFERENCES KhachHang(MaKhachHang),
    CONSTRAINT FK_DonHang_NhanVien FOREIGN KEY (MaNhanVien) REFERENCES NguoiDung(MaNguoiDung),
    CONSTRAINT CK_DonHang_Tien CHECK (TongGiaTri >= 0 AND TienCocYeuCau >= 0 AND TienDaThanhToan >= 0),
    CONSTRAINT CK_DonHang_TrangThai CHECK (TrangThaiDonHang IN (
        N'Chờ xác nhận', N'Chờ đặt cọc', N'Đã đặt cọc', N'Đã đặt nhà cung cấp',
        N'Đang vận chuyển', N'Hàng đã về', N'Đang giao', N'Hoàn thành', N'Hủy', N'Hoàn tiền'
    ))
);

CREATE TABLE ChiTietDonHang (
    MaCTDH INT IDENTITY(1,1) PRIMARY KEY,
    MaDonHang INT NOT NULL,
    MaSanPham INT NOT NULL,
    SoLuong INT NOT NULL,
    MauSac NVARCHAR(50) NULL,
    KichThuoc VARCHAR(20) NULL,
    DonGiaBan DECIMAL(18,2) NOT NULL,
    DonGiaNhapDuKien DECIMAL(18,2) NOT NULL DEFAULT 0,
    ThanhTien AS (SoLuong * DonGiaBan) PERSISTED,
    CONSTRAINT FK_CTDH_DonHang FOREIGN KEY (MaDonHang) REFERENCES DonHang(MaDonHang),
    CONSTRAINT FK_CTDH_SanPham FOREIGN KEY (MaSanPham) REFERENCES SanPham(MaSanPham),
    CONSTRAINT CK_CTDH_SoLuong CHECK (SoLuong > 0),
    CONSTRAINT CK_CTDH_Gia CHECK (DonGiaBan >= 0 AND DonGiaNhapDuKien >= 0)
);

CREATE TABLE DonDatNhaCungCap (
    MaDonNCC INT IDENTITY(1,1) PRIMARY KEY,
    MaDonHang INT NOT NULL,
    MaNCC INT NOT NULL,
    NgayDat DATETIME NOT NULL DEFAULT GETDATE(),
    NgayNCCXacNhan DATETIME NULL,
    NgayDuKienVe DATE NULL,
    NgayHangVeThucTe DATETIME NULL,
    SoLuongDat INT NOT NULL,
    SoLuongDaNhan INT NOT NULL DEFAULT 0,
    SoLuongDaGiaoKhach INT NOT NULL DEFAULT 0,
    TrangThai NVARCHAR(50) NOT NULL DEFAULT N'Chờ đặt nhà cung cấp',
    GhiChuSuCo NVARCHAR(500) NULL,
    CONSTRAINT FK_DonNCC_DonHang FOREIGN KEY (MaDonHang) REFERENCES DonHang(MaDonHang),
    CONSTRAINT FK_DonNCC_NCC FOREIGN KEY (MaNCC) REFERENCES NhaCungCap(MaNCC),
    CONSTRAINT CK_DonNCC_SoLuong CHECK (SoLuongDat > 0 AND SoLuongDaNhan >= 0 AND SoLuongDaGiaoKhach >= 0),
    CONSTRAINT CK_DonNCC_TrangThai CHECK (TrangThai IN (
        N'Chờ đặt nhà cung cấp', N'Đã đặt hàng', N'Nhà cung cấp xác nhận',
        N'Đang vận chuyển', N'Hàng đã về shop', N'Sai mẫu/Lỗi/Thiếu hàng', N'Đã hoàn thành'
    ))
);

CREATE TABLE ThanhToan (
    MaThanhToan INT IDENTITY(1,1) PRIMARY KEY,
    MaDonHang INT NOT NULL,
    LoaiThanhToan NVARCHAR(30) NOT NULL,
    SoTien DECIMAL(18,2) NOT NULL,
    PhuongThuc NVARCHAR(50) NULL,
    NgayThanhToan DATETIME NOT NULL DEFAULT GETDATE(),
    MaNguoiGhiNhan INT NOT NULL,
    GhiChu NVARCHAR(255) NULL,
    CONSTRAINT FK_ThanhToan_DonHang FOREIGN KEY (MaDonHang) REFERENCES DonHang(MaDonHang),
    CONSTRAINT FK_ThanhToan_NguoiDung FOREIGN KEY (MaNguoiGhiNhan) REFERENCES NguoiDung(MaNguoiDung),
    CONSTRAINT CK_ThanhToan_SoTien CHECK (SoTien > 0),
    CONSTRAINT CK_ThanhToan_Loai CHECK (LoaiThanhToan IN (N'Đặt cọc', N'Thanh toán còn lại', N'Hoàn tiền'))
);

CREATE TABLE ChiPhi (
    MaChiPhi INT IDENTITY(1,1) PRIMARY KEY,
    MaDonHang INT NULL,
    LoaiChiPhi NVARCHAR(100) NOT NULL,
    SoTien DECIMAL(18,2) NOT NULL,
    NgayChi DATETIME NOT NULL DEFAULT GETDATE(),
    MaNguoiGhiNhan INT NOT NULL,
    MoTa NVARCHAR(255) NULL,
    CONSTRAINT FK_ChiPhi_DonHang FOREIGN KEY (MaDonHang) REFERENCES DonHang(MaDonHang),
    CONSTRAINT FK_ChiPhi_NguoiDung FOREIGN KEY (MaNguoiGhiNhan) REFERENCES NguoiDung(MaNguoiDung),
    CONSTRAINT CK_ChiPhi_SoTien CHECK (SoTien > 0)
);

CREATE TABLE LichSuThayDoi (
    MaLichSu INT IDENTITY(1,1) PRIMARY KEY,
    TenBang NVARCHAR(100) NOT NULL,
    MaBanGhi NVARCHAR(50) NOT NULL,
    HanhDong NVARCHAR(20) NOT NULL,
    DuLieuTruoc NVARCHAR(MAX) NULL,
    DuLieuSau NVARCHAR(MAX) NULL,
    MaNguoiThucHien INT NOT NULL,
    ThoiGianThucHien DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_LichSu_NguoiDung FOREIGN KEY (MaNguoiThucHien) REFERENCES NguoiDung(MaNguoiDung),
    CONSTRAINT CK_LichSu_HanhDong CHECK (HanhDong IN (N'THÊM', N'SỬA', N'XÓA', N'ĐĂNG NHẬP'))
);
GO
