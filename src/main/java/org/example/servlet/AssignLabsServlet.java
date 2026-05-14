package org.example.servlet;

import org.example.model.LabWork;
import org.example.service.FacultyService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

@WebServlet(name = "AssignLabsServlet", urlPatterns = "/AssignLabsServlet")
public class AssignLabsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        if (req.getSession().getAttribute("name") == null) {
            resp.sendRedirect(req.getContextPath() + "/LoginServlet");
            return;
        }

        req.setAttribute("groups", FacultyService.getAllGroups());
        req.getRequestDispatcher("/WEB-INF/views/assignLabs.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        String groupName = req.getParameter("groupName");
        String action    = req.getParameter("action");
        String scope     = req.getParameter("scope");
        boolean toAll    = "all".equals(scope);

        if (groupName == null || groupName.isBlank()) {
            req.setAttribute("errorMessage", "Выберите группу!");
            req.setAttribute("groups", FacultyService.getAllGroups());
            req.getRequestDispatcher("/WEB-INF/views/assignLabs.jsp").forward(req, resp);
            return;
        }

        switch (action != null ? action : "") {
            case "addLabs": {
                String[] titles       = req.getParameterValues("labTitle");
                String[] descriptions = req.getParameterValues("labDescription");

                if (titles == null) {
                    req.setAttribute("errorMessage", "Добавьте хотя бы одну лабораторную!");
                    req.setAttribute("groups", FacultyService.getAllGroups());
                    req.getRequestDispatcher("/WEB-INF/views/assignLabs.jsp").forward(req, resp);
                    return;
                }

                List<LabWork> labs = new ArrayList<>();
                for (int i = 0; i < titles.length; i++) {
                    if (!titles[i].isBlank()) {
                        String desc = (descriptions != null && i < descriptions.length)
                                ? descriptions[i] : "";
                        labs.add(new LabWork(titles[i], desc));
                    }
                }

                if (toAll) {
                    FacultyService.addLabsToGroup(groupName, labs);
                } else {
                    String[] selectedStudents = req.getParameterValues("studentNames");
                    List<String> students = selectedStudents != null
                            ? List.of(selectedStudents) : List.of();
                    if (!students.isEmpty())
                        FacultyService.addLabsToStudents(groupName, students, labs);
                }
                break;
            }
            case "removeLabs": {
                String studentName = req.getParameter("studentNames");
                String labTitle    = req.getParameter("labTitles");
                if (labTitle != null && !labTitle.isBlank()) {
                    if (toAll) {
                        FacultyService.removeLabsFromGroup(groupName, List.of(labTitle));
                    } else if (studentName != null && !studentName.isBlank()) {
                        FacultyService.removeLabsFromStudents(
                                groupName, List.of(studentName), List.of(labTitle));
                    }
                }
                break;
            }
            case "editLabDescription": {
                String labTitle = req.getParameter("labTitle");
                String newDesc  = req.getParameter("newDescription");
                if (labTitle != null && !labTitle.isBlank() && newDesc != null) {
                    FacultyService.updateLabDescription(groupName, labTitle, newDesc);
                }
                break;
            }
            case "clearLabs": {
                FacultyService.clearLabsForGroup(groupName);
                break;
            }
        }

        resp.sendRedirect(req.getContextPath() + "/AssignLabsServlet");
    }
}