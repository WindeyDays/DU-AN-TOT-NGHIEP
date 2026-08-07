// ============================================================
// notifications.js — chuông thông báo dùng chung cho header
// khách hàng và topbar admin/nhân viên. Gọi NotificationServlet
// (JSON) để lấy danh sách + số chưa đọc, poll mỗi 20 giây.
// ============================================================
(function () {
  var POLL_INTERVAL_MS = 20000;
  var CONTEXT_PATH = (function () {
    // Lấy context path từ chính URL script này (assets/js/notifications.js)
    var scripts = document.getElementsByTagName('script');
    var src = scripts[scripts.length - 1].src;
    var idx = src.indexOf('/assets/js/notifications.js');
    return idx >= 0 ? src.substring(0, idx).replace(location.origin, '') : '';
  })();

  document.addEventListener('DOMContentLoaded', function () {
    var bell = document.getElementById('notifBell');
    if (!bell) return; // fragment không render (chưa đăng nhập)

    var btn = document.getElementById('notifBellBtn');
    var badge = document.getElementById('notifBellBadge');
    var dropdown = document.getElementById('notifDropdown');
    var list = document.getElementById('notifDropdownList');
    var markAllBtn = document.getElementById('notifMarkAllBtn');
    var viewAllUrl = bell.getAttribute('data-view-all');

    var apiUrl = CONTEXT_PATH + '/NotificationServlet';
    var loadedOnce = false;

    function escapeHtml(str) {
      var div = document.createElement('div');
      div.textContent = str == null ? '' : str;
      return div.innerHTML;
    }

    function renderList(items) {
      if (!items.length) {
        list.innerHTML = '<p class="notif-empty">Chưa có thông báo nào.</p>';
        return;
      }
      var html = items.map(function (n) {
        var unreadClass = n.isRead ? '' : ' is-unread';
        return (
          '<a href="javascript:void(0)" class="notif-item' + unreadClass + '" data-id="' + n.id + '" data-order-id="' + (n.relatedOrderId || '') + '">' +
          '<p class="notif-item-title">' + escapeHtml(n.title) + '</p>' +
          '<p class="notif-item-content">' + escapeHtml(n.content) + '</p>' +
          '<span class="notif-item-time">' + escapeHtml(n.createdDate) + '</span>' +
          '</a>'
        );
      }).join('');
      list.innerHTML = html;
    }

    function loadList() {
      fetch(apiUrl + '?action=list&limit=8', { credentials: 'same-origin' })
        .then(function (res) { return res.json(); })
        .then(function (data) {
          if (data.error) return;
          renderList(data);
          loadedOnce = true;
        })
        .catch(function () {
          list.innerHTML = '<p class="notif-empty">Không tải được thông báo.</p>';
        });
    }

    function updateBadge() {
      fetch(apiUrl + '?action=unreadCount', { credentials: 'same-origin' })
        .then(function (res) { return res.json(); })
        .then(function (data) {
          if (data.error) return;
          var count = data.count || 0;
          if (count > 0) {
            badge.textContent = count > 99 ? '99+' : String(count);
            badge.hidden = false;
          } else {
            badge.hidden = true;
          }
        })
        .catch(function () {});
    }

    function toggleDropdown(forceOpen) {
      var willOpen = forceOpen !== undefined ? forceOpen : dropdown.hidden;
      dropdown.hidden = !willOpen;
      if (willOpen && !loadedOnce) {
        loadList();
      }
    }

    btn.addEventListener('click', function (e) {
      e.stopPropagation();
      toggleDropdown();
    });

    document.addEventListener('click', function (e) {
      if (!dropdown.hidden && !bell.contains(e.target)) {
        toggleDropdown(false);
      }
    });

    // Bấm vào 1 thông báo -> đánh dấu đã đọc + điều hướng nếu có đơn liên quan
    list.addEventListener('click', function (e) {
      var item = e.target.closest('.notif-item');
      if (!item) return;
      var id = item.getAttribute('data-id');
      var orderId = item.getAttribute('data-order-id');

      fetch(apiUrl + '?action=markRead&id=' + encodeURIComponent(id), {
        method: 'POST',
        credentials: 'same-origin'
      }).then(function () {
        item.classList.remove('is-unread');
        updateBadge();
      });

      // Đơn khách hàng -> nhảy thẳng tới OrderServlet?action=detail&id=X
      // Đơn admin/nhân viên -> nhảy tới danh sách đơn kèm ?highlight=X để tự cuộn tới
      // và tô sáng đúng dòng đơn đó (orders.jsp xử lý tham số này).
      if (orderId) {
        var isStaffView = viewAllUrl.indexOf('/admin/') !== -1 || viewAllUrl.indexOf('/employee/') !== -1;
        if (isStaffView) {
          window.location.href = CONTEXT_PATH + '/employee/OrderListServlet?highlight=' + encodeURIComponent(orderId);
        } else {
          window.location.href = CONTEXT_PATH + '/OrderServlet?action=detail&id=' + encodeURIComponent(orderId);
        }
      }
    });

    markAllBtn.addEventListener('click', function (e) {
      e.stopPropagation();
      fetch(apiUrl + '?action=markAllRead', { method: 'POST', credentials: 'same-origin' })
        .then(function () {
          document.querySelectorAll('.notif-item.is-unread').forEach(function (el) {
            el.classList.remove('is-unread');
          });
          updateBadge();
        });
    });

    updateBadge();
    setInterval(updateBadge, POLL_INTERVAL_MS);
  });
})();
