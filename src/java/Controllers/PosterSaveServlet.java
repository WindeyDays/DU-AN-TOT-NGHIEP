package Controllers;

import Models.Poster;
import Services.PosterServices;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.UUID;

@WebServlet(name = "PosterSaveServlet", value = "/admin/PosterSaveServlet")
@MultipartConfig(
        maxFileSize = 5 * 1024 * 1024,
        maxRequestSize = 10 * 1024 * 1024
)
public class PosterSaveServlet extends HttpServlet {
    PosterServices poSV = new PosterServices();
    private static final String SUB_FOLDER = "posters";

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        String posterIDStr = request.getParameter("posterID");
        boolean isEdit = (posterIDStr != null && !posterIDStr.isBlank());

        try {
            Poster p = new Poster();
            if (isEdit) {
                p.setPosterID(Integer.parseInt(posterIDStr));
            }
            p.setTitle(request.getParameter("title"));
            p.setStatus(request.getParameter("status"));

            String startDateStr = request.getParameter("startDate");
            String endDateStr = request.getParameter("endDate");
            p.setStartDate((startDateStr != null && !startDateStr.isBlank())
                    ? LocalDate.parse(startDateStr).atStartOfDay() : null);
            p.setEndDate((endDateStr != null && !endDateStr.isBlank())
                    ? LocalDate.parse(endDateStr).atTime(23, 59, 59) : null);

            String savedImageUrl = handleImageUpload(request);
            if (savedImageUrl != null) {
                p.setImageURL(savedImageUrl);
            } else {
                p.setImageURL(request.getParameter("existingImageURL"));
            }

            if (isEdit) {
                poSV.update(p);
            } else {
                poSV.add(p);
            }

            response.sendRedirect(request.getContextPath() + "/admin/PosterListServlet");

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Lưu poster thất bại: " + e.getMessage());
            request.getRequestDispatcher("/admin/poster-form.jsp").forward(request, response);
        }
    }

    private String handleImageUpload(HttpServletRequest request) throws IOException, ServletException {
        Part filePart = request.getPart("imageFile");
        if (filePart == null || filePart.getSize() == 0) {
            return null;
        }

        String originalName = filePart.getSubmittedFileName();
        String extension = "";
        if (originalName != null && originalName.contains(".")) {
            extension = originalName.substring(originalName.lastIndexOf('.'));
        }
        String newFileName = UUID.randomUUID().toString() + extension;

        File uploadDir = UploadPathHelper.getSubDir(SUB_FOLDER);
        File targetFile = new File(uploadDir, newFileName);
        try (InputStream input = filePart.getInputStream()) {
            Files.copy(input, targetFile.toPath(), StandardCopyOption.REPLACE_EXISTING);
        }

        return UploadPathHelper.buildPublicUrl(SUB_FOLDER, newFileName);
    }
}
