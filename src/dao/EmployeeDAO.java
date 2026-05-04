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

import entity.Employee;

public class EmployeeDAO {
    private Connection connection;

    public EmployeeDAO(Connection connection) {
        this.connection = connection;
    }

    public void addEmployee(Employee employee) throws SQLException {
        String sql = "INSERT INTO core.NhanVien (HoTen, DienThoai, Email, VaiTroID) VALUES (?, ?, NULL, ?)";
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            stmt.setString(1, employee.getFullName());
            stmt.setString(2, employee.getPhone());
            stmt.setInt(3, getRoleId(employee.getPosition()));
            stmt.executeUpdate();
        }
    }

    public List<Employee> getAllEmployees() throws SQLException {
        List<Employee> employees = new ArrayList<>();
        String sql = """
                SELECT
                    nv.NhanVienID,
                    nv.HoTen,
                    nv.DienThoai,
                    vt.TenVaiTro
                FROM core.NhanVien nv
                LEFT JOIN core.VaiTro vt ON vt.VaiTroID = nv.VaiTroID
                ORDER BY nv.NhanVienID
                """;
        try (PreparedStatement stmt = connection.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                Employee employee = new Employee();
                employee.setEmployeeId(formatEmployeeId(rs.getInt("NhanVienID")));
                employee.setFullName(rs.getString("HoTen"));
                employee.setDob("");
                employee.setPhone(rs.getString("DienThoai"));
                employee.setGender("");
                employee.setPosition(rs.getString("TenVaiTro"));
                employee.setSalary(0);
                employees.add(employee);
            }
        }
        return employees;
    }

    public Employee getEmployeeById(String employeeId) throws SQLException {
        String sql = """
                SELECT
                    nv.NhanVienID,
                    nv.HoTen,
                    nv.DienThoai,
                    vt.TenVaiTro
                FROM core.NhanVien nv
                LEFT JOIN core.VaiTro vt ON vt.VaiTroID = nv.VaiTroID
                WHERE nv.NhanVienID = ?
                """;
        Integer id = parseEmployeeId(employeeId);
        if (id == null) {
            return null;
        }

        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            stmt.setInt(1, id);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Employee employee = new Employee();
                    employee.setEmployeeId(formatEmployeeId(rs.getInt("NhanVienID")));
                    employee.setFullName(rs.getString("HoTen"));
                    employee.setDob("");
                    employee.setPhone(rs.getString("DienThoai"));
                    employee.setGender("");
                    employee.setPosition(rs.getString("TenVaiTro"));
                    employee.setSalary(0);
                    return employee;
                }
            }
        }
        return null;
    }

    public void updateEmployee(Employee employee) throws SQLException {
        String sql = "UPDATE core.NhanVien SET HoTen = ?, DienThoai = ?, VaiTroID = ? WHERE NhanVienID = ?";
        Integer id = parseEmployeeId(employee.getEmployeeId());
        if (id == null) {
            throw new SQLException("Ma nhan vien khong hop le: " + employee.getEmployeeId());
        }

        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            stmt.setString(1, employee.getFullName());
            stmt.setString(2, employee.getPhone());
            stmt.setInt(3, getRoleId(employee.getPosition()));
            stmt.setInt(4, id);
            stmt.executeUpdate();
        }
    }

    public void deleteEmployee(String employeeId) throws SQLException {
        Integer id = parseEmployeeId(employeeId);
        if (id == null) {
            return;
        }

        String sql = "DELETE FROM core.NhanVien WHERE NhanVienID = ?";
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            stmt.setInt(1, id);
            stmt.executeUpdate();
        }
    }

    public void deleteAllEmployees() throws SQLException {
        String sql = "DELETE FROM core.NhanVien";
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            stmt.executeUpdate();
        }
    }

    public Employee searchEmployee(String employeeId) throws SQLException {
        return getEmployeeById(employeeId);
    }

    public void saveToFile(String fileName) throws IOException {
        String currentDir = System.getProperty("user.dir");
        String filePath = currentDir + File.separator + fileName;
        File file = new File(filePath);

        try (BufferedWriter bufferedWriter = new BufferedWriter(new FileWriter(file))) {
            bufferedWriter.write("EmployeeId,FullName,DOB,Phone,Gender,Position,Salary");
            bufferedWriter.newLine();

            List<Employee> employees = getAllEmployees();
            for (Employee emp : employees) {
                String row = emp.getEmployeeId() + "," +
                             emp.getFullName() + "," +
                             emp.getDob() + "," +
                             emp.getPhone() + "," +
                             emp.getGender() + "," +
                             emp.getPosition() + "," +
                             emp.getSalary();
                bufferedWriter.write(row);
                bufferedWriter.newLine();
            }
        } catch (IOException e) {
            throw new IOException("Error writing to file: " + e.getMessage());
        } catch (SQLException e) {
            throw new IOException("Error retrieving employee data: " + e.getMessage());
        }
    }

    private String formatEmployeeId(int id) {
        return String.format("NV%03d", id);
    }

    private Integer parseEmployeeId(String employeeId) {
        if (employeeId == null) {
            return null;
        }
        String value = employeeId.trim().toUpperCase();
        if (value.matches("^NV\\d+$")) {
            return Integer.parseInt(value.substring(2));
        }
        if (value.matches("^\\d+$")) {
            return Integer.parseInt(value);
        }
        return null;
    }

    private int getRoleId(String position) throws SQLException {
        String roleName = position == null || position.trim().isEmpty() ? "NHAN_VIEN" : position.trim();
        String findSql = "SELECT TOP 1 VaiTroID FROM core.VaiTro WHERE TenVaiTro = ?";
        try (PreparedStatement stmt = connection.prepareStatement(findSql)) {
            stmt.setString(1, roleName);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }

        String insertSql = "INSERT INTO core.VaiTro (TenVaiTro) VALUES (?)";
        try (PreparedStatement stmt = connection.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
            stmt.setString(1, roleName);
            stmt.executeUpdate();
            try (ResultSet rs = stmt.getGeneratedKeys()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        throw new SQLException("Khong tao duoc vai tro nhan vien.");
    }
}
