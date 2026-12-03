// PHẦN CỦA NGƯỜI A: Bán hàng POS
// Demo giao diện: giỏ hàng cố định từ mock.js, chưa tính giá tự động.
// Việc cần làm: làm đẹp giao diện, sau đó gắn logic thanh toán (ngày mai).

window.PAGES.pos = {
  title: "Bán hàng POS",

  render: function () {
    const rows = window.MOCK.giohang.map(function (item) {
      const thanhTien = item.soLuong * item.gia;
      return `
        <tr>
          <td>${item.ma}</td>
          <td>${item.ten}</td>
          <td class="num">${item.soLuong}</td>
          <td class="num">${formatVND(item.gia)}</td>
          <td class="num">${formatVND(thanhTien)}</td>
        </tr>`;
    }).join("");

    const tong = window.MOCK.giohang.reduce(function (s, i) { return s + i.soLuong * i.gia; }, 0);

    return `
      <div class="grid">
        <div class="card">
          <h3>Giỏ hàng</h3>
          <div class="form-row">
            <div><label>Quét mã vạch / mã sản phẩm</label><input id="pos-ma" placeholder="VD: SP001"></div>
            <button id="pos-them">Thêm</button>
          </div>
          <table>
            <thead><tr><th>Mã</th><th>Tên hàng</th><th class="num">SL</th><th class="num">Đơn giá</th><th class="num">Thành tiền</th></tr></thead>
            <tbody>${rows}</tbody>
          </table>
          <div class="total">Tổng cộng: ${formatVND(tong)}</div>
        </div>

        <div class="card">
          <h3>Thanh toán</h3>
          <p class="note">Hóa đơn ${"HD-DEMO-0001"}</p>
          <div style="margin:14px 0;">
            <button>Tiền mặt</button>
            <button class="secondary">Chuyển khoản QR</button>
          </div>
          <label>Khách đưa</label>
          <input placeholder="Nhập số tiền" style="width:100%;margin-bottom:10px;">
          <button style="width:100%;">Hoàn tất giao dịch</button>
          <p class="note">Nút hoạt động sẽ được gắn logic vào ngày mai.</p>
        </div>
      </div>`;
  }
};
