// Dữ liệu mẫu dùng chung cho cả nhóm.
// Ngày "hôm nay" cố định là 2026-12-03 để demo ổn định.
// Ai cần thêm dữ liệu thì thêm vào đây, đừng sửa tên trường.

window.TODAY = "2026-12-03";
window.PAGES = window.PAGES || {};

window.MOCK = {
  // Sản phẩm: giá niêm yết, tồn kho tổng, tốc độ bán và thời gian giao (ngày)
  sanPham: [
    { ma: "SP001", ten: "Sữa tươi 1L",        gia: 32000, tonKho: 120, runRate: 15, leadTime: 2, safetyStock: 20, dynamicMarkdown: true },
    { ma: "SP002", ten: "Bánh quy bơ 200g",   gia: 25000, tonKho: 40,  runRate: 4,  leadTime: 5, safetyStock: 10, dynamicMarkdown: false },
    { ma: "SP003", ten: "Thịt heo ba chỉ kg", gia: 180000, tonKho: 15, runRate: 6,  leadTime: 1, safetyStock: 5,  dynamicMarkdown: true },
    { ma: "SP004", ten: "Nước ngọt lon 330ml", gia: 12000, tonKho: 300, runRate: 40, leadTime: 3, safetyStock: 50, dynamicMarkdown: false },
    { ma: "SP005", ten: "Rau cải xanh 500g",  gia: 15000, tonKho: 22,  runRate: 8,  leadTime: 1, safetyStock: 8,  dynamicMarkdown: true }
  ],

  // Lô hàng: mỗi lô có hạn sử dụng riêng, dùng cho FEFO và Dynamic Markdown
  loHang: [
    { lo: "LO-2601", sp: "SP001", soLuong: 40, hanSuDung: "2026-12-05", viTri: "K1-T2" },
    { lo: "LO-2602", sp: "SP001", soLuong: 80, hanSuDung: "2026-12-12", viTri: "K1-T3" },
    { lo: "LO-2603", sp: "SP003", soLuong: 5,  hanSuDung: "2026-12-04", viTri: "K3-T1" },
    { lo: "LO-2604", sp: "SP003", soLuong: 10, hanSuDung: "2026-12-07", viTri: "K3-T2" },
    { lo: "LO-2605", sp: "SP005", soLuong: 22, hanSuDung: "2026-12-06", viTri: "K4-T1" },
    { lo: "LO-2606", sp: "SP002", soLuong: 40, hanSuDung: "2027-03-01", viTri: "K2-T1" }
  ],

  // Bậc giảm giá Dynamic Markdown (số ngày còn lại -> % giảm)
  bacGiamGia: [
    { tuNgay: 0, denNgay: 1, tyLe: 50 },
    { tuNgay: 2, denNgay: 3, tyLe: 30 },
    { tuNgay: 4, denNgay: 5, tyLe: 15 }
  ],

  // Hóa đơn mẫu cho màn POS
  giohang: [
    { ma: "SP001", ten: "Sữa tươi 1L", soLuong: 2, gia: 32000 },
    { ma: "SP004", ten: "Nước ngọt lon 330ml", soLuong: 6, gia: 12000 }
  ]
};

// Hàm nhỏ dùng chung: định dạng tiền VND
window.formatVND = function (n) {
  return Number(n).toLocaleString("vi-VN") + " đ";
};

// Số ngày còn lại từ hôm nay đến hạn sử dụng
window.soNgayConLai = function (hanSuDung) {
  const a = new Date(window.TODAY);
  const b = new Date(hanSuDung);
  return Math.round((b - a) / (1000 * 60 * 60 * 24));
};
