# Pirate Fury: Ship Battle · Kế hoạch bản mobile

Căn cứ [tài liệu thiết kế do Quốc chốt ngày 31/12/2026](<Pirate Fury Ship Battle – hướng thiết kế bản mobile.md>). Mỗi mốc kết thúc bằng một bản có thể chơi, kết quả đo và quyết định có tiếp tục hay điều chỉnh. Các con số cân bằng là giả thuyết.

**Bản hiện tại · 0.4.0** — [Bảng đối chiếu nội dung, điều khiển xưởng tàu và kiểm thử](CONTENT-0.4.0.md). Chiến dịch hiện có 20 tàu, 80 ải, 8 trùm, 15 vũ khí độc nhất và hoạt động sau Leviathan. Các mốc 0.1–0.3 bên dưới lưu thông tin các lần bàn giao trước. Thử nghiệm với người thật, đo trên ARM và dịch vụ phát hành vẫn đang mở.

## P0 · Kiểm chứng người chơi có muốn ra khơi lần nữa

| Đợt | Đầu ra | Kiểm tra khi bàn giao |
| --- | --- | --- |
| P0.0 | Đối chiếu Pirate Twist, tên và dự án Godot dọc | Chơi đối chiếu cách xoay mạn, nhịp rơi đồ, cảm giác nhìn trước hướng lái. Hiện mới đọc [mô tả Steam](https://store.steampowered.com/app/4785950/Pirate_Twist/), chưa chơi trực tiếp. |
| P0.1 | Cảng một tay, Thuyền Gỗ và Hải Ưng | Mỗi tàu nhớ riêng mạn trái, phải và vũ khí độc nhất. Đổi tàu rồi khởi động lại vẫn đúng. |
| P0.2 | Pháo, cung, ba động tác và Bão pháo | Bốn pháo khác nhịp, tầm và đường bay. Chỉ lướt đạn và khép vòng nạp chiêu. Đổi tay, chạm kép, nhìn được địch ngoài màn. |
| P0.3 | Cướp đồ liên tục, hai luồng, hành trình 180 giây | Hạ tàu rơi kiện không hết hạn. Đi qua lấy, cấp tạm không vượt 3. Thua giữ bản vẽ. Chọn luồng khi đang lái. Không bật chọn thẻ. |
| P0.4 | Chuyến ba chặng và Vua Hải Tặc | Có sơ hở để lách, né và vây. Thử mốc trùm khoảng phút 4, đo kết thúc thực tế so với mục tiêu 5–6 phút. |
| P0.5 | Thử nghiệm 5–10 người | Đo số người tự bấm ra khơi lần nữa, phân biệt với bấm lại theo yêu cầu. Chỉ qua khi hơn một nửa tự chơi ván tiếp. |

Phạm vi thử mở sẵn hai tàu, bốn pháo, Vòi dầu cháy và Bình sương giá. Dùng hai chuyến mẫu để vào thử trùm ngay. Giữ nội dung 5.2 trong mã nguồn để đối chiếu, dùng hồ sơ riêng. Không đưa bộ thẻ, hệ thủy thủ, di vật, lò rèn, gacha, bảng xếp hạng hay thanh năng lượng vào luồng mới.

## Các mốc tiếp theo

| Mốc | Phạm vi | Điều kiện chuyển mốc |
| --- | --- | --- |
| P1 · Một hải vực hoàn chỉnh | Vịnh San Hô, 9 ải thường và 1 ải trùm. Khóa lại thứ tự nhận đồ, Sổ chiến tích, gợi ý sau hai trận thua. Súng địch lắp sau 1 giây, biến cố từng chặng, trùm mất đòn khi vỡ bộ phận. | Chơi từ hồ sơ mới trên điện thoại ARM, kiểm tra vùng khuyết màn hình, hiệu năng khi đông tàu, lưu và mở lại, người chơi hiểu cách săn bản vẽ. |
| P2 · Phát hành thử | Thử thách ngày chuẩn hóa, hoàn thiện nâng phẩm, kho chung và lắp theo loại ô. Đo D1, D7 và tỷ lệ xem quảng cáo tự nguyện. Giới hạn 3 lượt thưởng và 2 rương riêng mỗi ngày. | Xong thử consent, giới hạn lượt, đo trên thiết bị và cân bằng miễn phí. Mốc tham chiếu trong tài liệu không phải kết quả game. |
| P3 · Cửa hàng | Hồ sơ đám mây, giao dịch qua store, xác thực máy chủ, khôi phục và chống phát thưởng trùng trước khi cho mua Kim cương hoặc skin. | Chạy giao dịch sandbox, mất mạng, đổi máy, hoàn tiền. Không cho vượt trần chương. |
| P4 · Phát hành toàn cầu | Tiếng Anh trước, tiếng Việt dùng “Hải Chiến San Hô: Cướp Biển”. Phụ đề iOS “Cannons, Loot & Boss Fights”. Đủ 80 ải, 8 trùm, 6 tàu ra mắt, 5 tier, Biển Vô Tận và Thử thách ngày. | Kiểm tra tên trên store và nhãn hiệu, điều kiện phát hành theo thị trường, tuổi, quyền riêng tư, ký ứng dụng và kiểm thử nâng phiên bản. |

Sáu tàu ra mắt gồm Thuyền Gỗ, Hải Ưng, Tê Giác, Ong Chúa, Song Kình và Pháo Đài. Phần sau ra mắt gồm các tàu còn lại, Lệnh truy nã, Đại trùm, Mùa biển và thức tỉnh. Chỉ mở xếp hạng khi máy chủ xác minh được trận.

## Cách tổ chức lượt thử P0

Đưa máy ở màn hình cảng. Chỉ nói “Thử dựng tàu và ra khơi”. Để người chơi tự quyết định sau màn kết quả. Ghi thiết bị, tay thuận, thời gian hạ tàu đầu, số kiện, lần lướt và khép vòng, nhánh đã đi, thời gian chạm trùm, thời gian kết thúc, tự chơi tiếp hay không. Sau đó hỏi khẩu nào mạnh lên, thứ gì đi theo về cảng, lúc nào họ mất dấu địch. Ghi riêng mọi trợ giúp. Không gộp bot vào kết quả.

| Người | Thiết bị / tay | Lần đầu hạ / nhặt | Lướt / vòng / nhánh | Gặp trùm / hết ván | Tự chơi tiếp | Ghi chú |
| --- | --- | --- | --- | --- | --- | --- |
| Chưa có người thử | | | | | | |


## Bàn giao P0 · 0.1.0 ngày 31/12/2026

**Trạng thái 0.1.0** — Có bản để đưa người chơi thử. Chưa đủ điều kiện qua P0. Chưa chơi trực tiếp Pirate Twist, chưa có người thử và chưa đo máy ARM thật.

| Mục | Kết quả và phần còn hở |
| --- | --- |
| P0.1 | Cảng dọc, hai tàu, hai mạn và ô độc nhất lưu riêng. Có âm thanh, tay thuận và nâng phẩm chung từ Thường lên Lam. Đuôi của Gỗ và buồm Hải Ưng dùng món cố định. |
| P0.2 | Khép vòng, lướt sát, đổi hướng gấp, Bão pháo, bốn loại pháo, cung thủ tên thường, lửa và băng. Cần đo mức dễ đọc của đạn và địch ngoài màn trên máy thật. |
| P0.3 | Chuyến 180 giây, cờ êm và dữ, tàu vàng mỗi chặng, kiện thường, đổi súng tinh anh và thưởng mang về. Mỗi loại pháo cần 12 bản vẽ để lên Lam. Đây là mức thử. Chưa có tinh chỉnh nòng và ngắm. |
| P0.4 | Vua Hải Tặc đến từ giây 240. Ba ngưỡng máu tắt lần lượt đòn tỏa, quạt và lao đâm, đồng thời rơi kiện. Chưa có vùng va chạm riêng cho từng bộ phận để người chơi chủ động bắn gãy. |
| P0.5 | Chưa có dữ liệu người chơi. Lấy thời điểm hạ và nhặt lần đầu từ màn tạm dừng hoặc kết quả, ghi quyết định chơi lại vào bảng trên. |

### Kiểm thử kỹ thuật

- Godot 4.7.2, công cụ `tools/fury_p0.gd`. Luồng có khiên và sát thương bổ sung để kiểm tra chuyển chặng được tách riêng với hai lượt mô phỏng chiến đấu bình thường.
- Với seed 351, bước mô phỏng 0,1 giây, lái vòng và tự bấm Bão pháo khi đầy, lượt không cộng khiên và không ép sát thương kết thúc ở 311,6 giây với Thuyền Gỗ và 310,9 giây với Hải Ưng khi chạy headless. Đây là thời gian trong game trên một bản đồ. Chưa thể kết luận độ khó từ hai lần này.
- Android API 35 x86_64, màn hình thử 540 × 1110. Đã cài, chọn Hải Ưng, chuyển tay, kéo lái, quan sát tự bắn và kiểm tra lựa chọn sau khi cài đè. Lần đầu hiển thị hiệu ứng bị khựng nhiều giây. Sau đó một số đoạn đông hiệu ứng vẫn chậm. Không suy ra tốc độ máy ARM từ giả lập.
- Windows x64 đã đóng gói. Bản thử dùng hồ sơ riêng, chưa khôi phục trận đang chơi dở.

**Việc kế tiếp trong P0** — Chơi đối chiếu, đo thời gian tải lần đầu và các khung hình chậm lúc bắn, trúng và chìm trên điện thoại thật. Kiểm tra người mới có tìm được cờ, hiểu mạn nào được nâng và nhận ra bản vẽ tích lũy. Ghi lại quyết định tự chơi tiếp của 5–10 người rồi mới chốt có chuyển sang P1 hay sửa lõi.


## P0 · Bản 0.1.1 ngày 31/12/2026

**Mục tiêu** — Giảm khựng khi khai hỏa lần đầu, ngăn bắn nhầm khi lái và lưu lại thông tin cần cho lượt thử với người chơi.

- Cảng có **Nhật ký** lưu tối đa 10 chuyến trên thiết bị. Mỗi dòng trong phiếu quan sát vẫn tương ứng một người, không đếm số chuyến thành số người. Bản ghi tự động phân biệt nút chơi lại và đi qua cảng trong cùng phiên. Việc có được nhắc hay không phải do người quan sát ghi.
- Nhật ký phân biệt chủ động chọn cờ êm với hết giờ tự vào luồng êm. Thời gian giao chiến, FPS, P95 và khung dài nhất loại trừ thời gian tải và tạm dừng. Những lần bấm bỏ chuyến được ghi riêng và không nhận thưởng.
- Nút Bão pháo xử lý lúc nhả tay để phân biệt chạm bắn và kéo lái. Sơ đồ tàu hiển thị đúng loại pháo, vòng hồi và ba cấp tăng theo từng mạn. Tàu tinh anh báo trước khẩu có thể cướp. Cung thủ trên boong, khẩu pháo, vị trí khai hỏa và độ giật nòng theo bộ súng đang dùng.
- Android nạp trước hiệu ứng của đạn, nòng pháo, nước, lửa và mảnh vỡ trước lần lái đầu trong phiên. Bước này không tiến đồng hồ chiến đấu. Các chuyến sau trong cùng phiên bỏ qua bước nạp.

### Số đo và quyết định

Đo bằng bản riêng trên Android API 35 x86_64, giả lập 540 × 1110, Hải Ưng, seed 351, mỗi khung mô phỏng 0,05 giây. Đo khoảng cách giữa khung hình bằng đồng hồ thực. Chỉ dùng các số này để phát hiện khựng. Chúng không dự đoán tốc độ trên điện thoại thật.

| Phép đo | Trước | Thử nạp trước theo nhóm |
| --- | --- | --- |
| 10 khung vào trận đầu, tính cả nạp | 2,73 giây | 20,05 giây |
| 40 khung từ lúc lái | 21,67 giây | 3,37 giây |
| Khung dài nhất trong 40 khung đó | 5.298 ms | 219 ms |
| P95 trong 40 khung đó | 2.669 ms | 149 ms |

Thời gian chờ đã chuyển sang bước chuẩn bị. Các lượt khác có thời gian chờ dao động đáng kể. Bản đóng gói chia nhỏ bước chuẩn bị để thanh tiến độ cập nhật sau từng hiệu ứng. Cần đo bản đóng gói trên ARM trước khi quyết định mức chi tiết hoặc ngân sách thời gian tải.

Đã thử loại bớt các lá bị che trên đảo. Dù cảnh thử còn khoảng 224 nghìn thay vì 283 nghìn tam giác, các lượt dùng bản rút gọn có trung vị 78,6 và 85,5 ms mỗi khung, hai lượt đối chứng là 69,5 và 72,8 ms. Đã bỏ thay đổi và giữ mô hình gốc.

### Cách kiểm tra lại

- Chạy bài thử trong README. Bản này qua 33 kiểm tra headless, bao gồm lưu và đọc lại ba bản ghi với mốc thời gian cụ thể. Có thể chạy thêm với tham số `-- shots` ở chế độ đồ họa sau khi tạo thư mục `tmp/fury`. Kiểm tra đó xác nhận bước chuẩn bị không tạo đạn hay trừ thời gian của người chơi.
- Chạy `powershell -File tools/fury_bench.ps1 -Target apk -Godot <đường-dẫn-Godot>` ở gốc dự án. Tệp đo `tmp/fury/bench.apk` dùng gói riêng `vn.sanho.piratefury.bench`, tự chạy hai lượt rồi thoát. Xem dòng `FURYTEST` trong logcat. Bản đo không dùng hồ sơ người chơi. Chọn `-Target desktop` để kiểm tra bài đo trên Windows.
- **Chưa chuyển P1.** Cần đo trên ARM, đối chiếu trực tiếp Pirate Twist và thử 5–10 người theo tiêu chí ban đầu. Các trận tự động chỉ dùng để phát hiện lỗi.


### Kiểm tra gói 0.1.1

- Bản Windows x64 khởi động được trong kiểm tra headless, ZIP có EXE và PCK. Kiểm tra riêng trên PC dùng cấu hình đồ họa mobile và giới hạn 30 FPS đạt trung vị 33,3 ms trong hai lượt. Đây là máy PC dùng GPU rời.
- Bản Android đã xác minh chữ ký thử nghiệm và chạy trên giả lập. Khi kiểm tra phát hiện lỗi lưu đè nhật ký rỗng. Đã sửa và kiểm tra trên APK mới bằng cách lái thử, bỏ chuyến, buộc dừng ứng dụng, mở lại rồi xem đúng bản ghi trong Nhật ký.
- Trên lượt cài sạch, bước chuẩn bị hiệu ứng mất khoảng 29 giây. Lượt ngắn dùng để kiểm tra lưu dữ liệu ghi nhận 8 FPS, P95 252 ms và khung dài nhất 274 ms. Mẫu này chỉ có hai giây trong game. Hiệu năng trong trận và thời gian vào trận vẫn cần cải thiện. Ưu tiên đo lại bằng bản phát hành trên ARM trước khi thay mức chi tiết.


<a id="coral-020"></a>

## Vịnh San Hô · 0.2.0

Cảng mặc định dùng hồ sơ chiến dịch riêng. Nút **Chơi thử tự do** mở lại hai chuyến P0 cùng dữ liệu cũ. Các mốc trao Liên thanh, Hải Ưng, thưởng phụ và chỉ số dưới đây là lựa chọn thử nghiệm. Đồ chiến dịch có thể đổi tại cảng. Lần đầu nhận Vòi dầu cháy sẽ tự lắp vào ô còn trống.

| Ải | Biến cố theo chặng | Quà lần đầu |
| --- | --- | --- |
| 01 · Cửa vịnh | Cứu hộ → Kho báu | Liên thanh |
| 02 · Bãi cát vàng | Kho báu → Cứu hộ | Hải Ưng |
| 03 · Bến dầu | Đoàn buôn → Kho thuốc súng | Vòi dầu cháy |
| 04 · Đường buôn | Kho báu → Đoàn buôn | 4 bản vẽ Liên thanh |
| 05 · Eo gió | Mắt xoáy → Cứu hộ | 4 bản vẽ Đại bác |
| 06 · Rạn sương | Cứu hộ → Mắt xoáy | Bình sương giá |
| 07 · Hạm đội đỏ | Kho thuốc súng → Đoàn buôn | 6 bản vẽ Đại bác |
| 08 · Lạch ngầm | Mắt xoáy → Kho báu | 6 bản vẽ Liên thanh |
| 09 · Tiền đồn | Đoàn buôn → Mắt xoáy | 8 bản vẽ Đại bác |
| 10 · Vua Hải Tặc | Kho báu → Kho thuốc súng → Đoàn buôn | Neo Vua Hải Tặc |

- Mười tuyến dùng sáu bố cục đảo có sẵn, thay góc, nhịp tiếp viện, biến cố và phân bố bản vẽ. Ải 10 bắt đầu trận trùm sau 240 giây. Va chạm pháo theo trục thân tàu quyết định thứ tự mất đòn. Ba bộ phận có 48, 64 và 48 độ bền. Khi vỡ có nổ, mất dấu bộ phận, tắt đòn và rơi kiện. Chưa tháo từng mảnh khỏi mô hình 3D.
- Hạ trùm lần đầu bằng mỗi thân tàu nhận 5 kim cương, 4 bản vẽ mỗi loại. Sổ chiến tích mở Thủy lôi Mẹ sau 5 vòng, Gương Tiên Cá sau 20 lần lướt sát, Cờ Đầu Lâu sau 3 tàu kho báu. Gợi ý trang bị hiện khi thua liên tiếp hai lần cùng ải.
- Đã hạ hồi máu kiện thường trong chiến dịch từ 11 xuống 4 và áp dụng đúng hệ số sát thương theo ải. Trong lượt headless seed 351, chạy tự động theo vòng với bước 0,1 giây qua cả 10 ải, trùm kết thúc ở 321 giây, còn 160/420 máu. Không dùng lượt có khiên để tính số này.
- Kiểm thử bằng `tools/fury_p0.gd` bao gồm chuyển hồ sơ, khóa ải, hai trận thua, mở đồ, đủ 21 chặng, phần thưởng một lần, tái lập tiến trình từ tệp, ba bộ phận trùm và từng vũ khí mới. Đã thử chuyển hồ sơ, chọn ải, kéo lái và gặp cứu hộ trên giả lập Android API 35. Chưa kiểm tra ARM, chơi đối chiếu trực tiếp hay đạt mốc thử người thật.
- **Tiếp theo về nội dung** — Quần Đảo Hoang, ải 11–20. Bổ sung Tê Giác, truy đuổi và lao đâm, Pháo chùm, Phao mồi, Cột điện, Cá Mập Khổng Lồ và Hàm Cá Mập. Mở tier 2 sau hải vực. Sau đó đến Mắt Bão, ba thân tàu còn lại lúc ra mắt và Súng cối.

### Xác minh gói 0.2.0

- 91 kiểm tra headless và 113 kiểm tra trong lượt chạy đồ họa, gồm lưu ảnh. Cả hai lượt đều qua 10 ải mà không cần chạy lại với khiên.
- Windows x64 đã kiểm tra ZIP và đóng cửa sổ sau khi dừng phát âm thanh. Tham số ép thoát `--quit-after` có thể báo tài nguyên âm thanh còn đang dùng vì bỏ qua thao tác đóng cửa sổ thông thường.
- APK thử nghiệm có chữ ký v2 và v3. Đã cài đè lên bản thử cùng phiên bản và kiểm tra lại nhật ký còn lượt 46 giây ở ải 1. Lượt này ghi nhận 12 FPS, P95 210 ms trên giả lập x86_64. Có cảnh báo phải biên dịch lại shader sau khi cài đè. Đây không phải số đo trên máy ARM.
