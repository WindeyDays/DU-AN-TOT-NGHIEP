package Utils;

import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;

// Băm mật khẩu bằng SHA-256 + salt ngẫu nhiên (không cần thêm thư viện ngoài như BCrypt,
// vì project hiện chưa có sẵn jar nào cho việc này trong WEB-INF/lib).
// Định dạng lưu trong cột ACCOUNT.PasswordHash: "saltBase64:hashBase64"
//
// TƯƠNG THÍCH NGƯỢC: các tài khoản tạo trước khi có class này đang lưu PLAIN TEXT
// (không có dấu ':'). verify() nhận diện được cả 2 định dạng, nên KHÔNG cần chạy
// migration đổi dữ liệu cũ — tài khoản cũ vẫn đăng nhập được bình thường.
// UserServices.login()/loginStaff() sẽ tự "nâng cấp" (re-hash) mật khẩu cũ ngay sau khi
// xác thực thành công, để dần dần mọi tài khoản đều chuyển sang định dạng đã băm.
public class PasswordUtil {
    private static final int SALT_LENGTH = 16;

    public static String hash(String plainPassword) {
        try {
            byte[] salt = new byte[SALT_LENGTH];
            new SecureRandom().nextBytes(salt);
            byte[] hash = sha256(plainPassword, salt);
            return Base64.getEncoder().encodeToString(salt) + ":" + Base64.getEncoder().encodeToString(hash);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }

    // So khớp mật khẩu người dùng nhập với giá trị đang lưu trong DB (dù cũ hay mới).
    public static boolean verify(String plainPassword, String stored) {
        if (stored == null || plainPassword == null) return false;
        if (isLegacyPlainText(stored)) {
            return stored.equals(plainPassword);
        }
        try {
            String[] parts = stored.split(":", 2);
            byte[] salt = Base64.getDecoder().decode(parts[0]);
            byte[] expectedHash = Base64.getDecoder().decode(parts[1]);
            byte[] actualHash = sha256(plainPassword, salt);
            return MessageDigest.isEqual(expectedHash, actualHash);
        } catch (Exception e) {
            return false;
        }
    }

    // true nếu giá trị đang lưu vẫn là mật khẩu cũ chưa băm (không chứa dấu ':').
    public static boolean isLegacyPlainText(String stored) {
        return stored != null && !stored.contains(":");
    }

    private static byte[] sha256(String password, byte[] salt) throws Exception {
        MessageDigest md = MessageDigest.getInstance("SHA-256");
        md.update(salt);
        return md.digest(password.getBytes("UTF-8"));
    }
}
