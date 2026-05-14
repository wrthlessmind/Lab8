<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ page contentType="text/html;charset=UTF-8" %>
<html>
<head>
    <title>Назначить лабораторные</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        .section-card {
            background: #f8f9fa;
            border: 1px solid #dee2e6;
            border-radius: 6px;
            padding: 1.25rem;
            margin-bottom: 1.5rem;
        }
        .lab-badge {
            display: inline-block;
            margin: 2px;
            font-size: 13px;
            cursor: context-menu;
            user-select: none;
        }
        .context-menu {
            position: fixed;
            background: white;
            border: 1px solid #dee2e6;
            border-radius: 4px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.15);
            z-index: 9999;
            display: none;
            min-width: 230px;
        }
        .context-menu-item {
            padding: 8px 16px;
            cursor: pointer;
            font-size: 14px;
        }
        .context-menu-item:hover { background-color: #f8f9fa; }
        .context-menu-item.danger { color: #dc3545; }
        .context-menu-item.danger:hover { background-color: #fff5f5; }
        .edit-panel {
            position: fixed;
            background: white;
            border: 1px solid #dee2e6;
            border-radius: 4px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.15);
            z-index: 9999;
            display: none;
            padding: 10px 12px;
            min-width: 300px;
        }
        .text-muted-italic { color: #6c757d; font-style: italic; }
    </style>
</head>
<body>
<div class="container mt-4" style="max-width: 960px;">
    <h2 class="mb-4">Лабораторные работы студентов</h2>

    <c:forEach items="${groups}" var="group">
        <h5>Группа: <strong>${group.groupName}</strong></h5>
        <table class="table table-bordered table-sm mb-3">
            <thead class="thead-light">
            <tr>
                <th style="width: 220px;">Студент</th>
                <th>Лабораторные работы</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach items="${group.students}" var="person">
                <tr>
                    <td>${person.fullName}</td>
                    <td>
                        <c:choose>
                            <c:when test="${empty person.labWorks}">
                                <span class="text-muted-italic">не назначены</span>
                            </c:when>
                            <c:otherwise>
                                <c:forEach items="${person.labWorks}" var="lab">
                                    <span class="badge badge-secondary lab-badge"
                                          title="${lab.description}"
                                          data-group="${group.groupName}"
                                          data-fullname="${person.fullName}"
                                          data-labtitle="${lab.title}"
                                          oncontextmenu="showLabCtx(event, this)">
                                            ${lab.title}
                                    </span>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>
                    </td>
                </tr>
            </c:forEach>
            </tbody>
        </table>
    </c:forEach>

    <div class="context-menu" id="ctxLabMenu">
        <div class="context-menu-item" onclick="openEditLabPanel()">Редактировать описание</div>
        <div class="context-menu-item danger" onclick="removeLab()">Удалить лабораторную</div>
        <div class="context-menu-item danger" onclick="removeLabFromGroup()">Удалить у всех студентов группы</div>
    </div>

    <div class="edit-panel" id="editLabPanel">
        <small class="text-muted d-block mb-1">Новое описание для <strong id="editLabTitle"></strong>:</small>
        <div class="form-row align-items-center">
            <div class="col">
                <input type="text" id="editLabInput" class="form-control form-control-sm"
                       placeholder="Новое описание"/>
            </div>
            <div class="col-auto">
                <button type="button" class="btn btn-outline-success btn-sm"
                        onclick="submitEditLab()">&#10003;</button>
            </div>
        </div>
    </div>

    <form method="POST" action="AssignLabsServlet" id="removeLabForm">
        <input type="hidden" name="action" value="removeLabs"/>
        <input type="hidden" name="groupName"    id="rlGroupName"/>
        <input type="hidden" name="studentNames" id="rlStudentName"/>
        <input type="hidden" name="labTitles"    id="rlLabTitle"/>
    </form>

    <form method="POST" action="AssignLabsServlet" id="removeLabGroupForm">
        <input type="hidden" name="action" value="removeLabs"/>
        <input type="hidden" name="scope"     value="all"/>
        <input type="hidden" name="groupName" id="rlgGroupName"/>
        <input type="hidden" name="labTitles" id="rlgLabTitle"/>
    </form>

    <form method="POST" action="AssignLabsServlet" id="editLabForm">
        <input type="hidden" name="action" value="editLabDescription"/>
        <input type="hidden" name="groupName"      id="elGroupName"/>
        <input type="hidden" name="labTitle"       id="elLabTitle"/>
        <input type="hidden" name="newDescription" id="elNewDesc"/>
    </form>

    <hr/>

    <div class="section-card">
        <h5 class="mb-3">Добавить лабораторные</h5>
        <p><span style="color:red">${errorMessage}</span></p>
        <form method="POST" action="AssignLabsServlet" id="assignForm">
            <input type="hidden" name="action" value="addLabs"/>

            <div class="form-group">
                <label for="groupSelect"><strong>Группа:</strong></label>
                <select id="groupSelect" name="groupName" class="form-control"
                        style="max-width:300px" onchange="updateStudentList(this)">
                    <c:forEach items="${groups}" var="g">
                        <option value="${g.groupName}">${g.groupName}</option>
                    </c:forEach>
                </select>
            </div>

            <div class="form-group">
                <label><strong>Студенты для назначения:</strong></label>
                <div id="studentCheckboxes" class="border rounded p-2" style="max-width:600px">
                    <c:forEach items="${groups}" var="g" varStatus="gs">
                        <div class="student-group-checkboxes"
                             data-group="${g.groupName}"
                             style="${gs.first ? '' : 'display:none'}">
                            <c:forEach items="${g.students}" var="person">
                                <div class="form-check form-check-inline">
                                    <input class="form-check-input" type="checkbox"
                                           name="studentNames"
                                           id="chk_${g.groupName}_${person.fullName}"
                                           value="${person.fullName}"/>
                                    <label class="form-check-label"
                                           for="chk_${g.groupName}_${person.fullName}">
                                            ${person.fullName}
                                    </label>
                                </div>
                            </c:forEach>
                        </div>
                    </c:forEach>
                </div>
            </div>

            <div class="form-group">
                <label><strong>Лабораторные работы:</strong></label>
                <div id="labs-container">
                    <div class="form-row mb-2 lab-row">
                        <div class="col-4">
                            <input name="labTitle" type="text" class="form-control"
                                   placeholder="Название (напр. Лаб. 1)"/>
                        </div>
                        <div class="col-7">
                            <input name="labDescription" type="text" class="form-control"
                                   placeholder="Описание (видно при наведении)"/>
                        </div>
                    </div>
                </div>
                <button type="button" class="btn btn-secondary btn-sm mt-1"
                        onclick="addLabRow()">+ Добавить строку</button>
            </div>

            <button type="submit" name="scope" value="selected"
                    class="btn btn-success mr-2">Добавить выбранным студентам</button>
            <button type="submit" name="scope" value="all"
                    class="btn btn-primary">Добавить всем студентам группы</button>
        </form>
    </div>

    <a href="WelcomeServlet" class="btn btn-secondary">← На главную</a>
</div>

<script>
    let ctxGroup    = '';
    let ctxFullName = '';
    let ctxLabTitle = '';
    let ctxMenuX    = 0;
    let ctxMenuY    = 0;

    function placeMenu(el) {
        el.style.display = 'block';
        let x = ctxMenuX, y = ctxMenuY;
        if (x + el.offsetWidth  > window.innerWidth)  x = window.innerWidth  - el.offsetWidth  - 8;
        if (y + el.offsetHeight > window.innerHeight) y = window.innerHeight - el.offsetHeight - 8;
        el.style.left = x + 'px';
        el.style.top  = y + 'px';
    }

    function closeAll() {
        ['ctxLabMenu', 'editLabPanel'].forEach(id =>
            document.getElementById(id).style.display = 'none');
    }

    function showLabCtx(event, el) {
        event.preventDefault();
        ctxGroup    = el.dataset.group;
        ctxFullName = el.dataset.fullname;
        ctxLabTitle = el.dataset.labtitle;
        ctxMenuX    = event.clientX;
        ctxMenuY    = event.clientY;
        closeAll();
        placeMenu(document.getElementById('ctxLabMenu'));
    }

    document.addEventListener('click', e => {
        if (!e.target.closest('#ctxLabMenu') && !e.target.closest('#editLabPanel'))
            closeAll();
    });
    document.addEventListener('contextmenu', e => {
        if (!e.target.classList.contains('lab-badge')) closeAll();
    });

    function removeLab() {
        document.getElementById('rlGroupName').value   = ctxGroup;
        document.getElementById('rlStudentName').value = ctxFullName;
        document.getElementById('rlLabTitle').value    = ctxLabTitle;
        document.getElementById('removeLabForm').submit();
    }

    function removeLabFromGroup() {
        if (!confirm('Удалить «' + ctxLabTitle + '» у всех студентов группы «' + ctxGroup + '»?')) return;
        document.getElementById('rlgGroupName').value = ctxGroup;
        document.getElementById('rlgLabTitle').value  = ctxLabTitle;
        document.getElementById('removeLabGroupForm').submit();
    }

    function openEditLabPanel() {
        document.getElementById('ctxLabMenu').style.display = 'none';
        document.getElementById('editLabTitle').textContent = ctxLabTitle;
        const panel = document.getElementById('editLabPanel');
        placeMenu(panel);
        const input = document.getElementById('editLabInput');
        input.value = '';
        input.focus();
    }

    function submitEditLab() {
        document.getElementById('elGroupName').value = ctxGroup;
        document.getElementById('elLabTitle').value  = ctxLabTitle;
        document.getElementById('elNewDesc').value   = document.getElementById('editLabInput').value;
        document.getElementById('editLabForm').submit();
    }

    document.getElementById('editLabInput').addEventListener('keydown', e => {
        if (e.key === 'Enter')  submitEditLab();
        if (e.key === 'Escape') document.getElementById('editLabPanel').style.display = 'none';
    });

    function updateStudentList(select) {
        document.querySelectorAll('.student-group-checkboxes').forEach(div => {
            div.style.display = div.dataset.group === select.value ? '' : 'none';
            div.querySelectorAll('input[type=checkbox]').forEach(cb => cb.checked = false);
        });
    }

    function addLabRow() {
        const container = document.getElementById('labs-container');
        const row = document.createElement('div');
        row.className = 'form-row mb-2 lab-row';
        row.innerHTML = `
            <div class="col-4">
                <input name="labTitle" type="text" class="form-control"
                       placeholder="Название"/>
            </div>
            <div class="col-7">
                <input name="labDescription" type="text" class="form-control"
                       placeholder="Описание"/>
            </div>
            <div class="col-1 d-flex align-items-center">
                <button type="button" class="btn btn-outline-danger btn-sm"
                        onclick="this.closest('.lab-row').remove()">&#10005;</button>
            </div>`;
        container.appendChild(row);
    }
</script>
</body>
</html>