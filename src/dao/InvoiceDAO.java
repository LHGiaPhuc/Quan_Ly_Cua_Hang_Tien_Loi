package dao;

import entity.Invoice;
import entity.InvoiceDetail;

import java.io.BufferedWriter;
import java.io.File;
import java.io.FileWriter;
import java.io.IOException;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;

public class InvoiceDAO {
    private Connection connection;
    private InvoiceDetailDAO invoiceDetailDAO;

    public InvoiceDAO(Connection connection) {
        this.connection = connection;
        this.invoiceDetailDAO = new InvoiceDetailDAO(connection);
    }

    public void addInvoice(Invoice invoice) throws SQLException {
        String sql = """
                INSERT INTO core.HoaDon
                    (MaHoaDon, NhanVienID, TongTienHang, TienGiam, TongThue, TongThanhToan)
                VALUES (?, ?, ?, 0, 0, ?)
                """;
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            stmt.setString(1, invoice.getInvoiceId());
            stmt.setInt(2, getDefaultEmployeeId());
            stmt.setDouble(3, invoice.getTotalAmount());
            stmt.setDouble(4, invoice.getTotalAmount());
            stmt.executeUpdate();
        }
    }

    public List<Invoice> getAllInvoices() throws SQLException {
        List<Invoice> invoices = new ArrayList<>();
        String sql = """
                SELECT MaHoaDon, NgayLap, TongThanhToan
                FROM core.HoaDon
                ORDER BY NgayLap DESC
                """;
        try (Statement stmt = connection.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                invoices.add(mapInvoice(rs));
            }
        }
        return invoices;
    }

    public Invoice getInvoiceById(String invoiceId) throws SQLException {
        String sql = """
                SELECT MaHoaDon, NgayLap, TongThanhToan
                FROM core.HoaDon
                WHERE MaHoaDon = ?
                """;
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            stmt.setString(1, invoiceId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapInvoice(rs);
                }
            }
        }
        return null;
    }

    public List<Invoice> getInvoicesByDate(String date) throws SQLException {
        List<Invoice> invoices = new ArrayList<>();
        String sql = """
                SELECT MaHoaDon, NgayLap, TongThanhToan
                FROM core.HoaDon
                WHERE CAST(NgayLap AS date) = ?
                ORDER BY NgayLap DESC
                """;
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            stmt.setDate(1, Date.valueOf(parseDate(date)));
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    invoices.add(mapInvoice(rs));
                }
            }
        }
        return invoices;
    }

    public List<Invoice> getInvoicesByMonth(int month) throws SQLException {
        List<Invoice> invoices = new ArrayList<>();
        String sql = """
                SELECT MaHoaDon, NgayLap, TongThanhToan
                FROM core.HoaDon
                WHERE MONTH(NgayLap) = ?
                ORDER BY NgayLap DESC
                """;
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            stmt.setInt(1, month);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    invoices.add(mapInvoice(rs));
                }
            }
        }
        return invoices;
    }

    public List<Invoice> getInvoicesByYear(int year) throws SQLException {
        List<Invoice> invoices = new ArrayList<>();
        String sql = """
                SELECT MaHoaDon, NgayLap, TongThanhToan
                FROM core.HoaDon
                WHERE YEAR(NgayLap) = ?
                ORDER BY NgayLap DESC
                """;
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            stmt.setInt(1, year);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    invoices.add(mapInvoice(rs));
                }
            }
        }
        return invoices;
    }

    public List<Invoice> getInvoicesByMonthYear(int month, int year) throws SQLException {
        List<Invoice> invoices = new ArrayList<>();
        String sql = """
                SELECT MaHoaDon, NgayLap, TongThanhToan
                FROM core.HoaDon
                WHERE MONTH(NgayLap) = ? AND YEAR(NgayLap) = ?
                ORDER BY NgayLap DESC
                """;
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            stmt.setInt(1, month);
            stmt.setInt(2, year);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    invoices.add(mapInvoice(rs));
                }
            }
        }
        return invoices;
    }

    public void saveToFile(String fileName, List<Invoice> invoices) throws IOException {
        String currentDir = System.getProperty("user.dir");
        String filePath = currentDir + File.separator + fileName;
        File file = new File(filePath);

        try (BufferedWriter bufferedWriter = new BufferedWriter(new FileWriter(file))) {
            bufferedWriter.write("InvoiceId,InvoiceDate,TotalAmount");
            bufferedWriter.newLine();

            for (Invoice invoice : invoices) {
                String invoiceRow = String.format("%s,%s,%.2f",
                        invoice.getInvoiceId(),
                        invoice.getInvoiceDate(),
                        invoice.getTotalAmount());
                bufferedWriter.write(invoiceRow);
                bufferedWriter.newLine();

                bufferedWriter.write("Details: ProductName,Quantity,UnitPrice,TotalPrice");
                bufferedWriter.newLine();

                List<InvoiceDetail> details = invoiceDetailDAO.getDetailsByInvoiceId(invoice.getInvoiceId());
                for (InvoiceDetail detail : details) {
                    String detailRow = String.format("%s,%d,%.2f,%.2f",
                            detail.getProductName(),
                            detail.getQuantity(),
                            detail.getUnitPrice(),
                            detail.getTotalPrice());
                    bufferedWriter.write(detailRow);
                    bufferedWriter.newLine();
                }
                bufferedWriter.newLine();
            }
            System.out.println("Saved invoices to: " + filePath);
        } catch (SQLException e) {
            throw new IOException("Error retrieving invoice details: " + e.getMessage());
        } catch (IOException e) {
            throw new IOException("Error writing to file: " + e.getMessage());
        }
    }

    private Invoice mapInvoice(ResultSet rs) throws SQLException {
        Invoice invoice = new Invoice();
        Timestamp timestamp = rs.getTimestamp("NgayLap");
        LocalDateTime dateTime = timestamp == null ? LocalDateTime.now() : timestamp.toLocalDateTime();
        invoice.setInvoiceId(rs.getString("MaHoaDon"));
        invoice.setInvoiceDate(dateTime.format(DateTimeFormatter.ofPattern("dd/MM/yyyy")));
        invoice.setTotalAmount(rs.getDouble("TongThanhToan"));
        return invoice;
    }

    private LocalDate parseDate(String date) {
        return LocalDate.parse(date, DateTimeFormatter.ofPattern("dd/MM/yyyy"));
    }

    private int getDefaultEmployeeId() throws SQLException {
        String sql = "SELECT TOP 1 NhanVienID FROM core.NhanVien ORDER BY NhanVienID";
        try (Statement stmt = connection.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        }
        throw new SQLException("Chua co nhan vien trong CSDL de lap hoa don.");
    }
}
