(function () {
  const STORAGE_KEY = "qlst_smart_demo_v3";

  const ROLES = {
    VT_QLST: {
      code: "VT_QLST",
      label: "Quản lý siêu thị",
      user: "Nguyễn Trọng Tuyển",
      canApprove: true,
      views: ["dashboard", "pos", "kho-fefo", "kiemke-xuathuy", "smartrop-po", "markdown-khuyenmai", "khieunai-congno"]
    },
    VT_TN: {
      code: "VT_TN",
      label: "Thu ngân",
      user: "Mai Thúy Vy",
      canApprove: false,
      views: ["pos", "markdown-khuyenmai"]
    },
    VT_KHO: {
      code: "VT_KHO",
      label: "Nhân viên kho",
      user: "Phạm Quốc Tiến",
      canApprove: false,
      views: ["kho-fefo", "kiemke-xuathuy"]
    },
    VT_MH: {
      code: "VT_MH",
      label: "Nhân viên mua hàng",
      user: "Phạm Thị Khánh Hòa",
      canApprove: false,
      views: ["smartrop-po"]
    },
    VT_KT: {
      code: "VT_KT",
      label: "Kế toán",
      user: "Lê Hoàng Anh",
      canApprove: false,
      views: ["dashboard", "kiemke-xuathuy", "khieunai-congno"]
    },
    VT_CSKH: {
      code: "VT_CSKH",
      label: "Nhân viên CSKH",
      user: "Võ Ngọc Hân",
      canApprove: false,
      views: ["khieunai-congno"]
    }
  };

  function clone(obj) {
    return JSON.parse(JSON.stringify(obj));
  }

  function nowTime() {
    const d = new Date();
    const pad = (n) => String(n).padStart(2, "0");
    return `${pad(d.getHours())}:${pad(d.getMinutes())}:${pad(d.getSeconds())}`;
  }

  function defaultState() {
    return {
      currentRole: "VT_QLST",
      posOffline: false,
      kpis: {
        todayRevenue: 6300000,
        invoiceCount: 18,
        totalStock: 580,
        nearExpiryLots: 4,
        ropAlertCount: 2,
        disposedValue: 483000
      },
      promo: {
        code: "KM2026T11",
        name: "VOUCHER10K - Giảm 10.000đ đơn từ 100k",
        maxBudget: 20000000,
        usedBudget: 18500000,
        status: "DangChay"
      },
      markdown: {
        ruleCode: "QTDM20261101",
        version: 3,
        floorPrice: 22000,
        tiers: [
          { min: 1, max: 2, rate: 35 },
          { min: 3, max: 5, rate: 20 },
          { min: 6, max: 10, rate: 10 }
        ]
      },
      catalog: [
        { code: "SP001", barcode: "8934673100011", name: "Sữa tươi tiệt trùng Vinamilk 1L",    unit: "Hộp",   price: 32000,  lot: "LO2611A",   exp: "06/12/2026", daysLeft: 3,   markdownEligible: true },
        { code: "SP002", barcode: "8934673100021", name: "Bánh mì sandwich lát Kinh Đô",      unit: "Gói",   price: 24000,  lot: "LO2611B",   exp: "10/12/2026", daysLeft: 7,   markdownEligible: true },
        { code: "SP003", barcode: "PLU1001",       name: "Thịt ba rọi heo VietGAP (kg)",      unit: "Kg",    price: 145000, lot: "LO2611T",   exp: "04/12/2026", daysLeft: 1,   markdownEligible: true },
        { code: "SP004", barcode: "PLU1002",       name: "Xà lách thủy canh Đà Lạt (HẾT HẠN)", unit: "Kg",  price: 42000,  lot: "LO2611EXP", exp: "01/12/2026", daysLeft: -2,  markdownEligible: true },
        { code: "SP005", barcode: "8935049500330", name: "Coca-Cola lon 330ml (Lốc 6)",       unit: "Lốc 6", price: 57000,  lot: "LO2611C",   exp: "01/06/2027", daysLeft: 180, markdownEligible: false },
        { code: "SP006", barcode: "8934803000451", name: "Snack khoai tây Oishi phô mai 45g", unit: "Gói",   price: 12000,  lot: "LO2611S",   exp: "02/04/2027", daysLeft: 120, markdownEligible: false },
        { code: "SP007", barcode: "8934868100111", name: "Nước suối tinh khiết Aquafina 500ml", unit: "Chai", price: 18000,  lot: "LO2611W",   exp: "15/08/2027", daysLeft: 250, markdownEligible: false },
        { code: "SP008", barcode: "8934673200088", name: "Sữa chua uống Probi 65ml (Lốc 5)",  unit: "Lốc 5", price: 28000,  lot: "LO2611P",   exp: "07/12/2026", daysLeft: 4,   markdownEligible: true },
        { code: "SP009", barcode: "PLU1003",       name: "Cá hồi phi lê tươi Na Uy (kg)",     unit: "Kg",    price: 380000, lot: "LO2611F",   exp: "05/12/2026", daysLeft: 2,   markdownEligible: true },
        { code: "SP010", barcode: "8934563138165", name: "Mì Hảo Hảo tôm chua cay (Thùng 30)", unit: "Thùng", price: 118000, lot: "LO2611M",  exp: "20/05/2027", daysLeft: 168, markdownEligible: false },
        { code: "SP011", barcode: "8934988010014", name: "Gạo ST25 Ông Cua túi 5kg",          unit: "Túi",   price: 195000, lot: "LO2611G",   exp: "15/09/2027", daysLeft: 285, markdownEligible: false },
        { code: "SP012", barcode: "8934841010220", name: "Dầu ăn Neptune Light 1L",           unit: "Chai",  price: 58000,  lot: "LO2611D",   exp: "10/11/2027", daysLeft: 340, markdownEligible: false },
        { code: "SP013", barcode: "8934868100222", name: "Kem đánh răng P/S Bảo vệ 123 180g", unit: "Tuýp",  price: 36000,  lot: "LO2611K",   exp: "12/04/2028", daysLeft: 495, markdownEligible: false },
        { code: "SP014", barcode: "8934868100333", name: "Nước giặt OMO Matic 3.6kg",         unit: "Túi",   price: 189000, lot: "LO2611O",   exp: "01/03/2028", daysLeft: 450, markdownEligible: false },
        { code: "SP015", barcode: "PLU1004",       name: "Trứng gà ta sạch Ba Huân (Vỉ 10)",  unit: "Vỉ",    price: 34000,  lot: "LO2611E",   exp: "08/12/2026", daysLeft: 5,   markdownEligible: true }
      ],
      members: [
        { code: "HV0012", phone: "0909123456", name: "Trần Minh Anh",   tier: "Hạng Vàng",      points: 450 },
        { code: "HV0015", phone: "0912345678", name: "Nguyễn Văn An",   tier: "Hạng Bạc",       points: 180 },
        { code: "HV0020", phone: "0933112233", name: "Lê Minh Tuấn",    tier: "Hạng Đồng",      points: 60 },
        { code: "HV0005", phone: "0909888777", name: "Phạm Thảo Nhi",   tier: "Hạng Kim Cương", points: 980 },
        { code: "HV0025", phone: "0918223344", name: "Lê Hoàng Nam",    tier: "Hạng Bạc",       points: 230 },
        { code: "HV0031", phone: "0977554433", name: "Đỗ Thị Thu Hà",   tier: "Hạng Vàng",      points: 520 }
      ],
      suppliers: [
        { code: "NCC01 - Vinamilk",         limit: 80000000, debt: 34500000 },
        { code: "NCC02 - Acecook Việt Nam", limit: 60000000, debt: 21800000 },
        { code: "NCC03 - DalatGAP",         limit: 40000000, debt: 5400000 },
        { code: "NCC04 - Unilever VN",      limit: 90000000, debt: 22000000 }
      ],
      member: {
        code: "HV0012",
        name: "Trần Minh Anh",
        phone: "0909123456",
        tier: "Hạng Vàng",
        points: 450
      },
      statuses: {
        poStatus: "ChoPheDuyetPO",
        ropStatus: "DaTongHopSmartROP",
        auditStatus: "DangKiemKeMu",
        disposeStatus: "ChoPheDuyetHuy",
        ticketStatus: "DangXuLy",
        uncStatus: "ChoPheDuyetChi"
      },
      poDraft: {
        supplier: "NCC01 - Vinamilk",
        items: [
          { code: "SP001", name: "Sữa tươi tiệt trùng 1L", qty: 90, price: 22000 },
          { code: "SP004", name: "Sữa chua uống lên men",  qty: 60, price: 15000 }
        ],
        subtotal: 2880000,
        vat: 230400,
        total: 3110400
      },
      heldCarts: [],
      complaints: [
        { id: "KN2026112807", target: "HV0012 - Trần Minh Anh", type: "Chất lượng / Hạn sử dụng", date: "28/11/2026", status: "DangXuLy" },
        { id: "KN2026112702", target: "NCC03 - DalatGAP",       type: "Rau củ dập lá giao nhận",  date: "27/11/2026", status: "DangXuLy" },
        { id: "KN2026112503", target: "HV0025 - Lê Hoàng Nam",  type: "Sai lệch điểm hội viên",   date: "25/11/2026", status: "DaGiaiQuyet" },
        { id: "KN2026112201", target: "HV0005 - Phạm Thảo Nhi", type: "Chênh lệch giá quầy kệ",   date: "22/11/2026", status: "DaGiaiQuyet" }
      ],
      uncHistory: [
        { id: "UNC2026112804", supplier: "NCC01 - Vinamilk",         date: "28/11/2026", amount: 15000000, status: "ChoPheDuyetChi" },
        { id: "UNC2026112602", supplier: "NCC03 - DalatGAP",         date: "26/11/2026", amount:  5400000, status: "ChoPheDuyetChi" },
        { id: "UNC2026112003", supplier: "NCC02 - Acecook Việt Nam", date: "20/11/2026", amount: 18500000, status: "DaPheDuyetChi" },
        { id: "UNC2026111501", supplier: "NCC01 - Vinamilk",         date: "15/11/2026", amount: 12000000, status: "DaPheDuyetChi" }
      ],
      invoices: [
        { id: "HD202612030018", time: "22:18:40", method: "VietQR động",  amount: 412000, offline: false, markdownSaved: 28500 },
        { id: "HD202612030017", time: "21:45:10", method: "Thẻ POS / Ví", amount: 289000, offline: false, markdownSaved: 18000 },
        { id: "HD202612030016", time: "21:12:05", method: "Tiền mặt",     amount: 164000, offline: false, markdownSaved: 12800 },
        { id: "HD202612030015", time: "20:33:22", method: "Tiền mặt",     amount: 118000, offline: true,  markdownSaved: 0 },
        { id: "HD202612030014", time: "19:50:11", method: "VietQR động",  amount: 545000, offline: false, markdownSaved: 42000 },
        { id: "HD202612030013", time: "19:08:49", method: "Tiền mặt",     amount:  94000, offline: false, markdownSaved: 8400 }
      ],
      batches: [
        { code: "LO2611C", product: "Sữa tươi tiệt trùng 1L", qty: 120, exp: "25/05/2027", loc: "KHO-A1-T2" },
        { code: "LO2611D", product: "Sữa chua uống lên men",  qty: 80,  exp: "26/12/2026", loc: "KHO-A1-T3" }
      ],
      auditLogs: [
        { time: "22:10:05", role: "Thu ngân",         user: "Mai Thúy Vy",        action: "CHECKOUT_POS",        table: "HoaDon",                recordId: "HD202612030018", detail: "Thanh toán VietQR 412.000đ, áp Dynamic Markdown -28.500đ" },
        { time: "21:30:18", role: "Nhân viên CSKH",   user: "Võ Ngọc Hân",        action: "CREATE_COMPLAINT",    table: "PhieuKhieuNai",         recordId: "KN2026112807",   detail: "Tiếp nhận khiếu nại chất lượng hộp sữa của HV0012" },
        { time: "20:45:00", role: "Nhân viên mua hàng", user: "Phạm Thị Khánh Hòa", action: "SUBMIT_ROP",        table: "PhieuDeXuatMuaHang",    recordId: "PDX2026112804",  detail: "Tổng hợp Smart ROP đề xuất nhập 150 ĐVT từ Vinamilk" },
        { time: "20:05:12", role: "Quản lý siêu thị", user: "Nguyễn Trọng Tuyển", action: "APPROVE_PO",          table: "DonDatHangPO",          recordId: "PO20261126009",  detail: "Phê duyệt đơn đặt hàng Vinamilk (4.536.000đ)" },
        { time: "19:40:30", role: "Quản lý siêu thị", user: "Nguyễn Trọng Tuyển", action: "CREATE_MARKDOWN",     table: "QuyTacDynamicMarkdown", recordId: "QTDM20261101",   detail: "Thiết lập giá sàn 22.000đ & 3 bậc giảm giá" },
        { time: "18:55:04", role: "Nhân viên kho",    user: "Phạm Quốc Tiến",     action: "IMPORT_BATCH",        table: "PhieuNhapKho",          recordId: "PN20261128004",  detail: "Nhập kho lô LO2611A (100 hộp sữa tươi)" },
        { time: "18:30:15", role: "Nhân viên kho",    user: "Phạm Quốc Tiến",     action: "FEFO_RESTOCK",        table: "LenhChamHang",          recordId: "LCH2026112802",  detail: "Châm 25 hộp sữa lô cận date LO2611A ra kệ KE-S02-T2" },
        { time: "18:10:00", role: "Kế toán",          user: "Lê Hoàng Anh",       action: "CLOSE_SHIFT",         table: "CaBanHang",             recordId: "CA2026112800",   detail: "Xác nhận bàn giao két ca sáng, chênh lệch = 0đ" }
      ]
    };
  }

  function readLocal() {
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      if (raw) return JSON.parse(raw);
    } catch (_) {}
    return null;
  }

  function writeLocal(st) {
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(st));
    } catch (_) {}
  }

  const syncListeners = [];
  const isChild = window.parent && window.parent !== window;

  const STORE = {
    ROLES: ROLES,
    state: readLocal() || defaultState(),

    getState: function () {
      const stored = readLocal();
      if (stored) this.state = stored;
      return this.state;
    },

    getRoleInfo: function () {
      return ROLES[this.state.currentRole] || ROLES.VT_QLST;
    },

    canAccessView: function (viewKey) {
      const role = this.getRoleInfo();
      return Array.isArray(role.views) && role.views.includes(viewKey);
    },

    requireApproval: function (actionName, table, recordId) {
      const role = this.getRoleInfo();
      if (role.canApprove) return true;
      this.addLog(
        "ACCESS_DENIED",
        table,
        recordId,
        `Từ chối thao tác ${actionName}: vai trò ${role.label} không có quyền phê duyệt/cấu hình`
      );
      this.save("access_denied");
      return false;
    },

    calcMarkdown: function (basePrice, daysLeft) {
      const md = this.state.markdown || { floorPrice: 0, tiers: [] };
      if (daysLeft <= 0) return { rate: 0, finalPrice: basePrice, discountPerUnit: 0, expired: true };
      const tier = (md.tiers || []).find((t) => daysLeft >= t.min && daysLeft <= t.max);
      if (!tier) return { rate: 0, finalPrice: basePrice, discountPerUnit: 0, expired: false };
      const raw = Math.round(basePrice * (1 - tier.rate / 100));
      const finalPrice = Math.max(raw, md.floorPrice || 0);
      const discountPerUnit = Math.max(0, basePrice - finalPrice);
      return { rate: tier.rate, finalPrice, discountPerUnit, expired: false };
    },

    save: function (eventName) {
      writeLocal(this.state);
      if (isChild) {
        try {
          window.parent.postMessage({ type: "STORE_UPDATE", state: clone(this.state), eventName: eventName || "update" }, "*");
        } catch (_) {}
      }
      this._notifyListeners(eventName || "update");
    },

    setRole: function (roleCode) {
      if (!ROLES[roleCode]) return;
      this.state.currentRole = roleCode;
      this.save("role");
    },

    addLog: function (action, table, recordId, detail) {
      const r = this.getRoleInfo();
      this.state.auditLogs.unshift({
        time: nowTime(),
        role: r.label,
        user: r.user,
        action: action,
        table: table,
        recordId: recordId,
        detail: detail
      });
      if (this.state.auditLogs.length > 60) {
        this.state.auditLogs.length = 60;
      }
    },

    reset: function () {
      this.state = defaultState();
      this.save("reset");
    },

    onSync: function (cb) {
      if (typeof cb === "function") syncListeners.push(cb);
    },

    _notifyListeners: function (eventName) {
      syncListeners.forEach((cb) => {
        try { cb(this.state, eventName); } catch (_) {}
      });
    }
  };

  window.addEventListener("message", function (ev) {
    const data = ev.data;
    if (!data || typeof data !== "object") return;
    if (data.type === "STORE_SYNC" && data.state) {
      STORE.state = data.state;
      writeLocal(STORE.state);
      STORE._notifyListeners(data.eventName || "sync");
    }
  });

  window.addEventListener("storage", function (ev) {
    if (ev.key === STORAGE_KEY && ev.newValue) {
      try {
        STORE.state = JSON.parse(ev.newValue);
        STORE._notifyListeners("storage");
      } catch (_) {}
    }
  });

  if (isChild) {
    try {
      window.parent.postMessage({ type: "STORE_GET" }, "*");
    } catch (_) {}
  }

  window.STORE = STORE;
})();
