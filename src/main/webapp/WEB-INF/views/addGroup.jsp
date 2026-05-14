<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ page contentType="text/html;charset=UTF-8" %>
<html>
<head>
    <title>Управление группами</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        .section-card {
            background: #f8f9fa;
            border: 1px solid #dee2e6;
            border-radius: 6px;
            padding: 1.25rem;
            margin-bottom: 1.5rem;
        }
        .ctx-group-name {
            cursor: context-menu;
            user-select: none;
            display: inline-block;
        }
        .ctx-name, .ctx-field {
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
            min-width: 200px;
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
    </style>
</head>
<body>
<div class="container mt-4" style="max-width: 960px;">
    <h2 class="mb-4">Факультет - список групп</h2>

    <c:forEach items="${groups}" var="group">
        <h5>
            Группа:
            <strong class="ctx-group-name"
                    data-group="${group.groupName}"
                    oncontextmenu="showGroupCtx(event, this)">
                    ${group.groupName}
            </strong>
        </h5>
        <table class="table table-bordered table-sm mb-2">
            <thead class="thead-light">
            <tr><th>ФИО</th><th>Телефон</th><th>Email</th></tr>
            </thead>
            <tbody>
            <c:forEach items="${group.students}" var="person">
                <tr>
                    <td class="ctx-name"
                        data-group="${group.groupName}"
                        data-fullname="${person.fullName}"
                        oncontextmenu="showNameCtx(event, this)">
                            ${person.fullName}
                    </td>
                    <td class="ctx-field"
                        data-group="${group.groupName}"
                        data-fullname="${person.fullName}"
                        data-field="phone"
                        oncontextmenu="showFieldCtx(event, this)">
                            ${person.phone}
                    </td>
                    <td class="ctx-field"
                        data-group="${group.groupName}"
                        data-fullname="${person.fullName}"
                        data-field="email"
                        oncontextmenu="showFieldCtx(event, this)">
                            ${person.email}
                    </td>
                </tr>
            </c:forEach>
            </tbody>
        </table>

        <button class="btn btn-sm btn-outline-success mb-3"
                onclick="toggleAddStudent('addStudent_${group.groupName}')">
            + Добавить студента в группу ${group.groupName}
        </button>
        <div id="addStudent_${group.groupName}" style="display:none" class="section-card mb-3">
            <form method="POST" action="AddGroupServlet">
                <input type="hidden" name="action" value="addStudent"/>
                <input type="hidden" name="groupName" value="${group.groupName}"/>
                <div class="form-row align-items-center mb-2">
                    <div class="col-4">
                        <input name="studentFullName" type="text" class="form-control form-control-sm"
                               placeholder="ФИО" required/>
                    </div>
                    <div class="col-3">
                        <input name="studentPhone" type="text" class="form-control form-control-sm"
                               placeholder="Телефон"/>
                    </div>
                    <div class="col-4">
                        <input name="studentEmail" type="text" class="form-control form-control-sm"
                               placeholder="Email"/>
                    </div>
                    <div class="col-1 d-flex align-items-center">
                        <button type="submit" class="btn btn-outline-success btn-sm">&#10003;</button>
                    </div>
                </div>
            </form>
        </div>
    </c:forEach>

    <div class="context-menu" id="ctxGroupMenu">
        <div class="context-menu-item danger" onclick="removeGroup()">Удалить группу</div>
    </div>

    <div class="context-menu" id="ctxNameMenu">
        <div class="context-menu-item danger" onclick="removeStudent()">Удалить студента</div>
    </div>

    <div class="context-menu" id="ctxFieldMenu">
        <div class="context-menu-item" id="ctxFieldLabel" onclick="openEditPanel()">Редактировать</div>
    </div>

    <div class="edit-panel" id="editPanel">
        <div class="form-row align-items-center">
            <div class="col">
                <input type="text" id="editInput" class="form-control form-control-sm"
                       placeholder="Новое значение"/>
            </div>
            <div class="col-auto">
                <button type="button" class="btn btn-outline-success btn-sm"
                        onclick="submitEdit()">&#10003;</button>
            </div>
        </div>
    </div>

    <form method="POST" action="AddGroupServlet" id="removeGroupForm">
        <input type="hidden" name="action" value="removeGroup"/>
        <input type="hidden" name="groupName" id="rgGroupName"/>
    </form>
    <form method="POST" action="AddGroupServlet" id="removeStudentForm">
        <input type="hidden" name="action" value="removeStudent"/>
        <input type="hidden" name="groupName" id="rsGroupName"/>
        <input type="hidden" name="studentFullName" id="rsFullName"/>
    </form>
    <form method="POST" action="AddGroupServlet" id="editFieldForm">
        <input type="hidden" name="action" id="editAction"/>
        <input type="hidden" name="groupName" id="efGroupName"/>
        <input type="hidden" name="studentFullName" id="efFullName"/>
        <input type="hidden" name="newValue" id="efNewValue"/>
    </form>

    <hr/>

    <div class="section-card">
        <h5 class="mb-3">Добавить новую группу</h5>
        <p><span style="color:red">${errorMessage}</span></p>
        <form method="POST" action="AddGroupServlet" id="addGroupForm">
            <input type="hidden" name="action" value="addGroup"/>
            <div class="form-group">
                <label for="groupName"><strong>Название группы:</strong></label>
                <input id="groupName" name="groupName" type="text" class="form-control"
                       style="max-width:300px" placeholder="напр. 111111" required/>
            </div>

            <label><strong>Студенты:</strong></label>
            <div id="students-container">
                <div class="form-row align-items-center mb-2 student-row">
                    <div class="col-4">
                        <input name="studentFullName" type="text" class="form-control" placeholder="ФИО"/>
                    </div>
                    <div class="col-3">
                        <input name="studentPhone" type="text" class="form-control" placeholder="Телефон"/>
                    </div>
                    <div class="col-4">
                        <input name="studentEmail" type="text" class="form-control" placeholder="Email"/>
                    </div>
                </div>
            </div>

            <button type="button" class="btn btn-secondary btn-sm mb-3"
                    onclick="addStudentRow()">+ Добавить студента</button>
            <br/>
            <button type="submit" class="btn btn-success">Добавить группу</button>
        </form>
    </div>

    <a href="WelcomeServlet" class="btn btn-secondary">← На главную</a>

</div>

<script>
    let ctxGroup    = '';
    let ctxFullName = '';
    let ctxField    = '';
    let ctxMenuX    = 0;
    let ctxMenuY    = 0;

    function placeMenu(el) {
        el.style.display = 'block';
        let x = ctxMenuX;
        let y = ctxMenuY;
        if (x + el.offsetWidth  > window.innerWidth)  x = window.innerWidth  - el.offsetWidth  - 8;
        if (y + el.offsetHeight > window.innerHeight) y = window.innerHeight - el.offsetHeight - 8;
        el.style.left = x + 'px';
        el.style.top  = y + 'px';
    }

    function closeAll() {
        ['ctxGroupMenu','ctxNameMenu','ctxFieldMenu','editPanel']
            .forEach(id => document.getElementById(id).style.display = 'none');
    }

    function showGroupCtx(event, el) {
        event.preventDefault();
        ctxGroup = el.dataset.group;
        ctxMenuX = event.clientX;
        ctxMenuY = event.clientY;
        closeAll();
        placeMenu(document.getElementById('ctxGroupMenu'));
    }

    function showNameCtx(event, el) {
        event.preventDefault();
        ctxGroup    = el.dataset.group;
        ctxFullName = el.dataset.fullname;
        ctxMenuX    = event.clientX;
        ctxMenuY    = event.clientY;
        closeAll();
        placeMenu(document.getElementById('ctxNameMenu'));
    }

    function showFieldCtx(event, el) {
        event.preventDefault();
        ctxGroup    = el.dataset.group;
        ctxFullName = el.dataset.fullname;
        ctxField    = el.dataset.field;
        ctxMenuX    = event.clientX;
        ctxMenuY    = event.clientY;
        closeAll();
        document.getElementById('ctxFieldLabel').textContent =
            'Редактировать ' + (ctxField === 'phone' ? 'телефон' : 'email');
        placeMenu(document.getElementById('ctxFieldMenu'));
    }

    document.addEventListener('click', e => {
        if (!e.target.closest('#ctxGroupMenu') &&
            !e.target.closest('#ctxNameMenu') &&
            !e.target.closest('#ctxFieldMenu') &&
            !e.target.closest('#editPanel')) {
            closeAll();
        }
    });
    document.addEventListener('contextmenu', e => {
        if (!e.target.classList.contains('ctx-group-name') &&
            !e.target.classList.contains('ctx-name') &&
            !e.target.classList.contains('ctx-field')) {
            closeAll();
        }
    });

    function removeGroup() {
        if (!confirm('Удалить группу ' + ctxGroup + '? Это действие нельзя отменить.')) return;
        document.getElementById('rgGroupName').value = ctxGroup;
        document.getElementById('removeGroupForm').submit();
    }

    function removeStudent() {
        document.getElementById('rsGroupName').value = ctxGroup;
        document.getElementById('rsFullName').value  = ctxFullName;
        document.getElementById('removeStudentForm').submit();
    }

    function openEditPanel() {
        document.getElementById('ctxFieldMenu').style.display = 'none';
        const panel = document.getElementById('editPanel');
        placeMenu(panel);
        const input = document.getElementById('editInput');
        input.placeholder = ctxField === 'phone' ? 'Новый телефон' : 'Новый email';
        input.value = '';
        input.focus();
    }

    function submitEdit() {
        document.getElementById('editAction').value  = ctxField === 'phone' ? 'editPhone' : 'editEmail';
        document.getElementById('efGroupName').value = ctxGroup;
        document.getElementById('efFullName').value  = ctxFullName;
        document.getElementById('efNewValue').value  = document.getElementById('editInput').value;
        document.getElementById('editFieldForm').submit();
    }

    document.getElementById('editInput').addEventListener('keydown', e => {
        if (e.key === 'Enter')  submitEdit();
        if (e.key === 'Escape') document.getElementById('editPanel').style.display = 'none';
    });

    function toggleAddStudent(id) {
        const el = document.getElementById(id);
        el.style.display = el.style.display === 'none' ? '' : 'none';
    }

    function addStudentRow() {
        const container = document.getElementById('students-container');
        const row = document.createElement('div');
        row.className = 'form-row align-items-center mb-2 student-row';
        row.innerHTML = `
            <div class="col-4">
                <input name="studentFullName" type="text" class="form-control" placeholder="ФИО"/>
            </div>
            <div class="col-3">
                <input name="studentPhone" type="text" class="form-control" placeholder="Телефон"/>
            </div>
            <div class="col-4">
                <input name="studentEmail" type="text" class="form-control" placeholder="Email"/>
            </div>
            <div class="col-1 d-flex align-items-center">
                <button type="button" class="btn btn-outline-danger btn-sm"
                        onclick="removeRow(this)">&#10005;</button>
            </div>`;
        container.appendChild(row);
    }

    function removeRow(btn) {
        btn.closest('.student-row').remove();
    }
</script>
</body>
</html>