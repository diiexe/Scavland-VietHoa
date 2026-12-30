# 04 — Technical Rules (Ràng Buộc Kỹ Thuật — Scavland)

## 1. Kiến trúc dữ liệu & Cơ chế nạp
- **Dữ liệu gốc:** `src/raw_text/en_tables.json` (**9.902 mục** trên **43 bảng** Unity Localization).
- **Dữ liệu dịch:** `src/translated_text/vi_tables.json` (ánh xạ 1-1 theo `table_name` và `id` số nguyên `64-bit`).
- **Cơ chế nạp (Runtime Patch + Fallback):**
  - Dùng `ScavlandVietMod.dll` nạp tự động qua `ScriptingAssemblies.json` và `RuntimeInitializeOnLoads.json` (tự chèn 1 dòng trên máy người dùng, **không sửa bất kỳ DLL, `.bundle` hay `catalog.bin` gốc nào**).
  - Nạp 3 phông chữ Tiếng Việt Dynamic SDF (`SairaCondensed.ttf`, `PatrickHand.ttf`, `Sriracha.ttf` — đã xác nhận phủ 134/134 ký tự dấu Tiếng Việt).
  - Tự động **fallback về tiếng Anh gốc** nếu bản game tương lai có thêm ID câu mới chưa dịch.

## 2. Thẻ Rich-Text & Biến Placeholder TUYỆT ĐỐI KHÔNG DỊCH / KHÔNG XÓA
Mọi Subagent phải giữ nguyên 100% các chuỗi sau (đúng chính tả, đúng chữ hoa/thường, đúng số lượng thẻ mở & đóng):

- **Thẻ Rich-Text:**
  - `<i>...</i>` (1.262 cặp)
  - `<b>...</b>` (63 cặp)
  - `<u>...</u>` (38 cặp)
  - `<br>` (13 thẻ)
  - `<color=#cb6f0c>...</color>` (2 cặp)
- **Biến Placeholder (Smart String):**
  - `{0}`, `{1}`, `{2}`
  - `{questName}`, `{taskName}`, `{itemName}`, `{item}`
  - `{count}`, `{amount}`, `{deliveredCount}`, `{remainingCount}`, `{tier}`
  - `{type}`, `{characterName}`, `{npcName}`, `{faction}`, `{questGiver}`
- **Ký tự xuống dòng:** Giữ nguyên cấu trúc `\n` và `\r\n` theo đúng vị trí phân đoạn của câu gốc.

## 3. Kiểm định QA tự động bắt buộc (Giai đoạn 3)
Trước khi đóng gói, bắt buộc chạy script Python kiểm tra:
1. Đủ `43 / 43` bảng và `9.902 / 9.902` ID khớp 1-1 với `en_tables.json`.
2. `0` lỗi cú pháp JSON UTF-8.
3. `0` lỗi lệch/thiếu thẻ Rich-Text (`<i>`, `<b>`, `<u>`, `<br>`, `<color=...>`).
4. `0` lỗi lệch/thiếu biến Placeholder (`{...}`).
5. Không sót dòng tiếng Anh dài chưa dịch (trừ tên riêng/mã vũ khí/từ Slav có chủ đích).
