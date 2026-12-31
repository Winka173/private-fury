# Kiểm tra theo mốc
- [x] 1. Hồ sơ và kinh tế (logbook.gd). Đọc lại được bản lưu, chỉ mở ải hợp lệ.
- [x] 2. Tài nguyên (tools, art). Bake mô hình và kiểm tra import.
- [x] 3. Trận đấu (sea.gd, combat.gd). Kiểm tra hướng dẫn, chọn bài, trùm, chết và nhận thưởng. Phụ thuộc 1, 2.
- [x] 4. Cảng và HUD (hud.gd). Thao tác được bằng chạm, lưu sau nâng cấp, xem được các bảng. Phụ thuộc 3.
- [x] 5. Tích hợp (qa, test, export). Chạy Godot, chụp màn hình, xác minh APK và gói nguồn. Phụ thuộc 4.


## Bằng chứng bản 2.0
- Godot 4.7.2 với qa.gd đã chạy hướng dẫn, 1-1 và 1-10 theo thời gian mô phỏng đầy đủ. Kiểm tra 80 × 3 lượt khởi tạo ải. Dùng thời gian rút ngắn và khiên cho bài kiểm tra từng trùm.
- Kiểm tra thêm khóa trang bị, chiêu mộ, xây nhà, giới hạn hồi sinh, rương bảo vệ, ghi và nạp lại, thanh toán thưởng, nhảy qua các mốc 5 phút Vô tận tới bản sao. Bản 2.1 bổ sung mô phỏng liên tục một giờ Vô tận, xem verification.md.
- test.gd và showcase.gd kết xuất ảnh 3D. Android 15 x86_64 giả lập đã nhận vuốt, chọn bài, vào cảng, xuất phát, đưa xuống nền và khôi phục sau khi dừng ứng dụng. apksigner xác minh chữ ký v2 và v3.
- Cần thử thêm trên các điện thoại ARM thật và cân bằng dài hạn.


## Mốc 3.0
- [x] Giao diện ưu tiên PC, bàn phím, chuột, điều chỉnh đồ họa, âm thanh và chuyển động.
- [x] Pháo chủ động, liên hạ, thuốc súng, nhịp nghỉ và phản hồi nhiều lớp. Xem feel.md.
- [x] Sáu quái biển mới, tám cảnh trùm, sóng, sét và hiệu ứng âm thanh.
- [x] Kiểm thử chức năng, màn hình, mô phỏng, xuất Windows và Android. Xem verification.md.
- [ ] Thử trên phần cứng ARM thật và phỏng vấn người chơi. Hiện không có thiết bị ARM thật hay người thử trong phiên làm việc.


## 3.1 · Hải trình
- [x] Chiếu sáng theo thời gian trận và tại cảng. Vệt sóng phát quang, hải đăng và cực quang Vô tận.
- [x] Hoạt cảnh tàu chìm, ván trôi giới hạn theo cấu hình. Thêm người khuân hàng, đèn và thuyền qua lại ở cầu tàu.
- [x] Tàu vàng tùy chọn trong đợt phục kích từ 1-2. Không thêm nút, kỹ năng hay tiền tệ.
- [x] Vẽ lại đường đi từ dữ liệu trận trong Nhật ký → Lịch sử, tương thích bản lưu cũ.


## 3.2 · Gió ngoài khơi

- [x] Thêm chi tiết tàu và chuyển động buồm theo gió, hư hại theo máu, lửa và khói trên boong.
- [x] Tám mẫu cổng bến cảng theo chương, san hô, xác thuyền, chim và ba nhóm sinh vật dưới nước.
- [x] Sóng xung kích, chuyển mưa, cảnh kết liễu trùm có thể bỏ qua và mặt biển dịu lại.
- [x] Tay cầm, đổi tám phím chiến đấu, chuyển menu và ba chủ đề nhạc thay đổi theo trận.
- [x] Thử độ phân giải lớn, nạp bản lưu cũ, mô phỏng nhiều chiến thuật, thử tải dựng hình và mô phỏng ba giờ. Chi tiết trong verification.md.
- [ ] Kiểm chứng trên tay cầm vật lý, điện thoại ARM và máy tính cấu hình thấp. Bài thử tay cầm hiện dùng sự kiện mô phỏng.
- [ ] Chơi xuyên chiến dịch với người thật, đánh giá kinh tế và độ dễ đọc khi nhiều hiệu ứng. Chưa chứng nhận an toàn quang cảm.
- [ ] Chữ ký thương mại cho Windows và Android khi có bộ khóa phát hành.


## 3.3 · Lái tàu và giao tranh

- [x] Điều chỉnh độ trễ bánh lái, giới hạn tốc độ quay, độ nghiêng và vệt nước.
- [x] Dựng phễu lốc nhiều lớp, lực hút liên tục và phản ứng mặt nước.
- [x] Xét đường đạn theo mạn tàu, thêm phản lực, mảnh vỡ, nước bắn và âm thanh.
- [x] Kiểm tra tự động, tải đồ họa, nạp bản lưu cũ, thử APK trên giả lập và quay cảnh mẫu.
- [ ] Đo lại độ trễ điều khiển và tải GPU khi hai lốc xuất hiện trên điện thoại ARM thật.

## 3.4 · Hải đồ và vùng biển ngoài

- [x] Tăng chiều rộng bản đồ, sinh thêm quần đảo, cập nhật hải đồ nhỏ và nhật ký hải trình.
- [x] Dựng hình đảo cho hai cỡ hải đồ, ký hiệu hướng lái, trùm, nhiệm vụ, hải pháo, đền, xưởng và núi lửa.
- [x] Tách AI thuyền con, đổi sóng theo tốc độ, điều chỉnh lực bắn, âm thanh và thời gian chìm.
- [x] Thử phá hải pháo, nhận thưởng, lưu và tải lại. Chạy thử thao tác mở rộng bản đồ trên giả lập.
- [ ] Kiểm tra cân bằng sau mở rộng với nhiều người chơi, thử GPU điện thoại và tay cầm vật lý.


## 3.5 · Sóng, cháy và sinh vật biển

- [x] Tách bọt lưu trên nước khỏi sóng áp lực ở mũi tàu. Giữ hướng từng đoạn cũ khi đổi lái.
- [x] Tính bọt theo chỗ mạn chìm xuống, bỏ các cột nước theo lịch. Tách khói khỏi nguồn lửa.
- [x] Điều khiển đàn cá và chim theo gió, tàu và phản ứng trước vụ nổ.
- [x] Kiểm tra thời gian cảnh quay 60 FPS, dọn các ảnh kiểm tra và bản quay cũ.
- [ ] Kiểm tra trên điện thoại ARM thực tế khi nhiều tàu bốc cháy.


## 3.6 · Pháo mạn và cung thủ

- [x] Chọn mục tiêu, số nòng và cung thủ theo thân tàu. Đồng bộ Xưởng tàu, trang bị boong và kiểm tra lưu trận giữa loạt.
- [x] Nhịp pháo, đạn sắt, tên, âm thanh định hướng, phản lực, rung thiết bị và tắt rung riêng.
- [x] Dò va chạm, đổ cột buồm, cháy lan, nổ phụ, vỡ mạn, nhiều kiểu chìm và phản ứng mặt biển.
- [ ] Đo trên máy ARM thật. Yêu cầu thử rung đã hủy từ 3.7.


## 3.7 · Pháo, tên và lửa

- [x] Bỏ rung, khựng thời gian và giật tàu khi bắn hoặc trúng đạn. Giữ sóng tự nhiên và chuyển cảnh trùm.
- [x] Kéo dài thời gian nạp, thu nhỏ nòng pháo, cung, tên và đạn.
- [x] Dựng lửa theo thể tích có kiểm tra chiều sâu với mô hình tàu và môi trường.
- [x] Kiểm tra trên PC và giả lập Android sử dụng GPU host.


## 4.8 · Tổng kết các mục còn mở

- [x] Tối ưu chuyển động tám xúc tu, đo lại cảnh tải nặng, thêm đo khung hình và độ trễ từ sự kiện đến khi engine kết thúc vẽ.
- [x] Điều chỉnh độ phân giải 3D tự động trên Android. Bỏ chớp đỏ toàn màn hình khi tắt Chớp sáng.
- [x] Kiểm tra đổi thiết bị, ngắt kết nối, ngắm khi đang di chuyển và điều khiển Xưởng tàu bằng sự kiện tay cầm mô phỏng.
- [x] Kiểm tra chiến dịch 80 ải với ví dùng xuyên suốt, cân lại chi phí và chống mất tiền khi nâng tối đa. Thử phục hồi tệp lưu.
- [x] Kiểm tra Windows và Android 15 x86_64. Thử cài đè và tiếp tục trận.
- [ ] Cần phần cứng thật để đo GPU và độ trễ trên ARM với hai lốc, nhiều tàu cháy, thử PC cấu hình thấp và tay cầm.
- [ ] Cần người chơi thử chiến dịch và đánh giá độ khó, kinh tế, độ dễ đọc. Chưa có đánh giá chuyên môn về quang cảm.
- [ ] Cần khóa phát hành Android và chứng thư ký mã Windows cho bản thương mại.


## 4.9 · Kiểm tra ở cảng

- [x] Tích hợp bài thử tải vào PC và Android, báo cáo cục bộ và khôi phục đúng hồ sơ.
- [x] Đo 30 trận trước và sau mỗi lần tinh chỉnh, sửa đóng băng liên tiếp và cách đội hình tiếp cận, chạy lại chiến dịch.
- [x] Bổ sung kiểm tra cường độ sáng trên cùng cảnh và giảm quầng chớp khi chọn tắt.
- [x] Kiểm tra công cụ xuất bản khi thiếu thông tin ký phát hành.
- [ ] Vẫn cần máy ARM, PC cấu hình thấp và tay cầm vật lý. Dùng Cảng → Thiết lập → Thử tải. Ghi riêng lần chạy đầu và lần chạy tiếp theo.
- [ ] Vẫn cần phản hồi người chơi thật về độ khó, kinh tế, khả năng đọc đòn và đánh giá chuyên môn về quang cảm.
- [ ] Ký phát hành thương mại cần khóa và chứng thư của nhà phát hành. Bản hiện tại là bản thử.

### Đóng gói bản có chữ ký

Chạy `./tools/release49.ps1 -Godot <đường-dẫn-Godot> -Platform Windows` hoặc `-Platform Android` từ thư mục gốc để kiểm tra đầu vào. Chỉ thêm `-Build` khi muốn xuất có chữ ký vào thư mục mới. Công cụ không gửi tệp ra ngoài.

- Windows cần chứng thư ký mã cùng khóa riêng trong kho My và dấu vân tay tại SANHO_SIGNING_CERT. Công cụ kiểm tra chữ ký Authenticode sau khi ký, hiện chưa cấu hình máy chủ dấu thời gian.
- Android cần ANDROID_HOME, GODOT_ANDROID_KEYSTORE_RELEASE_PATH, GODOT_ANDROID_KEYSTORE_RELEASE_USER, GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD và dấu vân tay chứng thư tại SANHO_ANDROID_CERT_SHA256. Khai báo qua môi trường riêng của máy dựng. Giữ tệp khóa và mật khẩu ngoài mã nguồn.


## 5.0 · Hạm đội, cảng và liên minh

- [x] Phối hợp tàu hộ vệ, chặn đầu, đánh sườn và rút lui. Thử chiến dịch 80 màn và 30 trận theo hai cách lái.
- [x] Vết rách tại điểm va chạm, dây buồm đứt, nước tràn và độ nghiêng tích lũy. Bổ sung tiếng đạn sượt qua, chuyển pha trùm, tàu buôn và xác tàu mắc cạn.
- [x] Cải tiến thẻ kết quả, huy chương, số liệu, nhãn sát thương và lựa chọn xây dựng lớn cuối chiến dịch.
- [x] Giảm tải lửa, thủy thủ ở xa và lốc. Đo và hiển thị thời gian khởi tạo riêng trong Thử tải. GPU có thể biên dịch lại shader trong lần chạy đầu.
- [x] Máy chủ cục bộ cho nhóm riêng. Thử nghiệm ghép máy, sao lưu, từ chối ghi đè phiên bản cũ, bang hội, bảng hạng, hủy liên kết và lưu thiết lập riêng. Hướng dẫn trong online.md.
- [ ] Đo trên thiết bị ARM, máy tính cấu hình thấp và tay cầm thật. Đánh giá với người chơi và chuyên gia quang cảm. Chưa có phần cứng và người tham gia tương ứng.
- [ ] Xuất bản thương mại cần khóa ký. Kết nối qua Internet cần hạ tầng HTTPS do quản trị viên kiểm soát. Nếu mở bảng hạng cho công chúng cần thêm xác minh kết quả. Không chia sẻ máy chủ thử ra Internet.

