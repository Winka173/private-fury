# Hải Chiến San Hô 5.2

## Chơi trên Windows 64 bit

Giải nén toàn bộ HaiChienSanHo-Windows-5.2.zip. Mở HaiChienSanHo.exe trong thư mục vừa giải nén. Giữ tệp .pck cùng thư mục. Bản Windows chưa có chữ ký phát hành. Game chơi ngoại tuyến, lưu cục bộ trong thư mục dữ liệu người dùng của Godot. Bản PC và Android lưu riêng. Đồng bộ thủ công là tùy chọn ở cảng.

| Thao tác | Điều khiển |
| --- | --- |
| Di chuyển, đổi hướng để né | W A S D hoặc giữ chuột trái và kéo |
| Bão pháo khi tích đủ 100% | Space để nhắm tàu gần nhất trong tầm hoặc giữ chuột phải, ngắm và thả |
| Hủy ngắm | Esc khi đang giữ chuột phải |
| Đổi tầm nhìn, hải đồ | Cuộn chuột, Tab |
| Tạm dừng hoặc quay về | Esc |
| Chọn thẻ, nhánh, đổi bài | 1, 2, 3 và R |
| Vào các khu ở cảng | 1 đến 8 theo thứ tự trong danh sách |
| Điều hướng menu | Mũi tên hoặc Tab, Enter để chọn |
| Toàn màn hình, âm thanh | F11 hoặc Alt + Enter, M |
| Bỏ qua cảnh trùm | Space, Enter, Esc hoặc nhấp chuột |
| Ẩn hoặc hiện giao diện trong trận | F10 |
| Xoay tàu trong xưởng | Kéo chuột trái hoặc vuốt trên vùng tàu |
| Thu phóng trong xưởng | Lăn chuột hoặc dùng hai nút − và + |

## Bản 5.2

- Tàu tiếp viện vào từ ngoài khung nhìn theo tỷ lệ màn hình, mức zoom và vị trí đảo. Những tàu ở đầu ải đã có sẵn trong cảnh. Tàu chở vàng hết hạn sẽ mất phần thưởng rồi tìm đường rời khỏi khung hình. Đồng hồ kho thuốc có thêm thời gian tiếp cận khi bắt đầu ở xa.
- Trùm đuổi theo tàu thay vì nhảy vị trí. Vua Hải Tặc ra lệnh đánh chéo mạn. Cá mập lặn, di chuyển dưới nước và nổi trở lại. Quái biển vào trận từ dưới nước.
- Màn hình chính mới trên PC. Cảng dùng huy hiệu riêng cho tám khu vực. Hải trình, Lò rèn, Thủy thủ, Cổ vật, Nhật ký và Thiết lập có tranh nền theo ngữ cảnh. Trong Xưởng tàu, so sánh ngay số pháo mỗi mạn và cung thủ giữa các tàu. Nhật ký có thanh tiến độ và trạng thái nhận thưởng.
- Android 5.2.0 mã 29 là APK thử nghiệm. Kiểm tra trên giả lập Android 15 x86_64 cho thấy phản hồi chậm. Chưa xác nhận hiệu năng trên điện thoại ARM.
- Kiểm tra vị trí tiếp viện bằng lệnh `godot --headless --path game --script ../tools/approach52.gd`. Chạy các bài kiểm tra cần GPU như `steady37.gd` và `controls48.gd` với trình kết xuất đồ họa.

## Bản 5.1

- Đạn đại bác của người chơi bay nhanh hơn khoảng 15%. Đuôi đạn sáng hơn và vệt khói vẫn ngắn. Tên phe mình bay chậm hơn khoảng 10%, có thân tương phản và vệt khí mảnh theo đường bay. Kích thước đạn và tên, sát thương, nhịp nạp, tốc độ đạn địch và thời gian bay của Bão pháo giữ nguyên.
- Kiểm tra ba cự ly ở 30, 60 và 120 bước mô phỏng mỗi giây bằng lệnh `godot --path game --script ../tools/velocity51.gd`.

## Bản 5.0

- Từ ải 1-10, đội tàu địch có thể che chắn cho tàu chỉ huy, cắt hướng di chuyển và kéo tàu gần chìm ra khỏi giao tranh. Đổi hướng trước khi hai cánh khép lại. Các trùm có động tác chuyển pha riêng.
- Đạn trúng buồm có thể xé vải, làm tuột dây. Trúng gần mớn nước khiến tàu nghiêng dần về bên bị thủng. Hồi máu giảm ngập. Loạt đạn có tiếng rít, tiếng gãy, thân tàu rền khi chịu tải và tiếng nổ xa đến chậm.
- Có tàu buôn đi theo luồng, xác tàu ven bờ và sóng bão. Sau 1-10, vào Công trình → Trang trí để mở rộng cảng theo ba đợt, giá 18.000, 42.000 và 68.000 vàng. Các công trình này chỉ thay đổi cảnh cảng.
- Tại Cảng → Liên minh có thể ghép máy, chủ động đưa lên hoặc tải về hồ sơ, lập bang, gia nhập và xem xếp hạng. Tải gói Server riêng nếu muốn tự chạy máy chủ. Đọc online.md trong gói đó hoặc tasks/online.md của mã nguồn. Cần Python 3.11 trở lên ở máy chạy dịch vụ. Địa chỉ trên máy đang chạy dịch vụ là http://127.0.0.1:8765. Kết nối từ xa cần máy chủ riêng qua HTTPS.
- Thử tải cho biết thời gian chuẩn bị bên cạnh FPS. Trên thiết bị yếu, ưu tiên Tự chỉnh độ phân giải. Khi quá tải, game bớt các lớp lửa phụ ở xa cùng mật độ hạt và lưới lốc xoáy. Thông số pháo và sát thương giữ nguyên.

## Bản 4.9

- Từ chương ba, trùm ở mức Thường và Khó dùng hai viên trong loạt bắn để chặn đường đi thẳng ở các pha sau. Quan sát hướng bắn và đổi hướng sau khi thấy đạn rời nòng. Khi tàu địch áp sát từ hai phía, hãy lái qua khoảng trống giữa hai cánh.
- Trùm thoát khỏi các đòn đóng băng liên tiếp và có 1,85 giây để phản công trước khi có thể bị đông cứng lần nữa. Thời gian ấp trứng của Phượng Hoàng vẫn là sáu giây mô phỏng khi nó hoạt động. Không có vòng dự đoán mục tiêu.
- Tắt Chớp sáng để giảm thêm ánh lửa hắt trên nước, bỏ quầng chớp trắng của đạn pháo và hiệu ứng lóe trên pháo đài. Vẫn còn lửa, hiệu ứng thời tiết và chuyển động nhanh.

### Đo trực tiếp trên thiết bị

Vào Cảng → Thiết lập → Thử tải. Sau khi chuẩn bị tài nguyên, game chạy hai cảnh trong 20 giây. Cảnh đầu có 12 tàu và 26 viên đạn. Cảnh bão có 40 tàu địch, 10 tàu cháy, 112 viên đạn và hai lốc. Chạm màn hình, nhấp chuột hoặc bấm nút tay cầm để lấy mẫu phản hồi. Dùng Dừng, Esc hoặc B để hủy. Thử tải dùng hồ sơ riêng. Không nhận thưởng hay thay đổi chiến dịch.

Báo cáo hiển thị FPS trung bình, P50 và P95 thời gian giữa hai khung hình, cùng thời gian GPU trung vị nếu trình điều khiển hỗ trợ. GPU n/a nghĩa là thiếu dữ liệu. Thời gian phản hồi tính từ lúc game nhận sự kiện đến khi Godot kết thúc vẽ. Báo cáo gần nhất được ghi đè vào `user://sea-trial.json` trên máy, không gửi qua mạng. Thời gian khởi tạo ghi riêng trong `setup_ms`.

## Thay đổi trong bản 4.8

- Tối ưu chuyển động của tám xúc tu Kraken. Trong Xưởng tàu, dùng cần phải để xoay, LB/RB để thu phóng và X để bắn thử. Trong trận, hướng ngắm bằng cần phải đi theo tàu khi lái. Ngắt tay cầm đang dùng sẽ tạm dừng trận.
- Cấp đầu có chi phí thấp. Các bậc cuối của tàu, thủy thủ, nhà và trang bị cần tích lũy qua nhiều trận hơn. Rút thưởng chỉ chọn tàu hoặc thủy thủ còn có thể tăng bậc. Tài khoản cũ giữ nguyên vàng, cấp và vật phẩm.
- Tắt Chớp sáng để bỏ lớp đỏ toàn màn hình khi bị bắn và giảm các hiệu ứng sáng. Game vẫn có lửa, sét và chuyển động nhanh.
- Nhấn F9 trong trận hoặc chọn Đo FPS trong Thiết lập ở màn hình chính PC hoặc tại cảng Android. P95 là thời gian mà 95% khung hình trong khoảng đo gần nhất không vượt quá. Số ms cuối là thời gian từ lúc game nhận thao tác đến khi Godot kết thúc vẽ khung hình. Màn hình và độ trễ thiết bị nằm ngoài phép đo.
- Android có tùy chọn Tự chỉnh độ phân giải. Khi máy chậm liên tục, game giảm tối đa 20% độ phân giải 3D của mức đang chọn. Mức này tăng lại khi nhịp khung hình ổn định và trở về mức đã chọn khi về cảng. Chữ và nút bấm giữ nguyên kích thước.

## Thử Kraken

Trên Windows, giải nén toàn bộ gói. Mở **Thu-Kraken.cmd** để vào thẳng trận thử với tàu Hải Thần, Bão pháo đầy và trùm đủ bốn pha. Trận thử dùng hồ sơ tạm. Mọi thay đổi đến khi đóng game đều không lưu. Muốn tiếp tục chiến dịch, đóng cửa sổ thử rồi mở **HaiChienSanHo.exe** như thường lệ. Trong chiến dịch, gặp Kraken ở ải 3-10.

- Kraken có tám xúc tu uốn riêng, đồng tử chớp, mào và các điểm sáng. Thủy quái ngoi lên giữa hai đợt sóng. Khi nó thu tay, hãy để ý các xúc tu đang nhô lên ở gần tàu. Chúng quật xuống lệch nhịp. Lái ra xa hướng đổ của chúng. Có thể bắn hạ hai xúc tu canh gác mang thanh máu.
- Đã bỏ các vòng báo đòn, vòng đánh dấu điểm yếu, đường ngắm pháo trên đảo và vòng ngắm Bão pháo. Với Bão pháo, giữ chuột phải để đặt dấu ngắm nhỏ, thả để bắn. Để ý nòng pháo sáng lên và mặt nước sủi bọt. Bọt nước sau va chạm, sóng tràn lúc trùm chết và ký hiệu vật phẩm vẫn hiện.
- Tám trùm dùng tám bản nhạc riêng. Thủy thủ tự chọn vị trí nạp pháo, tránh đòn, xử lý lửa, chỉnh dây và giữ bánh lái. Đây là hoạt động trên boong phục vụ hình ảnh, không thay đổi sát thương, thời gian nạp hoặc máu.
- Đã kèm sẵn tài nguyên. Nếu muốn dựng lại mô hình, dùng Blender 4.5 chạy `blender -b --factory-startup --python tools/abyss47.py`, sau đó `godot --headless --path game --script bake.gd -- deep47`. Kiểm tra bằng `godot --path game --script ../tools/kraken47.gd`.

## Các thay đổi đã có từ 4.6

- Ở cảng, nhấn phím 2 hoặc chọn Xưởng tàu. Chọn tàu rồi nhấn Xem bậc để so sánh số nòng và cung thủ với tàu đang dùng. Bắn thử dùng đúng số nòng của bậc đang xem và không tiêu vàng. Với tàu đã đạt bậc 5, nút xem trước bị khóa.
- Chọn công trình có dấu hình thoi để đến khu tương ứng. Hải trình có tranh cho tám hải vực. Mỗi loại thẻ lên cấp có minh họa riêng. Trong Thiết lập, mục Giao diện trận đổi cỡ chữ tình trạng tàu và bản đồ nhỏ.
- Nhật ký sau trận vẽ lại hải trình, các điểm giao tranh và vị trí trùm bị hạ. Tỷ lệ trúng tính theo số viên pháo mạn tàu chính chạm mục tiêu, mỗi viên tính tối đa một lần. Tổng sát thương tính trên máu thực mất của địch, gồm cả đòn từ các nguồn khác. Không tính phần sát thương vượt máu còn lại. Hải trình cũ chưa lưu loại đảo vẫn dùng ký hiệu tròn.
- Tàu có thêm thủy thủ trên boong và phụ kiện. Gần đảo có cụm đá, san hô hoặc phế tích theo vùng. Khi trời êm, đàn cá heo có thể theo mũi tàu. Tàu hộ tống đổi đội hình khi qua đảo. Một số địch rút ra khi bị thương nặng.
- Nhịp nhạc thay đổi khi tàu địch kéo đến hoặc bạn hạ nhiều mục tiêu liên tiếp. Tiếng gỗ và buồm thay đổi theo tốc độ. Khi thắng có một đoạn nhạc kết.
- Tái tạo lưới 3D bổ sung bằng Blender 4.5 với lệnh `blender -b --factory-startup --python tools/atelier46.py` từ thư mục gốc, sau đó chạy `godot --headless --path game --script bake.gd -- craft`. Các lưới đã được đóng gói trong game/art nên có thể mở dự án ngay.

## Đường đạn và vụ nổ

- Đạn pháo tầm gần bay thấp hơn. Độ vồng tính theo khoảng cách giữa nòng và điểm đến. Phát pháo nhắm cao vào buồm chỉ xuất hiện khi cách mục tiêu trên 10 đơn vị. Bão pháo vẫn có 9 viên và 0,82 giây bay mỗi viên. Đường bay, góc chạm nước và vệt đuôi được tính riêng cho từng viên.
- Khi tàu vỡ, tâm nổ lóe sáng, các khối lửa cuộn qua khe vỡ rồi nguội thành khói ở rìa. Hướng bắn của mảnh gỗ và tàn lửa được chốt lúc nổ. Khối khí trôi theo gió. Mức chất lượng cao tăng độ chi tiết khi nhìn xuyên qua lửa và khói.

## Giao tranh và mặt biển

- Khi đối phương sắp bắn, đổi tốc độ hoặc đổi hướng để thoát khỏi đường đạn đã ngắm. Ở cự ly xa, đạn pháo mạn có thể thiếu tầm, quá tầm hoặc lệch ngang. Áp mạn ở cự ly vừa để tận dụng nhiều nòng hơn. Tầm bắn, góc mạn, quỹ đạo và chuyển động mục tiêu cùng ảnh hưởng đến kết quả.
- Pháo mạn tính quỹ đạo riêng từ từng nòng. Viên đạn gặp biển tạo quạt nước thấp hoặc cột nước cao tùy góc rơi. Bọt dội lại sau khi nước đổ xuống. Đạn thấp có thể va vào bờ. Địa hình chắn đạn dùng vùng xấp xỉ quanh đảo. Bão pháo vẫn là đòn diện rộng có thời gian bay cố định.
- Bệ pháo lùi và hồi riêng. Lửa, dăm gỗ, khói và tiếng va chạm thay đổi theo vật liệu. Nước bám mạn thay đổi khi vào cua. Buồm rơi xẹp xuống và sẫm màu. Phần tàu chìm nhanh đẩy ra nhiều bọt hơn. Sóng khi trùm xuất hiện tràn sang hai bên. Tia sét rọi lên tàu, đảo và nước khi bật chớp sáng.
- Mức Cao và Tối đa có thêm biến dạng không khí ở vùng nóng, giọt mưa trên mặt biển và lưới nước chi tiết hơn. Khi máy chậm, thử hạ chất lượng một mức.

## Đồ họa và âm thanh 4.6

Trên PC hãy chọn **Cao** và bật toàn màn hình để xem đúng độ phân giải màn hình. Chọn **Tối đa** nếu GPU còn dư hiệu năng. Hai mục Kết xuất và MSAA trong Thiết lập cho phép thử từng mức độc lập. Để quay về cấu hình gợi ý, chọn Tự động cho cả hai mục.

| Mức | Kết xuất PC | MSAA PC | Kết xuất di động | MSAA di động |
| --- | ---: | ---: | ---: | ---: |
| Thấp | 72% | Tắt | 55% | Tắt |
| Vừa | 90% | 2× | 70% | Tắt |
| Cao | 100% | 4× | 85% | 2× |
| Tối đa | 125% | 4× | 100% | 2× |

Trên PC có thể chọn 100%, 125% hoặc 150% và MSAA 2×, 4× hoặc 8× tùy GPU. Hệ số tính trên mỗi chiều. 150% cần vẽ 2,25 lần số điểm ảnh. Phần cứng có thể giới hạn số mẫu thực tế. Bộ lọc tăng độ nét theo tương phản chỉ áp dụng cho cảnh 3D ở hai mức PC cao nhất. Thu phóng từ 0,7× đến 2,05×, trận mới bắt đầu ở 1,15×.

Ánh sáng trên đảo được tính trước với bản đồ che khuất và bóng mặt trời. Màu ván gỗ, viền kim loại, vải, tán cây, bóng trên boong và vùng nước sát mạn được xử lý bằng shader. Phản chiếu dùng bộ ảnh 64 hướng biến dạng theo sóng. Bóng buồm, bóng lá, độ võng dây và ánh sáng xuyên vải là hiệu ứng cách điệu. Độ sáng mặt biển giảm quanh tâm giao tranh lúc nhả đạn.

Âm thanh sử dụng mẫu có sẵn, phối tiếng bệ pháo và sắt, thêm tiếng vọng theo khoảng cách đến bờ, thay đổi cao độ theo vận tốc tương đối khi đạn bay qua. Không cần tải thêm dữ liệu.

## Pháo và cung thủ trong bản 4.6

Tàu hộ tống đi tuần ở tốc độ tối đa 3,85 đơn vị mỗi giây, thuyền nhặt đồ ở 4,35. Cả hai tăng tốc dần để bắt kịp khi cách xa tàu chính.

Đạn pháo chính bay 15,5 đơn vị mỗi giây, tên phe mình bay 17,5 đơn vị mỗi giây, đạn tàu hộ tống bay 16 đơn vị mỗi giây. Bão pháo có thời gian bay 0,82 giây mỗi viên. Vệt lửa dài tối đa 0,33 đơn vị. Chiều dài tên khi bay giảm từ 0,62 xuống 0,32 đơn vị. Nhịp nạp pháo và sát thương giữ như bản trước.

Lõi sắt có điểm bắt sáng, phía đuôi nóng đỏ. Vệt nhiệt theo độ dốc thực tế, khói trôi một đoạn sau khi đạn trúng. Vị trí va chạm trong hệ tọa độ tàu phân biệt mạn gỗ, buồm, pháo, kính cabin, đường nước, cột buồm, boong và kho thuốc. Từng loại có hiệu ứng riêng. Đạn thường chủ yếu trúng mạn. Một phần pháo mạn có góc cao để chạm boong, buồm hoặc cột. Các phản ứng phụ này không cộng sát thương. Trận mới không cần thêm thao tác.

Đại bác cổ có bệ gỗ và đai đồng. Khi khai hỏa, chớp sáng trắng vàng chuyển sang cam trong khoảng 0,15 giây. Khói thuốc cuộn khỏi nòng, trôi theo gió và tan trong khoảng 1,5 giây. Phần giáp khi nâng cấp tàu nằm dưới hàng pháo. Khi đạn đập vào mạn tàu, lửa bùng ngay tại vết thủng rồi lụi dần trong khoảng 0,5–0,7 giây. Tâm nổ và khói ở vết thủng đi theo chuyển động của tàu. Dăm gỗ và tia lửa văng theo quán tính. Đạn xuyên có thêm mảnh vỡ ở phía thoát. Đá trên pháo đài và nước bắn trên quái biển có hiệu ứng riêng. Lửa bám boong vẫn tiếp tục cháy độc lập. Đạn có viền than hồng và vệt sáng ngắn. Thứ tự khai hỏa và vùng nhắm thay đổi theo từng loạt. Bão pháo giữ viên trung tâm tại điểm đã chọn.

Tàu mới nhận sát thương sẽ rách buồm, rỉ nước và bốc khói dần. Khi cháy nặng, lửa lan từ một điểm sang boong và lên cột buồm. Từng tàu có thời gian chìm riêng. Tàu thường mất 8,4–13 giây, tàu tinh anh 10–15 giây, tàu trùm 12–17 giây. Thời điểm nước tràn vào và thời điểm tàu chìm hẳn cũng thay đổi. Cảnh kết thúc trận chờ tàu trùm chìm nếu bật chuyển cảnh. Khoảng 33% tàu bị hạ sẽ nổ gãy đôi hoặc gãy ba ngay khi hết máu, sau đó có 1–3 tiếng nổ nhỏ ở các phần thân tàu. Một số tàu bị thủng sát mực nước có thể lật hoặc chúi xuống với vài tiếng nổ nhỏ. Các kiểu khác có thể nổ chậm sau vài đợt cháy. Tàu nổ kho thuốc và quái biển có cơ chế riêng. Chuỗi nổ trên xác tàu chỉ tạo hiệu ứng. Vụ nổ kho thuốc của đoàn vận tải vẫn gây sát thương dây chuyền.

Tàu có thể gãy đôi, gãy ba, lật mạn, chúi mũi, cháy rụi, trôi theo quán tính hoặc nổ kho thuốc. Trùm tàu và tàu tinh anh có xác suất gãy ba cao hơn. Sau vụ nổ chính, thân tàu, buồm và đồ trên boong chuyển động riêng. Có cột buồm đổ xuống biển trước, có cột bị dây giữ lại và chìm theo tàu. Khi thân tàu tách ra, bóng dưới nước đi theo vị trí, hướng và độ chìm của từng phần. Các phần thân gập ở vết gãy và cùng trôi theo đà tàu. Khi tàu gãy ba, khoang giữa ngập trước. Dăm nhỏ chìm khi chạm nước. Tối đa năm mảnh ván lớn, cột buồm gãy và đồ rơi từ boong có thể nhấp nhô trên sóng vài giây, để lại gợn nước rồi chìm dần. Các mảnh này không gây sát thương.

Máu cơ bản của người chơi tăng từ 400 lên 660 trước trang bị. Tàu địch thường ở các ải chính có máu gấp khoảng 2,38–3,95 lần tùy loại, tinh anh gấp 1,85 lần và trùm gấp 1,22 lần. Các tàu đã có trong bản lưu cũ giữ số máu cũ. Tàu mới sinh dùng mức mới. Nhịp xuất hiện của địch thường thưa hơn, điểm kinh nghiệm từ vật phẩm thường cao hơn. Cá nhỏ, cá heo và cá voi bơi theo hướng và tốc độ riêng, có giới hạn tốc độ quay.

Tàu và camera giữ nhịp chuyển động tự nhiên khi bắn và trúng đạn. Đã bỏ rung thiết bị, rung camera và khựng thời gian lúc va chạm. Vào Thiết lập để điều chỉnh chuyển cảnh và cảnh trùm.

Thân pháo, cung, tên và đạn pháo nhỏ hơn khoảng một phần ba. Lửa cháy trên boong và pháo đài được dựng theo thể tích, nghiêng theo gió và bị che bởi các bề mặt đặc. Các mức đồ họa dùng từ 6 đến 18 mẫu chiều sâu cho mỗi tia nhìn xuyên lửa. Khói vẫn dùng các cụm hạt trôi theo gió.


Lái song song với mục tiêu để huy động cả mạn. Nếu mục tiêu thẳng trước mũi hoặc sau đuôi, tàu chỉ dùng một khẩu. Cung thủ tự chọn mục tiêu trong tầm 14 đơn vị. Tên có thân gỗ, lông đuôi và đầu thép, bay theo vòng cung và biến mất khi trúng tàu địch. Tên địch màu đỏ cam vẫn có thể cắm tạm trên tàu người chơi. Thuyền thu gom không có vũ khí.

| Mẫu tàu | Pháo một mạn ở bậc 1 | Từ bậc 3 | Cung thủ |
| --- | ---: | ---: | ---: |
| Thuyền gỗ | 1 | 1 | 1 |
| Hải Ưng | 3 | 4 | 4 |
| Thiết Giáp | 5 | 6 | 2 |
| Pháo Đài | 7 | 8 | 1 |
| Hải Tặc | 4 | 5 | 5 |
| U Linh | 2 | 3 | 6 |
| Hải Thần | 4 | 5 | 3 |
| Long Vương | 6 | 7 | 3 |
| Đô Đốc | 6 | 7 | 4 |

- Ở cấp vũ khí đầu tiên, pháo nạp khoảng 3,39 giây. Các khẩu trong một loạt bắn lệch nhau 64–129 ms, thỉnh thoảng hai khẩu cách nhau 26 ms. Mỗi cung thủ bắn một tên cách nhau 64 ms. Chu kỳ cả đội cung là 0,45–0,70 giây, có thể lùi lại khi pháo đang nhả đạn. Sát thương phân bổ theo số khẩu và số cung thủ, có thưởng khi đánh ngang mạn.
- Vệt cháy, lỗ thủng, cột buồm gãy, pháo văng và gỗ trôi phản ánh hư hại. Có bảy kiểu chìm cho tàu gỗ, gồm gãy đôi, gãy ba, lật, chúi mũi, cháy, trôi mất lái và nổ kho thuốc. Quái biển dùng hiệu ứng riêng.
- Đạn thường dùng đường bao thân tàu để phát hiện va chạm. Bão pháo dò thêm tam giác boong và buồm. Tàu vỡ và ngập nước là mô phỏng cách điệu.
- Chạy `godot --path game --script ../tools/ordnance38.gd` có đồ họa để đo độ sáng tại nòng và điểm trúng, kiểm tra đạn xuyên, tên và cú kết liễu.
- Dùng tools/action39.gd để kiểm tra độ tản của đạn, chuỗi nổ và đàn cá. tools/pace39.gd đo thời gian hạ từng loại tàu trong trận thử đứng yên.
- Dùng tools/steady37.gd để kiểm tra camera và thân tàu khi khai hỏa và nhận sát thương. Dùng tools/battery36.gd để kiểm tra trang bị, nạp đạn, lưu giữa loạt và các kiểu chìm. tools/archer36.py dựng cung thủ, tools/bluewater.py --deck-only dựng phụ kiện boong và pháo, tools/sound36.py tạo các tiếng động ngắn. Tài nguyên đã dựng được đóng gói sẵn.

## Điểm mới trong 3.5

- Nước rẽ ở mũi, còn bọt phía sau lưu theo quỹ đạo thực của đuôi tàu. Khi bẻ lái, vệt cũ tiếp tục loang tại nơi đã đi qua.
- Lúc tàu nghiêng và chìm, bọt nổi dọc mạn đang chạm nước. Lửa tắt khi boong ngập. Khói còn lại tiếp tục trôi theo gió. Dấu vật phẩm hiện khi thân tàu đã lún xuống, thời điểm nhận thưởng giữ nguyên.
- Hải âu bay thành nhóm, đổi độ cao khi có vụ nổ và có bóng trên sóng. Đàn cá tản ra khi tàu đến gần. Cá heo để lại gợn nước khi lặn. Gió ảnh hưởng đến khói, vệt nước, buồm và cối xay.

## Điểm mới trong 3.4

- Hải đồ thu nhỏ hiện liên tục bên phải. Nhấn Tab, Y trên tay cầm hoặc chạm bản đồ để phóng to và xem chú giải. Mũi tên trắng chỉ hướng tàu, khung sáng là vùng camera, tàu đỏ là địch, vương miện chỉ trùm. Ngôi sao vàng đánh dấu mục tiêu. Hải đồ lớn có đường đi gần đây.
- Vùng di chuyển rộng 108 × 108 đơn vị. Hình đảo trên hải đồ được dựng từ mô hình trong trận. Bờ ngoài có thêm tối đa 16 đảo. Sóng ở biên giới đánh dấu giới hạn đi lại.
- Hải pháo đỏ có thể bị phá bằng đại bác tự động hoặc Bão pháo. Quan sát hướng nòng pháo khi nó bắt đầu sáng. Phá đài sập sẽ rơi rương, cộng vàng và nạp Bão pháo. Xưởng sửa tàu hồi tối đa 26% máu, đền pha lê cho khiên 8 giây. Mỗi điểm hỗ trợ dùng một lần mỗi trận. Núi lửa bắn dung nham vào địch ở gần.
- Hộ vệ tự chọn mục tiêu, tiếp cận hai sườn, nạp và bắn độc lập. Thuyền thu gom tìm đồ rơi. Dải sóng và bọt ở mũi thay đổi theo tốc độ thực.
- Đại bác bắn chậm, từng viên mạnh hơn. Bão pháo chia ba loạt. Hiệu ứng cháy, nổ phụ, tàu mất thăng bằng và chìm diễn ra sau khi đã tính chiến lợi phẩm. Có thể bỏ qua cảnh kết thúc trận.

## Điểm mới trong 3.3

- Tàu vào cua từ từ, nghiêng theo hướng rẽ và hãm dần khi gần đúng hướng. Ở tốc độ cao, hãy bắt đầu đánh lái sớm hơn. Vệt bọt phía sau lưu lại đường cong của tàu.
- Thủy lốc có thân phễu, bụi nước và dòng hút xoáy. Lốc trắng xanh thuộc phe mình, lốc tím của địch. Đường cảnh báo trên biển vẫn cho biết vùng nguy hiểm.
- Đạn dò giao điểm trên thân tàu dọc đường bay. Mạn trúng đạn ám khói và bắn mảnh gỗ theo hướng va chạm. Đạn hụt tạo cột nước. Tiếng gỗ vỡ và gió lốc được tạo bằng Sound.
- Giữ nguyên cách điều khiển và hệ kỹ năng.

## Điểm mới trong 3.2

- Trong Thiết lập → Phím và tay cầm, chọn một trong tám lệnh rồi nhấn phím mới. Phím đã dùng sẽ đổi chỗ với phím cũ. Esc hủy ghi phím. Chọn Khôi phục mặc định để đặt lại. Chọn Nhạc nền để đổi âm lượng nhạc theo nấc 20%, sau 100% là tắt. Âm thanh chung vẫn chi phối cả nhạc và hiệu ứng.
- Tay cầm dùng cần trái để lái, cần phải để ngắm, A hoặc X để bắn Bão pháo, Y để mở hải đồ, LB và RB để thu phóng và Start để tạm dừng. Trong menu, dùng D-pad để chuyển mục, A chọn, B trở lại, X đổi thẻ. Khi di chuyển nhà hoặc đặt trang trí, dùng cần phải di chuyển vòng tròn rồi nhấn X để đặt.
- Cổng ở bến cảng và làng thay đổi theo từng chương. Quan sát đàn cá, cá voi, cá heo, chim, san hô và xác thuyền khi đi qua vùng nước nông. Cấu hình Thấp giảm số sinh vật và phản chiếu.
- Gió làm buồm căng theo hướng chạy. Mạn sạm màu, buồm rách và tàu bốc lửa khi mất nhiều máu. Các dấu hiệu này chỉ để quan sát. Không cần học thêm kỹ năng hay thao tác sửa tàu.
- Camera tiến gần trùm khi hạ gục. Esc, Space, Enter, nhấp chuột, chạm hoặc nhấn A để bỏ qua. Thiết lập Cảnh trùm và Chuyển cảnh cho phép giảm chuyển động. Lúc trận kết thúc, biển dịu lại và nhạc trở về chủ đề cảng.

## Điểm mới trong 3.1

- Từ ải 1-2, một đợt phục kích có thể có tàu buồm vàng đi cùng hai tàu hộ tống. Bám theo để pháo tự bắn. Hạ tàu trong 45 giây để nhận thêm vàng. Bỏ qua không mất sao. Không có đoàn tàu này trong Săn trùm.
- Biển đổi ánh sáng theo thời gian trong trận. Vệt sóng phát sáng về đêm. Ở cảng có đèn, người đi lại và thuyền hàng. Mảnh vỡ khi tàu đang chìm trôi vài giây và không cản đạn hay đường lái.
- Vào Nhật ký → Lịch sử rồi chọn một trận để xem đường đi và những nơi hạ tàu địch. Tối đa mười trận gần đây. Trận đã kết thúc trước bản 3.1 chỉ còn thông tin chữ.

## Giao tranh

- Tàu tự khai hỏa. Bão pháo dùng được sau hướng dẫn. Nạp bằng cách hạ tàu, lướt sát đạn địch hoặc khép vòng. Chiêu có chín viên rơi thành ba hàng, hãy ngắm trước đường đi của mục tiêu. Trên màn hình cảm ứng, chạm thanh Bão pháo khi đầy để bắn tự động.
- Các lần hạ cách nhau tối đa 2,8 giây tạo một chuỗi. Mốc 3, 5, 8 và mỗi bội số của 5 từ 10 trở đi hút chiến lợi phẩm trong chốc lát. Khi bị phục kích, ưu tiên tàu chở thuốc súng có biểu tượng lửa. Hạ trong tám giây để kích nổ và lấy thêm 24 vàng.
- Khi chiến đấu căng hoặc gần tới trùm, một số đợt tiếp viện tạm ngừng. Các mục tiêu đang có trên biển vẫn hoạt động. Cảnh giới thiệu 3D tạm dừng mô phỏng và chỉ xuất hiện khi gặp trùm chiến dịch hoặc Săn trùm. Vô tận bỏ qua cảnh này.
- Thiết lập cho phép tắt chuyển cảnh, chớp sáng do sét, cảnh trùm hoặc số sát thương. Hiệu ứng đạn, lửa, va chạm và vùng cảnh báo vẫn còn. Có thể đổi âm lượng, chất lượng đồ họa và giới hạn khung hình trên PC. Khi mất tiêu điểm trò chơi tự tạm dừng.

## Chơi trên Android

Chép HaiChienSanHo-5.1.apk sang điện thoại và mở tệp để cài. Cài đè nếu đang dùng bản thử cùng chữ ký. Đừng gỡ bản cũ nếu muốn giữ dữ liệu. Đây là APK ký debug. Trên điện thoại game mở thẳng vào hướng dẫn, trận đang lưu hoặc cảng.

## Cảng và điều hướng

- Ở cảng, chọn biểu tượng hai bên đảo để vào từng khu. Các ổ khóa ghi rõ ải cần vượt. Ra khơi bắt đầu nhanh. Hải trình cho chọn chương, chạm trực tiếp vào một trong mười điểm và chọn độ khó. Khi thắng, dùng Ải kế nếu có để đi tiếp.
- Lò rèn có kho theo trang, mỗi trang mười hai ô. Chạm một món để xem chỉ số và thao tác. Trong Thủy thủ, chọn phe rồi chọn chân dung hoặc chạm thẳng vào thành viên đang ra khơi.
- Trong trận, máu, cấp và kinh nghiệm nằm ở góc trái. Chạm tạm dừng để xem Nhật ký trận, vũ khí, kỹ năng và thành tích. Chọn Thiết lập ở cảng để bật số sát thương nếu muốn. Cảnh báo vùng nguy hiểm vẫn luôn hiện.

## Hệ thống tiến triển

- Mỗi vị trí ải trong chương có một luật chiến đấu. Chương quyết định hiểm họa môi trường và trùm. Hãy xem luật trong Hải trình. Để ý chuyển động của trùm và bọt nước khi đòn quật sắp đến.
- Mỗi vũ khí và kỹ năng có ba lựa chọn riêng ở cấp 4 sau 1-5, tổng cộng 24 nhánh. Cấp 8 kèm đúng thẻ hỗ trợ sẽ tiến hóa. Vào Nhật ký → Sổ tay để tra tiến hóa, tổ hợp, bí mật và sự kiện đã gặp. Trận có từ hai đến bốn lần phát tín hiệu, mỗi lần có thể dẫn đến nhiều chặng. Ở chế độ Săn trùm, thay vào đó sẽ có ba dấu vết xanh. Mỗi dấu giảm 14% máu trùm và kéo một tinh anh tới.
- Công trình có mười mẫu. Qua 1-10, 2-10 và 3-10 mở thêm các đảo. Chọn nhà → Di chuyển → chọn đảo đích → chạm một vị trí trống. Mỗi cấp nhà đóng tại Đảo Thợ Rèn cho 2% công, Bến Hoa Tiêu cho 1% tốc độ, Đảo Thủy Triều cho 4 vàng/giờ. Nút Trang trí cho phép đặt dừa, hoa, đuốc, rương và pha lê, tối đa 80 vật trên cả quần đảo. Bốn đảo dùng chung địa hình nền, khác màu nước và lợi ích.
- Xưởng tàu cho xem trước mẫu chưa mua. Có năm màu buồm và năm lá cờ. Bậc mới gắn thêm giáp mạn, pháo, đèn đuôi và cánh trang trí. 24 thủy thủ có đặc tính riêng, thuyền trưởng nhận gấp đôi chỉ số cá nhân. Trang bị đỏ có hiệu ứng riêng theo từng vị trí.
- Nhật ký có 21 nhiệm vụ và thành tựu. Vô tận luân phiên sáu lời nguyền, có trùm đôi, đảo chìm, thiên tai, hạm đội và bản sao. Mốc tính theo thời gian kể từ khi vào Vô tận. Bản sao dùng ngoại hình thân tàu và một số đòn theo bộ kỹ năng hiện tại.

## Ra khơi
- Chạm rồi kéo ở vùng biển bất kỳ để lái. Sau phần hướng dẫn, cần lái chỉ hiện khi chạm. Thả tay để trôi chậm dần. Tàu tự chọn mục tiêu, tự bắn và kích hoạt kỹ năng. Trên máy tính dùng WASD, P hoặc Esc, M.
- Thu rương và ngọc xanh, né các đòn quật và đạn pháo. Đổi hướng mạnh để né, giữ thẳng để tăng tốc, khép vòng để đánh cả nhóm. Tới mũi tên vàng để nhận sự kiện. Khi gặp chiến hạm ma, đi theo đường sáng tới hải đăng.
- Chọn một trong ba thẻ khi lên cấp. Mỗi trận có ba lượt đổi, hai lượt loại và một lần giữ thẻ. Bỏ qua nhận 15 vàng. Nâng cấp trong trận làm thay đổi vũ khí và hiệu ứng. Vỏ tàu giữ nguyên. Xem Nhật ký → Sổ tay để biết tổ hợp tiến hóa.
- Dùng nút tạm dừng để phóng to, thu nhỏ hoặc rút lui. Trận lưu tự động mỗi 10 giây, khi chọn bài và khi app xuống nền. Nếu hệ thống buộc thoát đột ngột có thể mất tiến độ từ lần lưu gần nhất.
- Chiến dịch gồm 8 chương × 10 ải với ba độ khó. Mỗi chuyến chọn một trong sáu bố cục, thay đổi góc, tỷ lệ và điểm xuất hiện. Ải đầu có 3 phút chuẩn bị trước trùm, tăng dần lên 10 phút. Ba sao lần lượt ứng với thắng, không hồi sinh và xong ít nhất một sự kiện.
- Khi thua, giữ trọn vàng đã bảo vệ ở phút 3, 6 và 9 cùng nửa phần dư. Hồi sinh một lần bằng 10 KC hoặc dùng cổ vật Mạng thứ hai. Rời Vô tận chủ động sẽ giữ hết. Thua trong Vô tận chỉ làm mất nửa vàng của chặng phụ.
- Lần lượt qua 1-1 đến 1-9 mở Xưởng tàu, Lò rèn, Chiêu mộ, xếp đội, tiến hóa, tàu nhặt đồ, Học viện, khế ước và cộng hưởng. Qua 1-10 mở Săn trùm, cổ vật và lựa chọn Vô tận. Sau mỗi trận cuối chương, chọn về cảng hoặc tiếp tục trên cùng tàu và bộ bài. Thưởng chiến dịch được ghi trước khi chọn.
- Ở cảng, chạm Công trình để xây và đổi vị trí trên các đảo đã mở. Chợ và bến cá tăng vàng tích lũy, tối đa 12 giờ. Chiêu mộ có một lượt miễn phí mỗi ngày. Các lượt tiếp theo dùng KC trong game. Các mốc ngày và tuần dựa trên lịch máy.
- Xưởng tàu có 8 dòng, 5 bậc và màu buồm. Trong lò rèn, ghép dùng thêm hai món cùng phẩm theo thứ tự kho. Khóa những món cần giữ trước khi ghép.

## Mở dự án
Mở game/project.godot bằng Godot 4.7.2, dùng Compatibility. Tất cả lưới .res, ảnh, âm thanh, phông và shader cần cho game đã nằm trong game/. Trong thư mục gốc chạy các lệnh sau nếu dùng dòng lệnh.

```powershell
New-Item -ItemType Directory -Force build
godot --headless --path game --import
godot --headless --path game --script qa.gd
godot --path game --script desktop_test.gd
godot --path game --script ../tools/fracture310.gd
godot --path game --script ../tools/flight40.gd
godot --path game --script ../tools/plunge44.gd
godot --path game --script ../tools/ignition45.gd
godot --path game --script ../tools/harbor46.gd
godot --path game --script ../tools/controls48.gd
godot --path game --script ../tools/sea50.gd
python -B tools/harbor_test.py godot
godot --path game --script ../tools/light49.gd
godot --path game --script ../tools/trial49.gd -- probe
godot --headless --path game --script ../tools/campaign48.gd
godot --path game --script test.gd
New-Item -ItemType Directory -Force build/Windows51
godot --headless --path game --export-release Windows ../build/Windows51/HaiChienSanHo.exe
godot --path game --script showcase.gd
godot --headless --path game --export-debug Android ../build/HaiChienSanHo-5.1.apk
```

Xuất APK cần JDK 17, Android SDK và export templates cùng bản Godot. Các kịch bản QA và ảnh dùng dữ liệu thử riêng. Ảnh test.gd và showcase.gd được dàn cảnh trong engine để xem rõ mô hình, HUD và trạng thái mở khóa, không phải thành tích của một tài khoản chơi thật.

## Mã nguồn
- game/surface_memory.gd lưu vệt sóng. game/combustion.gd quản lý lửa và khói. game/tides.gd điều khiển thân tàu chìm. game/wreckage.gd xử lý các đoạn thân, cột buồm và vật thể rơi sau khi tàu vỡ. game/ocean_life.gd điều khiển gió và các đàn sinh vật biển.
- game/combat.gd xử lý mô phỏng trận, AI, thẻ, trùm, sự kiện, cứu tàu, Vô tận và trạng thái tạm.
- game/logbook.gd xử lý hồ sơ, kinh tế, kho đồ, tiến độ, thưởng và tệp user://captain2 cùng bản sao .bak. Đây là lưu cục bộ. Gỡ ứng dụng có thể mất dữ liệu.
- game/sea.gd nối cảnh 3D và thao tác. game/hud.gd vẽ giao diện. 
- tasks/plan.md và tasks/todo.md ghi kế hoạch và kiểm thử.

## Dựng lại tài nguyên tùy chọn
Không cần Python để chơi hay xuất APK. Nếu thay mô hình, dùng Python 3.11 và chạy từ gốc dự án.

```powershell
python -m pip install numpy scipy pillow embreex
python tools/models.py
python tools/expedition.py
python tools/harbor.py
python tools/port_life.py
python tools/bastions.py
python tools/cartography.py
python tools/light.py coast34_base0 coast34_base1 coast34_wall coast34_gun coast34_yard coast34_lava coast34_shrine coast34_ruins
python tools/powder.py
python tools/squall.py
python tools/bluewater.py
python tools/monsters.py
python tools/light.py
python tools/light.py home wood ship0 ship1 ship2 ship3 ship4 ship5 ship6 ship7 beast0 beast1 beast2 beast3 beast4 beast5 house0 house1 house2 house3 house4 house5 house6 house7 house8 house9
python tools/fracture310.py
python tools/reflection.py
python tools/water.py
godot --headless --path game --script bake.gd
godot --headless --path game --import
```

Chạy `python tools/powder42.py` để dựng lại dữ liệu khói và lửa cho shader khai hỏa. Camera nghiêng 48 độ. Dữ liệu .geo, .trim, .occlusion là trung gian. Dùng bake_ui.gd để dựng atlas điều khiển cơ bản. Lora, Be Vietnam Pro và Nunito có giấy phép OFL trong game/art. Tranh mở đầu, chân dung và bầu trời được tạo bằng imagegen. Các âm thanh sóng, pháo, va chạm, nhặt đồ, lên cấp và cảnh báo trùm được tạo bằng Sound. Ba bản nhạc không lời riêng cho cảng, hải chiến và trùm được tạo bằng Sound và biên tập thành vòng lặp Ogg Vorbis.

## Kiểm tra và phạm vi

Xem tasks/verification.md và các tệp CSV trong tasks/. Bản APK Android ký debug phục vụ chơi thử. Chưa đo trên điện thoại thật, chưa có máy chủ công cộng, quảng cáo hay mua hàng bằng tiền thật. Các ải sử dụng lại thành phần địa hình và luật theo chương. Mô phỏng tự động giúp phát hiện hồi quy, không dự đoán tỉ lệ thắng của người chơi thật.




## Đoạn xem thử

Clip 5.1 dài 12 giây, quay trong Godot ở 1080p, 60 FPS, tốc độ 1×. Hai tàu giữ nguyên vị trí để so sánh loạt tên và loạt đại bác ở cự ly 5, 10 và 14 đơn vị. Thời điểm kích hoạt từng loại vũ khí được đặt sẵn cho cảnh thử.

Ghi bằng lệnh `godot --path game --script ../tools/velocity51.gd --fixed-fps 60 --write-movie ../build/SeaHD51.avi -- film`. Để ghi 1080p, tạo bản sao thư mục game và đặt viewport cùng window override trong project.godot của bản sao thành 1920 × 1080. Kịch bản giữ bố cục giao diện 1280 × 720.
