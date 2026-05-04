package cuahangtienloi;

import connectDB.DatabaseConnection;
import gui.MainFrame;

import javax.swing.BorderFactory;
import javax.swing.Box;
import javax.swing.BoxLayout;
import javax.swing.ImageIcon;
import javax.swing.JButton;
import javax.swing.JFrame;
import javax.swing.JLabel;
import javax.swing.JOptionPane;
import javax.swing.JPanel;
import javax.swing.JPasswordField;
import javax.swing.JTextField;
import javax.swing.SwingUtilities;
import java.awt.BorderLayout;
import java.awt.Color;
import java.awt.Component;
import java.awt.Dimension;
import java.awt.Font;
import java.awt.GridLayout;
import java.awt.Image;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class FancyLoginUI extends JFrame {

    public FancyLoginUI() {
        setTitle("Đăng nhập");
        setSize(600, 350);
        setLocationRelativeTo(null);
        setDefaultCloseOperation(EXIT_ON_CLOSE);
        setLayout(new BorderLayout());

        JPanel mainPanel = new JPanel(new GridLayout(1, 2));
        mainPanel.setBackground(Color.WHITE);

        JLabel avatarLabel = new JLabel();
        avatarLabel.setHorizontalAlignment(JLabel.CENTER);
        ImageIcon img = new ImageIcon("img/cuahangtienloi.jpg");
        Image scaledImage = img.getImage().getScaledInstance(200, 200, Image.SCALE_SMOOTH);
        avatarLabel.setIcon(new ImageIcon(scaledImage));
        mainPanel.add(avatarLabel);

        JPanel loginPanel = new JPanel();
        loginPanel.setBackground(Color.WHITE);
        loginPanel.setLayout(new BoxLayout(loginPanel, BoxLayout.Y_AXIS));
        loginPanel.setBorder(BorderFactory.createEmptyBorder(40, 30, 40, 30));

        JLabel lblTitle = new JLabel("Đăng nhập", JLabel.CENTER);
        lblTitle.setFont(new Font("Arial", Font.BOLD, 22));
        lblTitle.setAlignmentX(Component.CENTER_ALIGNMENT);
        loginPanel.add(lblTitle);
        loginPanel.add(Box.createRigidArea(new Dimension(0, 20)));

        JTextField tfUsername = new JTextField();
        tfUsername.setMaximumSize(new Dimension(Integer.MAX_VALUE, 40));
        tfUsername.setBorder(BorderFactory.createTitledBorder("Tên đăng nhập"));
        loginPanel.add(tfUsername);
        loginPanel.add(Box.createRigidArea(new Dimension(0, 10)));

        JPasswordField pfPassword = new JPasswordField();
        pfPassword.setMaximumSize(new Dimension(Integer.MAX_VALUE, 40));
        pfPassword.setBorder(BorderFactory.createTitledBorder("Mật khẩu"));
        loginPanel.add(pfPassword);
        loginPanel.add(Box.createRigidArea(new Dimension(0, 20)));

        JButton btnLogin = new JButton("Đăng nhập");
        btnLogin.setBackground(new Color(0, 200, 0));
        btnLogin.setForeground(Color.WHITE);
        btnLogin.setFocusPainted(false);
        btnLogin.setFont(new Font("Arial", Font.BOLD, 16));
        btnLogin.setMaximumSize(new Dimension(Integer.MAX_VALUE, 40));
        loginPanel.add(btnLogin);
        loginPanel.add(Box.createRigidArea(new Dimension(0, 15)));

        mainPanel.add(loginPanel);
        add(mainPanel, BorderLayout.CENTER);

        btnLogin.addActionListener(e -> {
            String username = tfUsername.getText().trim();
            String password = new String(pfPassword.getPassword()).trim();

            if (login(username, password)) {
                SwingUtilities.invokeLater(() -> {
                    new MainFrame().setVisible(true);
                    dispose();
                });
            } else {
                JOptionPane.showMessageDialog(this, "Tên đăng nhập hoặc mật khẩu không đúng!", "Lỗi đăng nhập", JOptionPane.ERROR_MESSAGE);
                tfUsername.setText("");
                pfPassword.setText("");
                tfUsername.requestFocus();
            }
        });

        setVisible(true);
    }

    private boolean login(String username, String password) {
        if (username.isEmpty() || password.isEmpty()) {
            return false;
        }

        String sql = """
                SELECT MatKhauHash
                FROM core.TaiKhoan
                WHERE TenDangNhap = ? AND DangHoatDong = 1
                """;
        try {
            Connection connection = DatabaseConnection.getConnection();
            try (PreparedStatement stmt = connection.prepareStatement(sql)) {
                stmt.setString(1, username);
                try (ResultSet rs = stmt.executeQuery()) {
                    if (!rs.next()) {
                        return false;
                    }

                    String savedPassword = rs.getString("MatKhauHash");
                    return password.equals(savedPassword) || sha256Hex(password).equals(savedPassword);
                }
            }
        } catch (SQLException e) {
            JOptionPane.showMessageDialog(this, "Lỗi kết nối cơ sở dữ liệu: " + e.getMessage(), "Lỗi", JOptionPane.ERROR_MESSAGE);
            return false;
        }
    }

    private String sha256Hex(String raw) {
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] bytes = digest.digest(raw.getBytes(StandardCharsets.UTF_8));
            StringBuilder result = new StringBuilder();
            for (byte b : bytes) {
                result.append(String.format("%02x", b));
            }
            return result.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException("Không có thuật toán SHA-256.", e);
        }
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(FancyLoginUI::new);
    }
}
