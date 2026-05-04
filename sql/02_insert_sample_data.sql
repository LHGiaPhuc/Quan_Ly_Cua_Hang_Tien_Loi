USE QuanLyCuaHangTienLoi;
GO

SET NOCOUNT ON;
GO

-- Sample data: VaiTro
INSERT INTO core.VaiTro (TenVaiTro)
VALUES
    (N'ADMIN'),
    (N'QUAN_LY'),
    (N'NHAN_VIEN');
GO

-- Sample data: NhanVien
INSERT INTO core.NhanVien (HoTen, NgaySinh, DienThoai, GioiTinh, Email, Luong, VaiTroID)
VALUES
    (N'Nguyen Van A', '1990-03-15', N'0900000001', N'Nam', N'admin@store.local', 15000000, 1),
    (N'Tran Thi B', '1995-07-22', N'0900000002', N'Nu', N'user@store.local', 8000000, 3);
GO

-- Sample data: TaiKhoan
INSERT INTO core.TaiKhoan (TenDangNhap, MatKhauHash, DangHoatDong, NhanVienID)
VALUES
    (N'admin', N'123', 1, 1),
    (N'user', N'123', 1, 2);
GO

-- Sample data: Login
INSERT INTO core.[Login] (TaiKhoanID, ThoiGianDangNhap, TrangThai, DiaChiIP, GhiChu)
VALUES
    (1, SYSDATETIME(), N'THANH_CONG', N'127.0.0.1', N'Dang nhap tai khoan admin'),
    (2, SYSDATETIME(), N'THANH_CONG', N'127.0.0.1', N'Dang nhap tai khoan user');
GO

-- Sample data: KhachHang
INSERT INTO core.KhachHang (HoTen, DienThoai, Email)
VALUES
    (N'Khach le', N'0000000000', NULL),
    (N'Le Thi Hoa', N'0911111111', N'hoa@example.com');
GO

-- Sample data: DanhMuc
INSERT INTO core.DanhMuc (TenDanhMuc)
VALUES
    (N'Do uong'),
    (N'Do an'),
    (N'Do gia dung'),
    (N'Khac');
GO

-- Sample data: Thue
INSERT INTO core.Thue (TenThue, PhanTramThue, MoTa, DangApDung)
VALUES
    (N'VAT 0%', 0, N'Khong tinh thue', 1),
    (N'VAT 8%', 8, N'Thue gia tri gia tang 8%', 1),
    (N'VAT 10%', 10, N'Thue gia tri gia tang 10%', 1);
GO

-- Sample data: SanPham
INSERT INTO core.SanPham (TenSanPham, DonViTinh, GiaBan, MaVach, DangBan, DanhMucID, ThueID)
VALUES
    (N'Nuoc suoi Lavie', N'Chai', 7000, N'SP001', 1, 1, 2),
    (N'Coca Cola', N'Lon', 10000, N'SP002', 1, 1, 2),
    (N'Mi Hao Hao', N'Goi', 5000, N'SP003', 1, 2, 2),
    (N'Banh mi sandwich', N'Goi', 15000, N'SP004', 1, 2, 2),
    (N'Khan giay', N'Goi', 12000, N'SP005', 1, 3, 2);
GO

-- Sample data: TonKho
INSERT INTO store.TonKho (SanPhamID, SoLuongTon, MucCanhBao)
VALUES
    (1, 100, 10),
    (2, 80, 10),
    (3, 200, 20),
    (4, 50, 10),
    (5, 60, 10);
GO

-- Sample data: HinhThucThanhToan
INSERT INTO core.HinhThucThanhToan (TenHinhThuc)
VALUES
    (N'TIEN_MAT'),
    (N'CHUYEN_KHOAN'),
    (N'THE');
GO

-- Sample data: HoaDon
INSERT INTO core.HoaDon (MaHoaDon, NhanVienID, KhachHangID, TongTienHang, TienGiam, TongThue, TongThanhToan)
VALUES
    (N'HD001', 1, 1, 17000, 0, 0, 17000);
GO

-- Sample data: ChiTietHoaDon
INSERT INTO core.ChiTietHoaDon (HoaDonID, SanPhamID, SoLuong, DonGia, ThanhTien)
VALUES
    (1, 1, 1, 7000, 7000),
    (1, 2, 1, 10000, 10000);
GO

-- Sample data: ThanhToan
INSERT INTO core.ThanhToan (HoaDonID, HinhThucThanhToanID, SoTien)
VALUES
    (1, 1, 17000);
GO
