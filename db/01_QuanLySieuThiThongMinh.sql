USE master;
GO
IF DB_ID(N'QuanLySieuThiThongMinh') IS NOT NULL
BEGIN
    ALTER DATABASE QuanLySieuThiThongMinh SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE QuanLySieuThiThongMinh;
END;
GO

CREATE DATABASE QuanLySieuThiThongMinh;
GO
USE QuanLySieuThiThongMinh;
GO

-- =============================================
-- 1. PHÂN QUYỀN (RBAC) & NHẬT KÝ KIỂM TOÁN (APPEND-ONLY)
-- =============================================
CREATE TABLE VaiTroRBAC (
    maVaiTro NVARCHAR(30) PRIMARY KEY,
    tenVaiTro NVARCHAR(100) NOT NULL,
    moTaQuyenHan NVARCHAR(255) NULL
);

CREATE TABLE NguoiDung (
    maNguoiDung NVARCHAR(30) PRIMARY KEY,
    tenDangNhap NVARCHAR(50) NOT NULL UNIQUE,
    matKhau NVARCHAR(255) NOT NULL,
    hoTen NVARCHAR(100) NOT NULL,
    soDienThoai NVARCHAR(20) NULL,
    trangThaiHoatDong NVARCHAR(30) NOT NULL DEFAULT N'HoatDong',
    maVaiTro NVARCHAR(30) NOT NULL,
    rowVersion ROWVERSION,
    CONSTRAINT FK_NguoiDung_VaiTro FOREIGN KEY (maVaiTro) REFERENCES VaiTroRBAC(maVaiTro)
);

CREATE TABLE NhatKyKiemToanAuditLog (
    maLog BIGINT IDENTITY(1,1) PRIMARY KEY,
    thoiGianThaoTac DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    hanhDongThaoTac NVARCHAR(100) NOT NULL,
    tenBangAnhHuong NVARCHAR(100) NOT NULL,
    maBanGhi NVARCHAR(100) NULL,
    giaTriCu NVARCHAR(MAX) NULL,
    giaTriMoi NVARCHAR(MAX) NULL,
    diaChiIP NVARCHAR(50) NULL,
    maNguoiDung NVARCHAR(30) NULL,
    CONSTRAINT FK_AuditLog_NguoiDung FOREIGN KEY (maNguoiDung) REFERENCES NguoiDung(maNguoiDung)
);
GO

CREATE TRIGGER TRG_NhatKyKiemToanAuditLog_AppendOnly
ON NhatKyKiemToanAuditLog
INSTEAD OF UPDATE, DELETE
AS
BEGIN
    RAISERROR (N'NhatKyKiemToanAuditLog la nhat ky Append-only, khong duoc phep sua hoac xoa.', 16, 1);
    ROLLBACK TRANSACTION;
END;
GO

-- =============================================
-- 2. DANH MỤC, SẢN PHẨM, QUY ĐỔI ĐVT & VỊ TRÍ PLANOGRAM
-- =============================================
CREATE TABLE DanhMuc (
    maDanhMuc NVARCHAR(30) PRIMARY KEY,
    tenDanhMuc NVARCHAR(120) NOT NULL,
    capDanhMuc INT NOT NULL DEFAULT 1,
    trangThai NVARCHAR(30) NOT NULL DEFAULT N'HoatDong',
    maDanhMucCha NVARCHAR(30) NULL,
    CONSTRAINT FK_DanhMuc_Cha FOREIGN KEY (maDanhMucCha) REFERENCES DanhMuc(maDanhMuc)
);

CREATE TABLE NhaCungCap (
    maNCC NVARCHAR(30) PRIMARY KEY,
    tenNCC NVARCHAR(150) NOT NULL,
    soDienThoai NVARCHAR(20) NULL,
    email NVARCHAR(100) NULL,
    leadTimeGiaoHang INT NOT NULL DEFAULT 1 CHECK (leadTimeGiaoHang >= 0),
    hanMucCongNo DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (hanMucCongNo >= 0),
    congNoHienTai DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (congNoHienTai >= 0),
    trangThai NVARCHAR(30) NOT NULL DEFAULT N'HoatDong',
    rowVersion ROWVERSION
);

CREATE TABLE SanPham (
    maSanPham NVARCHAR(30) PRIMARY KEY,
    tenSanPham NVARCHAR(150) NOT NULL,
    thuongHieu NVARCHAR(100) NULL,
    maPLU NVARCHAR(30) NULL UNIQUE,
    apDungDynamicMarkdown BIT NOT NULL DEFAULT 0,
    tonKhoTong DECIMAL(18,3) NOT NULL DEFAULT 0 CHECK (tonKhoTong >= 0),
    safetyStock DECIMAL(18,3) NOT NULL DEFAULT 0 CHECK (safetyStock >= 0),
    trangThaiKinhDoanh NVARCHAR(30) NOT NULL DEFAULT N'DangBan',
    maDanhMuc NVARCHAR(30) NOT NULL,
    maNCCMacDinh NVARCHAR(30) NULL,
    rowVersion ROWVERSION,
    CONSTRAINT FK_SanPham_DanhMuc FOREIGN KEY (maDanhMuc) REFERENCES DanhMuc(maDanhMuc),
    CONSTRAINT FK_SanPham_NCCMacDinh FOREIGN KEY (maNCCMacDinh) REFERENCES NhaCungCap(maNCC)
);

CREATE TABLE DonViTinhQuyDoi (
    maDVT NVARCHAR(30) PRIMARY KEY,
    tenDonVi NVARCHAR(30) NOT NULL,
    heSoQuyDoi INT NOT NULL CHECK (heSoQuyDoi > 1),
    maVach NVARCHAR(50) NOT NULL UNIQUE,
    barcode NVARCHAR(50) NULL,
    donGiaBan DECIMAL(18,2) NOT NULL CHECK (donGiaBan >= 0),
    trangThai NVARCHAR(30) NOT NULL DEFAULT N'HoatDong',
    maSanPham NVARCHAR(30) NOT NULL,
    CONSTRAINT FK_DVTQuyDoi_SanPham FOREIGN KEY (maSanPham) REFERENCES SanPham(maSanPham)
);

CREATE TABLE ViTriPlanogram (
    maViTri NVARCHAR(30) PRIMARY KEY,
    phanVung NVARCHAR(30) NOT NULL CHECK (phanVung IN (N'KhoLuuTru', N'QuayKeTrungBay')),
    sucChuaToiDa DECIMAL(18,3) NOT NULL CHECK (sucChuaToiDa > 0),
    mucTonToiThieuShelf DECIMAL(18,3) NOT NULL DEFAULT 0 CHECK (mucTonToiThieuShelf >= 0),
    mucTonToiDaShelf DECIMAL(18,3) NOT NULL DEFAULT 0 CHECK (mucTonToiDaShelf >= 0),
    trangThai NVARCHAR(30) NOT NULL DEFAULT N'HoatDong',
    maSanPhamLienKet NVARCHAR(30) NULL,
    CONSTRAINT FK_ViTriPlanogram_SanPham FOREIGN KEY (maSanPhamLienKet) REFERENCES SanPham(maSanPham)
);

CREATE TABLE LoHang (
    maLoBatchNo NVARCHAR(40) PRIMARY KEY,
    ngaySanXuat DATE NULL,
    hanSuDungEXP DATE NULL,
    ngayNhap DATE NOT NULL DEFAULT CAST(SYSDATETIME() AS DATE),
    soLuongNhap DECIMAL(18,3) NOT NULL CHECK (soLuongNhap >= 0),
    soLuongTonKho DECIMAL(18,3) NOT NULL DEFAULT 0 CHECK (soLuongTonKho >= 0),
    soLuongTonQuayKe DECIMAL(18,3) NOT NULL DEFAULT 0 CHECK (soLuongTonQuayKe >= 0),
    trangThaiLo NVARCHAR(30) NOT NULL DEFAULT N'HoatDong',
    maSanPham NVARCHAR(30) NOT NULL,
    maViTri NVARCHAR(30) NULL,
    rowVersion ROWVERSION,
    CONSTRAINT FK_LoHang_SanPham FOREIGN KEY (maSanPham) REFERENCES SanPham(maSanPham),
    CONSTRAINT FK_LoHang_ViTri FOREIGN KEY (maViTri) REFERENCES ViTriPlanogram(maViTri)
);

-- =============================================
-- 3. CHÂM HÀNG FEFO, NHẬP KHO, KIỂM KÊ MÙ & XUẤT HỦY
-- =============================================
CREATE TABLE LenhChamHang (
    maLenhCham NVARCHAR(30) PRIMARY KEY,
    thoiGianTao DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    loaiLenh NVARCHAR(30) NOT NULL DEFAULT N'FEFO',
    trangThai NVARCHAR(30) NOT NULL DEFAULT N'ChoThucHien',
    maNhanVienKho NVARCHAR(30) NULL,
    maNhanVienQuayKe NVARCHAR(30) NULL,
    CONSTRAINT FK_LenhCham_NVKho FOREIGN KEY (maNhanVienKho) REFERENCES NguoiDung(maNguoiDung),
    CONSTRAINT FK_LenhCham_NVQuayKe FOREIGN KEY (maNhanVienQuayKe) REFERENCES NguoiDung(maNguoiDung)
);

CREATE TABLE ChiTietChamHang (
    maCTCham INT IDENTITY(1,1) PRIMARY KEY,
    soLuongYeuCau DECIMAL(18,3) NOT NULL CHECK (soLuongYeuCau > 0),
    soLuongThucLay DECIMAL(18,3) NOT NULL DEFAULT 0 CHECK (soLuongThucLay >= 0),
    soLuongThucXep DECIMAL(18,3) NOT NULL DEFAULT 0 CHECK (soLuongThucXep >= 0),
    lyDoChenhLech NVARCHAR(255) NULL,
    maLenhCham NVARCHAR(30) NOT NULL,
    maSanPham NVARCHAR(30) NOT NULL,
    maLoBatchNo NVARCHAR(40) NULL,
    maViTriNguon NVARCHAR(30) NULL,
    maViTriDich NVARCHAR(30) NULL,
    CONSTRAINT FK_CTCham_Lenh FOREIGN KEY (maLenhCham) REFERENCES LenhChamHang(maLenhCham),
    CONSTRAINT FK_CTCham_SanPham FOREIGN KEY (maSanPham) REFERENCES SanPham(maSanPham),
    CONSTRAINT FK_CTCham_Lo FOREIGN KEY (maLoBatchNo) REFERENCES LoHang(maLoBatchNo),
    CONSTRAINT FK_CTCham_ViTriNguon FOREIGN KEY (maViTriNguon) REFERENCES ViTriPlanogram(maViTri),
    CONSTRAINT FK_CTCham_ViTriDich FOREIGN KEY (maViTriDich) REFERENCES ViTriPlanogram(maViTri)
);

CREATE TABLE PhieuNhapKho (
    maPhieuNhap NVARCHAR(30) PRIMARY KEY,
    ngayNhap DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    soChungTuGiaoHangNCC NVARCHAR(50) NULL,
    tongTienNhap DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (tongTienNhap >= 0),
    trangThai NVARCHAR(30) NOT NULL DEFAULT N'DaNhap',
    maNCC NVARCHAR(30) NOT NULL,
    maNhanVienKho NVARCHAR(30) NOT NULL,
    CONSTRAINT FK_PhieuNhap_NCC FOREIGN KEY (maNCC) REFERENCES NhaCungCap(maNCC),
    CONSTRAINT FK_PhieuNhap_NVKho FOREIGN KEY (maNhanVienKho) REFERENCES NguoiDung(maNguoiDung)
);

CREATE TABLE CTPhieuNhapKho (
    maCTNhap INT IDENTITY(1,1) PRIMARY KEY,
    soLuongThucNhan DECIMAL(18,3) NOT NULL CHECK (soLuongThucNhan >= 0),
    donGiaNhap DECIMAL(18,2) NOT NULL CHECK (donGiaNhap >= 0),
    thanhTien DECIMAL(18,2) NOT NULL CHECK (thanhTien >= 0),
    maPhieuNhap NVARCHAR(30) NOT NULL,
    maSanPham NVARCHAR(30) NOT NULL,
    maLoBatchNo NVARCHAR(40) NULL,
    CONSTRAINT FK_CTNhap_Phieu FOREIGN KEY (maPhieuNhap) REFERENCES PhieuNhapKho(maPhieuNhap),
    CONSTRAINT FK_CTNhap_SanPham FOREIGN KEY (maSanPham) REFERENCES SanPham(maSanPham),
    CONSTRAINT FK_CTNhap_Lo FOREIGN KEY (maLoBatchNo) REFERENCES LoHang(maLoBatchNo)
);

CREATE TABLE PhieuKiemKe (
    maPhieuKiemKe NVARCHAR(30) PRIMARY KEY,
    ngayKiemKe DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    phanVungKiemKe NVARCHAR(30) NULL,
    trangThai NVARCHAR(30) NOT NULL DEFAULT N'DangKiem',
    maNguoiLap NVARCHAR(30) NOT NULL,
    maNguoiDuyet NVARCHAR(30) NULL,
    CONSTRAINT FK_PhieuKK_NguoiLap FOREIGN KEY (maNguoiLap) REFERENCES NguoiDung(maNguoiDung),
    CONSTRAINT FK_PhieuKK_NguoiDuyet FOREIGN KEY (maNguoiDuyet) REFERENCES NguoiDung(maNguoiDung)
);

CREATE TABLE CTPhieuKiemKe (
    maCTKiemKe INT IDENTITY(1,1) PRIMARY KEY,
    soLuongThucDem DECIMAL(18,3) NOT NULL CHECK (soLuongThucDem >= 0),
    soLuongSoSach DECIMAL(18,3) NOT NULL DEFAULT 0 CHECK (soLuongSoSach >= 0),
    doLech DECIMAL(18,3) NOT NULL DEFAULT 0,
    lyDoGiaiTrinh NVARCHAR(255) NULL,
    maPhieuKiemKe NVARCHAR(30) NOT NULL,
    maSanPham NVARCHAR(30) NOT NULL,
    maLoBatchNo NVARCHAR(40) NULL,
    maViTri NVARCHAR(30) NULL,
    CONSTRAINT FK_CTKK_Phieu FOREIGN KEY (maPhieuKiemKe) REFERENCES PhieuKiemKe(maPhieuKiemKe),
    CONSTRAINT FK_CTKK_SanPham FOREIGN KEY (maSanPham) REFERENCES SanPham(maSanPham),
    CONSTRAINT FK_CTKK_Lo FOREIGN KEY (maLoBatchNo) REFERENCES LoHang(maLoBatchNo),
    CONSTRAINT FK_CTKK_ViTri FOREIGN KEY (maViTri) REFERENCES ViTriPlanogram(maViTri)
);

CREATE TABLE BienBanXuatHuy (
    maBienBanHuy NVARCHAR(30) PRIMARY KEY,
    ngayLap DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    lyDoHuy NVARCHAR(255) NOT NULL,
    trangThai NVARCHAR(30) NOT NULL DEFAULT N'ChoDuyet',
    maNguoiLap NVARCHAR(30) NOT NULL,
    maNguoiDuyet NVARCHAR(30) NULL,
    CONSTRAINT FK_XuatHuy_NguoiLap FOREIGN KEY (maNguoiLap) REFERENCES NguoiDung(maNguoiDung),
    CONSTRAINT FK_XuatHuy_NguoiDuyet FOREIGN KEY (maNguoiDuyet) REFERENCES NguoiDung(maNguoiDung)
);

CREATE TABLE CTBienBanXuatHuy (
    maCTXuatHuy INT IDENTITY(1,1) PRIMARY KEY,
    soLuongHuy DECIMAL(18,3) NOT NULL CHECK (soLuongHuy > 0),
    giaTriUocTinh DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (giaTriUocTinh >= 0),
    maBienBanHuy NVARCHAR(30) NOT NULL,
    maSanPham NVARCHAR(30) NOT NULL,
    maLoBatchNo NVARCHAR(40) NULL,
    CONSTRAINT FK_CTXuatHuy_BienBan FOREIGN KEY (maBienBanHuy) REFERENCES BienBanXuatHuy(maBienBanHuy),
    CONSTRAINT FK_CTXuatHuy_SanPham FOREIGN KEY (maSanPham) REFERENCES SanPham(maSanPham),
    CONSTRAINT FK_CTXuatHuy_Lo FOREIGN KEY (maLoBatchNo) REFERENCES LoHang(maLoBatchNo)
);

-- =============================================
-- 4. MUA HÀNG SMART ROP, ĐƠN PO & CÔNG NỢ / ỦY NHIỆM CHI
-- =============================================
CREATE TABLE PhieuDeXuatMuaHang (
    maPhieuDX NVARCHAR(30) PRIMARY KEY,
    ngayLap DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    nguoiKhoiTao NVARCHAR(30) NOT NULL,
    tongTienDuKien DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (tongTienDuKien >= 0),
    trangThai NVARCHAR(30) NOT NULL DEFAULT N'Nhap',
    maNCC NVARCHAR(30) NOT NULL,
    CONSTRAINT FK_PhieuDX_NguoiKhoiTao FOREIGN KEY (nguoiKhoiTao) REFERENCES NguoiDung(maNguoiDung),
    CONSTRAINT FK_PhieuDX_NCC FOREIGN KEY (maNCC) REFERENCES NhaCungCap(maNCC)
);

CREATE TABLE CTPhieuDeXuat (
    maCTDeXuat INT IDENTITY(1,1) PRIMARY KEY,
    tonKhaDung DECIMAL(18,3) NOT NULL DEFAULT 0,
    runRateTheoNgay DECIMAL(18,3) NOT NULL DEFAULT 0,
    leadTime INT NOT NULL DEFAULT 0,
    giaTriROP DECIMAL(18,3) NOT NULL DEFAULT 0,
    soLuongDeXuat DECIMAL(18,3) NOT NULL CHECK (soLuongDeXuat > 0),
    soLuongDieuChinh DECIMAL(18,3) NULL CHECK (soLuongDieuChinh >= 0),
    lyDoDieuChinh NVARCHAR(255) NULL,
    maPhieuDX NVARCHAR(30) NOT NULL,
    maSanPham NVARCHAR(30) NOT NULL,
    CONSTRAINT FK_CTDX_Phieu FOREIGN KEY (maPhieuDX) REFERENCES PhieuDeXuatMuaHang(maPhieuDX),
    CONSTRAINT FK_CTDX_SanPham FOREIGN KEY (maSanPham) REFERENCES SanPham(maSanPham)
);

CREATE TABLE DonDatHangPO (
    soDonHangPO NVARCHAR(30) PRIMARY KEY,
    ngayDat DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    ngayGiaoDuKien DATE NULL,
    tongTienHang DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (tongTienHang >= 0),
    thueVAT DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (thueVAT >= 0),
    phiVanChuyen DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (phiVanChuyen >= 0),
    tongTienThanhToan DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (tongTienThanhToan >= 0),
    trangThai NVARCHAR(30) NOT NULL DEFAULT N'ChoDuyet',
    maPhieuDX NVARCHAR(30) NULL,
    maNCC NVARCHAR(30) NOT NULL,
    maNguoiDuyet NVARCHAR(30) NULL,
    rowVersion ROWVERSION,
    CONSTRAINT FK_PO_PhieuDX FOREIGN KEY (maPhieuDX) REFERENCES PhieuDeXuatMuaHang(maPhieuDX),
    CONSTRAINT FK_PO_NCC FOREIGN KEY (maNCC) REFERENCES NhaCungCap(maNCC),
    CONSTRAINT FK_PO_NguoiDuyet FOREIGN KEY (maNguoiDuyet) REFERENCES NguoiDung(maNguoiDung)
);

CREATE TABLE UyNhiemChi (
    maUNC NVARCHAR(30) PRIMARY KEY,
    ngayLapLenh DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    soTienChiThanhToan DECIMAL(18,2) NOT NULL CHECK (soTienChiThanhToan > 0),
    noiDungChuyenKhoan NVARCHAR(255) NULL,
    trangThai NVARCHAR(30) NOT NULL DEFAULT N'ChoDuyet',
    maNCC NVARCHAR(30) NOT NULL,
    maPhieuNhap NVARCHAR(30) NULL,
    maNguoiLap NVARCHAR(30) NOT NULL,
    maNguoiDuyet NVARCHAR(30) NULL,
    CONSTRAINT FK_UNC_NCC FOREIGN KEY (maNCC) REFERENCES NhaCungCap(maNCC),
    CONSTRAINT FK_UNC_PhieuNhap FOREIGN KEY (maPhieuNhap) REFERENCES PhieuNhapKho(maPhieuNhap),
    CONSTRAINT FK_UNC_NguoiLap FOREIGN KEY (maNguoiLap) REFERENCES NguoiDung(maNguoiDung),
    CONSTRAINT FK_UNC_NguoiDuyet FOREIGN KEY (maNguoiDuyet) REFERENCES NguoiDung(maNguoiDung)
);

-- =============================================
-- 5. KHUYẾN MÃI, DYNAMIC MARKDOWN & BÁN CHÉO
-- =============================================
CREATE TABLE ChuongTrinhKhuyenMai (
    maKhuyenMai NVARCHAR(30) PRIMARY KEY,
    tenChuongTrinh NVARCHAR(150) NOT NULL,
    loaiKhuyenMai NVARCHAR(50) NOT NULL,
    giaTriKhuyenMai DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (giaTriKhuyenMai >= 0),
    nganSachToiDa DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (nganSachToiDa >= 0),
    nganSachDaDung DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (nganSachDaDung >= 0),
    ngayBatDau DATETIME2 NOT NULL,
    ngayKetThuc DATETIME2 NOT NULL,
    trangThai NVARCHAR(30) NOT NULL DEFAULT N'HieuLuc',
    CONSTRAINT CK_CTKM_Ngay CHECK (ngayKetThuc >= ngayBatDau)
);

CREATE TABLE QuyTacDynamicMarkdown (
    maQuyTac NVARCHAR(30) PRIMARY KEY,
    tenQuyTac NVARCHAR(150) NOT NULL,
    giaSan DECIMAL(18,2) NULL CHECK (giaSan >= 0),
    ngayBatDau DATETIME2 NOT NULL,
    ngayKetThuc DATETIME2 NOT NULL,
    soPhienBan INT NOT NULL DEFAULT 1,
    trangThai NVARCHAR(30) NOT NULL DEFAULT N'HieuLuc',
    maDanhMuc NVARCHAR(30) NULL,
    maSanPham NVARCHAR(30) NULL,
    CONSTRAINT FK_DM_DanhMuc FOREIGN KEY (maDanhMuc) REFERENCES DanhMuc(maDanhMuc),
    CONSTRAINT FK_DM_SanPham FOREIGN KEY (maSanPham) REFERENCES SanPham(maSanPham),
    CONSTRAINT CK_DM_Ngay CHECK (ngayKetThuc >= ngayBatDau)
);

CREATE TABLE BacGiamGia (
    maBac INT IDENTITY(1,1) PRIMARY KEY,
    tuNgayConLai INT NOT NULL CHECK (tuNgayConLai >= 0),
    denNgayConLai INT NOT NULL CHECK (denNgayConLai >= 0),
    tyLeGiamPhanTram DECIMAL(5,2) NOT NULL CHECK (tyLeGiamPhanTram > 0 AND tyLeGiamPhanTram <= 100),
    maQuyTac NVARCHAR(30) NOT NULL,
    CONSTRAINT FK_BacGiamGia_QuyTac FOREIGN KEY (maQuyTac) REFERENCES QuyTacDynamicMarkdown(maQuyTac),
    CONSTRAINT CK_BacGiamGia_Ngay CHECK (denNgayConLai <= tuNgayConLai)
);

CREATE TABLE QuyTacBanCheo (
    maQuyTacBanCheo NVARCHAR(30) PRIMARY KEY,
    giaUuDai DECIMAL(18,2) NULL CHECK (giaUuDai >= 0),
    doUuTien INT NOT NULL DEFAULT 1,
    trangThai NVARCHAR(30) NOT NULL DEFAULT N'HoatDong',
    maSanPhamGoc NVARCHAR(30) NOT NULL,
    maSanPhamGoiY NVARCHAR(30) NOT NULL,
    CONSTRAINT FK_BanCheo_SPGoc FOREIGN KEY (maSanPhamGoc) REFERENCES SanPham(maSanPham),
    CONSTRAINT FK_BanCheo_SPGoiY FOREIGN KEY (maSanPhamGoiY) REFERENCES SanPham(maSanPham),
    CONSTRAINT CK_BanCheo_KhacSP CHECK (maSanPhamGoc <> maSanPhamGoiY)
);

-- =============================================
-- 6. KHÁCH HÀNG (CRM), KHIẾU NẠI, CA BÁN HÀNG, HÓA ĐƠN & ĐỔI TRẢ
-- =============================================
CREATE TABLE HangThe (
    maHangThe NVARCHAR(30) PRIMARY KEY,
    tenHangThe NVARCHAR(50) NOT NULL UNIQUE,
    nguongChiTieuTichLuy DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (nguongChiTieuTichLuy >= 0),
    tyLeTichDiem DECIMAL(5,2) NOT NULL DEFAULT 0 CHECK (tyLeTichDiem >= 0),
    giaTriQuyDoiDiem DECIMAL(18,2) NOT NULL DEFAULT 1 CHECK (giaTriQuyDoiDiem > 0),
    moTa NVARCHAR(255) NULL
);

CREATE TABLE HoiVien (
    maHoiVien NVARCHAR(30) PRIMARY KEY,
    soDienThoai NVARCHAR(20) NOT NULL UNIQUE,
    hoTenKhachHang NVARCHAR(100) NOT NULL,
    diemTichLuyHienTai INT NOT NULL DEFAULT 0 CHECK (diemTichLuyHienTai >= 0),
    tongChiTieuTichLuy DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (tongChiTieuTichLuy >= 0),
    trangThai NVARCHAR(30) NOT NULL DEFAULT N'HoatDong',
    maHangThe NVARCHAR(30) NOT NULL,
    rowVersion ROWVERSION,
    CONSTRAINT FK_HoiVien_HangThe FOREIGN KEY (maHangThe) REFERENCES HangThe(maHangThe)
);

CREATE TABLE PhieuKhieuNai (
    maKhieuNai NVARCHAR(30) PRIMARY KEY,
    ngayTiepNhan DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    loaiKhieuNai NVARCHAR(50) NOT NULL,
    noiDungKhieuNai NVARCHAR(MAX) NOT NULL,
    phuongAnGiaiQuyet NVARCHAR(MAX) NULL,
    trangThai NVARCHAR(30) NOT NULL DEFAULT N'DangXuLy',
    maHoiVien NVARCHAR(30) NULL,
    maNCC NVARCHAR(30) NULL,
    maNguoiTiepNhan NVARCHAR(30) NOT NULL,
    maNguoiXuLy NVARCHAR(30) NULL,
    CONSTRAINT FK_KhieuNai_HoiVien FOREIGN KEY (maHoiVien) REFERENCES HoiVien(maHoiVien),
    CONSTRAINT FK_KhieuNai_NCC FOREIGN KEY (maNCC) REFERENCES NhaCungCap(maNCC),
    CONSTRAINT FK_KhieuNai_TiepNhan FOREIGN KEY (maNguoiTiepNhan) REFERENCES NguoiDung(maNguoiDung),
    CONSTRAINT FK_KhieuNai_XuLy FOREIGN KEY (maNguoiXuLy) REFERENCES NguoiDung(maNguoiDung)
);

CREATE TABLE CaBanHang (
    maCa NVARCHAR(30) PRIMARY KEY,
    thoiGianMoCa DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    thoiGianDongCa DATETIME2 NULL,
    tienDauCa DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (tienDauCa >= 0),
    tienMatLyThuyet DECIMAL(18,2) NOT NULL DEFAULT 0,
    tienMatThucTe DECIMAL(18,2) NULL CHECK (tienMatThucTe >= 0),
    tienChenhLech DECIMAL(18,2) NULL,
    trangThai NVARCHAR(30) NOT NULL DEFAULT N'DangMo',
    maThuNgan NVARCHAR(30) NOT NULL,
    maKeToanXacNhan NVARCHAR(30) NULL,
    CONSTRAINT FK_Ca_ThuNgan FOREIGN KEY (maThuNgan) REFERENCES NguoiDung(maNguoiDung),
    CONSTRAINT FK_Ca_KeToan FOREIGN KEY (maKeToanXacNhan) REFERENCES NguoiDung(maNguoiDung)
);

CREATE TABLE HoaDon (
    maHoaDon NVARCHAR(30) PRIMARY KEY,
    thoiGianLap DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    tongTienGoc DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (tongTienGoc >= 0),
    tongTienGiamMarkdown DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (tongTienGiamMarkdown >= 0),
    tongTienGiamKhuyenMai DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (tongTienGiamKhuyenMai >= 0),
    soTienTruDiemHoiVien DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (soTienTruDiemHoiVien >= 0),
    tongTienThanhToan DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (tongTienThanhToan >= 0),
    cheDoOffline BIT NOT NULL DEFAULT 0,
    trangThai NVARCHAR(30) NOT NULL DEFAULT N'DaThanhToan',
    maCa NVARCHAR(30) NOT NULL,
    maHoiVien NVARCHAR(30) NULL,
    rowVersion ROWVERSION,
    CONSTRAINT FK_HoaDon_Ca FOREIGN KEY (maCa) REFERENCES CaBanHang(maCa),
    CONSTRAINT FK_HoaDon_HoiVien FOREIGN KEY (maHoiVien) REFERENCES HoiVien(maHoiVien)
);

CREATE TABLE CTHoaDon (
    maCTHoaDon INT IDENTITY(1,1) PRIMARY KEY,
    soLuongBan DECIMAL(18,3) NOT NULL CHECK (soLuongBan > 0),
    donViTinhBan NVARCHAR(30) NOT NULL,
    tyLeGiamMarkdown DECIMAL(5,2) NOT NULL DEFAULT 0 CHECK (tyLeGiamMarkdown >= 0 AND tyLeGiamMarkdown <= 100),
    soTienGiam DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (soTienGiam >= 0),
    thanhTien DECIMAL(18,2) NOT NULL CHECK (thanhTien >= 0),
    laHangCanDate BIT NOT NULL DEFAULT 0,
    laGoiYBanCheo BIT NOT NULL DEFAULT 0,
    maHoaDon NVARCHAR(30) NOT NULL,
    maSanPham NVARCHAR(30) NOT NULL,
    maLoBatchNo NVARCHAR(40) NULL,
    CONSTRAINT FK_CTHD_HoaDon FOREIGN KEY (maHoaDon) REFERENCES HoaDon(maHoaDon),
    CONSTRAINT FK_CTHD_SanPham FOREIGN KEY (maSanPham) REFERENCES SanPham(maSanPham),
    CONSTRAINT FK_CTHD_Lo FOREIGN KEY (maLoBatchNo) REFERENCES LoHang(maLoBatchNo)
);

CREATE TABLE ThanhToan (
    maGiaoDich NVARCHAR(30) PRIMARY KEY,
    phuongThuc NVARCHAR(30) NOT NULL,
    soTienPhaiThu DECIMAL(18,2) NOT NULL CHECK (soTienPhaiThu >= 0),
    tienKhachDua DECIMAL(18,2) NULL CHECK (tienKhachDua >= 0),
    soTienThoiLai DECIMAL(18,2) NULL CHECK (soTienThoiLai >= 0),
    maGiaoDichNganHang NVARCHAR(100) NULL,
    trangThai NVARCHAR(30) NOT NULL DEFAULT N'ThanhCong',
    maHoaDon NVARCHAR(30) NOT NULL,
    CONSTRAINT FK_ThanhToan_HoaDon FOREIGN KEY (maHoaDon) REFERENCES HoaDon(maHoaDon)
);

CREATE TABLE HoaDonDoiTra (
    maPhieuDoiTra NVARCHAR(30) PRIMARY KEY,
    thoiGianDoiTra DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    tongTienHoanTra DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (tongTienHoanTra >= 0),
    soTienChenhLech DECIMAL(18,2) NOT NULL DEFAULT 0,
    lyDoDoiTra NVARCHAR(255) NOT NULL,
    trangThai NVARCHAR(30) NOT NULL DEFAULT N'HoanTat',
    maHoaDonGoc NVARCHAR(30) NOT NULL,
    maCa NVARCHAR(30) NOT NULL,
    CONSTRAINT FK_DoiTra_HoaDonGoc FOREIGN KEY (maHoaDonGoc) REFERENCES HoaDon(maHoaDon),
    CONSTRAINT FK_DoiTra_Ca FOREIGN KEY (maCa) REFERENCES CaBanHang(maCa)
);

CREATE TABLE CTHoaDonDoiTra (
    maCTDoiTra INT IDENTITY(1,1) PRIMARY KEY,
    soLuongTra DECIMAL(18,3) NOT NULL CHECK (soLuongTra > 0),
    soTienHoan DECIMAL(18,2) NOT NULL CHECK (soTienHoan >= 0),
    maPhieuDoiTra NVARCHAR(30) NOT NULL,
    maSanPham NVARCHAR(30) NOT NULL,
    maLoBatchNo NVARCHAR(40) NULL,
    CONSTRAINT FK_CTDoiTra_Phieu FOREIGN KEY (maPhieuDoiTra) REFERENCES HoaDonDoiTra(maPhieuDoiTra),
    CONSTRAINT FK_CTDoiTra_SanPham FOREIGN KEY (maSanPham) REFERENCES SanPham(maSanPham),
    CONSTRAINT FK_CTDoiTra_Lo FOREIGN KEY (maLoBatchNo) REFERENCES LoHang(maLoBatchNo)
);
GO