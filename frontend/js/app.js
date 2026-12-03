// Khung chung: tạo menu và chuyển trang theo #hash.
// Không cần sửa file này khi thêm trang, chỉ cần khai báo trang trong js/pages/.

(function () {
  const menu = document.getElementById("menu");
  const page = document.getElementById("page");
  const title = document.getElementById("page-title");

  const ORDER = ["pos", "khuyenmai", "kho", "muahang", "baocao"];

  // Tạo menu từ danh sách trang
  ORDER.forEach(function (key) {
    const p = window.PAGES[key];
    if (!p) return;
    const a = document.createElement("a");
    a.href = "#" + key;
    a.textContent = p.title;
    a.dataset.key = key;
    menu.appendChild(a);
  });

  function show() {
    const key = (location.hash || "#" + ORDER[0]).slice(1);
    const p = window.PAGES[key] || window.PAGES[ORDER[0]];
    const realKey = window.PAGES[key] ? key : ORDER[0];

    title.textContent = p.title;
    page.innerHTML = p.render();

    menu.querySelectorAll("a").forEach(function (a) {
      a.classList.toggle("active", a.dataset.key === realKey);
    });

    if (typeof p.afterRender === "function") p.afterRender();
  }

  window.addEventListener("hashchange", show);
  show();
})();
