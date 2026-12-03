// PHẦN CỦA NGƯỜI C: Mua hàng – đề xuất đặt hàng Smart ROP
// Công thức: ROP = Lead Time × Run rate + Safety Stock
// Khi tồn kho <= ROP thì sản phẩm cần đặt hàng.
// Demo giao diện: đã tính sẵn ROP để hiển thị. Logic đầy đủ sẽ làm ngày mai.

window.PAGES.muahang = {
  title: "Đề xuất đặt hàng",

  render: function () {
    const rows = window.MOCK.sanPham.map(function (s) {
      const rop = s.leadTime * s.runRate + s.safetyStock;
      const canDat = s.tonKho <= rop;
      const soLuongDeXuat = canDat ? Math.max(rop * 2 - s.tonKho, 0) : 0;
      const tag = canDat ? "red" : "green";
      return `
        <tr>
          <td>${s.ma}</td>
          <td>${s.ten}</td>
          <td class="num">${s.tonKho}</td>
          <td class="num">${s.runRate}</td>
          <td class="num">${s.leadTime}</td>
          <td class="num">${s.safetyStock}</td>
          <td class="num">${rop}</td>
          <td><span class="tag ${tag}">${canDat ? "Cần đặt" : "Đủ hàng"}</span></td>
          <td class="num">${soLuongDeXuat || "-"}</td>
        </tr>`;
    }).join("");

    return `
      <div class="card">
        <h3>Smart ROP – gợi ý đặt hàng</h3>
        <table>
          <thead>
            <tr>
              <th>Mã</th><th>Sản phẩm</th>
              <th class="num">Tồn</th><th class="num">Run rate/ngày</th>
              <th class="num">Lead time (ngày)</th><th class="num">Safety stock</th>
              <th class="num">ROP</th><th>Trạng thái</th><th class="num">Đề xuất SL</th>
            </tr>
          </thead>
          <tbody>${rows}</tbody>
        </table>
        <p class="note">ROP = Lead time × Run rate + Safety stock. Số đề xuất hiển thị mẫu, chưa phải thuật toán thật.</p>
        <div style="margin-top:12px;"><button>Tạo phiếu đề xuất</button></div>
      </div>`;
  }
};
