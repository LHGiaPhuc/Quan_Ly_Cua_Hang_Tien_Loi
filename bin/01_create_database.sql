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

-- Create schema
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'core')
    EXEC('CREATE SCHEMA core');
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'store')
    EXEC('CREATE SCHEMA store');
GO

-- Table: VaiTro
CREATE TABLE core.VaiTro (
    VaiTroID INT IDENTITY(1,1) PRIMARY KEY,
    TenVaiTro NVARCHAR(100) NOT NULL UNIQUE
);
GO

-- Table: NhanVien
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
    CONSTRAINT CK_NhanVien_GioiTinh CHECK (GioiTinh IS NULL OR GioiTinh IN (N'Nam', N'Nu')),
    CONSTRAINT CK_NhanVien_Luong CHECK (Luong >= 0),
    CONSTRAINT FK_NhanVien_VaiTro FOREIGN KEY (VaiTroID) REFERENCES core.VaiTro(VaiTroID)
);
GO

-- Table: TaiKhoan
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

-- Table: Login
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

-- Table: KhachHang
CREATE TABLE core.KhachHang (
    KhachHangID INT IDENTITY(1,1) PRIMARY KEY,
    HoTen NVARCHAR(150) NOT NULL,
    DienThoai NVARCHAR(20) NULL,
    Email NVARCHAR(150) NULL
);
GO

-- Table: DanhMuc
CREATE TABLE core.DanhMuc (
    DanhMucID INT IDENTITY(1,1) PRIMARY KEY,
    TenDanhMuc NVARCHAR(100) NOT NULL UNIQUE
);
GO

-- Table: Thue
CREATE TABLE core.Thue (
    ThueID INT IDENTITY(1,1) PRIMARY KEY,
    TenThue NVARCHAR(100) NOT NULL UNIQUE,
    PhanTramThue DECIMAL(5,2) NOT NULL,
    MoTa NVARCHAR(255) NULL,
    DangApDung BIT NOT NULL CONSTRAINT DF_Thue_DangApDung DEFAULT (1),
    CONSTRAINT CK_Thue_PhanTram CHECK (PhanTramThue >= 0 AND PhanTramThue <= 100)
);
GO

-- Table: SanPham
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

-- Table: TonKho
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

-- Table: PhieuDatHang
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

-- Table: ChiTietPhieuDatHang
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

-- Table: HoaDon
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

-- Table: ChiTietHoaDon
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

-- Table: HinhThucThanhToan
CREATE TABLE core.HinhThucThanhToan (
    HinhThucThanhToanID INT IDENTITY(1,1) PRIMARY KEY,
    TenHinhThuc NVARCHAR(100) NOT NULL UNIQUE
);
GO

-- Table: ThanhToan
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

-- Index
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
