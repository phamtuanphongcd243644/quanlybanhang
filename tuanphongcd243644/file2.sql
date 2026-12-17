USE QuanLyBanHangOrder_JOK;
GO

INSERT INTO VaiTro (TenVaiTro) VALUES
(N'Quản lý'),
(N'Nhân viên');

INSERT INTO NguoiDung (TenDangNhap, MatKhauHash, HoTen, SoDienThoai, Email, MaVaiTro, TrangThai) VALUES
('linhnv', 'hash_linh_123', N'Nguyễn Văn Linh', '0901000001', 'linh@jokauthentic.vn', 1, N'Hoạt động'),
('phongpt', 'hash_phong_123', N'Phạm Tuấn Phong', '0901000002', 'phong@jokauthentic.vn', 2, N'Hoạt động'),
('huynd', 'hash_huy_123', N'Nguyễn Đăng Huy', '0901000003', 'huy@jokauthentic.vn', 2, N'Hoạt động'),
('tunglh', 'hash_tung_123', N'Lương Hoàng Tùng', '0901000004', 'tung@jokauthentic.vn', 2, N'Hoạt động'),
('huyendt', 'hash_huyen_123', N'Đỗ Thu Huyền', '0901000005', 'huyen@jokauthentic.vn', 2, N'Hoạt động');

INSERT INTO KhachHang (HoTen, SoDienThoai, DiaChiNhanHang, ChieuCao, CanNang, SoDo, SizeThuongDung, GhiChuSoThich) VALUES
(N'Trần Minh Anh', '0912345678', N'Cầu Giấy, Hà Nội', 165.0, 52.0, N'84-62-90', 'M', N'Thích áo hoodie, màu đen/trắng'),
(N'Lê Hoàng Nam', '0923456789', N'Đống Đa, Hà Nội', 175.0, 70.0, N'96-80-95', 'L', N'Ưu tiên hàng Stussy, Nike'),
(N'Nguyễn Phương Thảo', '0934567890', N'Hai Bà Trưng, Hà Nội', 160.0, 48.0, N'82-60-88', 'S', N'Thích giày sneaker phối màu sáng'),
(N'Phạm Đức Huy', '0945678901', N'Quốc Oai, Hà Nội', 178.0, 75.0, N'100-84-98', 'XL', N'Hay order áo khoác form rộng');

INSERT INTO NhaCungCap (TenNCC, SoDienThoai, ThongTinLienHe, DiaChi) VALUES
(N'Store Nike US', '+1-800-806-6453', 'nike-us@supply.example', N'Oregon, USA'),
(N'SSENSE Canada', '+1-514-600-5818', 'orders@ssense.example', N'Montreal, Canada'),
(N'StockX Authentic', '+1-313-338-0000', 'support@stockx.example', N'Detroit, USA');

INSERT INTO DanhMuc (TenDanhMuc) VALUES
(N'Áo thun'),
(N'Áo khoác / Hoodie'),
(N'Giày Sneaker'),
(N'Phụ kiện');

INSERT INTO SanPham (MaSPCode, TenSanPham, ThuongHieu, MaDanhMuc, MaNCC, DuongDanThamKhao, MauSac, KichThuoc, BangSize, GiaNhapDuKien, GiaBan, SoLuongTon, TinhTrang) VALUES
('SP001', N'Nike Air Force 1 Low 07', 'Nike', 3, 1, 'https://nike.com/af1', N'Trắng', '42', N'EU 36-45', 2200000, 2900000, 0, N'Hàng đặt trước'),
('SP002', N'Stussy 8 Ball Hoodie', 'Stussy', 2, 2, 'https://stussy.com/8ball', N'Đen', 'L', N'S/M/L/XL', 2800000, 3800000, 0, N'Hàng đặt trước'),
('SP003', N'Essentials Fear of God Tee', 'FOG', 1, 2, 'https://fearofgod.com/tee', N'Be', 'M', N'XS-XL', 1100000, 1650000, 2, N'Còn hàng'),
('SP004', N'New Balance 550 White Grey', 'New Balance', 3, 3, 'https://newbalance.com/550', N'Trắng Xám', '38', N'EU 36-44', 2400000, 3200000, 0, N'Hàng đặt trước'),
('SP005', N'Mũ lưỡi trai MLB NY', 'MLB', 4, 3, 'https://mlb.com/ny', N'Xanh Navy', 'Free', N'Freesize', 550000, 850000, 0, N'Hết hàng');

INSERT INTO DonHang (MaDHCode, MaKhachHang, MaNhanVien, KenhTiepNhan, NgayDuKienHangVe, TongGiaTri, TienCocYeuCau, TienDaThanhToan, TrangThaiDonHang, GhiChu) VALUES
('DH001', 1, 2, 'Facebook', '2026-12-28', 1650000, 495000, 1650000, N'Hoàn thành', N'Khách đã nhận hàng'),
('DH002', 2, 3, 'Zalo', '2026-12-25', 3800000, 1140000, 1140000, N'Đang vận chuyển', N'Chờ hàng về kho Hà Nội'),
('DH003', 3, 4, 'Instagram', '2026-12-10', 3200000, 960000, 960000, N'Đã đặt nhà cung cấp', N'Đơn bị trễ dự kiến'),
('DH004', 4, 5, 'Facebook', '2026-12-30', 2900000, 870000, 0, N'Chờ đặt cọc', N'Đã báo giá qua mess');

INSERT INTO ChiTietDonHang (MaDonHang, MaSanPham, SoLuong, MauSac, KichThuoc, DonGiaBan, DonGiaNhapDuKien) VALUES
(1, 3, 1, N'Be', 'M', 1650000, 1100000),
(2, 2, 1, N'Đen', 'L', 3800000, 2800000),
(3, 4, 1, N'Trắng Xám', '38', 3200000, 2400000),
(4, 1, 1, N'Trắng', '42', 2900000, 2200000);

INSERT INTO DonDatNhaCungCap (MaDonHang, MaNCC, NgayDat, NgayNCCXacNhan, NgayDuKienVe, NgayHangVeThucTe, SoLuongDat, SoLuongDaNhan, SoLuongDaGiaoKhach, TrangThai, GhiChuSuCo) VALUES
(1, 2, '2026-12-01', '2026-12-02', '2026-12-10', '2026-12-09', 1, 1, 1, N'Đã hoàn thành', NULL),
(2, 2, '2026-12-12', '2026-12-13', '2026-12-25', NULL, 1, 0, 0, N'Đang vận chuyển', NULL),
(3, 3, '2026-12-01', NULL, '2026-12-10', NULL, 1, 0, 0, N'Đã đặt hàng', N'NCC chưa xác nhận, quá hạn dự kiến');

INSERT INTO ThanhToan (MaDonHang, LoaiThanhToan, SoTien, PhuongThuc, MaNguoiGhiNhan, GhiChu) VALUES
(1, N'Đặt cọc', 495000, N'Chuyển khoản', 2, N'Cọc 30%'),
(1, N'Thanh toán còn lại', 1155000, N'Chuyển khoản', 2, N'Thanh toán khi nhận hàng'),
(2, N'Đặt cọc', 1140000, N'Chuyển khoản', 3, N'Cọc 30%'),
(3, N'Đặt cọc', 960000, N'Tiền mặt', 4, N'Cọc 30%');

INSERT INTO ChiPhi (MaDonHang, LoaiChiPhi, SoTien, MaNguoiGhiNhan, MoTa) VALUES
(1, N'Nhập hàng', 1100000, 1, N'Tiền hàng DH001'),
(1, N'Vận chuyển quốc tế', 120000, 1, N'Phí ship US-VN DH001'),
(2, N'Nhập hàng', 2800000, 1, N'Tiền hàng DH002'),
(3, N'Nhập hàng', 2400000, 1, N'Tiền hàng DH003');

INSERT INTO LichSuThayDoi (TenBang, MaBanGhi, HanhDong, DuLieuTruoc, DuLieuSau, MaNguoiThucHien) VALUES
('DonHang', '1', N'THÊM', NULL, N'Tạo đơn DH001 tổng 1650000', 2),
('DonHang', '1', N'SỬA', N'TrangThai=Đang giao', N'TrangThai=Hoàn thành', 1),
('DonHang', '2', N'THÊM', NULL, N'Tạo đơn DH002 tổng 3800000', 3);
GO
