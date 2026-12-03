# Quản lý Siêu thị Thông minh – Bản demo đơn giản

Mở `frontend/index.html` bằng trình duyệt là chạy được, không cần cài đặt gì.

## Cấu trúc
- `frontend/index.html`: khung trang (menu bên trái, nội dung bên phải).
- `frontend/css/style.css`: giao diện chung.
- `frontend/js/mock.js`: dữ liệu mẫu dùng chung. Thêm dữ liệu ở đây, đừng đổi tên trường.
- `frontend/js/app.js`: khung chung chuyển trang. Không cần sửa khi làm trang mới.
- `frontend/js/pages/`: mỗi file là một trang, mỗi người làm file của mình.
- `db/01_QuanLySieuThiThongMinh.sql`: script tạo CSDL (chạy trong SQL Server). Script sẽ xóa CSDL cũ cùng tên nếu có.
- `docs/`: sơ đồ và báo cáo.

## Phân công
| Người | File | Việc |
|---|---|---|
| A | `pos.js`, `khuyenmai.js` | Giao diện POS, bảng giá Dynamic Markdown theo lô |
| B | `kho.js` | Nhập lô, lộ trình FEFO, kiểm kê mù |
| C | `muahang.js`, `baocao.js` | Đề xuất đặt hàng Smart ROP, dashboard |

## Ghi chú
- Các nút hiện chỉ để hiển thị, chưa ghi dữ liệu. Logic sẽ gắn vào sáng mai.
- Công thức ROP: ROP = Lead time × Run rate + Safety stock.
- Công thức giảm giá: giá bán = giá gốc × (1 − tỷ lệ giảm), tỷ lệ theo số ngày còn hạn.
