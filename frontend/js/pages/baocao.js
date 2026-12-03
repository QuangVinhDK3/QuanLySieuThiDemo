// PHẦN CỦA NGƯỜI C: Dashboard & báo cáo
// Demo giao diện: các con số và thanh biểu đồ tĩnh.
// Việc cần làm: thay số tĩnh bằng số tính từ dữ liệu mẫu khi có thời gian.

window.PAGES.baocao = {
  title: "Dashboard",

  render: function () {
    const sp = window.MOCK.sanPham;
    const tongTon = sp.reduce(function (s, x) { return s + x.tonKho; }, 0);
    const soCanDat = sp.filter(function (x) {
      return x.tonKho <= x.leadTime * x.runRate + x.safetyStock;
    }).length;
    const loSapHet = window.MOCK.loHang.filter(function (lo) {
      return soNgayConLai(lo.hanSuDung) <= 3;
    }).length;

    // Doanh thu mẫu theo ngày (triệu đồng)
    const doanhThu = [
      { ngay: "28/11", v: 8.2 }, { ngay: "29/11", v: 7.5 }, { ngay: "30/11", v: 9.1 },
      { ngay: "01/12", v: 10.4 }, { ngay: "02/12", v: 9.8 }, { ngay: "03/12", v: 6.3 }
    ];
    const max = Math.max.apply(null, doanhThu.map(function (d) { return d.v; }));

    const cot = doanhThu.map(function (d) {
      return `
        <div style="margin-bottom:8px;">
          <div style="display:flex;justify-content:space-between;"><span>${d.ngay}</span><span>${d.v} tr</span></div>
          <div class="bar"><div style="width:${Math.round(d.v / max * 100)}%"></div></div>
        </div>`;
    }).join("");

    return `
      <div class="stats">
        <div class="stat"><div class="label">Tổng tồn kho (SP)</div><div class="value">${tongTon}</div></div>
        <div class="stat"><div class="label">Sản phẩm cần đặt</div><div class="value">${soCanDat}</div></div>
        <div class="stat"><div class="label">Lô sắp hết hạn (≤3 ngày)</div><div class="value">${loSapHet}</div></div>
        <div class="stat"><div class="label">Doanh thu hôm nay</div><div class="value">6,3 tr</div></div>
      </div>
      <div class="grid">
        <div class="card">
          <h3>Doanh thu 6 ngày gần nhất (dữ liệu mẫu)</h3>
          ${cot}
        </div>
        <div class="card">
          <h3>Sản phẩm bán chậm</h3>
          <table>
            <thead><tr><th>Sản phẩm</th><th class="num">Tồn</th></tr></thead>
            <tbody>
              ${sp.filter(function (x) { return x.runRate <= 5; }).map(function (x) {
                return `<tr><td>${x.ten}</td><td class="num">${x.tonKho}</td></tr>`;
              }).join("")}
            </tbody>
          </table>
        </div>
      </div>`;
  }
};
