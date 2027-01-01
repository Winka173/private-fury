# Pirate Fury: Ship Battle

Game hải chiến màn hình dọc cho điện thoại, chơi ngoại tuyến · bản 0.5.3 · Godot 4.7.2 (GDScript, gl_compatibility).

Bạn lái một con tàu nhìn từ trên xuống. Pháo hai mạn tự bắn khi địch nằm ngang thân tàu, nên việc của người chơi là lái: xoay mạn về phía địch, lách đạn, khép vòng quanh cụm địch và dùng Bão pháo đúng lúc.

[Thiết kế gốc](<doc/Pirate Fury Ship Battle – hướng thiết kế bản mobile.md>) · [Danh sách polish giao diện](doc/POLISH-UI-UX.md) · [Brief tranh vẽ](doc/ART-BRIEF-CODEX.md)

## Có gì trong bản 0.5.3

- **Chiến dịch 80 ải** qua tám hải vực: Vịnh San Hô, Quần Đảo Hoang, Mắt Bão, Biển Băng, Hỏa Ngục, Biển Ma, Atlantis và Vực Thẳm. Mỗi hải vực có nước, thời tiết, nhạc và bộ sáu hòn đảo riêng.
- **Cấp tàu 1–80**: tàu ra trận nhận kinh nghiệm, hoặc luyện bằng vàng ở xưởng. Bậc I–V là mốc đột phá mở trần cấp 20, 40, 60, 70, 80. Địch ở ải N có cấp N; Biển Vô Tận leo tới cấp 150. Ngang cấp thì hai bên đánh như trước khi có cấp.
- **Tám trùm**, mỗi con một cách đánh: Vua Hải Tặc, Cá Mập, Kraken, Hải Long Băng, Phượng Hoàng Lửa, U Linh, Hải Thần, Leviathan. Đòn nào cũng báo trước bằng hình vẽ trên mặt nước và có đường né. Trùm chỉ có một thanh máu và hung dữ hơn khi còn 2/3 và 1/3.
- **20 tàu, mỗi tàu 5 bậc**, nhìn khác nhau từ xa, mỗi tàu một nội tại và một kiểu Bão pháo riêng. Bốn loại pháo mạn (Đại bác, Liên thanh, Pháo chùm, Súng cối) với bốn phẩm, cùng các vũ khí độc nhất, công cụ mũi, đuôi và buồm.
- **Biến cố trên biển**: mỗi hải vực có hai lời mời xuất hiện cùng lúc ở hai bên mũi tàu, nhận cái này thì cái kia rời đi.
- **Cảng nhà** lớn dần theo số hải vực đã thắng: xưởng đóng tàu, lò rèn, quán rượu, chợ, hải đăng, tượng trùm.
- **Sau ải 80**: thử thách ngày, Biển Vô Tận, truy nã và mùa.
- Tiếng Việt và tiếng Anh. Ba mức đồ họa (Thấp, Vừa, Cao) và chế độ tự chọn theo máy.

## Điều khiển

- Kéo ở nửa dưới màn hình để lái. Tàu có quán tính: cần chỗ để quay đầu.
- Pháo tự bắn về mạn đang hướng vào địch. Vòng quanh mỗi khẩu cho biết thời gian nạp.
- Lướt sát đạn hoặc khép vòng quanh địch để nạp **Bão pháo**, rồi chạm nút: chín quả đạn rơi xuống địch gần nhất, kèm một đòn riêng của từng tàu (ghi trên thẻ tàu trong xưởng).
- Công cụ buồm tự hoạt động: Lướt né lách đi ngay sau khi trúng đạn, Căng gió tăng tốc khi lướt sát đạn.
- Lái qua kiện đồ để nâng pháo ở mạn đó trong chuyến. Áp sát tàu địch đã kiệt sức để cướp.
- Trên Windows: chuột hoặc WASD, Space, Esc để tạm dừng.

## Chạy và kiểm tra

Mở `game/project.godot` bằng Godot 4.7.2. Lần đầu cần import tài nguyên.

```powershell
godot --headless --path game --import
godot --headless --path game --script ../tools/fury_extras.gd     # luật và dữ liệu
godot --headless --path game --script ../tools/fury_world.gd      # đi hết 80 ải
godot --headless --path game --script ../tools/hulls_apart.gd     # tàu không xuyên nhau
godot --headless --path game --script ../tools/level_test.gd      # cấp tàu, kinh nghiệm, huấn luyện
godot --headless --path game --script ../tools/salvo_test.gd      # Bão pháo riêng của 20 tàu
godot --headless --path game --script ../tools/kings_test.gd      # mọi đòn của trùm đều né được
godot --headless --path game --script ../tools/modes_test.gd      # thử thách ngày, lệnh truy nã, Biển Vô Tận
godot --headless --path game --script ../tools/pace_test.gd       # biến cố trên biển
godot --headless --path game --script ../tools/shores_sail.gd     # đâm vào cả 48 đảo
godot --headless --path game --script ../tools/sound_check.gd     # âm thanh trong một chuyến
godot --resolution 540x960 --path game --script ../tools/fury_p0.gd -- shots
godot --resolution 540x960 --path game --script ../tools/fury_studio.gd
godot --resolution 540x960 --path game --script ../tools/map_shots.gd -- rules
godot --resolution 1440x2560 --path game -s ../tools/ui_tour.gd -- shots   # chụp và soát mọi màn hình
```

Ảnh và bảng chụp ghi vào `tmp/`. Bài `fury_world.gd -- balance` (bot cân bằng) để dành cho lúc game đã chốt nội dung.

Xuất bản cần export templates 4.7.2, Android SDK và JDK 17 cấu hình trong Godot:

```powershell
godot --headless --path game --export-debug Android ../build/PirateFury/PirateFury.apk
godot --headless --path game --export-release Windows ../build/PirateFury/Windows/PirateFury.exe
```

## Dựng lại tài nguyên

Chỉ cần khi sửa hình học hoặc âm thanh. Dùng Python có NumPy, Pillow, SciPy.

| Việc | Lệnh |
|---|---|
| 20 thân tàu và các bậc | `python tools/fleet20.py`, rồi `light.py`, `bake.gd`, `reflection.py` |
| 48 hòn đảo | `python tools/isles.py`, rồi `godot --headless --path game --script bake.gd -- isle` |
| Cảng nhà | `python tools/haven.py` |
| Thủy quái | `python tools/titans.py` |
| Thủy thủ và dân đảo | `python tools/crew.py` |
| Nhạc và hiệu ứng âm | bản thu tự do (CC0, CC BY) cắt bằng `tools/soundlab/real.py`; tác giả và giấy phép ghi ở `tools/SOUND-CREDITS.md` và màn Ghi công trong Cài đặt |

Tranh vẽ trong `game/art/paint` (màn mở đầu, tám hải vực, tám trùm, huy chương, icon) do Codex vẽ theo brief trong `doc/`.

## Chưa kiểm tra

- Tốc độ khung hình, bộ nhớ và độ nóng trên điện thoại thật.
- Âm thanh và nhạc là bản thu thật nhưng được chọn theo mô tả và số đo (độ dài, âm lượng, phổ), chưa có người nghe duyệt.
- Cân bằng độ khó sau khi tàu được làm nặng tay hơn.
