package Controllers;

import Models.Notification;
import Models.Users;
import Services.NotificationServices;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.io.PrintWriter;
import java.time.format.DateTimeFormatter;
import java.util.List;

// API JSON dùng chung cho chuông thông báo ở header khách hàng VÀ
// topbar admin/nhân viên. Không bị StaffAuthFilter chặn (chỉ chặn
// /admin/* và /employee/*), tự nhận diện tài khoản đang đăng nhập
// qua sessionScope "user" (khách) hoặc "staff" (admin/nhân viên).
@WebServlet(name = "NotificationServlet", value = "/NotificationServlet")
public class NotificationServlet extends HttpServlet {

    private static final DateTimeFormatter FORMAT = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
    private final NotificationServices nSV = new NotificationServices();

    // Lấy tài khoản đang đăng nhập, bất kể là khách hàng hay admin/nhân viên
    private Users getCurrentAccount(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null) return null;
        Users account = (Users) session.getAttribute("user");
        if (account == null) account = (Users) session.getAttribute("staff");
        return account;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        Users account = getCurrentAccount(request);

        if (account == null) {
            writeJson(response, "{\"error\":\"UNAUTHENTICATED\"}");
            return;
        }

        String action = request.getParameter("action");
        if (action == null) action = "list";

        try {
            switch (action) {
                case "unreadCount": {
                    int count = nSV.countUnread(account.getId());
                    writeJson(response, "{\"count\":" + count + "}");
                    break;
                }
                case "list":
                default: {
                    int limit = 5;
                    String limitParam = request.getParameter("limit");
                    if (limitParam != null) {
                        try {
                            limit = Math.max(1, Math.min(100, Integer.parseInt(limitParam)));
                        } catch (NumberFormatException ignored) {
                        }
                    }
                    List<Notification> list = nSV.getRecentByAccount(account.getId(), limit);
                    writeJson(response, toJsonArray(list));
                    break;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            writeJson(response, "{\"error\":\"SERVER_ERROR\"}");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        Users account = getCurrentAccount(request);

        if (account == null) {
            writeJson(response, "{\"error\":\"UNAUTHENTICATED\"}");
            return;
        }

        String action = request.getParameter("action");

        try {
            if ("markRead".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                boolean ok = nSV.markRead(id, account.getId());
                writeJson(response, "{\"success\":" + ok + "}");
            } else if ("markAllRead".equals(action)) {
                nSV.markAllRead(account.getId());
                writeJson(response, "{\"success\":true}");
            } else {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                writeJson(response, "{\"error\":\"UNKNOWN_ACTION\"}");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            writeJson(response, "{\"error\":\"SERVER_ERROR\"}");
        }
    }

    private String toJsonArray(List<Notification> list) {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < list.size(); i++) {
            Notification n = list.get(i);
            if (i > 0) sb.append(",");
            sb.append("{")
                    .append("\"id\":").append(n.getNotificationID()).append(",")
                    .append("\"title\":\"").append(escapeJson(n.getTitle())).append("\",")
                    .append("\"content\":\"").append(escapeJson(n.getContent())).append("\",")
                    .append("\"createdDate\":\"").append(n.getCreatedDate() != null ? n.getCreatedDate().format(FORMAT) : "").append("\",")
                    .append("\"isRead\":").append(n.isRead()).append(",")
                    .append("\"relatedOrderId\":").append(n.getRelatedOrderID() != null ? n.getRelatedOrderID() : "null").append(",")
                    .append("\"type\":\"").append(escapeJson(n.getType())).append("\"")
                    .append("}");
        }
        sb.append("]");
        return sb.toString();
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "");
    }

    private void writeJson(HttpServletResponse response, String json) throws IOException {
        try (PrintWriter out = response.getWriter()) {
            out.print(json);
        }
    }
}
