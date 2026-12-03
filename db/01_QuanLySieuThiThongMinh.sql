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
    maPLU NVARCHAR(30) NULL,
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
CREATE UNIQUE INDEX UX_SanPham_maPLU ON SanPham(maPLU) WHERE maPLU IS NOT NULL;

CREATE TABLE DonViTinhQuyDoi (
    maDVT NVARCHAR(30) PRIMARY KEY,
    tenDonVi NVARCHAR(30) NOT NULL,
    heSoQuyDoi INT NOT NULL CHECK (heSoQuyDoi >= 1),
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
    CONSTRAINT CK_BacGiamGia_Ngay CHECK (tuNgayConLai <= denNgayConLai)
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

-- =============================================
-- 7. DỮ LIỆU MẪU (SEED DATA)
-- =============================================

-- 7.1 VAI TRÒ RBAC & NGƯỜI DÙNG
INSERT INTO VaiTroRBAC (maVaiTro, tenVaiTro, moTaQuyenHan) VALUES
(N'VT_ADMIN', N'Quản trị viên hệ thống', N'Toàn quyền quản trị tài khoản, phân quyền RBAC và xem Audit Log'),
(N'VT_QLST',  N'Quản lý siêu thị',        N'Phê duyệt PO, xuất hủy, ủy nhiệm chi, cấu hình Dynamic Markdown & khuyến mãi'),
(N'VT_TN',    N'Thu ngân',                N'Vận hành POS, mở/đóng ca, thanh toán đa kênh, đổi trả hàng'),
(N'VT_KHO',   N'Nhân viên kho',           N'Nhập kho theo lô, xuất châm hàng FEFO, kiểm kê kho mù, lập biên bản hủy'),
(N'VT_QK',    N'Nhân viên quầy kệ',       N'Sắp xếp Planogram, châm hàng lên kệ, kiểm tra date & đồng bộ cân PLU'),
(N'VT_MH',    N'Nhân viên mua hàng',      N'Rà soát đề xuất Smart ROP, lập và gửi đơn đặt hàng PO cho NCC'),
(N'VT_KT',    N'Kế toán',                 N'Đối soát ca thu ngân, kiểm kê kho, theo dõi công nợ & lập ủy nhiệm chi'),
(N'VT_CSKH',  N'Nhân viên CSKH',          N'Quản lý hội viên, hạng thẻ và tiếp nhận/xử lý khiếu nại khách hàng');

INSERT INTO NguoiDung (maNguoiDung, tenDangNhap, matKhau, hoTen, soDienThoai, trangThaiHoatDong, maVaiTro) VALUES
(N'ND_ADMIN', N'admin',       N'hashed_pw_admin',  N'La Quang Vinh',     N'0901000001', N'HoatDong', N'VT_ADMIN'),
(N'ND_QLST',  N'quanly01',    N'hashed_pw_qlst',   N'Nguyễn Trọng Tuyển', N'0901000002', N'HoatDong', N'VT_QLST'),
(N'ND_TN01',  N'thungan01',   N'hashed_pw_tn01',   N'Mai Thúy Vy',        N'0901000003', N'HoatDong', N'VT_TN'),
(N'ND_KHO01', N'nvkho01',     N'hashed_pw_kho01',  N'Phạm Quốc Tiến',     N'0901000004', N'HoatDong', N'VT_KHO'),
(N'ND_QK01',  N'nvquayke01',  N'hashed_pw_qk01',   N'Trần Minh Khôi',     N'0901000005', N'HoatDong', N'VT_QK'),
(N'ND_MH01',  N'nvmuahang01', N'hashed_pw_mh01',   N'Phạm Thị Khánh Hòa', N'0901000006', N'HoatDong', N'VT_MH'),
(N'ND_KT01',  N'ketoan01',    N'hashed_pw_kt01',   N'Lê Hoàng Anh',       N'0901000007', N'HoatDong', N'VT_KT'),
(N'ND_CSKH',  N'cskh01',      N'hashed_pw_cskh01', N'Võ Ngọc Hân',        N'0901000008', N'HoatDong', N'VT_CSKH');
GO

-- 7.2 DANH MỤC ĐA TẦNG & NHÀ CUNG CẤP
INSERT INTO DanhMuc (maDanhMuc, tenDanhMuc, capDanhMuc, trangThai, maDanhMucCha) VALUES
-- Cấp 1: Ngành hàng
(N'DM_TPK',   N'Thực phẩm khô & Đồ uống', 1, N'HoatDong', NULL),
(N'DM_TPTS',  N'Thực phẩm tươi sống',     1, N'HoatDong', NULL),
(N'DM_SUA',   N'Sữa & Chế phẩm từ sữa',   1, N'HoatDong', NULL),
(N'DM_HMP',   N'Hóa mỹ phẩm',             1, N'HoatDong', NULL),
-- Cấp 2: Nhóm hàng
(N'DM_NGK',   N'Nước giải khát',          2, N'HoatDong', N'DM_TPK'),
(N'DM_BK',    N'Bánh kẹo & Snack',        2, N'HoatDong', N'DM_TPK'),
(N'DM_RAUCU', N'Rau củ quả sạch',         2, N'HoatDong', N'DM_TPTS'),
(N'DM_THIT',  N'Thịt tươi sống',          2, N'HoatDong', N'DM_TPTS'),
(N'DM_SUATT', N'Sữa tươi tiệt trùng',     2, N'HoatDong', N'DM_SUA'),
(N'DM_VSCN',  N'Chăm sóc cá nhân',        2, N'HoatDong', N'DM_HMP'),
-- Cấp 3: Phân nhóm
(N'DM_NGK_GAS', N'Nước ngọt có gas',      3, N'HoatDong', N'DM_NGK'),
(N'DM_SNACK',   N'Snack đóng gói',        3, N'HoatDong', N'DM_BK');

INSERT INTO NhaCungCap (maNCC, tenNCC, soDienThoai, email, leadTimeGiaoHang, hanMucCongNo, congNoHienTai, trangThai) VALUES
(N'NCC_VNM',   N'Công ty CP Sữa Việt Nam (Vinamilk)',   N'02854155555', N'sales@vinamilk.com.vn', 2, 100000000.00, 18500000.00, N'HoatDong'),
(N'NCC_COCA',  N'Công ty TNHH Nước giải khát Coca-Cola', N'02838961000', N'order@cocacola.vn',     3,  80000000.00, 12000000.00, N'HoatDong'),
(N'NCC_DALAT', N'HTX Nông sản sạch DalatGAP',           N'02633822111', N'cungung@dalatgap.vn',   1,  40000000.00,  5400000.00, N'HoatDong'),
(N'NCC_UNILV', N'Công ty TNHH Quốc tế Unilever VN',     N'02854135678', N'b2b@unilever.com.vn',   4,  90000000.00, 22000000.00, N'HoatDong');
GO

-- 7.3 SẢN PHẨM, QUY ĐỔI ĐVT & VỊ TRÍ PLANOGRAM
INSERT INTO SanPham (maSanPham, tenSanPham, thuongHieu, maPLU, apDungDynamicMarkdown, tonKhoTong, safetyStock, trangThaiKinhDoanh, maDanhMuc, maNCCMacDinh) VALUES
(N'SP001', N'Sữa tươi tiệt trùng Vinamilk 1L Ít đường', N'Vinamilk',  NULL,      1, 120.000, 30.000, N'DangBan', N'DM_SUATT',   N'NCC_VNM'),
(N'SP002', N'Sữa chua uống Probi 65ml',                 N'Vinamilk',  NULL,      1,  18.000, 25.000, N'DangBan', N'DM_SUATT',   N'NCC_VNM'),
(N'SP003', N'Thịt ba rọi heo VietGAP (kg)',             N'DalatMeat', N'PLU1001', 1,  25.000, 10.000, N'DangBan', N'DM_THIT',    N'NCC_DALAT'),
(N'SP004', N'Xà lách thủy canh Đà Lạt (kg)',            N'DalatGAP',  N'PLU1002', 1,  16.000, 12.000, N'DangBan', N'DM_RAUCU',   N'NCC_DALAT'),
(N'SP005', N'Coca-Cola lon 330ml',                      N'Coca-Cola', NULL,      0, 240.000, 60.000, N'DangBan', N'DM_NGK_GAS', N'NCC_COCA'),
(N'SP006', N'Snack khoai tây Oishi vị phô mai 45g',     N'Oishi',     NULL,      0,  95.000, 30.000, N'DangBan', N'DM_SNACK',   N'NCC_COCA'),
(N'SP007', N'Bàn chải đánh răng P/S Lông tơ mềm mại',   N'P/S',       NULL,      0,  40.000, 15.000, N'DangBan', N'DM_VSCN',    N'NCC_UNILV'),
(N'SP008', N'Kem đánh răng P/S Bảo vệ 123 180g',        N'P/S',       NULL,      0,  12.000, 20.000, N'DangBan', N'DM_VSCN',    N'NCC_UNILV'),
(N'SP009', N'Bánh mì Sandwich Lạt 350g',                N'Kinh Đô',   N'PLU2001', 1,  14.000, 10.000, N'DangBan', N'DM_BK',      N'NCC_VNM');

INSERT INTO DonViTinhQuyDoi (maDVT, tenDonVi, heSoQuyDoi, maVach, barcode, donGiaBan, trangThai, maSanPham) VALUES
(N'DVT001', N'Hộp 1L', 1,  N'8934673100011', N'8934673100011',  38000.00, N'HoatDong', N'SP001'),
(N'DVT002', N'Thùng',  12, N'8934673100012', N'8934673100012', 432000.00, N'HoatDong', N'SP001'),
(N'DVT003', N'Lốc',    5,  N'8934673100021', N'8934673100021',  28000.00, N'HoatDong', N'SP002'),
(N'DVT004', N'Kg',     1,  N'2001001000001', N'PLU1001',       145000.00, N'HoatDong', N'SP003'),
(N'DVT005', N'Kg',     1,  N'2001002000002', N'PLU1002',        42000.00, N'HoatDong', N'SP004'),
(N'DVT006', N'Lon',    1,  N'8935049500330', N'8935049500330',  10000.00, N'HoatDong', N'SP005'),
(N'DVT007', N'Lốc',    6,  N'8935049500336', N'8935049500336',  57000.00, N'HoatDong', N'SP005'),
(N'DVT008', N'Thùng',  24, N'8935049500324', N'8935049500324', 216000.00, N'HoatDong', N'SP005'),
(N'DVT009', N'Gói',    1,  N'8934803000451', N'8934803000451',  12000.00, N'HoatDong', N'SP006'),
(N'DVT010', N'Cây',    1,  N'8934868100111', N'8934868100111',  29000.00, N'HoatDong', N'SP007'),
(N'DVT011', N'Tuýp',   1,  N'8934868100222', N'8934868100222',  36000.00, N'HoatDong', N'SP008'),
(N'DVT012', N'Túi',    1,  N'8934680002001', N'PLU2001',        26000.00, N'HoatDong', N'SP009');

INSERT INTO ViTriPlanogram (maViTri, phanVung, sucChuaToiDa, mucTonToiThieuShelf, mucTonToiDaShelf, trangThai, maSanPhamLienKet) VALUES
(N'KHO-A01-T1', N'KhoLuuTru',      300.000,  0.000,  0.000, N'HoatDong', N'SP001'),
(N'KHO-A02-T1', N'KhoLuuTru',      500.000,  0.000,  0.000, N'HoatDong', N'SP005'),
(N'KHO-B01-T1', N'KhoLuuTru',      100.000,  0.000,  0.000, N'HoatDong', N'SP003'),
(N'KHO-B02-T1', N'KhoLuuTru',      150.000,  0.000,  0.000, N'HoatDong', N'SP008'),
(N'KE-D01-T2',  N'QuayKeTrungBay',  60.000, 15.000, 50.000, N'HoatDong', N'SP001'),
(N'KE-D02-T1',  N'QuayKeTrungBay',  30.000,  8.000, 25.000, N'HoatDong', N'SP003'),
(N'KE-D03-T2',  N'QuayKeTrungBay', 120.000, 24.000, 96.000, N'HoatDong', N'SP005'),
(N'KE-D03-T3',  N'QuayKeTrungBay',  80.000, 15.000, 60.000, N'HoatDong', N'SP006'),
(N'KE-D04-T1',  N'QuayKeTrungBay',  50.000, 10.000, 40.000, N'HoatDong', N'SP007'),
(N'KE-D04-T2',  N'QuayKeTrungBay',  50.000, 10.000, 40.000, N'HoatDong', N'SP008'),
(N'KE-D01-T1',  N'QuayKeTrungBay',  40.000,  8.000, 30.000, N'HoatDong', N'SP009');
GO

-- 7.4 LÔ HÀNG (BAO GỒM CẬN DATE, BÌNH THƯỜNG & HẾT HẠN)
INSERT INTO LoHang (maLoBatchNo, ngaySanXuat, hanSuDungEXP, ngayNhap, soLuongNhap, soLuongTonKho, soLuongTonQuayKe, trangThaiLo, maSanPham, maViTri) VALUES
-- SP001: 1 lô cận date (+2 ngày -> kích hoạt Dynamic Markdown 30% & FEFO) + 1 lô dài hạn
(N'LOT-SP001-01', DATEADD(DAY, -28, CAST(SYSDATETIME() AS DATE)), DATEADD(DAY,   2, CAST(SYSDATETIME() AS DATE)), DATEADD(DAY, -20, CAST(SYSDATETIME() AS DATE)),  60.000, 20.000, 12.000, N'CanDate',  N'SP001', N'KHO-A01-T1'),
(N'LOT-SP001-02', DATEADD(DAY, -10, CAST(SYSDATETIME() AS DATE)), DATEADD(DAY, 120, CAST(SYSDATETIME() AS DATE)), DATEADD(DAY,  -5, CAST(SYSDATETIME() AS DATE)), 100.000, 60.000, 28.000, N'HoatDong', N'SP001', N'KHO-A01-T1'),
-- SP002: lô cận date (+4 ngày -> giảm 20%)
(N'LOT-SP002-01', DATEADD(DAY, -20, CAST(SYSDATETIME() AS DATE)), DATEADD(DAY,   4, CAST(SYSDATETIME() AS DATE)), DATEADD(DAY, -15, CAST(SYSDATETIME() AS DATE)),  40.000,  8.000, 10.000, N'CanDate',  N'SP002', N'KHO-A01-T1'),
-- SP003: thịt tươi (cận date +1 ngày -> giảm 50%)
(N'LOT-SP003-01', DATEADD(DAY,  -2, CAST(SYSDATETIME() AS DATE)), DATEADD(DAY,   1, CAST(SYSDATETIME() AS DATE)), DATEADD(DAY,  -2, CAST(SYSDATETIME() AS DATE)),  30.000, 10.000, 15.000, N'CanDate',  N'SP003', N'KHO-B01-T1'),
-- SP004: rau xà lách có 1 lô hết hạn (-2 ngày -> xuất hủy) & 1 lô mới (+3 ngày)
(N'LOT-SP004-EXP', DATEADD(DAY, -5, CAST(SYSDATETIME() AS DATE)), DATEADD(DAY,  -2, CAST(SYSDATETIME() AS DATE)), DATEADD(DAY,  -5, CAST(SYSDATETIME() AS DATE)),  10.000,  0.000,  4.000, N'HetHan',   N'SP004', N'KE-D02-T1'),
(N'LOT-SP004-02',  DATEADD(DAY, -1, CAST(SYSDATETIME() AS DATE)), DATEADD(DAY,   3, CAST(SYSDATETIME() AS DATE)), DATEADD(DAY,  -1, CAST(SYSDATETIME() AS DATE)),  20.000,  6.000, 10.000, N'CanDate',  N'SP004', N'KHO-B01-T1'),
-- Hàng khô / đồ uống / hóa mỹ phẩm
(N'LOT-SP005-01', DATEADD(DAY, -30, CAST(SYSDATETIME() AS DATE)), DATEADD(DAY, 300, CAST(SYSDATETIME() AS DATE)), DATEADD(DAY, -15, CAST(SYSDATETIME() AS DATE)), 240.000, 160.000, 80.000, N'HoatDong', N'SP005', N'KHO-A02-T1'),
(N'LOT-SP006-01', DATEADD(DAY, -25, CAST(SYSDATETIME() AS DATE)), DATEADD(DAY, 180, CAST(SYSDATETIME() AS DATE)), DATEADD(DAY, -10, CAST(SYSDATETIME() AS DATE)), 120.000,  55.000, 40.000, N'HoatDong', N'SP006', N'KHO-A02-T1'),
(N'LOT-SP007-01', DATEADD(DAY, -60, CAST(SYSDATETIME() AS DATE)), DATEADD(DAY, 700, CAST(SYSDATETIME() AS DATE)), DATEADD(DAY, -20, CAST(SYSDATETIME() AS DATE)),  50.000,  20.000, 20.000, N'HoatDong', N'SP007', N'KHO-B02-T1'),
(N'LOT-SP008-01', DATEADD(DAY, -60, CAST(SYSDATETIME() AS DATE)), DATEADD(DAY, 500, CAST(SYSDATETIME() AS DATE)), DATEADD(DAY, -20, CAST(SYSDATETIME() AS DATE)),  40.000,   4.000,  8.000, N'HoatDong', N'SP008', N'KHO-B02-T1'),
(N'LOT-SP009-01', DATEADD(DAY,  -4, CAST(SYSDATETIME() AS DATE)), DATEADD(DAY,   2, CAST(SYSDATETIME() AS DATE)), DATEADD(DAY,  -3, CAST(SYSDATETIME() AS DATE)),  20.000,   4.000, 10.000, N'CanDate',  N'SP009', N'KE-D01-T1');
GO

-- 7.5 MUA HÀNG SMART ROP, PO, NHẬP KHO & ỦY NHIỆM CHI
INSERT INTO PhieuDeXuatMuaHang (maPhieuDX, ngayLap, nguoiKhoiTao, tongTienDuKien, trangThai, maNCC) VALUES
(N'DXMH_001', DATEADD(DAY, -3, SYSDATETIME()), N'ND_MH01', 4200000.00, N'DaDuyet',  N'NCC_VNM'),
(N'DXMH_002', DATEADD(DAY, -1, SYSDATETIME()), N'ND_MH01', 3600000.00, N'ChoDuyet', N'NCC_UNILV');

INSERT INTO CTPhieuDeXuat (tonKhaDung, runRateTheoNgay, leadTime, giaTriROP, soLuongDeXuat, soLuongDieuChinh, lyDoDieuChinh, maPhieuDX, maSanPham) VALUES
(18.000, 12.000, 2, 49.000, 100.000, 120.000, N'Tăng số lượng dự phòng cuối tuần', N'DXMH_001', N'SP002'),
(12.000,  5.000, 4, 40.000, 100.000,    NULL, NULL,                              N'DXMH_002', N'SP008');

INSERT INTO DonDatHangPO (soDonHangPO, ngayDat, ngayGiaoDuKien, tongTienHang, thueVAT, phiVanChuyen, tongTienThanhToan, trangThai, maPhieuDX, maNCC, maNguoiDuyet) VALUES
(N'PO_2026_001', DATEADD(DAY, -3, SYSDATETIME()), DATEADD(DAY, -1, CAST(SYSDATETIME() AS DATE)), 4200000.00, 336000.00, 0.00, 4536000.00, N'DaDuyet',  N'DXMH_001', N'NCC_VNM',   N'ND_QLST'),
(N'PO_2026_002', DATEADD(DAY, -1, SYSDATETIME()), DATEADD(DAY,  3, CAST(SYSDATETIME() AS DATE)), 3600000.00, 288000.00, 0.00, 3888000.00, N'ChoDuyet', N'DXMH_002', N'NCC_UNILV', NULL);

INSERT INTO PhieuNhapKho (maPhieuNhap, ngayNhap, soChungTuGiaoHangNCC, tongTienNhap, trangThai, maNCC, maNhanVienKho) VALUES
(N'PNK_001', DATEADD(DAY, -5, SYSDATETIME()), N'DO-VNM-8812',  3000000.00, N'DaNhap', N'NCC_VNM',   N'ND_KHO01'),
(N'PNK_002', DATEADD(DAY, -1, SYSDATETIME()), N'DO-DLG-1024',   560000.00, N'DaNhap', N'NCC_DALAT', N'ND_KHO01');

INSERT INTO CTPhieuNhapKho (soLuongThucNhan, donGiaNhap, thanhTien, maPhieuNhap, maSanPham, maLoBatchNo) VALUES
(100.000, 30000.00, 3000000.00, N'PNK_001', N'SP001', N'LOT-SP001-02'),
( 20.000, 28000.00,  560000.00, N'PNK_002', N'SP004', N'LOT-SP004-02');

INSERT INTO UyNhiemChi (maUNC, ngayLapLenh, soTienChiThanhToan, noiDungChuyenKhoan, trangThai, maNCC, maPhieuNhap, maNguoiLap, maNguoiDuyet) VALUES
(N'UNC_001', DATEADD(DAY, -2, SYSDATETIME()), 3000000.00, N'Thanh toán phiếu nhập PNK_001 - Vinamilk', N'DaDuyet',  N'NCC_VNM',   N'PNK_001', N'ND_KT01', N'ND_QLST'),
(N'UNC_002', DATEADD(HOUR,-5, SYSDATETIME()),  560000.00, N'Thanh toán phiếu nhập PNK_002 - DalatGAP', N'ChoDuyet', N'NCC_DALAT', N'PNK_002', N'ND_KT01', NULL);
GO

-- 7.6 CHÂM HÀNG FEFO, KIỂM KÊ MÙ & XUẤT HỦY
INSERT INTO LenhChamHang (maLenhCham, thoiGianTao, loaiLenh, trangThai, maNhanVienKho, maNhanVienQuayKe) VALUES
(N'LCH_001', DATEADD(HOUR, -6, SYSDATETIME()), N'FEFO', N'HoanTat',     N'ND_KHO01', N'ND_QK01'),
(N'LCH_002', DATEADD(HOUR, -1, SYSDATETIME()), N'FEFO', N'ChoThucHien', N'ND_KHO01', N'ND_QK01');

INSERT INTO ChiTietChamHang (soLuongYeuCau, soLuongThucLay, soLuongThucXep, lyDoChenhLech, maLenhCham, maSanPham, maLoBatchNo, maViTriNguon, maViTriDich) VALUES
(12.000, 12.000, 12.000, NULL,                       N'LCH_001', N'SP001', N'LOT-SP001-01', N'KHO-A01-T1', N'KE-D01-T2'),
(10.000,  0.000,  0.000, N'Đang chờ lấy từ kho lạnh', N'LCH_002', N'SP003', N'LOT-SP003-01', N'KHO-B01-T1', N'KE-D02-T1');

INSERT INTO PhieuKiemKe (maPhieuKiemKe, ngayKiemKe, phanVungKiemKe, trangThai, maNguoiLap, maNguoiDuyet) VALUES
(N'KK_001', DATEADD(DAY, -1, SYSDATETIME()), N'QuayKeTrungBay', N'DaDuyet', N'ND_KT01', N'ND_QLST');

INSERT INTO CTPhieuKiemKe (soLuongThucDem, soLuongSoSach, doLech, lyDoGiaiTrinh, maPhieuKiemKe, maSanPham, maLoBatchNo, maViTri) VALUES
(80.000, 80.000,  0.000, NULL,                                N'KK_001', N'SP005', N'LOT-SP005-01', N'KE-D03-T2'),
( 8.000, 10.000, -2.000, N'Thiếu 2 tuýp do thất thoát quầy kệ', N'KK_001', N'SP008', N'LOT-SP008-01', N'KE-D04-T2');

INSERT INTO BienBanXuatHuy (maBienBanHuy, ngayLap, lyDoHuy, trangThai, maNguoiLap, maNguoiDuyet) VALUES
(N'BBH_001', DATEADD(HOUR, -4, SYSDATETIME()), N'Xà lách thủy canh hết hạn sử dụng, héo úa', N'DaDuyet', N'ND_KHO01', N'ND_QLST');

INSERT INTO CTBienBanXuatHuy (soLuongHuy, giaTriUocTinh, maBienBanHuy, maSanPham, maLoBatchNo) VALUES
(4.000, 112000.00, N'BBH_001', N'SP004', N'LOT-SP004-EXP');
GO

-- 7.7 KHUYẾN MÃI, DYNAMIC MARKDOWN & BÁN CHÉO
INSERT INTO ChuongTrinhKhuyenMai (maKhuyenMai, tenChuongTrinh, loaiKhuyenMai, giaTriKhuyenMai, nganSachToiDa, nganSachDaDung, ngayBatDau, ngayKetThuc, trangThai) VALUES
(N'KM_HE2026', N'Giảm 10% Đồ uống giải nhiệt',    N'GiamPhanTram', 10.00, 20000000.00, 1450000.00, DATEADD(DAY, -10, SYSDATETIME()), DATEADD(DAY, 20, SYSDATETIME()), N'HieuLuc'),
(N'KM_VIP50K', N'Giảm 50K hóa đơn trên 500K',     N'ChietKhauHD',  50000.00, 10000000.00, 3500000.00, DATEADD(DAY, -5, SYSDATETIME()), DATEADD(DAY, 15, SYSDATETIME()), N'HieuLuc');

INSERT INTO QuyTacDynamicMarkdown (maQuyTac, tenQuyTac, giaSan, ngayBatDau, ngayKetThuc, soPhienBan, trangThai, maDanhMuc, maSanPham) VALUES
(N'DMK_SUA',  N'Giảm bậc thang nhóm Sữa cận date',       15000.00, DATEADD(DAY, -15, SYSDATETIME()), DATEADD(DAY, 60, SYSDATETIME()), 1, N'HieuLuc', N'DM_SUATT', NULL),
(N'DMK_THIT', N'Giảm bậc thang Thịt tươi sống cận date', 60000.00, DATEADD(DAY, -15, SYSDATETIME()), DATEADD(DAY, 60, SYSDATETIME()), 1, N'HieuLuc', N'DM_THIT',  NULL);

-- Lưu ý: CK_BacGiamGia_Ngay yêu cầu tuNgayConLai <= denNgayConLai
INSERT INTO BacGiamGia (tuNgayConLai, denNgayConLai, tyLeGiamPhanTram, maQuyTac) VALUES
(1, 1, 50.00, N'DMK_SUA'),
(2, 3, 30.00, N'DMK_SUA'),
(4, 5, 20.00, N'DMK_SUA'),
(1, 1, 50.00, N'DMK_THIT'),
(2, 3, 25.00, N'DMK_THIT');

INSERT INTO QuyTacBanCheo (maQuyTacBanCheo, giaUuDai, doUuTien, trangThai, maSanPhamGoc, maSanPhamGoiY) VALUES
(N'BC_001', 10000.00, 1, N'HoatDong', N'SP005', N'SP006'),
(N'BC_002', 32000.00, 1, N'HoatDong', N'SP007', N'SP008'),
(N'BC_003', 24000.00, 2, N'HoatDong', N'SP001', N'SP009');
GO

-- 7.8 CRM (HẠNG THẺ, HỘI VIÊN), KHIẾU NẠI, CA & POS
INSERT INTO HangThe (maHangThe, tenHangThe, nguongChiTieuTichLuy, tyLeTichDiem, giaTriQuyDoiDiem, moTa) VALUES
(N'HT_DONG',     N'Đồng',      0.00,        1.00, 1000.00, N'Hạng mặc định khi đăng ký mới, tích 1%'),
(N'HT_BAC',      N'Bạc',       5000000.00,  2.00, 1000.00, N'Chi tiêu từ 5 triệu, tích 2%'),
(N'HT_VANG',     N'Vàng',      15000000.00, 3.00, 1000.00, N'Chi tiêu từ 15 triệu, tích 3%'),
(N'HT_KIMCUONG', N'Kim Cương', 30000000.00, 5.00, 1000.00, N'Chi tiêu từ 30 triệu, tích 5%');

INSERT INTO HoiVien (maHoiVien, soDienThoai, hoTenKhachHang, diemTichLuyHienTai, tongChiTieuTichLuy, trangThai, maHangThe) VALUES
(N'HV001', N'0912345678', N'Nguyễn Văn An',  120,  6500000.00, N'HoatDong', N'HT_BAC'),
(N'HV002', N'0987654321', N'Trần Thị Bích',  450, 18200000.00, N'HoatDong', N'HT_VANG'),
(N'HV003', N'0933112233', N'Lê Minh Tuấn',    35,  1200000.00, N'HoatDong', N'HT_DONG'),
(N'HV004', N'0909888777', N'Phạm Thảo Nhi',  980, 35400000.00, N'HoatDong', N'HT_KIMCUONG');

INSERT INTO CaBanHang (maCa, thoiGianMoCa, thoiGianDongCa, tienDauCa, tienMatLyThuyet, tienMatThucTe, tienChenhLech, trangThai, maThuNgan, maKeToanXacNhan) VALUES
(N'CA_2026_01', DATEADD(DAY, -1, SYSDATETIME()), DATEADD(HOUR, -16, SYSDATETIME()), 2000000.00, 2079800.00, 2079800.00, 0.00, N'DaDong', N'ND_TN01', N'ND_KT01'),
(N'CA_2026_02', DATEADD(HOUR, -3, SYSDATETIME()), NULL,                            2000000.00, 2000000.00, NULL,       NULL, N'DangMo', N'ND_TN01', NULL);

INSERT INTO HoaDon (maHoaDon, thoiGianLap, tongTienGoc, tongTienGiamMarkdown, tongTienGiamKhuyenMai, soTienTruDiemHoiVien, tongTienThanhToan, cheDoOffline, trangThai, maCa, maHoiVien) VALUES
-- HD_001: Tiền mặt + Dynamic Markdown (Sữa tươi cận date 2 ngày giảm 30%)
(N'HD_001', DATEADD(HOUR, -20, SYSDATETIME()), 114000.00, 34200.00, 0.00,     0.00,  79800.00, 0, N'DaThanhToan', N'CA_2026_01', N'HV001'),
-- HD_002: VietQR + Bán chéo (Coca + Snack Oishi) + Trừ 20 điểm (20.000đ)
(N'HD_002', DATEADD(HOUR,  -2, SYSDATETIME()),  69000.00,     0.00, 5700.00, 20000.00,  43300.00, 0, N'DaThanhToan', N'CA_2026_02', N'HV002'),
-- HD_003: Giao dịch ghi nhận ở chế độ POS Offline Mode
(N'HD_003', DATEADD(HOUR,  -1, SYSDATETIME()),  65000.00,     0.00, 0.00,     0.00,  65000.00, 1, N'DaThanhToan', N'CA_2026_02', NULL);

INSERT INTO CTHoaDon (soLuongBan, donViTinhBan, tyLeGiamMarkdown, soTienGiam, thanhTien, laHangCanDate, laGoiYBanCheo, maHoaDon, maSanPham, maLoBatchNo) VALUES
(3.000, N'Hộp 1L', 30.00, 34200.00, 79800.00, 1, 0, N'HD_001', N'SP001', N'LOT-SP001-01'),
(1.000, N'Lốc',     0.00,  5700.00, 51300.00, 0, 1, N'HD_002', N'SP005', N'LOT-SP005-01'),
(1.000, N'Gói',     0.00,     0.00, 12000.00, 0, 1, N'HD_002', N'SP006', N'LOT-SP006-01'),
(1.000, N'Cây',     0.00,     0.00, 29000.00, 0, 0, N'HD_003', N'SP007', N'LOT-SP007-01'),
(1.000, N'Tuýp',    0.00,     0.00, 36000.00, 0, 0, N'HD_003', N'SP008', N'LOT-SP008-01');

INSERT INTO ThanhToan (maGiaoDich, phuongThuc, soTienPhaiThu, tienKhachDua, soTienThoiLai, maGiaoDichNganHang, trangThai, maHoaDon) VALUES
(N'TT_001', N'TienMat', 79800.00, 100000.00, 20200.00, NULL,               N'ThanhCong', N'HD_001'),
(N'TT_002', N'VietQR',  43300.00,      NULL,     NULL, N'VCB-QR-202600012', N'ThanhCong', N'HD_002'),
(N'TT_003', N'TienMat', 65000.00,  65000.00,     0.00, NULL,               N'ThanhCong', N'HD_003');

INSERT INTO HoaDonDoiTra (maPhieuDoiTra, thoiGianDoiTra, tongTienHoanTra, soTienChenhLech, lyDoDoiTra, trangThai, maHoaDonGoc, maCa) VALUES
(N'DT_001', DATEADD(MINUTE, -30, SYSDATETIME()), 29000.00, 0.00, N'Khách đổi trả bàn chải do mua nhầm độ cứng lông', N'HoanTat', N'HD_003', N'CA_2026_02');

INSERT INTO CTHoaDonDoiTra (soLuongTra, soTienHoan, maPhieuDoiTra, maSanPham, maLoBatchNo) VALUES
(1.000, 29000.00, N'DT_001', N'SP007', N'LOT-SP007-01');

INSERT INTO PhieuKhieuNai (maKhieuNai, ngayTiepNhan, loaiKhieuNai, noiDungKhieuNai, phuongAnGiaiQuyet, trangThai, maHoiVien, maNCC, maNguoiTiepNhan, maNguoiXuLy) VALUES
(N'KN_001', DATEADD(DAY, -2, SYSDATETIME()), N'GiaCa',     N'Giá tính tiền trên POS cao hơn bảng giá niêm yết cũ trên kệ', N'Hoàn tiền chênh lệch và đồng bộ lại bảng giá quầy kệ', N'DaGiaiQuyet', N'HV001', NULL,          N'ND_CSKH', N'ND_QLST'),
(N'KN_002', DATEADD(HOUR,-4, SYSDATETIME()), N'ChatLuong', N'Rau xà lách có dấu hiệu dập lá bên trong túi đóng gói',     N'Đổi túi mới cho khách và tổng hợp phản hồi NCC DalatGAP', N'DangXuLy',    N'HV003', N'NCC_DALAT',  N'ND_CSKH', N'ND_QLST');
GO

-- 7.9 NHẬT KÝ KIỂM TOÁN (APPEND-ONLY AUDIT LOG)
INSERT INTO NhatKyKiemToanAuditLog (hanhDongThaoTac, tenBangAnhHuong, maBanGhi, giaTriCu, giaTriMoi, diaChiIP, maNguoiDung) VALUES
(N'APPROVE_PO',        N'DonDatHangPO',           N'PO_2026_001', N'trangThai=ChoDuyet', N'trangThai=DaDuyet',  N'192.168.1.10', N'ND_QLST'),
(N'CREATE_MARKDOWN',   N'QuyTacDynamicMarkdown',  N'DMK_SUA',     NULL,                  N'giaSan=15000',       N'192.168.1.10', N'ND_QLST'),
(N'APPROVE_DISPOSAL',  N'BienBanXuatHuy',         N'BBH_001',     N'trangThai=ChoDuyet', N'trangThai=DaDuyet',  N'192.168.1.10', N'ND_QLST'),
(N'CLOSE_SHIFT',       N'CaBanHang',              N'CA_2026_01',  N'trangThai=DangMo',   N'trangThai=DaDong',   N'192.168.1.21', N'ND_KT01');
GO