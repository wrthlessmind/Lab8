<%@ page contentType="text/html;charset=UTF-8" %>
<html>
<head>
    <title>Вход</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/css/bootstrap.min.css"
          rel="stylesheet">
    <style>
        body {
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            background-color: #f8f9fa;
        }
        .login-card {
            width: 360px;
            padding: 2rem;
            background: white;
            border-radius: 8px;
            box-shadow: 0 2px 16px rgba(0,0,0,0.1);
        }
    </style>
</head>
<body>
<div class="login-card">
    <h4 class="mb-4 text-center">Вход в систему</h4>
    <p><span style="color:red">${errorMessage}</span></p>
    <form action="LoginServlet" method="POST">
        <div class="form-group">
            <label for="loginName">Логин:</label>
            <input id="loginName" name="name" type="text" class="form-control"/>
        </div>
        <div class="form-group">
            <label for="loginPassword">Пароль:</label>
            <input id="loginPassword" name="password" type="password" class="form-control"/>
        </div>
        <button type="submit" class="btn btn-primary btn-block">Войти</button>
    </form>
</div>
</body>
</html>