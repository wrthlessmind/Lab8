package org.example.servlet;

import org.example.model.Group;
import org.example.model.Person;
import org.example.service.FacultyService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet(name = "AddGroupServlet", urlPatterns = "/AddGroupServlet")
public class AddGroupServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        if (req.getSession().getAttribute("name") == null) {
            resp.sendRedirect(req.getContextPath() + "/LoginServlet");
            return;
        }

        req.setAttribute("groups", FacultyService.getAllGroups());
        req.getRequestDispatcher("/WEB-INF/views/addGroup.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        String action = req.getParameter("action");

        switch (action != null ? action : "") {

            case "addGroup": {
                String groupName = req.getParameter("groupName");
                if (groupName == null || groupName.isBlank()) {
                    req.setAttribute("errorMessage", "Укажите название группы!");
                    req.setAttribute("groups", FacultyService.getAllGroups());
                    req.getRequestDispatcher("/WEB-INF/views/addGroup.jsp").forward(req, resp);
                    return;
                }
                Group newGroup = new Group(groupName);
                String[] fullNames = req.getParameterValues("studentFullName");
                String[] phones    = req.getParameterValues("studentPhone");
                String[] emails    = req.getParameterValues("studentEmail");
                if (fullNames != null) {
                    for (int i = 0; i < fullNames.length; i++) {
                        if (!fullNames[i].isBlank()) {
                            String ph = (phones != null && i < phones.length) ? phones[i] : "";
                            String em = (emails != null && i < emails.length) ? emails[i] : "";
                            newGroup.addStudent(new Person(fullNames[i], ph, em));
                        }
                    }
                }
                FacultyService.addGroup(newGroup);
                break;
            }

            case "removeGroup": {
                String groupName = req.getParameter("groupName");
                if (groupName != null && !groupName.isBlank())
                    FacultyService.removeGroup(groupName);
                break;
            }

            case "addStudent": {
                String groupName = req.getParameter("groupName");
                String fullName  = req.getParameter("studentFullName");
                String phone     = req.getParameter("studentPhone");
                String email     = req.getParameter("studentEmail");
                if (groupName != null && fullName != null && !fullName.isBlank())
                    FacultyService.addStudentToGroup(groupName, new Person(fullName, phone, email));
                break;
            }

            case "removeStudent": {
                String groupName = req.getParameter("groupName");
                String fullName  = req.getParameter("studentFullName");
                if (groupName != null && fullName != null)
                    FacultyService.removeStudentFromGroup(groupName, fullName);
                break;
            }

            case "editPhone": {
                String groupName = req.getParameter("groupName");
                String fullName  = req.getParameter("studentFullName");
                String newPhone  = req.getParameter("newValue");
                if (groupName != null && fullName != null && newPhone != null)
                    FacultyService.updateStudentPhone(groupName, fullName, newPhone);
                break;
            }

            case "editEmail": {
                String groupName = req.getParameter("groupName");
                String fullName  = req.getParameter("studentFullName");
                String newEmail  = req.getParameter("newValue");
                if (groupName != null && fullName != null && newEmail != null)
                    FacultyService.updateStudentEmail(groupName, fullName, newEmail);
                break;
            }
        }
        resp.sendRedirect(req.getContextPath() + "/AddGroupServlet");
    }
}