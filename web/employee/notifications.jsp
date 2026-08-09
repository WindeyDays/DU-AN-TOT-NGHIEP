<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" import="Models.Users" %>
<%
    Users notifStaff = (Users) session.getAttribute("staff");
    if (notifStaff == null) {
        response.sendRedirect(request.getContextPath() + "/staff/login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Thông báo - Nhân viên</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">
</head>
<body>
<jsp:include page="_nav.jsp"/>

<main class="content">
    <div class="toolbar" style="display:flex;justify-content:space-between;align-items:center;">
        <h1 style="margin:0;font-size:18px;">Thông báo</h1>
        <button type="button" id="pageMarkAllBtn" style="background:none;border:none;color:#2f5fa3;font-size:13px;font-weight:600;cursor:pointer;">Đánh dấu đã đọc tất cả</button>
    </div>
    <div id="pageNotifList" style="background:#fff;border-radius:6px;border:1px solid #e0e2e8;overflow:hidden;margin-top:12px;">
        <p style="padding:24px;text-align:center;color:#7a7a86;">Đang tải...</p>
    </div>
</main>

<script>
(function () {
    var apiUrl = '${pageContext.request.contextPath}/NotificationServlet';
    var list = document.getElementById('pageNotifList');

    function escapeHtml(str) {
        var div = document.createElement('div');
        div.textContent = str == null ? '' : str;
        return div.innerHTML;
    }

    function render(items) {
        if (!items.length) {
            list.innerHTML = '<p style="padding:24px;text-align:center;color:#7a7a86;">Chưa có thông báo nào.</p>';
            return;
        }
        list.innerHTML = items.map(function (n) {
            var unreadStyle = n.isRead ? '' : 'background:#fdecec;';
            return (
                '<a href="javascript:void(0)" class="notif-item" data-id="' + n.id + '" data-order-id="' + (n.relatedOrderId || '') + '" ' +
                'style="display:block;padding:14px 16px;border-bottom:1px solid #ececf1;text-decoration:none;' + unreadStyle + '">' +
                '<p style="margin:0 0 4px;font-size:14px;font-weight:700;color:#1f2430;">' + escapeHtml(n.title) + '</p>' +
                '<p style="margin:0 0 6px;font-size:13px;line-height:1.6;color:#5b6070;">' + escapeHtml(n.content) + '</p>' +
                '<span style="font-size:11.5px;color:#9c9ca8;">' + escapeHtml(n.createdDate) + '</span>' +
                '</a>'
            );
        }).join('');
    }

    function load() {
        fetch(apiUrl + '?action=list&limit=50', { credentials: 'same-origin' })
            .then(function (res) { return res.json(); })
            .then(function (data) { if (!data.error) render(data); })
            .catch(function () {
                list.innerHTML = '<p style="padding:24px;text-align:center;color:#7a7a86;">Không tải được thông báo.</p>';
            });
    }

    list.addEventListener('click', function (e) {
        var item = e.target.closest('.notif-item');
        if (!item) return;
        var id = item.getAttribute('data-id');
        var orderId = item.getAttribute('data-order-id');
        fetch(apiUrl + '?action=markRead&id=' + encodeURIComponent(id), { method: 'POST', credentials: 'same-origin' })
            .then(function () { item.style.background = '#fff'; });
        if (orderId) {
            window.location.href = '${pageContext.request.contextPath}/employee/OrderListServlet';
        }
    });

    document.getElementById('pageMarkAllBtn').addEventListener('click', function () {
        fetch(apiUrl + '?action=markAllRead', { method: 'POST', credentials: 'same-origin' })
            .then(function () {
                document.querySelectorAll('#pageNotifList .notif-item').forEach(function (el) { el.style.background = '#fff'; });
            });
    });

    load();
})();
</script>
</body>
</html>
