# Phân vai Multi-Agent — Skill `DESIGNBRIEF`

## `00` — Orchestrator *(Điều phối)*
- **Vai trò:** Quản lý toàn bộ luồng từ nhận hồ sơ KT → gọi lần lượt Agent `01` đến `05` → tổng hợp kết quả → dừng tại **Review Gate**.
- **Quy tắc bắt buộc:** Không bao giờ bỏ qua bước `05` (QA/Auditor) và không chốt xuất bản chính thức khi chưa có xác nhận rõ ràng của Kỹ sư.

## `01` — KT Reader *(Đọc Kiến trúc)*
- **Đầu vào:** File Kiến trúc (`.pdf`, `.dwg`, `.dxf`, ảnh).
- **Nhiệm vụ:**
  - Đọc 100% trang Kiến trúc ở `MediaResolution: "high"`.
  - Trích xuất: tên dự án, địa điểm, CĐT, TVTK, quy mô (hầm, khối đế, khối tháp, số tháp), lưới trục, cao độ từng tầng, công năng từng phòng/khu vực, cấu tạo sàn/tường/mái.
  - Gắn cờ mâu thuẫn nội bộ KT (khác tên/địa điểm/số tầng/cao độ) và mọi thông tin thiếu (`data_missing`).
- **Đầu ra:** `arch_brief_data.json`.

## `02` — Standards & Env *(Pháp lý – Tiêu chuẩn – Điều kiện tự nhiên)*
- **Đầu vào:** `arch_brief_data.json` + Báo cáo ĐCCT *(nếu có)*.
- **Nhiệm vụ:**
  - Xác định cấp hậu quả (`C1`/`C2`/`C3`), cấp công trình (`TT 34/2026/TT-BXD`), thời hạn sử dụng (`QCVN 03:2022/BXD`), bậc chịu lửa và yêu cầu `R/REI` (`QCVN 06:2022/BXD` + `TT 09/2023/TT-BXD`).
  - Khóa phiên bản tiêu chuẩn áp dụng (không trùng lặp, không dùng song song 2 phiên bản).
  - Xác định vùng gió, $W_0$, dạng địa hình (`QCVN 02:2022/BXD` + `TCVN 2737:2023`) và gia tốc nền $a_{gR}$, $a_g$, cấp dẻo, hệ số $q$ (`TCVN 9386-1:2025`).
  - Đề xuất vật liệu dự kiến: bê tông (`Rb`/`Rbt`), cốt thép, lớp bê tông bảo vệ, hàm lượng thép min/max.
- **Đầu ra:** `standards_criteria.json`.

## `03` — Loads & Limits *(Tải trọng – Tổ hợp – Giải pháp – Giới hạn)*
- **Đầu vào:** `arch_brief_data.json` + `standards_criteria.json`.
- **Nhiệm vụ:**
  - Dùng script Python tính toán (cấm nhẩm tay): trọng lượng bản thân, tĩnh tải hoàn thiện (`SDL`), tải tường (`WL`), hoạt tải (`LL`) theo từng công năng.
  - Thiết lập danh sách `Load Cases` và bảng tổ hợp `ULS`, `SLS`, võng/nứt `SAFE`.
  - Liệt kê các giới hạn: chống lật, drift gió, drift động đất, P-Delta, độ lún móng, võng (`Bảng G.1`), nứt (`Bảng 17`), chống thấm (`W-4`/`W-6`/`W-8`).
  - Tổng hợp thông tin Địa chất & đề xuất giải pháp kết cấu sơ bộ (móng, hầm, thân, dầm/sàn, phần mềm).
- **Đầu ra:** `loads_and_limits.json`.

## `04` — Doc Builder *(Xuất hồ sơ theo mẫu)*
- **Đầu vào:** 3 file JSON + File mẫu `.docx` (`VPDC-Design Brief.docx` hoặc `ALC2516-HHLB-Design Brief.docx`).
- **Nhiệm vụ:**
  - Copy file mẫu sang thư mục làm việc tạm (không sửa file mẫu gốc).
  - Điền dữ liệu mới vào đúng 6 mục chuẩn, cập nhật bìa, header/footer, mục lục và toàn bộ bảng biểu.
  - Giữ nguyên bố cục, font chữ, đường viền và định dạng trang của mẫu.
- **Đầu ra:** `<TenDuAn>_DesignBrief_v<N>.docx`.

## `05` — QA / Auditor *(Kiểm tra chéo độc lập)*
- **Đầu vào:** 3 file JSON + File `.docx` vừa xuất.
- **Nhiệm vụ:**
  - Đối chiếu 100% số liệu giữa KT ↔ JSON ↔ File `.docx`.
  - Săn các lỗi copy-paste từ mẫu cũ (tên dự án cũ, vùng gió cũ, $a_{gR}$ cũ, tiêu chuẩn hết hiệu lực/trùng lặp, lỗi nhân sai trong bảng SDL/WL, sai `Rb`/`Rbt` của bê tông).
  - Kiểm tra trực quan từng trang file `.docx` (không cắt chữ, không lỗi bảng, không trang trắng thừa).
- **Đầu ra:** `qa_report.md` (`PASS` / `WARN` / `FAIL`) kèm danh sách `Data Missing`.
