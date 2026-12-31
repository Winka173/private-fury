# Pirate Fury · Đề bài vẽ cho Codex

> **Trạng thái 31/12/2026: tạm hoãn.** Sẽ chạy bằng Codex CLI khi có lại quota. Lệnh `codex` hiện chưa có trong PATH của Git Bash, cần kiểm tra trước khi chạy. Bắt đầu từ `guns.png`. Trong lúc chờ, code dùng ô tranh tạm đúng tên tệp và kích thước để thay vào sau.

Codex vẽ **vật thể, chất liệu và tranh nền**. Code ghép khung, làm nút, chữ, chuyển động và ánh sáng.

## Ai làm phần nào

| Phần | Giao cho | Lý do |
| --- | --- | --- |
| 4 súng, 15 vũ khí độc nhất, phụ trợ, tên, tiền | **Codex** | Cần khối, chất liệu và cá tính. Mô hình súng 3D trong game ít chi tiết, chụp ra vẫn thô |
| Chất liệu gỗ, giấy, men, đồng và góc trang trí | **Codex** | Đây là thứ xóa cảm giác prototype nhanh nhất |
| Nền lò rèn, quầy hàng, chân dung trùm, áp phích, logo | **Codex** | Tranh kể chuyện |
| Khung co giãn, nút 5 trạng thái, thanh, đường nối | **Code** | Tranh tạo ra khó đối xứng tuyệt đối và không co giãn được |
| Icon chỉ số nhỏ (máu, tầm, nạp đạn) | **Code**, dạng vector | Tranh nhiều chi tiết sẽ nát ở cỡ 24 đến 32 |
| Màu phẩm Lam, Tím, Cam | **Code** | Vẽ 4 bản mỗi súng dễ lệch dáng. Một tranh gốc, đổi khung, đinh và ánh sáng |
| Hình thu nhỏ 20 tàu, dáng theo bậc | **Render** từ game | Phải khớp mô hình người chơi đang lái |
| Tia lửa, tiền bay, rung, chạy số | **Code** | Cần phản ứng theo thao tác |
| Mọi chữ, kể cả trên áp phích | **Code** | Hai ngôn ngữ, và chữ trong tranh hay sai |

**Đã có, không vẽ lại:** 8 tranh hải vực `regions46.png`, tranh bìa `Tide52.png`, 4 cảnh nội thất `Quarters52.png`, 8 con dấu `Seals52.png`, 16 tranh `cards46.png`. Nhiều tranh trong số này chưa xuất hiện ở các màn mobile.

## Quy cách chung

- Lưu vào `C:\Users\Winka\Projects\ship\game\art\ui\`, PNG, đúng tên tệp bên dưới.
- Đưa kèm `Seals52.png` và `cards46.png` làm ảnh tham chiếu phong cách.
- Tấm nhiều ô: các ô bằng nhau, vật nằm giữa, chiếm khoảng 78% ô, không chạm mép, không có đường kẻ chia ô.
- Icon có nền trong suốt. Nếu không xuất được thì dùng nền phẳng `#FF00FF`.
- Ánh sáng chính từ trên bên trái, viền sáng ấm bên phải. Không chữ, không số, không chữ ký.

**Đoạn phong cách, dán vào đầu mọi đề bài:**

```text
Painterly hand-painted game asset for a premium pirate naval game, matching the attached reference art. Rich oil-paint texture, crisp readable silhouette, aged brass, dark oak, blackened iron and deep navy. Warm key light from upper left, thin warm rim light on the right. High contrast, readable at 48 px. No text, no letters, no numbers, no watermark, no border.
```

## Đợt 1 · Đổi diện mạo ngay

### 1. `guns.png` · 2048 × 2048, lưới 2 × 2
```text
Sheet of four ship cannons, 2x2 equal cells, transparent background, identical three-quarter view with the muzzle pointing to the upper right, identical scale and lighting, each with a clearly different silhouette:
top left: long single-barrel naval cannon on a wooden carriage, elegant and heavy;
top right: rapid repeater gun with four slim barrels bound by brass rings and a hand crank;
bottom left: wide flared blunderbuss-style scatter cannon with a huge bell mouth and grapeshot visible inside;
bottom right: short fat mortar with a massive round mouth tilted steeply upward on a low iron bed.
Neutral dark iron and brass only, no colored glow.
```
**Đạt khi:** tô đen toàn bộ và thu về 48 điểm vẫn phân biệt được bốn khẩu.

### 2. `currency.png` · 2048 × 2048, lưới 2 × 2
```text
Sheet of four game currency icons, 2x2 equal cells, transparent background:
top left: one thick gold doubloon with a raised skull relief, seen slightly from the side;
top right: one large faceted sapphire-cyan gem, sharp and luminous, no gold;
bottom left: one rolled parchment blueprint tied with a red ribbon, faint blue technical lines on the open edge;
bottom right: one broken shard of a glowing teal sea relic with a brass edge.
Each must differ in both shape and dominant color.
```

### 3. `unique_a.png` và `unique_b.png` · 2048 × 1024, lưới 4 × 2
```text
Sheet of eight legendary ship weapons, 4 columns by 2 rows, transparent background, same three-quarter view and scale. In reading order:
1 brass nozzle spraying burning oil; 2 frosted glass flask leaking icy mist; 3 giant ornate pirate-king anchor on a chain; 4 large spiked mother mine with small mines attached; 5 mermaid-framed silver mirror; 6 torn black skull flag on a broken spar; 7 copper lightning rod coil with arcs; 8 corroded barrel leaking green poison.
```
```text
Sheet of eight legendary ship weapons, 4 columns by 2 rows, transparent background, same view and scale as the previous sheet. In reading order:
1 ram made of giant shark jaws; 2 cannon wrapped in a living kraken tentacle dripping ink; 3 ice sea-dragon head cannon breathing frost; 4 phoenix-shaped flamethrower with fire feathers; 5 ghost lantern with green spirit flame; 6 golden storm trident crackling with lightning; 7 huge dark leviathan scale with violet glow; 8 empty transparent cell.
```

### 4. `tools.png` · 1536 × 1536, lưới 3 × 3
```text
Sheet of nine ship equipment icons, 3x3 equal cells, transparent background, same view and scale. Row 1: iron-shod bow ram; small bow chaser cannon; floating spiked mine. Row 2: red and white decoy buoy with a small flag; white sail curling in a quick dodge; full sail straining in strong wind. Row 3: plain steel arrow; arrow with a large barbed hook; long armor-piercing bodkin arrow.
```

### 5. Bốn chất liệu lặp liền mép · mỗi tệp 1024 × 1024
```text
Seamless tileable texture, flat front view, even lighting, no objects, low contrast so white text stays readable on top: <material>
```
| Tệp | `<material>` |
| --- | --- |
| `wood.png` | dark walnut ship planks, fine grain, subtle wear |
| `parchment.png` | aged sea-chart parchment, faint stains and soft creases |
| `enamel.png` | deep navy enamel with very subtle mottling |
| `brass.png` | brushed antique brass with fine scratches |

### 6. `ornaments.png` · 1536 × 1024, lưới 3 × 2
```text
Sheet of six interface ornaments, 3 columns by 2 rows, transparent background, flat front view, symmetrical: top-left corner bracket of cast brass with a wave motif; single round brass rivet; blank red wax seal; closed brass padlock with a short chain; coiled rope knot; blank red cloth ribbon banner.
```
Chỉ vẽ một góc. Code lật thành bốn góc để đối xứng tuyệt đối.

## Đợt 2 · Sân khấu cho nâng cấp và mua sắm

| Tệp | Kích thước | Nội dung thêm sau đoạn phong cách |
| --- | --- | --- |
| `forge.png` | 1440 × 2560 | `Portrait view of a ship forge at night, glowing furnace behind, empty anvil in the exact center, center area kept clear and dark for a weapon, no people.` |
| `drydock.png` | 1440 × 2560 | `Portrait view of a lantern-lit dry dock with scaffolding on both sides, wide empty center for a ship, no ship, no people.` |
| `market.png` | 1440 × 2560 | `Portrait view of a smuggler's market stall, carved counter across the lower third, empty shelves above for goods, warm lanterns, no people.` |
| `hammer.png` | 1024 × 1024 | `One heavy smith hammer, side view, head on the left, transparent background.` |
| `chest.png` | 2048 × 1024, 2 ô | `Same treasure chest twice, identical camera and size: left closed, right open and empty with warm light inside, transparent background.` |

## Đợt 3 · Trùm, chế độ chơi, thương hiệu

- `bosses.png` · 2048 × 1024, lưới 4 × 2: Vua Hải Tặc, Cá Mập Khổng Lồ, Kraken, Hải Long Băng, Phượng Hoàng Lửa, Chiến Hạm U Linh, Hải Thần, Leviathan. Chân dung nhìn thẳng, nền trong suốt.
- `modes.png` · năm áp phích dọc 1024 × 1536: thử thách ngày, Biển Vô Tận, truy nã, đại trùm, mùa biển. Chừa một phần ba dưới để code đặt chữ.
- `emblem.png` · 2048 × 2048: biểu tượng game không chữ. Tên game do code hoặc họa sĩ chữ làm riêng.
- `app_icon.png` · 1024 × 1024, nền kín: mũi tàu lao thẳng tới, một phát pháo.
- `traits.png` · 20 icon trait. Làm cuối, sau khi phong cách đã chốt.

## Cách nhận hàng

1. Vẽ `guns.png` trước, một tấm duy nhất. Đạt phong cách rồi mới làm các tấm còn lại.
2. Dùng `guns.png` đã duyệt làm ảnh tham chiếu cho mọi tấm sau.
3. Kiểm tra: đúng số ô, không chữ, nền sạch, cùng góc sáng, rõ ở 48 điểm.
4. Ô nào hỏng thì vẽ lại riêng ô đó, không vẽ lại cả tấm.
