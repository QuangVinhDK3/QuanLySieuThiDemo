// PHẦN CỦA NGƯỜI A: Khuyến mãi & Dynamic Markdown
// Demo giao diện: bảng bậc giảm giá và bảng giá thực tế theo từng lô.
// Giá sau giảm đang tính sẵn để hiển thị, sẽ chuyển thành logic thật vào ngày mai.

window.PAGES.khuyenmai = {
  title: "Khuyến mãi & Markdown",

  render: function () {
    const bac = window.MOCK.bacGiamGia.map(function (b) {
      return `<tr><td>${b.tuNgay} – ${b.denNgay} ngày</td><td class="num">${b.tyLe}%</td></tr>`;
    }).join("");

    const sp = window.MOCK.sanPham;
    const dong = window.MOCK.loHang.map(function (lo) {
      const s = sp.find(function (x) { return x.ma === lo.sp; });
      const ngay = soNgayConLai(lo.hanSuDung);
      const bacApDung = window.MOCK.bacGiamGia.find(function (b) { return ngay >= b.tuNgay && ngay <= b.denNgay; });
      const tyLe = bacApDung ? bacApDung.tyLe : 0;
      const giaSau = Math.round(s.gia * (1 - tyLe / 100));
      const tag = ngay <= 1 ? "red" : ngay <= 3 ? "yellow" : "green";
      return `
        <tr>
          <td>${lo.lo}</td>
          <td>${s.ten}</td>
          <td><span class="tag ${tag}">${ngay} ngày</span></td>
          <td class="num">${formatVND(s.gia)}</td>
          <td class="num">${tyLe}%</td>
          <td class="num">${formatVND(giaSau)}</td>
        </tr>`;
    }).join("");

    return `
      <div class="grid">
        <div class="card">
          <h3>Giá theo từng lô (Dynamic Markdown)</h3>
          <table>
            <thead><tr><th>Lô</th><th>Sản phẩm</th><th>Còn hạn</th><th class="num">Giá gốc</th><th class="num">Giảm</th><th class="num">Giá bán</th></tr></thead>
            <tbody>${dong}</tbody>
          </table>
        </div>

        <div>
          <div class="card">
            <h3>Bậc giảm giá</h3>
            <table>
              <thead><tr><th>Số ngày còn lại</th><th class="num">Giảm</th></tr></thead>
              <tbody>${bac}</tbody>
            </table>
          </div>
          <div class="card">
            <h3>Chương trình đang chạy</h3>
            <p>Khuyến mãi "Cuối tuần giảm 10%"</p>
            <p class="note">Ngân sách: 5.000.000 đ – đã dùng 1.200.000 đ</p>
            <div class="bar" style="margin-top:8px;"><div style="width:24%"></div></div>
          </div>
        </div>
      </div>`;
  }
};
