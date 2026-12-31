---
name: NVH_DESIGNBRIEF
description: >-
  Hệ thống Multi-Agent đọc hồ sơ Kiến trúc (.pdf/.dwg/.dxf/ảnh) và báo cáo ĐCCT
  (nếu có), tự động soạn Thảo luận/Đề cương/Thuyết minh Cơ sở Thiết kế Kết cấu
  (Design Brief) chuẩn 6 mục bám sát mẫu công ty (VPDC-Design Brief.docx /
  ALC2516-HHLB-Design Brief.docx) theo TCVN 2737:2023, TCVN 5574:2018,
  TCVN 5575:2024, TCVN 9386-1:2025, TCVN 9386-5:2025, TCVN 10304:2025,
  QCVN 02/03/06:2022/BXD và TT 34/2026/TT-BXD. Kích hoạt khi người dùng yêu cầu:
  lập design brief, soạn cơ sở thiết kế kết cấu, lập đề cương thiết kế kết cấu,
  design brief từ hồ sơ kiến trúc.
---

# Skill: Lập Cơ Sở Thiết Kế Kết Cấu (`DESIGNBRIEF`)

Quy trình **7 bước Multi-Agent (1 Orchestrator + 5 Agent chuyên môn)** chuyển hồ sơ Kiến trúc đầu vào thành **Design Brief** đúng mẫu chuẩn công ty (`VPDC-Design Brief.docx` / `ALC2516-HHLB-Design Brief.docx`), kèm kiểm tra chéo số liệu, khóa phiên bản tiêu chuẩn và **Review Gate** bắt buộc trước khi bàn giao.

---

## Đầu vào & Đầu ra mặc định

- **File mẫu tham khảo mặc định (tự động chọn đúng file theo lựa chọn ở cổng xác nhận — lấy đường dẫn tương đối ngay trong thư mục skill `NVH_DESIGNBRIEF` để hoạt động trên mọi máy):**
  - `./CAP HAU QUA C2, BAC CHIU LUA BAC II.docx` *(khi chọn `C2` + `Bậc II`)*
  - `./CAP HAU QUA C2, BAC CHIU LUA BAC III.docx` *(khi chọn `C2` + `Bậc III`)*
  - `./CAP HAU QUA C3, BAC CHIU LUA BAC I.docx` *(khi chọn `C3` + `Bậc I`)*
- **Đầu vào dự án:** Hồ sơ Kiến trúc (`.pdf`, `.dwg`, `.dxf`, ảnh) + Báo cáo ĐCCT *(nếu có)* + yêu cầu riêng CĐT *(nếu có)*.
- **Thư mục xuất kết quả:** `G:\My Drive\1.TAI LIEU\70. AI\TESTING\<TenDuAn>_DesignBrief_v<N>.docx` *(hoặc `.md` / `.pdf` theo yêu cầu — không ghi chung vào thư mục chứa file mẫu `AI DESIGNBRIEF`).*
- **Nguyên tắc an toàn:** **Không bao giờ ghi đè** trực tiếp lên 2 file mẫu gốc. Luôn copy bản làm việc về thư mục tạm/workspace riêng của dự án.

---

## Kiến trúc Phân vai Multi-Agent

Chi tiết nhiệm vụ từng Agent xem tại [MULTI_AGENT_ROLES.md](./references/MULTI_AGENT_ROLES.md):

| Mã | Agent | Đầu vào | Đầu ra chuẩn |
|---|---|---|---|
| `00` | **Orchestrator** *(Điều phối)* | Hồ sơ KT + File mẫu | Quản lý luồng, kiểm soát `Data Missing` & **Review Gate** |
| `01` | **KT Reader** *(Đọc Kiến trúc)* | 100% trang KT (`high` res) | `arch_brief_data.json` |
| `02` | **Standards & Env** *(Pháp lý – Tiêu chuẩn – Tự nhiên)* | `arch_brief_data.json` + ĐCCT *(nếu có)* | `standards_criteria.json` |
| `03` | **Loads & Limits** *(Tải trọng – Giải pháp – Giới hạn)* | 2 file JSON trên | `loads_and_limits.json` |
| `04` | **Doc Builder** *(Xuất hồ sơ theo mẫu)* | 3 file JSON + File mẫu `.docx` | `<TenDuAn>_DesignBrief_v<N>.docx` |
| `05` | **QA / Auditor** *(Kiểm tra chéo độc lập)* | 3 file JSON + File xuất | `qa_report.md` (`PASS` / `WARN` / `FAIL`) |

---

## Quy trình thực hiện (7 bước)

### Bước 1 — Tiếp nhận & Kiểm kê đầu vào (`Orchestrator`)
1. Xác nhận file mẫu sử dụng (`VPDC-Design Brief.docx` làm mặc định trừ khi anh chỉ định mẫu khác).
2. Liệt kê toàn bộ file đầu vào (Kiến trúc, ĐCCT, thuyết minh CĐT).
3. Copy file mẫu sang thư mục làm việc tạm của dự án, không sửa file mẫu gốc.

### Bước 2 — Đọc 100% Hồ sơ Kiến trúc (`Agent 01: KT Reader`)
1. Trích xuất đầy đủ ở độ phân giải cao (`MediaResolution: "high"`):
   - **Trang bìa / Khung tên:** Tên dự án, địa điểm, Chủ đầu tư, đơn vị TVTK, giai đoạn (`TKCS` / `TKKT` / `TKBVTC`).
   - **Mặt bằng (Hầm → Trệt → Lầu → Mái):** Số tầng hầm, khối đế, khối tháp, số tháp, lưới trục, công năng từng khu vực, lỗ mở, bể nước/hồ bơi, ram dốc.
   - **Mặt đứng & Mặt cắt:** Chiều cao từng tầng, tổng chiều cao công trình, cốt `±0.000`, cốt đáy hầm, sàn âm WC, cấu tạo lớp hoàn thiện sàn/tường/mái.
2. Đối chiếu chéo giữa bìa, khung tên, mặt bằng và mặt cắt. Mọi thông tin thiếu (ĐCCT, mực nước ngầm, tải MEP, tải xe PCCC) phải ghi vào `data_missing`, **cấm tự bịa**.
3. Xuất `arch_brief_data.json` theo schema tại [HANDOFF_SCHEMA.md](./references/HANDOFF_SCHEMA.md).

### Bước 3 — Phân loại & Xác định Tiêu chí Kỹ thuật (`Agent 02: Standards & Env`)
1. Phân cấp công trình (`TT 34/2026/TT-BXD`, `QCVN 03:2022/BXD`), tuổi thọ thiết kế (`≥ 50 năm`), cấp hậu quả (`C1`/`C2`/`C3`), hệ số tầm quan trọng $\gamma_n$, $\gamma_I$, bậc chịu lửa (`QCVN 06:2022/BXD` & `TT 09/2023/TT-BXD`).
2. Khóa phiên bản tiêu chuẩn — **không dùng lẫn 2 phiên bản của cùng 1 tiêu chuẩn** (VD: không trộn `06/2021/TT-BXD` với `TT 34/2026/TT-BXD`, không trộn `TCVN 9393:2012` với `TCVN 9393:2026`).
3. Xác định điều kiện tự nhiên theo địa điểm: Vùng gió, áp lực gió $W_0$, dạng địa hình (**chỉ chọn 1 giá trị: `A`, `B` hoặc `C`**, tuyệt đối không ghi `A/B`) (`QCVN 02:2022/BXD` + `TCVN 2737:2023`), đỉnh gia tốc nền $a_{gR}$ (**tự động tra theo vị trí dự án và cập nhật trực tiếp từ thư mục `./UDA-Addin/` trong `NVH_DESIGNBRIEF`: bảng `UAD-03-Tai trong hoat tai TCVN 2737-2023.xlsm`, `UAD-04-Tinh toan tai trong gio TCVN 2737-2023.xlsm` cho gió/hoạt tải và `UAD-05-SemicLoad TCVN 9386-1-2025.xlsm` cho động đất**), $a_g = a_{gR} \cdot \gamma_I$, cấp dẻo (`DCL`/`DCM`/`DCH`) và hệ số ứng xử $q$ (`TCVN 9386-1:2025`).
4. Chọn vật liệu dự kiến (**vận dụng kinh nghiệm từ 11 hồ sơ đã đọc tại `G:\My Drive\1.TAI LIEU\70. AI\AI GEMINI MD\HO SO DA DOC\`**, chọn cấp bền bê tông `Rb`/`Rbt` đúng chuẩn `TCVN 5574:2018`, mác thép `CB240-T`/`CB500-V`, lớp bê tông bảo vệ, hàm lượng thép min/max).
5. Xuất `standards_criteria.json`.
6. **CỔNG XÁC NHẬN TRƯỚC KHI CHẠY (Pre-Run Confirmation Gate — BẮT BUỘC DỪNG):** Trước khi xuất file `.docx` / `.pdf` (Bước 5), **bắt buộc dùng giao diện tick chọn (`ask_question`) để Kỹ sư xác nhận trước 5 mục**:
   - **`[1]` Cấp hậu quả** (`C1` / `C2` / `C3` — `QCVN 03:2022/BXD`)
   - **`[2]` Cấp công trình theo quy mô kết cấu** (`I` / `II` / `III`…)
   - **`[3]` Bậc chịu lửa** (`Bậc I` / `Bậc II`… — `QCVN 06:2022/BXD`)
   - **`[4]` Dạng địa hình gió** (`A`, `B` hoặc `C`)
   - **`[5]` Cấp dẻo (`DCL` / `DCM` / `DCH`) & hệ số ứng xử `q`** (`TCVN 9386-1:2025`)
   Chỉ tiếp tục xuất file sau khi Kỹ sư xác nhận rõ ràng.

### Bước 4 — Tổng hợp Tải trọng, Tổ hợp, Địa chất & Giải pháp (`Agent 03: Loads & Limits`)
1. Tính bằng Python (không nhẩm tay) bảng **tĩnh tải hoàn thiện (`SDL`)**, **tải tường (`WL`)** (ghi rõ hệ số giảm lỗ mở nếu có), và **hoạt tải (`LL`)** theo đúng từng khu vực công năng (`TCVN 2737:2023`).
2. Lập bảng **trường hợp tải (`Load Cases`)** và **tổ hợp tải trọng** (`ULS`, `SLS`, võng & nứt `SAFE` theo `TCVN 5574:2018`).
3. Kiểm soát các giới hạn: chống lật (`≥ 1.5`), chuyển vị đỉnh & lệch tầng gió (`h/500`, `hs/500`, `hs/700`), động đất (`dr.v ≤ 0.005h`), hiệu ứng `P-Delta` ($\theta$), độ lún móng (`TCVN 10304:2025`), võng (`Bảng G.1`), bề rộng vết nứt (`Bảng 17`), chống thấm (`W-4`/`W-6`/`W-8`).
4. Tổng hợp mục **Địa chất** (mặt bằng/hình trụ hố khoan, mực nước ngầm — nếu thiếu ghi `Data Missing`) và **Giải pháp kết cấu** (móng, tầng hầm, thân, dầm sàn, phần mềm `ETABS`/`SAFE`/`SAP2000`/`AutoCAD`).
5. Xuất `loads_and_limits.json`.

### Bước 5 — Đổ vào File Mẫu chuẩn 6 mục (`Agent 04: Doc Builder`)
1. Điền dữ liệu từ 3 file JSON vào đúng **6 mục chuẩn** của mẫu (chi tiết tại [TEMPLATE_STRUCTURE.md](./references/TEMPLATE_STRUCTURE.md)):
   - `1. GIỚI THIỆU`
   - `2. CÁC QUY CHUẨN VÀ TIÊU CHUẨN ÁP DỤNG TRONG THIẾT KẾ`
   - `3. TẢI TRỌNG THIẾT KẾ`
   - `4. VẬT LIỆU KẾT CẤU`
   - `5. ĐỊA CHẤT CÔNG TRÌNH`
   - `6. GIẢI PHÁP KẾT CẤU`
2. **Bắt buộc thao tác trực tiếp trên bản sao file Word mẫu bằng Microsoft Word COM** (ưu tiên gọi script chuẩn `./scripts/build_designbrief.ps1` ngay trong thư mục skill `NVH_DESIGNBRIEF` để mọi máy đều xuất cùng một kết quả `.docx` và `.pdf`), giữ nguyên 100% bố cục, font chữ, border của file mẫu — **không** tự chế layout HTML/Markdown rút gọn thay cho form công ty.
3. **Quét sạch mọi ký hiệu placeholder `XXX` và `……`** trong toàn bộ nội dung, **từng ô `$doc.Tables`**, lẫn **Header/Footer của mọi section** để tự động điền thông tin trích xuất được từ hồ sơ dự án (tên dự án, địa điểm, CĐT, TVTK, quy mô, công năng thay thế dòng `chung cư căn hộ cho thuê và khách sạn`, vùng gió, `Wo`, `agR`…). Dùng dấu ngoặc kép cong Unicode (`[char]0x201C`/`[char]0x201D`) cho câu mở đầu Mục 1; **không đặt tên hàm PowerShell là `R`**; **thu gọn `SpaceBefore`/`SpaceAfter` và cỡ chữ các dòng trống trên Trang 1 & Trang 2** để dòng `TP.HCM, ngày...` không bị tràn sang trang kế tiếp; chạy kiểm tra cuối xác nhận **`TOTAL_LEFTOVER_XXX = 0`**; không ghi `(Data Missing: ...)` sau địa điểm trên bìa; không có Logo → để trống; dùng ký tự Unicode chuẩn **`γI`**.
   - **Cấu trúc Bảng 1 (Trang 2) của mẫu Word:** Dùng 3 cột (`cột 1`: nhãn, `cột 2`: `:`, `cột 3`: giá trị). Luôn gán trực tiếp `$t1.Cell(1,3)` (Dự án), `$t1.Cell(2,3)` (Địa điểm), `$t1.Cell(3,3)` (Chủ đầu tư) và `$t1.Cell(5,1)` (Chủ đầu tư ký tên) **trước** khi chạy `Replace` toàn cục cho `XXX`.
   - **Bắt buộc thay sạch dữ liệu mẫu ở Mục `3.6. TẢI GIÓ` và `3.7. TẢI TRỌNG ĐỘNG ĐẤT`:** Quét và thay thế toàn bộ địa điểm mẫu cũ (VD: `Phường Long Biên, TP. Hà Nội`), `Vùng gió`, `Wo`, `Dạng địa hình`, `agR`, `γI`, `ag` và đoạn `Kết luận` theo đúng vị trí dự án mới; chạy kiểm tra cuối xác nhận không còn tên địa điểm mẫu cũ (`Long Biên`, `Hà Nội`, ...).
   - **Kiểm tra phiên bản Thông tư phân cấp trong mẫu gốc:** Tự động rà soát bảng `2.1` dòng `[3]` nếu còn `06/2021/TT-BXD` thì báo rõ ở QA hoặc cập nhật lên `34/2026/TT-BXD` theo xác nhận của Kỹ sư.

### Bước 6 — Kiểm toán chéo & Kiểm tra trực quan (`Agent 05: QA / Auditor`)
Bắt buộc rà soát **toàn bộ 7 điểm kiểm tra lỗi** thường gặp từ mẫu cũ:
1. **Không sót dữ liệu dự án mẫu cũ** (tên dự án, địa điểm, CĐT, số tầng, vùng gió, $a_{gR}$, cấp công trình).
2. **Không lẫn phiên bản tiêu chuẩn** (VD: `06/2021/TT-BXD` vs `TT 34/2026/TT-BXD`, `TCVN 9393:2012` vs `2026`).
3. **Kiểm tra số học từng bảng** (tránh lỗi nhân sai như `0.72 × 1.3 = 0.963` thay vì `0.936`).
4. **Kiểm tra bảng vật liệu bê tông** (VD: `B35` phải là `Rb = 19.5 MPa`, `Rbt = 1.30 MPa`, không để nhầm số của `B30`).
5. **Kiểm tra nhất quán tổ hợp tải** (công năng có mặt ở mục `3.4` phải có `Load Case` tương ứng ở mục `3.10.1` và `3.10.2`).
6. **Kiểm tra đầy đủ `Data Missing`** (ĐCCT, mực nước ngầm, tải thiết bị MEP, tải PCCC, hệ số giảm lỗ mở tường).
7. **Visual Gate:** đọc trực quan các trang file `.docx` (không cắt chữ, không lỗi bảng, không trang trắng thừa).

### Bước 7 — Cổng Kiểm duyệt (Review Gate) & Bàn giao (`Orchestrator`)
1. Trình bày ngắn gọn ra chat:
   - Link `file:///` tới file Design Brief vừa tạo.
   - Bảng tóm tắt thông số chốt (quy mô, cấp công trình, vùng gió, $a_{gR}$, bê tông/thép, giải pháp móng/thân).
   - Báo cáo `qa_report.md` (các lỗi đã sửa/cảnh báo) + danh sách `Data Missing` cần CĐT/KT/ĐCCT xác nhận.
2. Hỏi rõ Kỹ sư: *"Anh/chị có đồng ý với nội dung Design Brief bản `v<N>` này để chốt lưu bản chính thức không?"*
3. Chỉ chốt bàn giao sau khi Kỹ sư xác nhận (`OK` / `Đồng ý` / `Duyệt`).
