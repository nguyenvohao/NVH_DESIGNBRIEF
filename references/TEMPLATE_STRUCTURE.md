# Cấu trúc Mẫu Design Brief Chuẩn (từ `VPDC-Design Brief.docx` & `ALC2516-HHLB-Design Brief.docx`)

## Bố cục 6 mục chính
- **Trang bìa & Mục lục:** Tên công trình, địa điểm, Chủ đầu tư, Đơn vị TVTK, người ký duyệt.
- **1. GIỚI THIỆU:** Tên, địa điểm, CĐT, quy mô (hầm, khối đế, khối tháp), tóm tắt giải pháp kết cấu.
- **2. CÁC QUY CHUẨN VÀ TIÊU CHUẨN ÁP DỤNG TRONG THIẾT KẾ:**
  - `2.1` Danh mục quy chuẩn & tiêu chuẩn
  - `2.2` Phần mềm tính toán
  - `2.3` Thời hạn sử dụng theo thiết kế
  - `2.4` Cấp thiết kế của công trình (cấp hậu quả, cấp công trình, $\gamma_I$, bậc chịu lửa)
  - `2.5` Các yêu cầu về chống cháy (tầng hầm & tầng nổi)
  - `2.6` Ổn định tổng thể (chống lật, chuyển vị ngang giới hạn)
  - `2.7` Kiểm tra hiệu ứng P-Delta
  - `2.8` Độ lún của móng
  - `2.9` Độ võng của các cấu kiện
  - `2.10` Bề rộng vết nứt cho phép
  - `2.11` Các điều kiện chống thấm
- **3. TẢI TRỌNG THIẾT KẾ:**
  - `3.1` Trọng lượng bản thân
  - `3.2` Tải trọng hoàn thiện (`SDL`)
  - `3.3` Tải tường (`WL`)
  - `3.4` Hoạt tải (`LL`)
  - `3.5` Tải thiết bị
  - `3.6` Tải gió
  - `3.7` Tải trọng động đất
  - `3.8` Tải trọng áp lực đất vào tường tầng hầm
  - `3.9` Các tải trọng không tính toán
  - `3.10` Tải trọng và tổ hợp tải trọng (`3.10.1` Load Cases, `3.10.2` ULS / SLS / Võng / Nứt)
- **4. VẬT LIỆU KẾT CẤU:**
  - `4.1` Bê tông (`Rb`, `Rbt`)
  - `4.2` Cốt thép
  - `4.3` Bê tông bảo vệ
  - `4.4` Hàm lượng cốt thép (`min` / `max`)
- **5. ĐỊA CHẤT CÔNG TRÌNH:**
  - `5.1` Mặt bằng hố khoan
  - `5.2` Hình trụ hố khoan
  - `5.3` Nước ngầm
- **6. GIẢI PHÁP KẾT CẤU:**
  - `6.1` Phần ngầm (móng) & Phần thân (hệ chịu tải ngang, đứng, dầm sàn)
  - `6.2` Phương pháp phân tích
  - `6.3` Cơ sở lý thuyết tính toán (cọc, đài móng, ...)

---

## Các lỗi copy-paste thường gặp trong mẫu gốc (Agent 05 BẮT BUỘC kiểm tra)
1. **Lẫn phiên bản tiêu chuẩn:** ví dụ `06/2021/TT-BXD` đi cùng `TT 34/2026/TT-BXD`, hoặc `TCVN 9393:2012` vs `TCVN 9393:2026`, hoặc lặp dòng trong mục `2.1`.
2. **Sai số học trong bảng `SDL`:** ví dụ `0.720 × 1.3 = 0.963` (đúng phải là **`0.936`**).
3. **Sai cường độ bê tông `B35`:** bảng mẫu có chỗ ghi `B35: Rb = 17.0, Rbt = 1.15` (đúng theo `TCVN 5574:2018` phải là **`Rb = 19.5 MPa, Rbt = 1.30 MPa`**).
4. **Sót hệ số `v` trong kiểm tra drift động đất:** kiểm tra đúng `v = 0.4` hay `v = 0.5` theo cấp công trình và `TCVN 9386-1:2025`.
5. **Sót thông tin cũ ở mục `5` và `6`:** mực nước ngầm, đường kính cọc, số tầng hầm/nổi, tên dự án trong header/footer.
6. **Ghi sai chính tả đơn vị/ký hiệu:** `γI` (không phải `gI`), `γn` (không phải `gn`), `θ` (không phải `q`).
