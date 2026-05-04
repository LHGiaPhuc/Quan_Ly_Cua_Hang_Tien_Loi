package dao;

import java.io.BufferedWriter;
import java.io.File;
import java.io.FileWriter;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import entity.Product;

public class ProductDAO {
    private Connection connection;

    public ProductDAO(Connection connection) {
        this.connection = connection;
    }

    public void addProduct(Product product) throws SQLException {
        String sql = """
                INSERT INTO core.SanPham (TenSanPham, DonViTinh, GiaBan, MaVach, DangBan, DanhMucID)
                VALUES (?, N'Cai', ?, ?, 1, ?)
                """;
        try (PreparedStatement stmt = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            stmt.setString(1, product.getProductName());
            stmt.setDouble(2, product.getPrice());
            stmt.setString(3, product.getProductId());
            stmt.setInt(4, getCategoryId(product.getProductType()));
            stmt.executeUpdate();

            int productId = getGeneratedId(stmt);
            upsertInventory(productId, product.getQuantity());
        }
    }

    public List<Product> getAllProducts() throws SQLException {
        List<Product> products = new ArrayList<>();
        String sql = """
                SELECT
                    ISNULL(NULLIF(sp.MaVach, ''), 'SP' + RIGHT('000' + CAST(sp.SanPhamID AS varchar(10)), 3)) AS product_id,
                    sp.TenSanPham AS product_name,
                    CAST(ISNULL(tk.SoLuongTon, 0) AS int) AS quantity,
                    ISNULL(dm.TenDanhMuc, N'Khac') AS product_type,
                    CAST(sp.GiaBan AS float) AS price
                FROM core.SanPham sp
                LEFT JOIN store.TonKho tk ON tk.SanPhamID = sp.SanPhamID
                LEFT JOIN core.DanhMuc dm ON dm.DanhMucID = sp.DanhMucID
                WHERE sp.DangBan = 1
                ORDER BY sp.SanPhamID
                """;
        try (PreparedStatement stmt = connection.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                products.add(mapProduct(rs));
            }
        }
        return products;
    }

    public Product getProductById(String productId) throws SQLException {
        String sql = """
                SELECT
                    ISNULL(NULLIF(sp.MaVach, ''), 'SP' + RIGHT('000' + CAST(sp.SanPhamID AS varchar(10)), 3)) AS product_id,
                    sp.TenSanPham AS product_name,
                    CAST(ISNULL(tk.SoLuongTon, 0) AS int) AS quantity,
                    ISNULL(dm.TenDanhMuc, N'Khac') AS product_type,
                    CAST(sp.GiaBan AS float) AS price
                FROM core.SanPham sp
                LEFT JOIN store.TonKho tk ON tk.SanPhamID = sp.SanPhamID
                LEFT JOIN core.DanhMuc dm ON dm.DanhMucID = sp.DanhMucID
                WHERE sp.DangBan = 1
                  AND (
                        sp.MaVach = ?
                        OR sp.TenSanPham = ?
                        OR CAST(sp.SanPhamID AS varchar(20)) = ?
                        OR 'SP' + RIGHT('000' + CAST(sp.SanPhamID AS varchar(10)), 3) = ?
                  )
                """;
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            String key = productId == null ? "" : productId.trim();
            stmt.setString(1, key);
            stmt.setString(2, key);
            stmt.setString(3, key);
            stmt.setString(4, key);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapProduct(rs);
                }
            }
        }
        return null;
    }

    public void updateProduct(Product product) throws SQLException {
        int sanPhamId = getProductInternalId(product.getProductId());
        if (sanPhamId <= 0) {
            sanPhamId = getProductInternalId(product.getProductName());
        }
        if (sanPhamId <= 0) {
            throw new SQLException("Khong tim thay san pham: " + product.getProductId());
        }

        String sql = """
                UPDATE core.SanPham
                SET TenSanPham = ?, GiaBan = ?, MaVach = ?, DanhMucID = ?
                WHERE SanPhamID = ?
                """;
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            stmt.setString(1, product.getProductName());
            stmt.setDouble(2, product.getPrice());
            stmt.setString(3, product.getProductId());
            stmt.setInt(4, getCategoryId(product.getProductType()));
            stmt.setInt(5, sanPhamId);
            stmt.executeUpdate();
        }
        upsertInventory(sanPhamId, product.getQuantity());
    }

    public void deleteProduct(String productId) throws SQLException {
        int sanPhamId = getProductInternalId(productId);
        if (sanPhamId <= 0) {
            return;
        }
        try (PreparedStatement tonKhoStmt = connection.prepareStatement("DELETE FROM store.TonKho WHERE SanPhamID = ?");
             PreparedStatement sanPhamStmt = connection.prepareStatement("DELETE FROM core.SanPham WHERE SanPhamID = ?")) {
            tonKhoStmt.setInt(1, sanPhamId);
            tonKhoStmt.executeUpdate();
            sanPhamStmt.setInt(1, sanPhamId);
            sanPhamStmt.executeUpdate();
        }
    }

    public void deleteAllProducts() throws SQLException {
        try (PreparedStatement tonKhoStmt = connection.prepareStatement("DELETE FROM store.TonKho");
             PreparedStatement sanPhamStmt = connection.prepareStatement("DELETE FROM core.SanPham")) {
            tonKhoStmt.executeUpdate();
            sanPhamStmt.executeUpdate();
        }
    }

    public List<Product> searchProducts(String productId, String productName, String productType) throws SQLException {
        List<Product> products = new ArrayList<>();
        StringBuilder sql = new StringBuilder("""
                SELECT
                    ISNULL(NULLIF(sp.MaVach, ''), 'SP' + RIGHT('000' + CAST(sp.SanPhamID AS varchar(10)), 3)) AS product_id,
                    sp.TenSanPham AS product_name,
                    CAST(ISNULL(tk.SoLuongTon, 0) AS int) AS quantity,
                    ISNULL(dm.TenDanhMuc, N'Khac') AS product_type,
                    CAST(sp.GiaBan AS float) AS price
                FROM core.SanPham sp
                LEFT JOIN store.TonKho tk ON tk.SanPhamID = sp.SanPhamID
                LEFT JOIN core.DanhMuc dm ON dm.DanhMucID = sp.DanhMucID
                WHERE sp.DangBan = 1
                """);
        List<String> params = new ArrayList<>();

        if (!productId.isEmpty()) {
            sql.append(" AND (sp.MaVach = ? OR CAST(sp.SanPhamID AS varchar(20)) = ? OR 'SP' + RIGHT('000' + CAST(sp.SanPhamID AS varchar(10)), 3) = ?)");
            params.add(productId);
            params.add(productId);
            params.add(productId);
        }
        if (!productName.isEmpty()) {
            sql.append(" AND sp.TenSanPham LIKE ?");
            params.add("%" + productName + "%");
        }
        if (!productType.isEmpty()) {
            sql.append(" AND dm.TenDanhMuc = ?");
            params.add(productType);
        }

        sql.append(" ORDER BY sp.SanPhamID");

        try (PreparedStatement stmt = connection.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                stmt.setString(i + 1, params.get(i));
            }
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    products.add(mapProduct(rs));
                }
            }
        }
        return products;
    }

    public void saveToFile(String fileName) throws IOException {
        String currentDir = System.getProperty("user.dir");
        String filePath = currentDir + File.separator + fileName;
        File file = new File(filePath);

        try (BufferedWriter bufferedWriter = new BufferedWriter(new FileWriter(file))) {
            bufferedWriter.write("ProductId,ProductName,Quantity,ProductType,Price");
            bufferedWriter.newLine();

            List<Product> products = getAllProducts();
            for (Product prod : products) {
                String row = prod.getProductId() + "," +
                             prod.getProductName() + "," +
                             prod.getQuantity() + "," +
                             prod.getProductType() + "," +
                             prod.getPrice();
                bufferedWriter.write(row);
                bufferedWriter.newLine();
            }
        } catch (IOException e) {
            throw new IOException("Error writing to file: " + e.getMessage());
        } catch (SQLException e) {
            throw new IOException("Error retrieving product data: " + e.getMessage());
        }
    }

    private Product mapProduct(ResultSet rs) throws SQLException {
        Product product = new Product();
        product.setProductId(rs.getString("product_id"));
        product.setProductName(rs.getString("product_name"));
        product.setQuantity(rs.getInt("quantity"));
        product.setProductType(rs.getString("product_type"));
        product.setPrice(rs.getDouble("price"));
        return product;
    }

    private int getGeneratedId(PreparedStatement stmt) throws SQLException {
        try (ResultSet rs = stmt.getGeneratedKeys()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        }
        throw new SQLException("Khong lay duoc ma san pham vua them.");
    }

    private int getProductInternalId(String key) throws SQLException {
        String sql = """
                SELECT TOP 1 SanPhamID
                FROM core.SanPham
                WHERE MaVach = ?
                   OR TenSanPham = ?
                   OR CAST(SanPhamID AS varchar(20)) = ?
                   OR 'SP' + RIGHT('000' + CAST(SanPhamID AS varchar(10)), 3) = ?
                """;
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            String value = key == null ? "" : key.trim();
            stmt.setString(1, value);
            stmt.setString(2, value);
            stmt.setString(3, value);
            stmt.setString(4, value);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return -1;
    }

    private int getCategoryId(String categoryName) throws SQLException {
        String name = categoryName == null || categoryName.trim().isEmpty() ? "Khac" : categoryName.trim();
        String findSql = "SELECT TOP 1 DanhMucID FROM core.DanhMuc WHERE TenDanhMuc = ?";
        try (PreparedStatement stmt = connection.prepareStatement(findSql)) {
            stmt.setString(1, name);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }

        String insertSql = "INSERT INTO core.DanhMuc (TenDanhMuc) VALUES (?)";
        try (PreparedStatement stmt = connection.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
            stmt.setString(1, name);
            stmt.executeUpdate();
            return getGeneratedId(stmt);
        }
    }

    private void upsertInventory(int sanPhamId, int quantity) throws SQLException {
        String updateSql = "UPDATE store.TonKho SET SoLuongTon = ?, CapNhatLuc = SYSDATETIME() WHERE SanPhamID = ?";
        try (PreparedStatement stmt = connection.prepareStatement(updateSql)) {
            stmt.setInt(1, quantity);
            stmt.setInt(2, sanPhamId);
            if (stmt.executeUpdate() > 0) {
                return;
            }
        }

        String insertSql = "INSERT INTO store.TonKho (SanPhamID, SoLuongTon, MucCanhBao) VALUES (?, ?, 0)";
        try (PreparedStatement stmt = connection.prepareStatement(insertSql)) {
            stmt.setInt(1, sanPhamId);
            stmt.setInt(2, quantity);
            stmt.executeUpdate();
        }
    }
}
