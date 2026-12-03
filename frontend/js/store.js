(function () {
  const STORAGE_KEY = "qlst_smart_demo_v1";

  const ROLES = {
    VT_QLST: { code: "VT_QLST", label: "Quản lý siêu thị", user: "Nguyễn Trọng Tuyển" },
    VT_TN:   { code: "VT_TN",   label: "Thu ngân",         user: "Mai Thúy Vy" },
    VT_KHO:  { code: "VT_KHO",  label: "Nhân viên kho",    user: "Phạm Quốc Tiến" },
    VT_MH:   { code: "VT_MH",   label: "Nhân viên mua hàng", user: "Phạm Thị Khánh Hòa" },
    VT_KT:   { code: "VT_KT",   label: "Kế toán",          user: "Lê Hoàng Anh" },
    VT_CSKH: { code: "VT_CSKH", label: "Nhân viên CSKH",   user: "Võ Ngọc Hân" }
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
      invoices: [
        { id: "HD202611280017", time: "21:15:10", method: "VietQR động", amount: 245000, offline: false, markdownSaved: 18000 },
        { id: "HD202611280016", time: "20:42:05", method: "Tiền mặt",    amount: 164000, offline: false, markdownSaved: 12800 }
      ],
      batches: [
        { code: "LO2611C", product: "Sữa tươi tiệt trùng 1L",  qty: 120, exp: "25/05/2027", loc: "KHO-A1-T2" },
        { code: "LO2611D", product: "Sữa chua uống lên men",   qty: 80,  exp: "26/12/2026", loc: "KHO-A1-T3" }
      ],
      auditLogs: [
        { time: "20:05:12", role: "Quản lý siêu thị", user: "Nguyễn Trọng Tuyển", action: "APPROVE_PO",        table: "DonDatHangPO",          recordId: "PO20261126009", detail: "Phê duyệt đơn đặt hàng Vinamilk (4.536.000đ)" },
        { time: "19:40:30", role: "Quản lý siêu thị", user: "Nguyễn Trọng Tuyển", action: "CREATE_MARKDOWN",   table: "QuyTacDynamicMarkdown", recordId: "QTDM20261101",  detail: "Thiết lập giá sàn 22.000đ & 3 bậc giảm giá" },
        { time: "18:55:04", role: "Nhân viên kho",    user: "Phạm Quốc Tiến",     action: "IMPORT_BATCH",      table: "PhieuNhapKho",          recordId: "PN20261128004", detail: "Nhập kho lô LO2611A (100 hộp sữa tươi)" },
        { time: "18:10:00", role: "Kế toán",          user: "Lê Hoàng Anh",       action: "CLOSE_SHIFT",       table: "CaBanHang",             recordId: "CA2026112800",  detail: "Xác nhận bàn giao két ca sáng, chênh lệch = 0đ" }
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
