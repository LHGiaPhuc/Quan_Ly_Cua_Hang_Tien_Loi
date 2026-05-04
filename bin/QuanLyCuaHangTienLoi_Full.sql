-- Tao database
USE master;
GO

IF DB_ID(N'QuanLyCuaHangTienLoi') IS NOT NULL
BEGIN
    ALTER DATABASE QuanLyCuaHangTienLoi SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE QuanLyCuaHangTienLoi;
END
GO

CREATE DATABASE QuanLyCuaHangTienLoi;
GO

USE QuanLyCuaHangTienLoi;
GO

SET NOCOUNT ON;
GO

-- Tao schema
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'core')
    EXEC('CREATE SCHEMA core');
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'store')
    EXEC('CREATE SCHEMA store');
GO

-- Bang vai tro
CREATE TABLE core.VaiTro (
    VaiTroID INT IDENTITY(1,1) PRIMARY KEY,
    TenVaiTro NVARCHAR(100) NOT NULL UNIQUE
);
GO

-- Bang nhan vien
CREATE TABLE core.NhanVien (
    NhanVienID INT IDENTITY(1,1) PRIMARY KEY,
    HoTen NVARCHAR(150) NOT NULL,
    NgaySinh DATE NULL,
    DienThoai NVARCHAR(20) NULL,
    GioiTinh NVARCHAR(10) NULL,
    Email NVARCHAR(150) NULL,
    Luong DECIMAL(18,2) NOT NULL CONSTRAINT DF_NhanVien_Luong DEFAULT (0),
    TrangThai NVARCHAR(50) NOT NULL CONSTRAINT DF_NhanVien_TrangThai DEFAULT N'HOAT_DONG',
    NgayTao DATETIME2(0) NOT NULL CONSTRAINT DF_NhanVien_NgayTao DEFAULT SYSDATETIME(),
    VaiTroID INT NOT NULL,
    CONSTRAINT CK_NhanVien_GioiTinh CHECK (GioiTinh IS NULL OR GioiTinh IN (N'Nam', N'Nữ')),
    CONSTRAINT CK_NhanVien_Luong CHECK (Luong >= 0),
    CONSTRAINT FK_NhanVien_VaiTro FOREIGN KEY (VaiTroID) REFERENCES core.VaiTro(VaiTroID)
);
GO

-- Bang tai khoan
CREATE TABLE core.TaiKhoan (
    TaiKhoanID INT IDENTITY(1,1) PRIMARY KEY,
    TenDangNhap NVARCHAR(100) NOT NULL UNIQUE,
    MatKhauHash NVARCHAR(255) NOT NULL,
    DangHoatDong BIT NOT NULL CONSTRAINT DF_TaiKhoan_DangHoatDong DEFAULT (1),
    NgayTao DATETIME2(0) NOT NULL CONSTRAINT DF_TaiKhoan_NgayTao DEFAULT SYSDATETIME(),
    NhanVienID INT NOT NULL UNIQUE,
    CONSTRAINT FK_TaiKhoan_NhanVien FOREIGN KEY (NhanVienID) REFERENCES core.NhanVien(NhanVienID)
);
GO

-- Bang lich su dang nhap
CREATE TABLE core.[Login] (
    LoginID INT IDENTITY(1,1) PRIMARY KEY,
    TaiKhoanID INT NOT NULL,
    ThoiGianDangNhap DATETIME2(0) NOT NULL CONSTRAINT DF_Login_ThoiGianDangNhap DEFAULT SYSDATETIME(),
    TrangThai NVARCHAR(30) NOT NULL CONSTRAINT DF_Login_TrangThai DEFAULT N'THANH_CONG',
    DiaChiIP NVARCHAR(50) NULL,
    GhiChu NVARCHAR(255) NULL,
    CONSTRAINT CK_Login_TrangThai CHECK (TrangThai IN (N'THANH_CONG', N'THAT_BAI')),
    CONSTRAINT FK_Login_TaiKhoan FOREIGN KEY (TaiKhoanID) REFERENCES core.TaiKhoan(TaiKhoanID) ON DELETE CASCADE
);
GO

-- Bang khach hang
CREATE TABLE core.KhachHang (
    KhachHangID INT IDENTITY(1,1) PRIMARY KEY,
    HoTen NVARCHAR(150) NOT NULL,
    DienThoai NVARCHAR(20) NULL,
    Email NVARCHAR(150) NULL
);
GO

-- Bang danh muc
CREATE TABLE core.DanhMuc (
    DanhMucID INT IDENTITY(1,1) PRIMARY KEY,
    TenDanhMuc NVARCHAR(100) NOT NULL UNIQUE
);
GO

-- Bang thue
CREATE TABLE core.Thue (
    ThueID INT IDENTITY(1,1) PRIMARY KEY,
    TenThue NVARCHAR(100) NOT NULL UNIQUE,
    PhanTramThue DECIMAL(5,2) NOT NULL,
    MoTa NVARCHAR(255) NULL,
    DangApDung BIT NOT NULL CONSTRAINT DF_Thue_DangApDung DEFAULT (1),
    CONSTRAINT CK_Thue_PhanTram CHECK (PhanTramThue >= 0 AND PhanTramThue <= 100)
);
GO

-- Bang san pham
CREATE TABLE core.SanPham (
    SanPhamID INT IDENTITY(1,1) PRIMARY KEY,
    TenSanPham NVARCHAR(150) NOT NULL,
    DonViTinh NVARCHAR(50) NOT NULL,
    GiaBan DECIMAL(18,2) NOT NULL,
    MaVach NVARCHAR(50) NULL,
    DangBan BIT NOT NULL CONSTRAINT DF_SanPham_DangBan DEFAULT (1),
    NgayTao DATETIME2(0) NOT NULL CONSTRAINT DF_SanPham_NgayTao DEFAULT SYSDATETIME(),
    DanhMucID INT NOT NULL,
    ThueID INT NULL,
    CONSTRAINT UQ_SanPham_MaVach UNIQUE (MaVach),
    CONSTRAINT CK_SanPham_GiaBan CHECK (GiaBan >= 0),
    CONSTRAINT FK_SanPham_DanhMuc FOREIGN KEY (DanhMucID) REFERENCES core.DanhMuc(DanhMucID),
    CONSTRAINT FK_SanPham_Thue FOREIGN KEY (ThueID) REFERENCES core.Thue(ThueID)
);
GO

-- Bang ton kho
CREATE TABLE store.TonKho (
    SanPhamID INT NOT NULL PRIMARY KEY,
    SoLuongTon INT NOT NULL CONSTRAINT DF_TonKho_SoLuongTon DEFAULT (0),
    MucCanhBao INT NOT NULL CONSTRAINT DF_TonKho_MucCanhBao DEFAULT (0),
    CapNhatLuc DATETIME2(0) NOT NULL CONSTRAINT DF_TonKho_CapNhatLuc DEFAULT SYSDATETIME(),
    CONSTRAINT CK_TonKho_SoLuongTon CHECK (SoLuongTon >= 0),
    CONSTRAINT CK_TonKho_MucCanhBao CHECK (MucCanhBao >= 0),
    CONSTRAINT FK_TonKho_SanPham FOREIGN KEY (SanPhamID) REFERENCES core.SanPham(SanPhamID)
);
GO

-- Bang phieu dat hang
CREATE TABLE core.PhieuDatHang (
    PhieuDatHangID INT IDENTITY(1,1) PRIMARY KEY,
    MaPhieuDatHang NVARCHAR(50) NOT NULL UNIQUE,
    NgayDat DATETIME2(0) NOT NULL CONSTRAINT DF_PhieuDatHang_NgayDat DEFAULT SYSDATETIME(),
    TongTienTamTinh DECIMAL(18,2) NOT NULL CONSTRAINT DF_PhieuDatHang_TongTienTamTinh DEFAULT (0),
    TrangThai NVARCHAR(50) NOT NULL CONSTRAINT DF_PhieuDatHang_TrangThai DEFAULT N'CHO_XU_LY',
    GhiChu NVARCHAR(255) NULL,
    NhanVienID INT NOT NULL,
    KhachHangID INT NULL,
    CONSTRAINT CK_PhieuDatHang_TongTienTamTinh CHECK (TongTienTamTinh >= 0),
    CONSTRAINT FK_PhieuDatHang_NhanVien FOREIGN KEY (NhanVienID) REFERENCES core.NhanVien(NhanVienID),
    CONSTRAINT FK_PhieuDatHang_KhachHang FOREIGN KEY (KhachHangID) REFERENCES core.KhachHang(KhachHangID)
);
GO

-- Bang chi tiet phieu dat hang
CREATE TABLE core.ChiTietPhieuDatHang (
    ChiTietPhieuDatHangID INT IDENTITY(1,1) PRIMARY KEY,
    PhieuDatHangID INT NOT NULL,
    SanPhamID INT NOT NULL,
    SoLuong INT NOT NULL,
    DonGiaDat DECIMAL(18,2) NOT NULL,
    ThanhTien DECIMAL(18,2) NOT NULL CONSTRAINT DF_ChiTietPhieuDatHang_ThanhTien DEFAULT (0),
    GhiChu NVARCHAR(255) NULL,
    CONSTRAINT CK_ChiTietPhieuDatHang_SoLuong CHECK (SoLuong > 0),
    CONSTRAINT CK_ChiTietPhieuDatHang_DonGiaDat CHECK (DonGiaDat >= 0),
    CONSTRAINT CK_ChiTietPhieuDatHang_ThanhTien CHECK (ThanhTien >= 0),
    CONSTRAINT FK_ChiTietPhieuDatHang_PhieuDatHang FOREIGN KEY (PhieuDatHangID) REFERENCES core.PhieuDatHang(PhieuDatHangID) ON DELETE CASCADE,
    CONSTRAINT FK_ChiTietPhieuDatHang_SanPham FOREIGN KEY (SanPhamID) REFERENCES core.SanPham(SanPhamID)
);
GO

-- Bang hoa don
CREATE TABLE core.HoaDon (
    HoaDonID INT IDENTITY(1,1) PRIMARY KEY,
    MaHoaDon NVARCHAR(50) NOT NULL UNIQUE,
    NgayLap DATETIME2(0) NOT NULL CONSTRAINT DF_HoaDon_NgayLap DEFAULT SYSDATETIME(),
    TongTienHang DECIMAL(18,2) NOT NULL CONSTRAINT DF_HoaDon_TongTienHang DEFAULT (0),
    TienGiam DECIMAL(18,2) NOT NULL CONSTRAINT DF_HoaDon_TienGiam DEFAULT (0),
    TongThue DECIMAL(18,2) NOT NULL CONSTRAINT DF_HoaDon_TongThue DEFAULT (0),
    TongThanhToan DECIMAL(18,2) NOT NULL CONSTRAINT DF_HoaDon_TongThanhToan DEFAULT (0),
    TrangThai NVARCHAR(50) NOT NULL CONSTRAINT DF_HoaDon_TrangThai DEFAULT N'DA_THANH_TOAN',
    NhanVienID INT NOT NULL,
    KhachHangID INT NULL,
    GhiChu NVARCHAR(255) NULL,
    CONSTRAINT CK_HoaDon_Tien CHECK (TongTienHang >= 0 AND TienGiam >= 0 AND TongThue >= 0 AND TongThanhToan >= 0),
    CONSTRAINT FK_HoaDon_NhanVien FOREIGN KEY (NhanVienID) REFERENCES core.NhanVien(NhanVienID),
    CONSTRAINT FK_HoaDon_KhachHang FOREIGN KEY (KhachHangID) REFERENCES core.KhachHang(KhachHangID)
);
GO

-- Bang chi tiet hoa don
CREATE TABLE core.ChiTietHoaDon (
    ChiTietHoaDonID INT IDENTITY(1,1) PRIMARY KEY,
    HoaDonID INT NOT NULL,
    SanPhamID INT NOT NULL,
    SoLuong INT NOT NULL,
    DonGia DECIMAL(18,2) NOT NULL,
    ThueSuat DECIMAL(5,2) NOT NULL CONSTRAINT DF_CTHD_ThueSuat DEFAULT (0),
    TienThue DECIMAL(18,2) NOT NULL CONSTRAINT DF_CTHD_TienThue DEFAULT (0),
    ThanhTien DECIMAL(18,2) NOT NULL CONSTRAINT DF_CTHD_ThanhTien DEFAULT (0),
    GhiChu NVARCHAR(255) NULL,
    CONSTRAINT CK_CTHD_SoLuong CHECK (SoLuong > 0),
    CONSTRAINT CK_CTHD_DonGia CHECK (DonGia >= 0),
    CONSTRAINT CK_CTHD_ThueSuat CHECK (ThueSuat >= 0 AND ThueSuat <= 100),
    CONSTRAINT CK_CTHD_TienThue CHECK (TienThue >= 0),
    CONSTRAINT CK_CTHD_ThanhTien CHECK (ThanhTien >= 0),
    CONSTRAINT FK_CTHD_HoaDon FOREIGN KEY (HoaDonID) REFERENCES core.HoaDon(HoaDonID) ON DELETE CASCADE,
    CONSTRAINT FK_CTHD_SanPham FOREIGN KEY (SanPhamID) REFERENCES core.SanPham(SanPhamID)
);
GO

-- Bang hinh thuc thanh toan
CREATE TABLE core.HinhThucThanhToan (
    HinhThucThanhToanID INT IDENTITY(1,1) PRIMARY KEY,
    TenHinhThuc NVARCHAR(100) NOT NULL UNIQUE
);
GO

-- Bang thanh toan
CREATE TABLE core.ThanhToan (
    ThanhToanID INT IDENTITY(1,1) PRIMARY KEY,
    HoaDonID INT NOT NULL,
    HinhThucThanhToanID INT NOT NULL,
    SoTien DECIMAL(18,2) NOT NULL,
    ThoiGian DATETIME2(0) NOT NULL CONSTRAINT DF_ThanhToan_ThoiGian DEFAULT SYSDATETIME(),
    CONSTRAINT CK_ThanhToan_SoTien CHECK (SoTien >= 0),
    CONSTRAINT FK_ThanhToan_HoaDon FOREIGN KEY (HoaDonID) REFERENCES core.HoaDon(HoaDonID) ON DELETE CASCADE,
    CONSTRAINT FK_ThanhToan_HinhThuc FOREIGN KEY (HinhThucThanhToanID) REFERENCES core.HinhThucThanhToan(HinhThucThanhToanID)
);
GO

-- Tao index
CREATE INDEX IX_NhanVien_VaiTroID ON core.NhanVien(VaiTroID);
GO

CREATE INDEX IX_TaiKhoan_NhanVienID ON core.TaiKhoan(NhanVienID);
GO

CREATE INDEX IX_Login_TaiKhoanID ON core.[Login](TaiKhoanID);
GO

CREATE INDEX IX_Login_ThoiGianDangNhap ON core.[Login](ThoiGianDangNhap);
GO

CREATE INDEX IX_SanPham_DanhMucID ON core.SanPham(DanhMucID);
GO

CREATE INDEX IX_SanPham_ThueID ON core.SanPham(ThueID);
GO

CREATE INDEX IX_PhieuDatHang_NgayDat ON core.PhieuDatHang(NgayDat);
GO

CREATE INDEX IX_HoaDon_NgayLap ON core.HoaDon(NgayLap);
GO

CREATE INDEX IX_CTHD_HoaDonID ON core.ChiTietHoaDon(HoaDonID);
GO

CREATE INDEX IX_CTHD_SanPhamID ON core.ChiTietHoaDon(SanPhamID);
GO

-- Them du lieu mau
INSERT INTO core.VaiTro (TenVaiTro)
VALUES
    (N'ADMIN'),
    (N'QUAN_LY'),
    (N'NHAN_VIEN');
GO

INSERT INTO core.NhanVien (HoTen, NgaySinh, DienThoai, GioiTinh, Email, Luong, VaiTroID)
VALUES
    (N'Nguyen Van A', '1990-03-15', N'0900000001', N'Nam', N'admin@store.local', 15000000, 1),
    (N'Tran Thi B', '1995-07-22', N'0900000002', N'Nữ', N'user@store.local', 8000000, 3);
GO

INSERT INTO core.TaiKhoan (TenDangNhap, MatKhauHash, DangHoatDong, NhanVienID)
VALUES
    (N'admin', N'123', 1, 1),
    (N'user', N'123', 1, 2);
GO

INSERT INTO core.[Login] (TaiKhoanID, ThoiGianDangNhap, TrangThai, DiaChiIP, GhiChu)
VALUES
    (1, SYSDATETIME(), N'THANH_CONG', N'127.0.0.1', N'Dang nhap tai khoan admin'),
    (2, SYSDATETIME(), N'THANH_CONG', N'127.0.0.1', N'Dang nhap tai khoan user');
GO

INSERT INTO core.KhachHang (HoTen, DienThoai, Email)
VALUES
    (N'Khach le', N'0000000000', NULL),
    (N'Le Thi Hoa', N'0911111111', N'hoa@example.com');
GO

INSERT INTO core.DanhMuc (TenDanhMuc)
VALUES
    (N'Đồ uống'),
    (N'Đồ ăn'),
    (N'Đồ gia dụng'),
    (N'Khac');
GO

INSERT INTO core.Thue (TenThue, PhanTramThue, MoTa, DangApDung)
VALUES
    (N'VAT 0%', 0, N'Khong tinh thue', 1),
    (N'VAT 8%', 8, N'Thue gia tri gia tang 8%', 1),
    (N'VAT 10%', 10, N'Thue gia tri gia tang 10%', 1);
GO

INSERT INTO core.SanPham (TenSanPham, DonViTinh, GiaBan, MaVach, DangBan, DanhMucID, ThueID)
VALUES
    (N'Nuoc suoi Lavie', N'Chai', 7000, N'SP001', 1, 1, 2),
    (N'Coca Cola', N'Lon', 10000, N'SP002', 1, 1, 2),
    (N'Mi Hao Hao', N'Goi', 5000, N'SP003', 1, 2, 2),
    (N'Banh mi sandwich', N'Goi', 15000, N'SP004', 1, 2, 2),
    (N'Khan giay', N'Goi', 12000, N'SP005', 1, 3, 2);
GO

INSERT INTO store.TonKho (SanPhamID, SoLuongTon, MucCanhBao)
VALUES
    (1, 100, 10),
    (2, 80, 10),
    (3, 200, 20),
    (4, 50, 10),
    (5, 60, 10);
GO

INSERT INTO core.HinhThucThanhToan (TenHinhThuc)
VALUES
    (N'TIEN_MAT'),
    (N'CHUYEN_KHOAN'),
    (N'THE');
GO

INSERT INTO core.HoaDon (MaHoaDon, NhanVienID, KhachHangID, TongTienHang, TienGiam, TongThue, TongThanhToan)
VALUES
    (N'HD001', 1, 1, 17000, 0, 0, 17000);
GO

INSERT INTO core.ChiTietHoaDon (HoaDonID, SanPhamID, SoLuong, DonGia, ThanhTien)
VALUES
    (1, 1, 1, 7000, 7000),
    (1, 2, 1, 10000, 10000);
GO

INSERT INTO core.ThanhToan (HoaDonID, HinhThucThanhToanID, SoTien)
VALUES
    (1, 1, 17000);
GO

-- Kiem tra du lieu
SELECT * FROM core.VaiTro;
SELECT * FROM core.NhanVien;
SELECT * FROM core.TaiKhoan;
SELECT * FROM core.DanhMuc;
SELECT * FROM core.SanPham;
SELECT * FROM store.TonKho;
SELECT * FROM core.HoaDon;
SELECT * FROM core.ChiTietHoaDon;
GO
