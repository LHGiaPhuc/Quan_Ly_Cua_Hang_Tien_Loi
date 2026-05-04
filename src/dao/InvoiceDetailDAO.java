package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import entity.InvoiceDetail;

public class InvoiceDetailDAO {
    private Connection connection;

    public InvoiceDetailDAO(Connection connection) {
        this.connection = connection;
    }

    public void addInvoiceDetail(InvoiceDetail detail) throws SQLException {
        String sql = """
                INSERT INTO core.ChiTietHoaDon (HoaDonID, SanPhamID, SoLuong, DonGia, ThanhTien)
                VALUES (?, ?, ?, ?, ?)
                """;
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            stmt.setInt(1, getInvoiceInternalId(detail.getInvoiceId()));
            stmt.setInt(2, getProductInternalId(detail.getProductName()));
            stmt.setInt(3, detail.getQuantity());
            stmt.setDouble(4, detail.getUnitPrice());
            stmt.setDouble(5, detail.getTotalPrice());
            stmt.executeUpdate();
        }
    }

    public List<InvoiceDetail> getDetailsByInvoiceId(String invoiceId) throws SQLException {
        List<InvoiceDetail> details = new ArrayList<>();
        String sql = """
                SELECT
                    hd.MaHoaDon,
                    sp.TenSanPham,
                    cthd.SoLuong,
                    CAST(cthd.DonGia AS float) AS DonGia,
                    CAST(cthd.ThanhTien AS float) AS ThanhTien
                FROM core.ChiTietHoaDon cthd
                INNER JOIN core.HoaDon hd ON hd.HoaDonID = cthd.HoaDonID
                INNER JOIN core.SanPham sp ON sp.SanPhamID = cthd.SanPhamID
                WHERE hd.MaHoaDon = ?
                ORDER BY cthd.ChiTietHoaDonID
                """;
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            stmt.setString(1, invoiceId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    InvoiceDetail detail = new InvoiceDetail();
                    detail.setInvoiceId(rs.getString("MaHoaDon"));
                    detail.setProductName(rs.getString("TenSanPham"));
                    detail.setQuantity(rs.getInt("SoLuong"));
                    detail.setUnitPrice(rs.getDouble("DonGia"));
                    detail.setTotalPrice(rs.getDouble("ThanhTien"));
                    details.add(detail);
                }
            }
        }
        return details;
    }

    public void deleteDetailsByInvoiceId(String invoiceId) throws SQLException {
        String sql = """
                DELETE cthd
                FROM core.ChiTietHoaDon cthd
                INNER JOIN core.HoaDon hd ON hd.HoaDonID = cthd.HoaDonID
                WHERE hd.MaHoaDon = ?
                """;
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            stmt.setString(1, invoiceId);
            stmt.executeUpdate();
        }
    }

    private int getInvoiceInternalId(String invoiceId) throws SQLException {
        String sql = "SELECT TOP 1 HoaDonID FROM core.HoaDon WHERE MaHoaDon = ?";
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            stmt.setString(1, invoiceId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        throw new SQLException("Khong tim thay hoa don: " + invoiceId);
    }

    private int getProductInternalId(String productName) throws SQLException {
        String sql = "SELECT TOP 1 SanPhamID FROM core.SanPham WHERE TenSanPham = ? ORDER BY SanPhamID";
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            stmt.setString(1, productName);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        throw new SQLException("Khong tim thay san pham: " + productName);
    }
}
