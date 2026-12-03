// PHẦN CỦA NGƯỜI B: Kho – nhập lô, FEFO, kiểm kê mù
// Demo giao diện: 3 tab. Dữ liệu lấy từ mock.js.
// Việc cần làm: làm đẹp giao diện, sau đó gắn logic FEFO và đối chiếu kiểm kê (ngày mai).

window.PAGES.kho = {
  title: "Kho & Quầy kệ",

  render: function () {
    return `
      <div class="tabs">
        <button class="active" data-tab="nhap">Nhập kho theo lô</button>
        <button data-tab="fefo">Lộ trình FEFO</button>
        <button data-tab="kiemke">Kiểm kê mù</button>
      </div>
      <div id="kho-body">${khoNhap()}</div>`;
  },

  afterRender: function () {
    const body = document.getElementById("kho-body");
    document.querySelectorAll(".tabs button").forEach(function (btn) {
      btn.addEventListener("click", function () {
        document.querySelectorAll(".tabs button").forEach(function (b) { b.classList.remove("active"); });
        btn.classList.add("active");
        const tab = btn.dataset.tab;
        body.innerHTML = tab === "nhap" ? khoNhap() : tab === "fefo" ? khoFefo() : khoKiemKe();
      });
    });
  }
};

function khoNhap() {
  return `
    <div class="card">
      <h3>Nhập lô hàng mới</h3>
      <div class="form-row">
        <div><label>Sản phẩm</label>
          <select>${window.MOCK.sanPham.map(function (s) { return `<option>${s.ma} – ${s.ten}</option>`; }).join("")}</select></div>
        <div><label>Mã lô (Batch No)</label><input value="LO-2607"></div>
        <div><label>Số lượng</label><input value="50" style="width:90px"></div>
        <div><label>Hạn sử dụng</label><input type="date" value="2026-12-20"></div>
        <div><label>Vị trí</label><input value="K2-T2" style="width:90px"></div>
        <button>Xác nhận nhập</button>
      </div>
      <p class="note">Form chỉ để hiển thị, chưa ghi vào dữ liệu.</p>
    </div>`;
}

function khoFefo() {
  // Sắp xếp lô theo hạn sử dụng gần nhất trước (FEFO)
  const ds = window.MOCK.loHang.slice().sort(function (a, b) {
    return a.hanSuDung.localeCompare(b.hanSuDung);
  });
  const rows = ds.map(function (lo, i) {
    const s = window.MOCK.sanPham.find(function (x) { return x.ma === lo.sp; });
    const ngay = soNgayConLai(lo.hanSuDung);
    const tag = ngay <= 1 ? "red" : ngay <= 3 ? "yellow" : "green";
    return `
      <tr>
        <td>${i + 1}</td>
        <td>${lo.lo}</td>
        <td>${s.ten}</td>
        <td class="num">${lo.soLuong}</td>
        <td>${lo.viTri}</td>
        <td><span class="tag ${tag}">${lo.hanSuDung}</span></td>
      </tr>`;
  }).join("");

  return `
    <div class="card">
      <h3>Thứ tự xuất hàng theo FEFO (hết hạn trước xuất trước)</h3>
      <table>
        <thead><tr><th>STT</th><th>Lô</th><th>Sản phẩm</th><th class="num">SL</th><th>Vị trí</th><th>Hạn SD</th></tr></thead>
        <tbody>${rows}</tbody>
      </table>
    </div>`;
}

function khoKiemKe() {
  // Kiểm kê mù: nhân viên đếm không thấy số sổ sách
  const rows = window.MOCK.loHang.map(function (lo) {
    const s = window.MOCK.sanPham.find(function (x) { return x.ma === lo.sp; });
    return `
      <tr>
        <td>${lo.viTri}</td>
        <td>${s.ten}</td>
        <td><input type="number" placeholder="Nhập số đếm" style="width:120px"></td>
      </tr>`;
  }).join("");

  return `
    <div class="card">
      <h3>Kiểm kê mù – nhân viên nhập số đếm thực tế</h3>
      <p class="note">Số sổ sách được ẩn để tránh ghi khống cho khớp. Sau khi nộp, hệ thống mới đối chiếu.</p>
      <table style="margin-top:10px;">
        <thead><tr><th>Vị trí</th><th>Sản phẩm</th><th>Số đếm thực tế</th></tr></thead>
        <tbody>${rows}</tbody>
      </table>
      <div style="margin-top:12px;"><button>Nộp kiểm kê</button></div>
    </div>`;
}
