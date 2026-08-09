package Controllers;

import Models.Category;
import Services.CategoryServices;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

// Gộp cả xem danh sách + thêm/sửa/xoá vào 1 servlet vì thao tác với Category rất đơn giản
// (chỉ có 1 field CategoryName), khác với Product/Poster cần servlet riêng do có upload ảnh.
@WebServlet(name = "CategoryServlet", value = "/admin/CategoryServlet")
public class CategoryServlet extends HttpServlet {
    CategoryServices cSV = new CategoryServices();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getParameter("action");

        if ("delete".equals(action)) {
            try {
                int id = Integer.parseInt(request.getParameter("id"));
                boolean deleted = cSV.delete(id);
                if (!deleted) {
                    response.sendRedirect(request.getContextPath()
                            + "/admin/CategoryServlet?error=" + java.net.URLEncoder.encode(
                                    "Không thể xoá: vẫn còn sản phẩm thuộc danh mục này.", "UTF-8"));
                    return;
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
            response.sendRedirect(request.getContextPath() + "/admin/CategoryServlet");
            return;
        }

        try {
            List<Category> categories = cSV.getAll();
            request.setAttribute("categories", categories);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Không tải được danh sách danh mục.");
        }

        String errorParam = request.getParameter("error");
        if (errorParam != null) {
            request.setAttribute("error", errorParam);
        }

        request.getRequestDispatcher("/admin/categories.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        try {
            String idParam = request.getParameter("categoryID");
            String name = request.getParameter("categoryName");

            if (idParam != null && !idParam.isBlank()) {
                cSV.update(Integer.parseInt(idParam), name);
            } else {
                cSV.add(name);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        response.sendRedirect(request.getContextPath() + "/admin/CategoryServlet");
    }
}
