<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<html>
<head>
    <title>Главная</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/css/bootstrap.min.css"
          rel="stylesheet">
</head>
<body>
<div class="container mt-5" style="max-width:600px">
    <h3>Добро пожаловать, ${sessionScope.name}!</h3>
    <hr/>
    <p>Групп на факультете: <strong>${groups.size()}</strong></p>
    <div class="mt-4">
        <a href="AddGroupServlet" class="btn btn-success btn-block mb-2">
            Управление группами
        </a>
        <a href="AssignLabsServlet" class="btn btn-info btn-block mb-2">
            Назначить лабораторные
        </a>
    </div>
</div>
</body>
</html>