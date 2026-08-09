package Controllers;

import Models.Poster;
import Services.PosterServices;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

@WebServlet(name = "PosterListServlet", value = "/admin/PosterListServlet")
public class PosterListServlet extends HttpServlet {
    PosterServices poSV = new PosterServices();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        try {
            List<Poster> posters = poSV.getAll();
            request.setAttribute("posters", posters);
            request.getRequestDispatcher("/admin/posters.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Không tải được danh sách poster.");
            request.getRequestDispatcher("/admin/posters.jsp").forward(request, response);
        }
    }
}
