# Kiểm tra Hải Chiến San Hô 3.0

## Chiến dịch và Vô tận trong bản 2.1

Mỗi ải được khởi tạo riêng với mức phát triển giả định cho chương. Đây là cùng chiến thuật tự lái và ưu tiên thẻ trên 240 tổ hợp ải và độ khó. Mỗi trận có một hạt giống. Bước mô phỏng 0,1 giây. Tàu tự thu đồ, dự sự kiện, tránh vùng đạn và bám trùm. Dùng cổ vật hồi sinh từ chương 2. Không bất tử. Đồ được cấp theo chương, không mô phỏng tích lũy kinh tế từ một tài khoản trống.

| Dữ liệu | Bài thử | Kết quả |
|---|---|---|
| balance0.csv | Thường | 80 thắng / 80 |
| balance1.csv | Khó | 79 thắng / 80 |
| balance2.csv | Ác mộng | 68 thắng / 80 |
| balance3.csv | 8-10 Thường rồi Vô tận | 12 chu kỳ 5 phút sau chiến dịch |

Lượt đầu có 239/240 chiến thắng. Sau khi chỉnh khả năng hồi phục, mật độ vật phẩm, sát thương địch, áp lực từ xa, nhịp lên cấp và giới hạn sát thương mỗi giây của trùm ở các ải sau, kết quả là 227/240. Vực Thẳm mức Ác mộng gây nhiều thất bại. Cần thêm mẫu người chơi trước khi kết luận về độ khó.

Để tái chạy, tạo thư mục build ở cạnh game, nhập dự án rồi chạy từng lệnh. Mỗi lệnh ghi một tệp CSV riêng trong build. Cột seconds là tổng thời gian mô phỏng, block là số mốc Vô tận, peak là số tàu địch cao nhất.

```powershell
godot --headless --path game --script balance.gd -- 0
godot --headless --path game --script balance.gd -- 1
godot --headless --path game --script balance.gd -- 2
godot --headless --path game --script balance.gd -- 3
```

## Kiểm thử chức năng

qa.gd kiểm tra vòng chơi đầu, xây dựng, thay đổi đảo, trang trí, tàu xem trước, hồi sinh, bảo vệ vàng, lưu và nạp, mở Vô tận, 8 trùm trong kịch bản rút ngắn có khiên, 1-10 đầy đủ, dấu vết Săn trùm, kích hoạt các nhánh và chuỗi sự kiện. Bài mô phỏng dài ở trên tách biệt với bài chức năng.

test.gd dựng cảnh trong Godot với tài khoản thử. Các ảnh xưởng tàu, đảo phụ, trận Kraken và chọn nhánh là ảnh dàn cảnh bằng mã game. Trên Android 15 x86_64 giả lập đã cài 2.0 rồi cập nhật lên 2.1, mở lại trạng thái tạm dừng và thao tác đặt vật trang trí. Cảnh báo biên dịch lại bộ nhớ đệm shader trong giả lập không ngăn ứng dụng chạy.

Chưa đo pin, nhiệt, độ trễ cảm ứng hay FPS trên thiết bị ARM thật. Không có thiết bị thật trong danh sách ADB.


## Kiểm tra giao diện 2.2

- Godot 4.7.2 đã dựng ảnh giao diện 1280 × 720 của cảng, tám menu con, hướng dẫn, chọn thẻ, chọn nhánh, đảo phụ, trận Kraken, tạm dừng và kết quả bằng test.gd. Dữ liệu thử cho phép xem các mục mở khóa ở chương 4.
- Trên giả lập Android 15 x86_64 ở 1560 × 720, cài đè 2.2.0 (mã 5) lên 2.1 giữ trận 1-1 đang tạm dừng. Đã tiếp tục, vuốt lái, thả để ẩn cần lái, tạm dừng, rút lui, về cảng, mở Thiết lập và Hải trình rồi vào trận từ hải đồ. Tài khoản giả lập chưa mở mọi khu vực.
- Đã sửa cách ghi kết quả khi rút lui, thêm thời gian, số tàu hạ, cấp và số sự kiện. Bổ sung bài thử Vô tận trong qa.gd với 137 vàng ở chặng phụ. Khi từ chối hồi sinh giữ 68 vàng, khi rời chủ động lúc còn sống giữ 137 vàng. Thưởng chiến dịch đã ghi trước đó được giữ nguyên. Kết quả qa.gd không có lỗi.
- Bốn bảng cân bằng ở trên là kết quả mô phỏng bản 2.1. Bản 2.2 chạy lại kiểm thử chức năng riêng.


## Bản 3.0 trên Windows và Android

- Đã xuất Windows x86_64 Release, mở bằng tệp .exe kèm .pck, chạy 90 khung rồi thoát với mã 0 trên Windows, RTX 5070 Ti. Đây là phép thử khởi động. Kiểm thử tương tác tự động chạy trong Godot 4.7.2 bằng desktop_test.gd. Cả bài này và qa.gd đều báo 0 lỗi. Chưa thử thủ công xuyên chiến dịch hoặc đo FPS máy yếu.
- desktop_test.gd kiểm tra phím tắt, chuyển tám khu, tắt rung và chớp, zoom, tạm dừng khi đạn đang bay, ngắm bằng chuột, khóa bắn trùng, thuốc súng nổ lan, dừng mô phỏng và bỏ qua cảnh trùm. test.gd dựng tám cảnh trùm cùng menu, cảnh đánh Kraken và Bão pháo. Các cảnh này được dàn sẵn bằng dữ liệu thử.
- APK 3.0.0 ký debug v2 và v3, mã 6. Đã cài mới trên giả lập Android 15 x86_64, thử vuốt và mở Nhật ký trận. Chưa thử ARM thật.
- Các tệp balance0-2.csv tới balance3-2.csv được tạo bằng balance.gd với tham số thứ hai là 2. Bot bắn Bão pháo tự động khi đủ nạp và có mục tiêu trong tầm. Thường 80/80, Khó 80/80, Ác mộng 74/80. Hai lượt Ác mộng dừng ở quyết định hồi sinh vì bot chưa có cổ vật, bốn lượt thua. Bài 8-10 thử thêm 12 mốc Vô tận, 4.219 giây tính cả trận chính. Chỉ chạy một mẫu mỗi tổ hợp với trang bị theo chương. Không so sánh trực tiếp với 2.1 vì khác hạt giống và chiến thuật.
- Lệnh mẫu để chạy lại thử nghiệm 3.0 ở độ khó Ác mộng là `godot --headless --path game --script balance.gd -- 2 2`. Đổi đối số đầu thành 0, 1 hoặc 3 cho Thường, Khó hoặc chuyến Vô tận.


## 3.1 · Hải trình

- Godot 4.7.2, qa.gd và desktop_test.gd đều báo 0 lỗi kiểm thử. Có kiểm tra lưu và khôi phục đường đi, giới hạn 480 điểm sau 5.000 mẫu, tàu vàng không xuất hiện ở 1-1, trao thưởng một lần và rời trận khi hết giờ. Kiểm tra tàu chìm rồi dọn mảnh vỡ, hoạt cảnh bến cảng và ánh sáng ban đêm.
- test.gd chạy với OpenGL trên Windows. Đã xem ảnh cảnh cảng, hoàng hôn, Kraken ban đêm, tàu vàng, tàu chìm và trang hải trình. Đoạn xem thử được dàn cảnh, có chuyển thời gian bằng mã.
- Chạy balance.gd với tham số thứ hai là 3. Tệp balance0-3.csv đến balance2-3.csv có một lượt mỗi ải và độ khó. Bot thắng 80/80 Thường, 80/80 Khó và 77/80 Ác mộng. Thua ở 7-6, 8-5 và 8-6. Bài 8-10 kéo dài 4.239 giây mô phỏng gồm 12 mốc Vô tận, xem balance3-3.csv. Không suy ra tỉ lệ thắng của người chơi từ bot.
- APK 3.1.0 ký debug, xác minh v2 và v3. Cài trên máy ảo Android 15 x86_64 cấu hình Pixel 5, mở hướng dẫn, tạm dừng, tiếp tục và di chuyển bằng thao tác cảm ứng mô phỏng. Chưa thử trên điện thoại ARM thật.


## Bản 3.2

### Tương tác và tương thích

- Godot 4.7.2 trên Windows, qa.gd và desktop_test.gd đều báo 0 lỗi. test.gd chạy hết loạt ảnh. Video từ tools/preview32.gd dài khoảng 27 giây, cảnh được dàn dựng bằng hồ sơ thử. Nhạc trong game được cắt và nối vòng từ ba bản tạo bằng Sound.
- tools/display32.gd dựng 8 ảnh mỗi cỡ khung 1280 × 720, 2560 × 1440, 3440 × 1440 và 3840 × 2160 bằng SubViewport. Kiểm tra kích thước đầu ra, vùng bấm, đổi phím, chuyển nhạc, menu, lái, đặt công trình, hải đồ, ngắm, bắn, tạm dừng, bỏ qua kết liễu bằng sự kiện tay cầm giả lập. Cả bốn lượt báo 0 lỗi. Đây là tệp ảnh theo kích thước đích, chưa đo khả năng hiển thị trên bốn màn hình vật lý.
- tools/migrate32.gd ghi các trận tạm dừng bằng dự án 2.2, 3.0 và 3.1 đã giải nén. Dùng bản 3.2 đọc lại, đối chiếu vàng, ải, tàu, vị trí, trạng thái tạm dừng, mặc định mới, chạy tiếp, đổi nhạc và phím rồi kiểm tra ghi lại. Cả ba mẫu đạt. Lệnh nhận ba tham số gồm write hoặc read, mã phiên bản số và đường dẫn tuyệt đối đến thư mục tạm.
- APK 3.2.0 mã 8, ký debug v2/v3, đã cài mới trên máy ảo riêng Android 15 x86_64. Chạy hướng dẫn, vuốt, tạm dừng, bỏ qua, về cảng và chuyển nhạc từ 60% lên 80%. Máy ảo tắt đầu ra âm thanh. Chưa xác nhận trên máy ARM thật.

### Hiệu năng và giới hạn

- tools/load32.gd dựng cảnh nhân tạo 40 địch, 112 đạn, mưa, cháy và nổ, độ phân giải 1920 × 1080, RTX 5070 Ti, OpenGL, tắt VSync và giới hạn FPS. Mỗi mức lấy 179 khoảng giữa các khung sau khi làm nóng. Bài đo tập trung vào dựng hình, không chạy AI chiến đấu. Sau khi gom lượt vẽ đạn, số lệnh vẽ được báo ở khung cuối giảm từ 1144 xuống 549 ở mức Thấp và từ 1364 xuống 769 ở mức Tối đa.
- Lần cuối, trung vị và phân vị 95 ở mức Thấp là 4,90 và 6,96 ms. Ở mức Tối đa là 5,97 và 7,88 ms. Lượt trước ở mức Tối đa có phân vị 95 lên tới 24,74 ms. Kết quả dao động, không cam kết FPS. Sau 10, 30 và 55 lần đổi từ cảng vào trận, số nút lần lượt 89, 86, 89, bộ nhớ tĩnh Godot khoảng 47,11 đến 47,25 MiB. Lần thử đầu có cảnh báo khi thoát ngay sau giải phóng cảnh. Đã dừng các nguồn tiếng lúc thoát và dành thời gian hoàn tất việc dọn trong bài thử. Hai lượt cuối không có cảnh báo này.
- tools/soak.gd chạy 10.800 giây Vô tận mô phỏng, bước 0,1 giây, dùng khiên, không dựng hình. Đạt mốc 36, đỉnh 23 địch và 82 đạn, đường đi không vượt 480 mẫu. Xem soak32.csv về bộ nhớ tĩnh Godot và số đối tượng. Bài thử không bao gồm bộ nhớ trình điều khiển đồ họa và chưa thay thế thử liên tục ba giờ trên thiết bị thật.

### So sánh 640 lượt chiến dịch

- Hai bộ 80 ải × 3 độ khó với chiến thuật và hạt giống khác nhau, thêm hai bộ 80 ải Ác mộng để kiểm tra cùng hạt giống. Bot dùng ngân sách trang bị cố định theo chương. Các CSV nằm trong tasks.
- Đối số balance.gd gồm độ khó, mã lượt, chiến thuật và tùy chọn mã hạt giống thay thế. Bộ 4 dùng chiến thuật 1 ưu tiên Vòi rồng, Thủy lôi, Sóng thần, đuổi tàu vàng và giữ khoảng cách 8 khi giao chiến trùm. Kết quả Thường 80, Khó 80, Ác mộng 53. Bộ 5 dùng chiến thuật 2 ưu tiên Hộ vệ, Đại bác, Sấm sét, vòng ngược hướng và áp sát trùm. Kết quả 80, 80, 78.
- Cùng hạt giống ban đầu với bộ 4, bộ 6 dùng chiến thuật 0 đạt 76/80 và bộ 8 dùng chiến thuật 2 đạt 78/80 ở Ác mộng. Có thể chạy lại bằng các nhóm đối số 2 4 1, 2 6 0 4 và 2 8 2 4. Quyết định trong trận làm thay đổi trình tự các lần gọi ngẫu nhiên. Vì mỗi chiến thuật thay đổi nhiều hành vi, chưa thể kết luận một vũ khí là nguyên nhân chênh lệch. Chưa đổi sức mạnh hoặc giá nâng cấp.
- Hai bài thêm ở độ khó thử nghiệm 3 đều qua 12 mốc Vô tận. CSV có tổng thời gian tính cả chiến dịch là 4239 và 4219 giây.


## 3.3 · Điều khiển, lốc và pháo

- Godot 4.7.2. Chạy từ thư mục gốc với `godot --path game --script ../tools/squall33.gd`. Kiểm tra quay đầu, thứ tự va chạm gần xa, xuyên mục tiêu, hai loại lốc và thu hồi hiệu ứng. Không có lỗi. Thời gian đổi hướng 180° từ trạng thái nghỉ trong bài thử là 1,50 giây ở 10 Hz và 1,53 giây ở cả 30, 60, 120 Hz.
- qa.gd và desktop_test.gd báo 0 lỗi. Thử đọc và lưu lại các bản lưu tạm từ 2.2, 3.0, 3.1, 3.2.
- Mô phỏng với `godot --headless --path game --script balance.gd -- 0 10 0 4`, đổi đối số đầu sau dấu -- lần lượt thành 1, 2 và 3. Xem balance0-10.csv đến balance3-10.csv. Bot dùng ngân sách trang bị theo chương, thắng lần lượt 80, 80 và 73 trong 80 ải ở mỗi độ khó. Lần chạy 3 thử riêng ải 8-10 và tiếp tục vô tận hơn một giờ mô phỏng, kết thúc với 868 máu. Đây là kiểm tra hồi quy, không phải dự báo kết quả người chơi.
- tools/load33.gd, OpenGL Compatibility, RTX 5070 Ti, 1920 × 1080. Cảnh thử gồm 40 địch, 112 đạn, hai lốc, mưa và nổ. Thời gian khung hình trung vị và phân vị 95 ở mức thấp là 5,54 và 7,22 ms, mức cao nhất là 7,36 và 11,51 ms. Bộ nhớ tĩnh Godot ở vòng 10 và 55 là 47,43 và 47,57 MiB. Đo trước tinh chỉnh cuối về tia nước và camera.
- Android 3.3.0, mã 9. APK debug xác minh chữ ký v2/v3. Trên AVD riêng đã cài, mở cảnh hướng dẫn, kéo cần lái và mở tạm dừng ở 936 × 432. Không thấy lỗi Godot hoặc AndroidRuntime khi kiểm tra nhật ký. Chưa đo trên thiết bị vật lý.


## 3.4 · Hải đồ, đảo và hỏa lực

Godot 4.7.2. Từ thư mục gốc chạy `godot --path game --script ../tools/chart34.gd`, lần lượt thay tên bằng coast34.gd, fleet34.gd và squall33.gd. Các bài này cùng game/qa.gd và game/desktop_test.gd báo 0 lỗi. Thư mục build dùng cho ảnh chụp và kết quả mô phỏng.

- chart34.gd kiểm tra 80 ải ở một hạt giống, từ 23 đến 27 đảo, khoảng trống nhỏ nhất từ đảo mới đến bờ gần nhất 5,64 đơn vị. Đã thử sinh tàu sát biên, hải đồ mở và đóng bằng chạm và chuột, lưu rồi tải trạng thái ở ngoài khơi.
- coast34.gd kiểm tra cảnh báo, né đạn, phá tháp bằng pháo thường và Bão pháo, một lần nhận thưởng, trạng thái phế tích sau khi tải, sửa tàu, khiên và núi lửa. So sánh vệt nước ở tốc độ 1 và 8.
- fleet34.gd kiểm tra hai hộ vệ nhận mục tiêu khác nhau, khai hỏa ở khung 16 và 42 tại 60 Hz, tự vòng qua đảo và trở về, thu gom đồ ngoài tầm hút, lưu bộ đếm nạp đạn và phục hồi trận chưa có dữ liệu đội thuyền.
- Mô phỏng bằng `godot --headless --path game --script balance.gd -- 0 13 0 4`, đổi đối số đầu sau -- thành 1, 2 và 3. Xem balance0-13.csv đến balance3-13.csv. Bot thắng cả 240 trận ở bộ tham số này và sống qua một giờ vô tận mô phỏng. Đội hình và ngân sách trang bị được gán riêng theo ải. Kết quả cần đối chiếu với người thật để đánh giá độ khó.
- APK 3.4.0 mã 10 ký debug, xác minh chữ ký v2/v3. Đã cài trên AVD Android 35 x86_64 riêng, vào hướng dẫn, kiểm tra thu nhỏ và chạm mở hải đồ ở 936 × 432. Không thấy lỗi Godot hay AndroidRuntime. Chưa thử điện thoại ARM thật.


## 3.5.0 · Sóng, lửa và sinh vật biển

- Godot 4.7.2, kiểm tra sea35.gd xác nhận bọt cũ giữ tọa độ trên biển khi tàu đổi hướng, khói tách khỏi tàu và lửa tắt lúc chìm. Không có lỗi trong các lượt kiểm tra desktop, coast, chart, fleet, squall và qa.
- Chạy lại load33.gd ở 1920 × 1080 trên RTX 5070 Ti, 40 tàu địch và 112 viên đạn. Mức thấp có trung vị 14,64 ms, P95 16,21 ms. Mức cao nhất có trung vị 14,98 ms, P95 17,57 ms. Ở lượt đầu, P95 lần lượt là 30,82 và 40,92 ms. Kết quả thay đổi theo tải máy.
- Clip minh họa dùng hai tình huống dàn sẵn bằng preview35.gd, kiểm tra thời gian mô phỏng 12 và 14 giây ở 60 Hz. Tệp MP4 1280 × 720, 1.561 khung ở 60 FPS, tốc độ phát 1×.
- APK 3.5.0 mã 11 ký debug, xác minh chữ ký v2/v3. Cài và thử kéo cần lái trong màn hướng dẫn trên giả lập Android 35 x86_64 ở 936 × 432. Không thấy lỗi Godot hay AndroidRuntime khi thử. Chưa đo hiệu năng trên điện thoại ARM thật.


## 3.6.0 · Dàn pháo, cung thủ và hư hại

- Godot 4.7.2. battery36.gd kiểm tra 9 thân tàu ở bậc 1 và 3. Cả 18 trường hợp khớp số nòng, cung thủ và đạn thực bắn. Kiểm tra thêm bắn mũi, giữ mục tiêu, phục hồi giữa loạt, dấu tên và đạn, 6 kiểu chìm và giải phóng xác tàu. Không có lỗi trong các lượt battery, desktop, coast, fleet, chart, squall, sea và qa.
- load33.gd dựng cảnh bão với 40 tàu và 112 viên đạn ở 1920 × 1080 trên RTX 5070 Ti. Trung vị / P95 của một khung hình ở mức Thấp 8,94 / 10,93 ms, Tối đa 10,38 / 11,57 ms. Đây là phép đo dựng cảnh trên máy thử.
- Clip 35 giây ở 60 FPS. Cảnh bắn tên và pháo từ giây 0, nhiều tàu từ giây 11, trùm từ giây 20. Có khựng khi trúng đạn và cảnh kết thúc theo logic game.
- Android 35 x86_64, APK 3.6.0 mã 12, ký debug v2/v3. Đã thử tải lại trận, chạm tiếp tục, kéo lái và giao tranh ở 936 × 432 với GPU host. Trình giả lập SwiftShader OpenGL ES 3.0 báo vượt giới hạn uniform khi Godot khởi tạo trên cả APK 3.5 và 3.6. Dùng GPU host để kiểm tra. Chưa thử trên ARM thật hoặc xác nhận độ rung bằng thiết bị vật lý.


## 3.7.0 · Chuyển động ổn định và lửa theo thể tích

- tools/steady37.gd so sánh biến đổi của camera, tàu chính và tàu đối phương trong 27 bước sau khi khai hỏa, nhận sát thương và bắn Bão pháo, giữ pha sóng cố định. Chạy cả hai giá trị của tùy chọn chuyển cảnh. Kiểm tra đạn nhỏ, thời gian nạp, khối lửa và thời gian mô phỏng. Kết quả 0 lỗi.
- Các lượt kiểm tra battery36, fleet34, sea35, desktop_test, coast34, chart34, squall33 và qa đều đạt. Kiểm tra lại cùng các mẫu tàu ở bậc 1 và 3. Không đổi số pháo hay cung thủ. Thời gian nạp cơ bản của pháo chính là 3,6 / 1,0625 giây ở cấp 1. Hộ vệ và tàu địch bắn đại bác thông thường cũng nạp lâu hơn.
- Cảnh tải load33.gd trên RTX 5070 Ti với 40 tàu và 112 viên đạn, 1920 × 1080, P95 5,28 ms ở mức Thấp và 6,02 ms ở mức Tối đa trong lần đo này. Kết quả không đại diện cho điện thoại.
- APK 3.7.0 mã 13 xác minh ký debug v2/v3. Không còn quyền VIBRATE. Cài trên Android 35 x86_64 với GPU host, kiểm tra màn tập lái, bắn, mất máu, lửa và khói. Không thấy lỗi Godot hoặc AndroidRuntime. Chưa đo trên máy ARM thật.
- Clip 1×, 1280 × 720, 60 FPS, 2.281 khung hình. Hai cảnh đầu kiểm tra thời gian mô phỏng 12 và 9 giây. Cảnh trùm 17 giây gồm kết trận.


## 3.8.0 · Phân biệt khai hỏa, va chạm và cháy kéo dài

- Tham khảo [nghiên cứu thực nghiệm của Fred Hocker](https://www.vikingeskibsmuseet.dk/besoeg/udstillinger/i-roeg-og-brand/essays/essay-af-fred-hocker) để tách dăm nhỏ và mảnh gỗ lớn. Tham khảo [hướng dẫn về tính dễ đọc của Riot](https://www.riotgames.com/vi/artedu/visual-effects) và [phân tích nhịp hiệu ứng của 80 Level](https://80.lv/articles/constructing-vfx-worthy-of-league-of-legends) để tách tín hiệu khai hỏa, vật thể bay và điểm trúng. Đây là cách thể hiện cách điệu cho góc nhìn từ trên cao. Tia vàng, màu nhánh, độ lớn và thời lượng do nhóm phát triển chọn cho game.
- tools/ordnance38.gd đo trong cửa sổ 1280 × 720, khung cố định, vùng 192 × 192 trên mặt nước. Đếm điểm ảnh có kênh đỏ trên 0,78, xanh lá trên 0,49, đỏ tăng trên 0,19 so với nền. Cùng vị trí, góc và hạt giống cho hai tín hiệu. Mốc 33 ms ở mức Thấp có 47 điểm sáng đầu nòng và 1.099 điểm ở cú trúng. Mức Tối đa có 91 và 1.205. Mốc 167 ms đầu nòng còn 0 ở cả hai mức. Đây là kiểm tra độ tương phản cho một tình huống cố định, không phải đánh giá chủ quan của người chơi.
- Kiểm tra hướng đạn xuyên, mảnh vỡ hai phía, vết đạn ở mũi, sát thương của tên, sát thương không tiếp xúc, trễ 0,18 giây của vụ nổ sau cú trúng chí mạng làm chìm tàu và dọn hiệu ứng khi về cảng. 0 lỗi. Các lượt steady37, battery36, sea35, desktop_test, coast34, chart34, squall33, fleet34 và qa đều đạt.
- load33.gd ở 1920 × 1080 trên RTX 5070 Ti, 40 tàu và 112 viên đạn. P95 ở mức Thấp 3,87 ms, mức Tối đa 7,77 ms trong lần đo này. Clip 1× gồm 2.281 khung hình tại 60 FPS. Hai cảnh đầu khớp thời gian mô phỏng 12 và 9 giây. Cảnh cuối có cả kết trận.

- Android 3.8.0 mã 14, APK debug ký v2/v3. Giả lập Android 35 x86_64, GPU host, 936 × 432. Đã mở hướng dẫn, lái, giao tranh và chọn nâng cấp đến cấp 4. Không ghi nhận lỗi Godot hay AndroidRuntime trong lần kiểm tra. Có khựng ở lần đầu giao tranh (khoảng cách khung hình đỉnh xấp xỉ 14,8 giây) và cả lúc chọn thẻ. Máy thử chạy nhiều giả lập đồng thời và có lúc còn dưới 1 GB bộ nhớ vật lý trống. Chưa xác định nguyên nhân, chưa kiểm tra trên ARM thật.

## 3.9.0 · Hư hại tích lũy và chuỗi nổ trên boong

- Tham khảo [nhật ký trận hải chiến tại USS Constitution Museum](https://ussconstitutionmuseum.org/2012/08/14/the-battle/) và [diễn biến nghiêng tàu, ngập cửa pháo của Mary Rose và Vasa](https://maryrose.org/a-tale-of-two-ships-vasa-and-the-mary-rose/) để tách mất khả năng chiến đấu, mất đà, gãy cột và ngập nước. Các vụ nổ liên tiếp là lựa chọn cách điệu trong game.
- Áp dụng các giai đoạn bén lửa, phát triển và lan của [US Fire Administration](https://apps.usfa.fema.gov/ax/sm/sm_r0204.pdf#page=108) và cách thay đổi nhịp tiêu tán từ [VFX Apprentice](https://www.vfxapprentice.com/blog/the-soul-of-effects-what-is-timing-in-vfx). Đàn cá có gia tốc và góc quay giới hạn, có xu hướng tách nhau ở cự ly gần, tham khảo [Katz và cộng sự](https://pubmed.ncbi.nlm.nih.gov/21795604/).
- tools/pace39.gd đo 21 lần mỗi loại, 60 bước/giây, đầu ải 1-1, thuyền gỗ và mục tiêu đứng yên cách nhau 9 đơn vị, chỉ dùng súng và cung. So với 3.8, trung vị thời gian đến khi hết máu của vai trò 0 và 1 từ 0,48 giây lên lần lượt 4,02 và 4,00 giây. Vai trò 4 từ 2,58 lên 6,78 giây, tinh anh từ 7,22 lên 14,1 giây. Thời lượng này chưa tính hoạt cảnh chìm.
- tools/action39.gd thử 36 loạt pháo tám khẩu với ba cự ly, ba hướng, đứng yên hoặc chạy thẳng. 286/288 phát trúng, độ trải vết đạn trên tàu đứng ngang từ 3,92 đến 5,00 đơn vị cục bộ, chiều dài đường bao 6,30. Không suy rộng tỷ lệ này sang tàu đang đổi hướng. Kiểm tra thêm tên chỉ cắm ở tàu người chơi, tiến trình cháy và nổ, dọn xác tàu, giới hạn tốc độ, gia tốc và góc quay của đàn cá.
- Chạy lại các bài ordnance38, steady37, battery36, fleet34, coast34, sea35, squall33, chart34, desktop_test và qa theo nhịp mới. Tất cả đạt. Chạy balance.gd với tham số 0 39 0 0 0,1,4,9,16,29,39,49,59,69,79. Bot thắng 11/11 ải thử mức thường. Bộ thử này chưa đại diện mọi lối chơi hoặc mức khó.
- Clip 1× dài 51 giây có 3.061 khung ở 60 FPS. Ba tình huống sắp đặt theo tools/preview39.gd với máu, cấp pháo, vị trí tàu và thời điểm bắn Bão pháo định trước. Hai cảnh đầu khớp thời gian mô phỏng 18 giây và 12 giây. Cảnh cuối 21 giây gồm trận trùm và cảnh chìm tàu có thể bỏ qua.

- Trên RTX 5070 Ti ở 1920 × 1080 với 40 tàu địch và 112 viên đạn trong load33.gd, P95 đạt 11,75 ms ở mức Thấp, 12,73 ms ở mức Tối đa trong lần đo này. Không dùng số liệu PC để dự đoán tốc độ trên điện thoại.
- APK 3.9.0 mã 15 ký debug v2/v3. Đã mở hướng dẫn, điều khiển và theo dõi giao tranh đến lúc cháy, chìm và thả chiến lợi phẩm trên Android 35 x86_64 giả lập ở 936 × 432. Không thấy lỗi shader hay AndroidRuntime. Có những lần khựng nhiều giây khi bắt đầu giao tranh, riêng một khung khoảng 11,7 giây. Chưa xác định được nguyên nhân và chưa có kết quả từ thiết bị ARM thật.

## 3.10.0 · Đường đạn và tàu vỡ

- Khôi phục tốc độ đạn pháo và thời gian bay Bão pháo theo mã nguồn 3.8. Tên bay dài 0,32 thay vì 0,62 đơn vị. Vệt đạn giới hạn 0,16–0,33 đơn vị. Kiểm tra cửa sổ từng đợt của Bão pháo theo SALVO_FLIGHT.
- tools/fracture310.py tách các tam giác của 12 mẫu tàu thành 87 tài nguyên 3D. Mặt cắt đặt sẵn tại hai vị trí dọc thân. Độ trễ, hướng văng và kiểu chìm lấy từ bộ sinh số riêng. Gỗ bay theo quỹ đạo có trọng lực, không có va chạm gây sát thương giữa mảnh vỡ và tàu sống.
- tools/fracture310.gd chạy 24 tình huống gãy đôi và ba trên 12 mẫu, ở mức Thấp và Tối đa tương ứng. Kiểm tra thời điểm tách, số cột buồm, chuyển động, vải cháy không phục hồi, tiếp nước, dọn khi đổi cảnh và tự dọn theo tuổi xác tàu. Đạt từ dự án và gói PCK Windows.
- Các bài thử steady37, action39, battery36, sea35, desktop_test, ordnance38, fleet34, chart34, coast34, squall33 và qa đạt. Trong bài thử action39 có 286/288 phát trúng mục tiêu đứng yên hoặc chạy thẳng. Không đo độ chính xác khi địch đổi hướng.
- Video thử 1× dài 51,02 giây, 1280 × 720, 60 FPS, 3.061 khung, âm thanh AAC. tools/preview310.gd dàn cảnh gãy đôi, nổ kho thuốc trong nhóm bốn tàu và trùm gãy ba. Không thay đổi thời gian mô phỏng để làm chậm cảnh nổ.
- Android 3.10.0 mã 16, APK thử ký v2/v3 có 87 mesh tách rời. Cài trên giả lập Android 35 x86_64, 936 × 432, GPU host. Đã xem hướng dẫn, lái bằng cảm ứng, giao tranh, tàu cháy và chìm. Không có lỗi Godot hoặc AndroidRuntime trong log tiến trình lúc kiểm tra. Giả lập khởi động game chậm và khựng lúc vào trận. Chưa đo trên điện thoại ARM.

## 4.0.0 · Độ nét, vật liệu và hải pháo

- Năm đảo chính được dựng lại từ coast.py, tính lại bóng và độ che khuất bằng light.py. Các đảo có công trình chiến đấu dùng bộ mô hình riêng. Bóng mặt nước và bóng trên boong là mô phỏng bằng shader. Phản ứng theo điểm trúng dùng tọa độ cục bộ và ngưỡng theo loại tàu. Quỹ đạo của mảnh vỡ là hiệu ứng hình ảnh.
- tools/flight40.gd kiểm tra độ phân giải kết xuất, mức MSAA được yêu cầu, đổi thiết lập từ menu, độ dốc vệt trước và sau đỉnh, nhịp khai hỏa, phần khói còn lại sau khi đạn biến mất, tám kiểu phản ứng và dọn dữ liệu khi về cảng. Đã chạy từ dự án và PCK Windows. Tần số lấy mẫu phần cứng còn phụ thuộc GPU.
- Đã kiểm tra lại desktop_test, display32, steady37, battery36, action39, fracture310, sea35, ordnance38, coast34, chart34, squall33, fleet34 và qa. Thử 36 loạt có 286/288 phát trúng mục tiêu đứng yên hoặc chạy thẳng. Có 24 tình huống vỡ đôi và ba trên 12 mẫu tàu. Không cộng sát thương từ hiệu ứng phụ.
- Đo sơ bộ với load33 ở 1920 × 1080 trên RTX 5070 Ti, 40 tàu và 112 đạn, P95 khoảng 5,7 ms ở Thấp và 8,7 ms ở Tối đa. Đo trong cảnh thử tách biệt, trước khi hoàn thiện lô khói phụ và thùng gỗ. Không suy rộng đến mọi thiết bị.
- APK mã 17, ký debug v2/v3. Mở hướng dẫn, lái, quan sát giao tranh, khói và tàu chìm trên giả lập Android 35 x86_64, GPU host, 936 × 432. Không ghi nhận lỗi Godot hay AndroidRuntime. Vẫn khựng lúc vào trận, có khoảng cách khung 7,53 giây trên giả lập khi máy cũng đang quay clip. Chưa kiểm tra bằng điện thoại ARM.
- tools/preview40.gd dùng hồ sơ thử và thời gian 1×, cảnh tàu buồm đi qua làng, đấu pháo, nổ dây chuyền và trùm. Ảnh minh họa PNG được xuất trực tiếp từ khung 112 của cảnh mở đầu ở 2560 × 1440. Clip dùng bản sao cấu hình riêng cho 1440p.

## 4.1.0 • 26/12/2026

- Godot 4.7.2 Compatibility. Thay pháo boong và bệ trượt, thay pháo trang trí rank1 bằng giáp mạn, cập nhật pháo mũi và các cửa pháo của hạm đội. Dựng lại dữ liệu chiếu sáng cho các tàu thay đổi và cắt lại các phần xác tàu.
- ordnance38 ở mức Thấp và Tối đa đo được 384 và 386 điểm ảnh sáng ở nòng sau 33 ms, 0 sau 167 ms. Cú va chạm tương ứng có 1853 và 1911 điểm ảnh sáng tại 33 ms. Giữ nguyên sát thương, hồi pháo, số nòng hoạt động và vận tốc đạn.
- fleet34 xác nhận sau một giây chạy thẳng từ lúc đứng yên, tốc độ thuyền nhặt đồ đạt 4,07 và hộ tống đạt 3,60. Kiểm tra nhặt đồ, né đảo, hồi đội hình, chọn mục tiêu riêng và đọc lại dữ liệu lưu đều đạt.
- fracture310 thử 12 mẫu tàu, 2 kiểu tách thân và 2 thời điểm nổ. Cả 48 trường hợp đều đạt. 128 lần chọn tự nhiên cho 87 trường hợp trễ, 21 gãy đôi ngay, 20 gãy ba ngay. Không thay đổi trạng thái bộ số ngẫu nhiên của trận. Trường hợp kho thuốc đã kích hoạt luôn theo lịch nổ riêng.
- Đã chạy qa, steady37, ordnance38, battery36, desktop_test, action39, sea35, coast34, chart34, squall33, flight40, fleet34, fracture310. Lần chạy coast34 cùng nhiều cửa sổ lỗi khi gọi Bão pháo. Chạy riêng thành công. load33 thử 40 tàu, 112 đạn và 55 lần đổi cảnh khi máy đang ghi hình.
- APK mã 18 ký debug v2/v3. Đã vào hướng dẫn, lái và quan sát trận đầu trên giả lập Android 35 x86_64, GPU host, 936 × 432. Có khựng lúc vào trận và giao tranh đầu, khoảng cách khung có lúc tới 7,85 giây khi máy chạy đồng thời tác vụ ghi hình. Chưa thử trên điện thoại ARM.
- Clip preview41 gồm ba cảnh được bố trí sẵn. Tốc độ 1×, 60 bước mỗi giây. Ảnh PNG xuất từ khung 115 của cảnh đấu pháo.

## 4.2.0 • 26/12/2026

- Đã đối chiếu các tệp mô hình .res với mã nguồn 4.0. Đại bác và các thân tàu trùng khớp. Chỉ rank1.res giữ giáp mạn thay cho hàng đại bác trang trí che pháo hoạt động.
- tools/powder42.py tính mật độ, ánh sáng và nhiệt trong bốn khối khói. game/powder.gdshader dùng dữ liệu này cho các lớp lửa và khói di chuyển trong không gian 3D. Bộ lọc đồ họa và giảm chớp sáng vẫn có hiệu lực.
- tools/ordnance38.gd đo khói trên nền cố định tại 490 ms và 1580 ms. Mức Thấp có 1184 và 0 điểm ảnh nhận diện được. Mức Tối đa có 1839 và 0. Tại 167 ms, vùng sáng va chạm còn 910 và 1248 điểm ảnh. Đã xác nhận điểm bám khi tàu đổi hướng và vị trí. Kết quả trùng khớp khi chạy từ PCK Windows.
- 48 trường hợp trên 12 mẫu tàu thử tách đôi, tách ba, nổ trễ và nổ ngay. Kiểm tra bóng dưới các phần tách ở mức Tối đa. Bóng phần gãy được xấp xỉ bằng hình chiếu theo trục từng phần, có tính độ chìm. Đã loại bỏ ván nổi và vật thể trang trí sau khi tàu chìm. Mảnh nhỏ biến mất khi chạm nước.
- Đã chạy qa, steady37, ordnance38, battery36, desktop_test, action39, sea35, coast34, chart34, squall33, flight40, fleet34 và fracture310. Clip preview42 có hai cảnh bố trí trước ở tốc độ 1×. Ảnh PNG lấy từ khung 115 trong cảnh đầu.
- APK 4.2.0 mã 19 ký debug v2/v3, arm64-v8a, armeabi-v7a và x86_64. Kiểm tra trên giả lập Android 35 x86_64, màn hình 936 × 432 với GPU host. Đã vào hướng dẫn và quan sát đạn trúng tàu đang di chuyển. Có khựng khi tải và trong giao tranh đầu. Chưa đo trên điện thoại ARM.

## 4.3.0 • 26/12/2026

- Thân tàu giữ đà và trôi theo dòng nước. Vết gãy mở do hai phần nghiêng quanh sống tàu và ngập nước khác nhịp. Đã bỏ dịch chuyển ra ngoài, hất lên và đẩy ngang khoang giữa. Dựng lại 87 phần mô hình, làm ngắn và sẫm các đầu gỗ gãy.
- Ván lớn, thùng và cửa hầm rơi theo quỹ đạo riêng. Khi chạm nước, chúng giảm tốc, lắc theo sóng rồi chìm. Tối đa năm mảnh ván nổi mỗi xác tàu. Cột buồm nghiêng, trục buồm xoay khi gặp nước. Bóng và gợn nước đi theo vị trí thực. Hiệu ứng chỉ để hiển thị và kết thúc cùng xác tàu.
- tools/fracture310.gd kiểm tra 48 tình huống trên 12 mẫu tàu, hai kiểu gãy và hai thời điểm nổ. Độ lệch ngang ở điểm nối dưới 0,001 đơn vị trong hệ tọa độ tàu. Đã kiểm tra số mảnh nổi, bóng, thời điểm dọn mảnh và cảnh kết thúc trận trùm. Các bài thử đều đạt trong dự án và gói PCK Windows.
- Đã thử 128 tàu thường, 12 tinh anh và 12 trùm. Thời lượng ghi nhận lần lượt là 8,42–12,98, 11,18–14,65 và 12,03–16,24 giây. Khoảng cấu hình là 8,4–13, 10–15 và 12–17 giây. Hiệu ứng dùng bộ số ngẫu nhiên độc lập, kết quả có thể lặp lại khi phát lại đúng cùng tình huống.
- Đã chạy qa, steady37, ordnance38, battery36, desktop_test, action39, sea35, coast34, chart34, squall33, flight40, fleet34 và fracture310. Clip preview43 bố trí hai cảnh, tốc độ 1×. Ảnh PNG lấy từ khung 274 của cảnh đầu.
- APK mã 20 ký debug v2/v3. Đã cài và chạy màn tập lái trên giả lập Android 35 x86_64, GPU host, 936 × 432. Giả lập còn khựng khi khởi động và vào giao tranh. Chưa thử trên điện thoại ARM.

## 4.4.0 • 26/12/2026

- Đạn pháo thường kết thúc tại va chạm đầu tiên hoặc khi chạm biển. Kiểm tra điểm chạm ở 30 và 60 FPS, chướng ngại vật và độ tản đạn. Dự án Godot và PCK Windows cho kết quả giống nhau với tools/plunge44.gd. Trong 960 phát có 59 lần chạm phần buồm và dây. Mỗi ô dưới đây ghi số viên trượt trong 120 phát thử ở luồng nước trống.

| Mục tiêu | 4 | 8 | 14 | 17,5 |
| --- | --- | --- | --- | --- |
| Đứng yên | 0 | 5 | 8 | 28 |
| Đổi hướng né | 0 | 15 | 61 | 82 |

- Đã chạy qa, steady37, ordnance38, battery36, desktop_test, action39, sea35, coast34, chart34, squall33, flight40, fleet34, fracture310 và plunge44. Không ghi nhận lỗi trong lần chạy cuối. Kiểm tra 48 cảnh gãy trên 12 mẫu tàu. Thời gian chìm trong mẫu ngẫu nhiên là 8,42–12,98 giây trên tàu thường, 11,18–14,65 giây trên tàu tinh anh và 12,03–16,24 giây trên trùm.
- Tải tổng hợp tools/load33.gd ở 1920 × 1080 trên RTX 5070 Ti, 40 địch và 112 viên đạn. Phân vị 95 của thời gian khung hình đạt 11,57 ms ở mức thấp và 12,20 ms ở mức cao nhất trong lúc máy còn ghi hình. Chưa đo trên điện thoại thật.
- Clip minh họa 53 giây, 2560 × 1440, 60 FPS, 1×. Dùng tools/preview44.gd để bố trí vị trí, máu, thời tiết và các tình huống. Đã đối chiếu các khung hình khi bắn xuống biển, tàu né, gãy ba, gãy đôi và gặp Cá Mập Khổng Lồ. Âm thanh trung bình −22,9 dB, đỉnh −1,4 dB. Chưa nghe trên loa điện thoại.
- APK mã 21 ký debug v2/v3. Cài và mở màn tập lái, thử thao tác cảm ứng và giao tranh trên giả lập Android 35 x86_64, GPU host, 936 × 432. Lần chạy đầu đợi khoảng 17,5 giây, khi bắt đầu giao tranh có khựng khoảng 1,6 giây trong lúc máy đang ghi hình. Chưa kiểm tra điện thoại ARM.


## 4.5.0 • 26/12/2026

- Sửa lỗi tính lại hướng và vị trí ngẫu nhiên của hạt nổ theo tâm đám khí đang trôi. Vị trí ban đầu, hướng và gió được lưu khi châm ngòi. Lửa và muội khói cùng dùng một khối khí thay đổi liên tục theo thời gian. Tia nóng, tàn lửa và mảnh gỗ chuyển động riêng. Độ sâu của mô hình giới hạn phần nhìn thấy của thể tích. Đây là hiệu ứng cách điệu.
- Đối chiếu cách tách lớp khói và lửa trong [Battlefront II](https://simonschreibt.de/gat/battlefront-ii-layered-explosion/), [chia sẻ kỹ thuật của đội VFX](https://forums.ea.com/discussions/star-wars-battlefront-2-en/community-transmission-%E2%80%94-visual-effects-in-star-wars-battlefront-ii/10817132) và [góc va chạm trong World of Warships](https://worldofwarships.com/en/news/general-news/updated-visual-effects-review/). Không dùng tài nguyên từ các game này.
- Cự ly 4 đơn vị từ nòng, độ vồng trên đường nối hai đầu của pháo mạn giảm từ 0,232 xuống 0,064 và Bão pháo từ 4,1 xuống 0,168. Ở 18 đơn vị, các giá trị mới là 3,06 và 3,402. Đường tên cũng hạ ở gần. Tốc độ pháo mạn 13,5 và thời gian bay Bão pháo 0,82 giây được giữ nguyên.
- tools/ignition45.gd thử tính ổn định của hạt ở 30 và 60 Hz, 8 khoảng cách và 160 phát gần. tools/flight40.gd dùng hạt giống cố định và luồng trống để kiểm tra vệt của một viên trúng. Thử nghiệm độ tản đạn, chướng ngại và điểm rơi nằm trong tools/plunge44.gd. Trong 120 phát mỗi cự ly 4, 8, 14 và 17,5, số lần hụt khi đứng yên là 0, 0, 4 và 27. Khi đổi hướng là 0, 11, 56 và 90. Ghi nhận 30 lần chạm phần buồm và dây trong 960 viên.
- Đã chạy ignition45, flight40, plunge44, action39, desktop_test, ordnance38, battery36, fleet34, steady37, fracture310, qa và sea35. Chạy lại ignition45, flight40, plunge44 và fracture310 với PCK Windows. Tải tổng hợp 1080p trên RTX 5070 Ti với 40 tàu địch, 112 viên đạn và nhiều vụ nổ có phân vị 95 thời gian khung hình là 11,70 ms ở mức thấp và 10,33 ms ở mức tối đa. Một lần đo khi máy đang ghi hình, không dùng để xếp hạng các mức đồ họa.
- Đối chiếu khung hình 14,5–18,5 giây trên clip 1× dàn cảnh trong game 2560 × 1440, 60 FPS. Trong khoảng 16,5–17 giây, tỷ lệ điểm ảnh biến đổi mạnh trung bình mỗi khung giảm từ 1,42% xuống 0,44% trên vùng tàu 800 × 640 ở (1410, 360), thu về 400 × 320, ngưỡng chênh tuyệt đối trung bình RGB trên 50/255. Chỉ dùng để đối chiếu hình ảnh hai cảnh có chuyển động khác nhau, không phải phép đo FPS.
- APK ký debug v2/v3 mã 22 đã cài đặt và thử giao tranh trên giả lập Android 35 x86_64 ở 936 × 432. Chưa thử trên điện thoại ARM.


## 4.6.0 • 26/12/2026

- Godot 4.7.2, OpenGL Compatibility, Windows 64 bit và Android. Dùng Blender 4.5 để dựng cụm phụ kiện, thủy thủ và 8 cụm địa hình theo hải vực. Lưới đã chuyển thành .res bằng bake.gd. Không cần cài Blender để chạy game. Hai bộ minh họa mới cho 16 thẻ và 8 vùng được tạo bằng ImageGen. Ba mẫu âm thanh mới do Sound tạo cho trận đông tàu, buồm và thân tàu, chiến thắng.
- Đã chạy 17 bài thử desktop_test, display32, fleet34, action39, flight40, plunge44, ignition45, steady37, ordnance38, battery36, sea35, coast34, chart34, squall33, fracture310, qa và harbor46. Đã chạy lại harbor46, ignition45, flight40 và plunge44 với PCK Windows. Tất cả đều báo 0 lỗi. Đã kiểm tra các màn hình bằng 36 ảnh thử. Thử 48 lần vỡ tàu. Thử nghiệm tản đạn trên 120 lần mỗi tình huống cho số lần hụt giống 4.5. Mỗi bài sử dụng hồ sơ tạm.
- Bài harbor46 kiểm tra xoay, giới hạn thu phóng, xem trước bậc 3 của 8 tàu mà không thay dữ liệu đã mua, bắn thử không lặp trong lúc nạp, ẩn giao diện và chuyển sang chọn thẻ, tính lượng sát thương, nhạc chiến đấu và về cảng. Bài qa kiểm tra các mốc trùm và vòng vô tận bằng mô phỏng, không thay thế việc chơi thủ công đủ 80 màn.
- Tải tổng hợp load33 ở 1920 × 1080 với RTX 5070 Ti, 40 tàu, 112 viên đạn, mưa và lốc. Thời gian khung hình trung vị và phân vị 95 lần lượt là 11,26 và 13,45 ms ở mức thấp, 13,43 và 15,44 ms ở mức tối đa. Một lần đo lúc có tác vụ khác đang chạy. Kết quả không đại diện máy yếu hoặc di động.
- Quay phim 1× trong game với kịch bản preview46.gd. 3361 khung, 60 FPS, 1920 × 1080. Hai cảnh vỡ tàu kiểm tra 13 giây mô phỏng mỗi cảnh trong 780 bước. Clip đặt sẵn vị trí, máu, hướng lái và thời tiết. Kiểm tra hình ảnh sau mã hóa H.264 và âm thanh AAC.
- APK mã 23 ký debug v2/v3. Trên máy ảo Android 15 x86_64 dùng GPU host, đã cài thử ở 936 × 432, mở trận và bật hải đồ. Khi khởi động nguội mất nhiều thời gian để nạp, đã thêm màn hình chờ. Chưa đo trên ARM thật. Windows chưa ký phát hành. Chuyển động thủy thủ là hoạt cảnh, không có AI riêng từng người. Các trùm dùng chung nhạc trùm.


## 4.7.0 • 26/12/2026

- Dựng lại phần đầu, giác hút, xúc tu và thủy lôi trong Blender. Mỗi xúc tu có 24 đoạn với chiều dài cố định. Chuyển động do Godot tính theo từng đoạn, shader đặt các đỉnh dọc đường cong. Sóng, bóng, nhịp thở, chớp mắt, quật, rút lui và chìm theo diễn biến trận. Xúc tu đánh xa trồi từ dưới nước, không nối với mô hình đầu trên mặt biển. Hai xúc tu canh gác có thể bị hạ. Đòn quật lệch 127 ms giữa các vị trí, không còn đồng loạt.
- Gỡ vòng dự báo khỏi HUD kể cả hải pháo, vùng sát thương, xoáy địch, điểm yếu và Bão pháo. Dấu ngắm tay là một hình thoi nhỏ. Sóng thực sự sau va chạm, biểu tượng kho báu, hải đồ và thông tin thời gian của đoàn tàu vẫn hoạt động.
- Thủy thủ trên boong tự chọn tác vụ dựa trên thời gian khai hỏa từng nòng, vị trí cháy, tốc độ và va chạm. Hoạt động này không chi phối chỉ số chiến đấu. Tám đoạn nhạc trùm không lời mới được tạo bằng Sound, cân mức âm lượng và nối vòng bằng chuyển âm chồng lấn.
- 18 bộ thử đã chạy trong quá trình làm 4.7, gồm desktop_test, display32, fleet34, action39, flight40, plunge44, ignition45, steady37, ordnance38, battery36, sea35, coast34, chart34, squall33, fracture310, qa, harbor46 và kraken47. PCK Windows được thử lại với kraken47, harbor46, ignition45, flight40 và plunge44. Không có ca thất bại. Bài kraken47 thử hai mức chất lượng, kiểm tra từng xúc tu chuyển động, sai số chiều dài đoạn dưới 0,000001 đơn vị, chạm mặt nước theo thời gian gây sát thương, chìm và dọn mô hình, đổi nhạc và hành động thủy thủ.
- Cảnh trong clip sử dụng hồ sơ thử, cho sẵn pha cuối, chỉ số, thời tiết, hướng lái và đòn kết liễu ở giây 16,3. Quay 1321 khung hình ở 60 FPS, 1920 × 1080. Mỗi bước là 1/60 giây, không tua nhanh. Thu-Kraken.cmd trên Windows cho phép điều khiển thật từ pha 1, không dùng bộ nhớ lưu của người chơi.
- Android 15, x86_64, GPU máy chủ, 936 × 432. Thử cảnh vào trận và giao chiến bằng APK kiểm tra đặt điểm bắt đầu ngay tại Kraken. Gói cài đặt thông thường mở theo tiến độ. Có thời gian chờ biên dịch shader lần đầu trên giả lập. Chưa có phép đo trên máy ARM thật.


## 4.8 · Kiểm tra hiệu năng, điều khiển và tiến độ

- Bài load33, 1920 × 1080, OpenGL, RTX 5070 Ti, tắt giới hạn FPS. 40 tàu, 112 viên đạn, hai lốc, mưa, hiệu ứng va chạm, cùng thiết lập trước và sau. Mỗi mức lấy 179 mẫu sau 36 khung khởi động. Mức Thấp P50/P95 từ 13,20/16,37 xuống 11,10/12,94 ms. Tối đa từ 13,46/16,34 xuống 11,28/13,69 ms. Bộ nhớ tĩnh Godot ở vòng 10 và 55 lần lượt 57,17 và 57,32 MiB. Kết quả của một cặp lần chạy trên máy phát triển, có thể thay đổi theo tải nền.
- Bài pose48, 10 lượt × 200 tư thế ở cảnh giới thiệu, headless. Trung vị từ 522,5 xuống 203,8 µs/tư thế. Bài kraken47 kiểm tra độ dài đoạn, dấu tiếp nước, chuyển động và chìm, sai số đoạn tối đa đo được dưới 0,000001.
- 18 bộ thử của 4.7 và controls48 đều qua. PCK chạy lại controls48, kraken47, harbor46, ignition45, flight40 và plunge44. controls48 dùng sự kiện tổng hợp, kiểm tra hủy ngắm, ngắm khi tàu đổi vị trí, tay cầm thứ hai, ngắt kết nối, xưởng tàu, giới hạn tự đổi độ phân giải, tệp ghi dở, mua đồ tối đa và lượt rút cuối. Chỉ số đầu vào tính từ sự kiện Godot đến frame_post_draw, chưa tính thiết bị và màn hình.
- balance48.csv tổng hợp bốn nhóm 20 ải, trang bị ấn định theo chương. bosses48.csv bổ sung tám ải cuối chương trên mỗi mức Khó và Ác mộng. Bot được đọc dữ liệu vùng nguy hiểm trong hai bài chuẩn này. Kết quả 80/80 và 16/16.
- before48.csv và campaign48.csv theo dõi tài khoản mới sau tập lái. Bot dùng Hải Ưng, chiến thuật 0, seed 8548, bước 0,1 giây, không đọc vùng dự báo, chỉ chi vàng có trong ví. Bỏ qua thời gian chọn thẻ và đi cảng. Không rút thẻ thủy thủ, không thu vàng theo giờ, không chi kim cương. Hai lượt đạt 80/80, lần sau có 47.526 giây chiến đấu mô phỏng. Bậc 5 của Hải Ưng chuyển từ 1-5 đến 3-2. Chín nhà đầu đạt tổng cấp 45 từ 2-3 chuyển đến 5-7. Tổng chi 48.410 lên 190.150. Vàng dư sau 8-10 từ 322.357 còn 163.504, còn đủ để đầu tư các thân tàu và đội khác. Đã đối chiếu số dư từng màn. Bot thắng rất đều và cuối trận thường còn nhiều máu. Cần người chơi thật để kết luận về độ khó và thời lượng. Không tăng sát thương địch dựa trên một chiến thuật tự động.
- APK 4.8.0 mã 25, chữ ký thử v2/v3, arm64-v8a, armeabi-v7a và x86_64. Android 15 giả lập x86_64, GPU máy chủ 936 × 432. Kiểm tra lái, tạm dừng, bỏ qua tập lái, về cảng, thiết lập, đo khung hình, chiến đấu, cài đè và tiếp tục trận 1-1 đã lưu ở giây 17. Có cảnh báo nạp bộ nhớ đệm shader sau cài đè, Godot biên dịch lại và đi tiếp. Không suy ra hiệu năng điện thoại từ giả lập.
- Clip 1.921 khung 1080p, 60 FPS. Hai cảnh dàn dựng theo preview48, giữ nhịp 1×. Windows chưa ký thương mại. Các giới hạn phần cứng và thử nghiệm người chơi ghi trong todo.md.


## 4.9 · Chơi thử, hiệu năng và chiến dịch

- Hai chiến thuật, các ải 1-10, 3-10, 5-10, 7-10, 8-10 ở ba độ khó. Mỗi cấu hình gồm 30 lượt, trang bị theo chương, cầm lái cập nhật 0,6 giây/lần, xét Bão pháo 2,1 giây/lần, không đọc vùng sắp trúng đòn. before49.csv là mốc 4.8, after49.csv là lần thử đầu và test49.csv là bản 4.9 sau khi điều chỉnh đội hình. Với bản cuối, Thường và Khó đều thắng 10/10, Ác mộng thắng 8/10. Hai trận thua ở 7-10 và 8-10 với chiến thuật 1. Trên tám trận chương 3 trở đi ở Thường, trung bình HP thấp nhất từ 93,4% còn 91,7%. Chưa đủ dữ liệu để kết luận về người chơi thật.
- campaign49.csv chạy bot từ tiền khởi hành đến thắng 80/80 màn, 47.740 giây mô phỏng, không hồi sinh, còn 164.771 vàng. Đã kiểm tra số dư giữa từng màn. Đây là chiến thuật tối ưu tự động, có thể tích nhiều vàng vào cuối chiến dịch.
- Thử tải trên Windows bằng trial49 với đối số probe ở 1280 × 720, mức Cao, giới hạn 60 FPS, RTX 5070 Ti. Cảnh đầu trung bình 60,0 FPS, P95 16,85 ms. Cảnh bão 57,9 FPS, P95 16,80 ms. GPU trung vị 1,09 và 1,12 ms. Có một khung trên 50 ms trong cảnh bão, trong lúc chạy có chụp ảnh. Các sự kiện phím được tạo bằng kịch bản. Kiểm tra hủy, trở về, tách dữ liệu thuyền trưởng và cơ chế hồi phục sau đóng băng. Không dùng kết quả chạy nhanh không có probe để suy ra FPS.
- light49 so sánh cùng một góc máy, lấy mẫu 160 × 90. Độ sáng RGB trung bình khi không có chớp là 0,1105. Cùng cảnh sét và trúng đạn là 0,3008 khi bật Chớp sáng và 0,1105 khi tắt. Chỉ kiểm tra hiệu ứng, không đánh giá y khoa hay chứng nhận an toàn.
- Xác minh 21 bộ thử trong dự án gồm 19 bộ từ 4.8 và trial49, light49. Clip 32 giây 1×, 1.921 khung hình, 1080p60, hai cảnh dàn dựng với preview48.gd trên mã 4.9.


- Bản PCK Windows 4.9 đã qua trial49, light49, controls48, kraken47, harbor46, ignition45, flight40 và plunge44. APK 4.9.0 mã 26 đã xác minh chữ ký thử v2 và v3. Trên Android 15 giả lập x86_64 dùng GPU máy chủ, 936 × 432, mức Cao và Tự chỉnh độ phân giải, Chớp sáng tắt. Sau cài đè, Godot báo biên dịch lại shader. Bài thử đầu ghi riêng 38,86 giây chuẩn bị, sau đó còn khựng trong cảnh đầu, chỉ đạt 5,2 FPS và cảnh bão 35,6 FPS. Chạy lại với tài nguyên đã nạp đạt 58,6 và 45,7 FPS, P95 22,0 và 27,7 ms. Ba lần chạm tự động, trung vị từ nhận đến vẽ là 14,7 ms. Trình giả lập không trả thời gian GPU đáng tin cậy nên bỏ truy vấn đó. Đã thoát về cảng và lái thuyền gỗ tại 1-1, không mang trạng thái bài thử sang chiến dịch.
- Công cụ release49.ps1 đã thử nhánh thiếu chứng thư và khóa. Đã xác nhận dừng trước khi xuất. Nhánh ký thương mại chưa được chạy.


## 5.0 · Kiểm tra chiến dịch, hình ảnh và kết nối

- campaign50.csv ghép nhật ký 80 trận và sổ vàng theo mã ải. Bot thắng 80/80 ở mức Thường trong 47.749 giây mô phỏng, không hồi sinh. Kiểm tra số dư giữa mọi trận và công thức vàng đầu trận trừ chi phí cộng thưởng. Kết thúc với 159.265 vàng. Bot không mua ba công trình trang trí mới. Nếu mua cả ba sau trận cuối, số dư tính toán là 31.265 vàng.
- fleet50.csv gồm 30 trận ở 1-10, 3-10, 5-10, 7-10, 8-10 với hai cách lái và ba mức. Thường thắng 10/10, Khó thắng 10/10, Ác mộng thắng 8/10. So với test49.csv, trung bình phần trăm máu thấp nhất trong tám trận từ 3-10 giảm từ 91,74 xuống 86,67 trên Thường nhưng tăng từ 59,83 lên 72,53 trên Khó. Trên Ác mộng là 8,46 và 8,50. Chưa đủ bằng chứng rằng tất cả mức đã khó hơn. Trang bị tốt vẫn có thể vượt hầu hết màn.
- sea50 kiểm tra đội hình, rút lui, rách buồm, dây đứt, ngập nước, tám chuyển pha, tải lửa, lốc và khoảng hở tuyến thương thuyền qua 12 bản đồ. Khi thử steady37 lần đầu, tàu bị tụt ngay sau va chạm. Đã đổi sang lún dần theo thời gian. Chạy lại qua cả hai cấu hình chuyển cảnh. Không thêm rung máy.
- load33 ở 1920 × 1080, NVIDIA RTX 5070 Ti, không giới hạn FPS, 40 tàu, 112 đạn, hai lốc. Mức 0 có P50 6,60 ms và P95 9,20 ms. Mức 3 có P50 7,60 ms và P95 9,72 ms. Đo trong dự án trước khi điều chỉnh cuối cho tuyến tàu buôn, nhãn sát thương và bộ đếm thời gian chuẩn bị.
- Bản Windows PCK đã qua trial49, light49, sea50, controls48, kraken47, harbor46, ignition45, flight40, plunge44, online50. Lần đầu phát hiện tình huống không có tuyến tàu buôn và mất tiêu điểm cửa sổ làm dừng bài đo ánh sáng. Đã mở rộng tìm tuyến và khôi phục trạng thái chơi của bài thử trước khi đo. Độ sáng trung bình lấy mẫu lần cuối là 0,1114 khi không có chớp, 0,1114 khi tắt tùy chọn và 0,3015 khi bật. Không dùng phép đo này làm chứng nhận y khoa.
- harbor_test.py khởi động máy chủ SQLite tạm, chạy online50.gd trong Godot. Kiểm tra hai hồ sơ, hai thiết bị, bản sau trận, bản có vật phẩm sai, sao lưu vào đĩa trước xác nhận thay dữ liệu, mã ghép một lần, khóa bị thu hồi, từ chối phiên bản cũ, lập bang, gia nhập, rời bang và thứ hạng. Chưa thử dịch vụ trên Internet. Xếp hạng dựa vào dữ liệu người chơi gửi lên.
- Android 15 giả lập x86_64, đồ họa máy chủ, 936 × 432, mức Cao, tự chỉnh, tắt Chớp sáng. Lần đầu với ứng viên 5.0 trong quá trình chỉnh sửa, cảnh đầu mất 11,58 giây chuẩn bị và đạt 18,1 FPS, cảnh bão 40,0 FPS. Chạy bản cuối sau khi cài đè, log Godot có cảnh báo nạp cache shader và biên dịch lại. Đồng hồ mới tính từ trước khi tạo cảnh. Hai cảnh chuẩn bị tổng cộng 4,71 giây, đạt 60,0 và 54,5 FPS với P95 21,0 và 22,8 ms. Ba lần chạm tự động, P50 17,75 ms từ xử lý đến vẽ. Chạy tiếp cùng bản chuẩn bị 0,26 giây, đạt 60,0 và 51,7 FPS với P95 21,9 và 25,8 ms. GPU không có số đo. Chưa thử cài mới trên ARM thật. Không suy rộng các kết quả này sang điện thoại.
- APK 5.0.0 mã 27 cho arm64-v8a, armeabi-v7a, x86_64. Xác minh chữ ký thử v2 và v3, quyền mạng. Android giả lập tạo và đưa hồ sơ lên dịch vụ nội bộ qua adb reverse. Sau cài đè, kiểm tra báo lỗi khi mất đường kết nối, nối lại và tải về thành công, thoát thử tải rồi vào 1-1. Không gửi dữ liệu ra máy chủ công cộng.
- release49.ps1 kiểm tra thấy thiếu chứng thư Windows và thông tin khóa phát hành Android. Không ký thương mại. Chưa đánh giá bằng người chơi, tay cầm vật lý hoặc PC yếu.

- Clip minh họa dùng preview50.gd trong bản sao của dự án v5.0 ở chế độ Movie Maker 60 FPS. 2.341 khung hình, 39,02 giây, 1920 × 1080. Có dàn cảnh và đặt sẵn đòn kết liễu. Đã xem ảnh mẫu qua các cảnh cảng, pháo, lốc, Kraken, chìm và mở Vô tận. Âm lượng trung bình −20 dB, đỉnh −3 dB.

## 5.1 · Tốc độ đại bác và tên

- velocity51.gd dùng tàu cấp 4 bắn ngang mạn vào tàu đứng yên ở cự ly 5, 10, 14. Kiểm tra ở 30, 60 và 120 bước mỗi giây, kể cả tốc độ của tên và pháo tàu địch. Ở 60 bước, trung bình từ nòng đến lúc trúng là 0,24 / 0,56 / 0,81 giây cho pháo và 0,27 / 0,55 / 0,78 giây cho tên. Vị trí nòng và cung thủ khác nhau. Các số đo trùng bản thử B. Clip thử 12 giây gồm ba cảnh dàn sẵn ở 1080p60, tốc độ 1×.
- battery36 kiểm tra 9 loại tàu cấp 1 và 3, số đại bác và cung thủ, vận tốc từng viên, tải lại trận, thời gian nạp, kích thước loạt, sát thương tương đối và dọn vệt khí. plunge44 kiểm tra 960 phát. Ở cự ly 17,5, có 36/120 viên hụt khi mục tiêu đứng yên và 80/120 viên hụt khi mục tiêu bắt đầu né sau 0,4 giây. Ở cự ly 4 cả hai trường hợp đều trúng 120/120.
- Đã chạy lại các bộ thử trong dự án gồm velocity51, battery36, plunge44, fleet34, flight40, steady37, ignition45, fracture310, ordnance38, qa, sea50, controls48, kraken47. PCK Windows đã qua velocity51, battery36, fleet34, steady37, fracture310, ignition45, flight40, plunge44 và online50.
- Android 5.1.0 mã 28 có arm64-v8a, armeabi-v7a và x86_64. Chữ ký debug v2/v3. Bản Windows chưa ký phát hành.

- Trên Android 15 giả lập x86_64, tiến trình lần mở đầu bị dừng bằng SIGKILL, chưa xác định nguyên nhân. Mở lại thành công, gỡ và cài sạch trên máy ảo thử cũng vào được hướng dẫn và thử đánh tàu. Chưa thử trên điện thoại ARM.

## 5.2 · Tàu vào trận và giao diện hải đồ

- Godot 4.7.2. Bài approach52.gd kiểm tra 4.320 vị trí trên sáu bản đồ, bốn tỷ lệ khung nhìn, ba mức zoom và năm vị trí tàu chính. Đạt kiểm tra khoảng cách tới khung hình và đảo. Có kiểm tra riêng cho đổi hướng của Vua Hải Tặc, truy đuổi và tàu vàng. Đây là mẫu hữu hạn. Chưa kiểm chứng mọi đường di chuyển sát góc bản đồ.
- qa.gd, desktop_test.gd, fleet34, kraken47 đạt. Với gói PCK Windows, approach52, controls48, velocity51 và steady37 đạt. Kiểm tra hiển thị cần OpenGL thật. Ở chế độ headless, steady37 đọc sai kích thước MultiMesh và controls48 không nhận thời gian vẽ. Đã chạy lại với trình kết xuất OpenGL, sửa khâu dừng âm thanh và dọn lớp kiểm thử rồi xác nhận lại. online50 qua máy chủ tạm trên loopback.
- Chạy campaign48 với nơi ghi tạm và hạt 8548, Thường. 80/80 thắng, không thua, còn 154.709 vàng. Tàu xuất phát xa hơn có thể giảm số lần hạ và thu nhập. Chưa thể kết luận về cân bằng từ một lượt.
- Cảnh quay 10 giây, 600 khung hình 1280×720 ở 60 Hz, tắt âm, tốc độ 1×. Cảnh thử cho tàu tới từ ba hướng với lịch dàn sẵn, dùng cùng hàm deploy và chiến đấu của bản 5.2. Ảnh giao diện lấy từ hồ sơ thử.
- APK 5.2.0 mã 29 ký debug v2/v3. Trên bản sao giả lập tạm Android 15 x86_64 đã mở hướng dẫn, dùng nút quay lại, bỏ qua hướng dẫn, về cảng, chọn Hải trình, vào ải 1-1, thao tác kéo và thấy tàu bắn. Phản hồi chậm rõ trên máy ảo. Chưa đo FPS trên máy ARM.

