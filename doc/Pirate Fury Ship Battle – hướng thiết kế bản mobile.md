# Pirate Fury: Ship Battle – hướng thiết kế bản mobile

Dec 31, 2026 · @Quốc

## Định hướng

Dựng lại game quanh một ý: **dựng con tàu của riêng mình ở cảng, ra khơi phá tàu địch cướp đồ để mạnh thêm**. Đây là giả thuyết, cần chơi thử trước khi làm phần còn lại.

**Tên game đã chốt**

- Tên trên store: **Pirate Fury: Ship Battle** (24/30 ký tự)
- Phụ đề iOS: Cannons, Loot & Boss Fights
- Tên tiếng Việt: Hải Chiến San Hô: Cướp Biển
- Trước khi phát hành: gõ thử tên trên App Store, Google Play, Steam và tra nhãn hiệu (WIPO, USPTO). Mới tra qua web, chưa đảm bảo không trùng.

| Mục | Bản 5.1 | Bản mobile |
| --- | --- | --- |
| Thị trường, nền tảng | Windows, Android, ưu tiên PC | Toàn cầu, mobile trước |
| Cầm máy | Chưa thiết kế riêng cho điện thoại | Dọc, một tay |
| Độ dài ván | 3 đến 10 phút trước trùm | Ải thường 3 phút, ải trùm 5 đến 6 phút |
| Nâng sức trong trận | Dừng chọn thẻ, khoảng 12 giây một lần (mô phỏng) | Nhặt kiện đồ, không dừng trận |
| Kiếm tiền | Chưa có | Quảng cáo có thưởng và cash shop |

## Trái tim: ba động tác lái

Đã có game gần giống, ví dụ Pirate Twist và One More Broadside, cũng lái tàu còn súng tự bắn. Điểm riêng của game này phải là ba động tác của bản 5.1. Súng, tàu và trùm đều xoay quanh chúng.

| Động tác | Được gì | Trùm ép dùng thế nào |
| --- | --- | --- |
| Khép vòng | Kích nổ hiệu ứng trong vòng, nạp Bão pháo | Đàn tàu hộ vệ phải vây mới hạ nhanh |
| Lướt sát đạn | Nạp Bão pháo, cung thủ bắn dồn một loạt | Loạt đạn dày có khe hở |
| Đổi hướng gấp | Né cú lao, lật mạn đang cần bắn | Cú đâm và tia quét báo trước |

## Lõi mới: dựng tàu ở cảng, cướp đồ ngoài khơi

Ở cảng, người chơi chọn tàu, lắp súng vào từng ô và tinh chỉnh. Ra khơi thì dùng đúng bộ đó, pháo tự bắn, người chơi lo lái.

- **Phá tàu:** kiện đồ nổi lên, lướt qua là nhặt, không chìm và không mất.
- **Trong chuyến:** kiện đồ tăng tạm một cấp cho một khẩu, tối đa 3 cấp mỗi khẩu.
- **Về cảng:** mang về Vàng, Bản vẽ và đôi khi một khẩu súng mới.
- **Nguyên tố:** đến từ vũ khí độc nhất và trait của vài tàu. Súng thường khác nhau ở cách bắn.
- **Kết hợp:** vũ khí độc nhất tạo trạng thái, súng thường khai thác. Ví dụ sương băng đóng băng cả cụm, rồi pháo chùm quét cả cụm.
- **Bão pháo:** chỉ nạp bằng lướt sát đạn và khép vòng.

**Không thêm lớp thuyền trưởng:** cá tính nằm ở trait của tàu, để người chơi chỉ phải hiểu một thứ.

**Từ bản 5.1:** giữ cách lái, ba động tác, Bão pháo, 8 trùm và tên 9 thân tàu. Bỏ chọn thẻ, 6 ô trang bị, lò rèn và 24 thủy thủ. 8 di vật cũng bỏ.

## Quyết định trong chuyến

Ải thường có 2 chặng. Ải trùm có 3 chặng rồi tới trùm. Người chơi quyết định bằng cách lái, trận không dừng.

- **Ngã rẽ cuối chặng:** biển chia hai luồng, lái vào luồng nào là chọn luồng đó. Luồng êm ít địch. Luồng dữ có bão hoặc tinh anh, thưởng nhiều hơn.
- **Súng địch:** tinh anh chìm thì rơi nguyên một khẩu. Chạy sát 1 giây để lắp tạm vào ô cùng loại đến hết chuyến.
- **Sự kiện mỗi chặng:** một trong các sự kiện như đoàn buôn có hộ tống, tàu mắc cạn, xoáy nước, tàu kho báu. Ghé hay bỏ qua đều được.

## Vũ khí và tinh chỉnh

Mỗi ô lắp được bất kỳ súng nào đúng loại ô, hai mạn không cần giống nhau.

Bốn loại pháo, khác nhau ở sát thương, nhịp bắn và đường đạn, không có hiệu ứng phụ. Số dưới đây để thử.

| Pháo | Sát thương | Bắn mỗi | Tầm | Cách bắn |
| --- | --- | --- | --- | --- |
| Đại bác | 10 | 3,4 giây | 18 | Một viên thẳng |
| Liên thanh | 3 | 1 giây | 14 | Viên nhỏ, bắn liên tục |
| Pháo chùm | 4 mỗi viên, 5 viên | 3,4 giây | 10 | Tỏa hình quạt, áp sát mới trúng hết |
| Súng cối | 22, nổ lan | 6 giây | 18 | Vòng cầu, rơi chậm, địch né được |

Ô mũi, đuôi và buồm cũng giữ ít món:

| Ô | Món | Cách đánh |
| --- | --- | --- |
| Mũi | Mũi đâm | Lao thẳng qua đội hình |
| Mũi | Pháo mũi | Bắn phía trước khi rượt đuổi |
| Đuôi | Mìn | Gài kẻ bám theo |
| Đuôi | Phao mồi | Kéo đạn địch đi chỗ khác |
| Buồm | Lướt né | Lách qua đạn |
| Buồm | Căng gió | Tăng tốc ngắn để khép vòng |

**Tinh chỉnh ở cảng,** đổi miễn phí, mỗi lựa chọn đều có đánh đổi:

- **Nòng:** dài thì xa nhưng chậm, ngắn thì nhanh nhưng phải áp sát.
- **Ngắm:** ưu tiên tàu gần nhất, tàu yếu nhất hoặc bộ phận trùm.

Súng lên phẩm Thường, Lam, Tím, Cam bằng Bản vẽ. Lên Cam thì chọn một trong hai nhánh.

## Pháo và cung thủ

Tàu có hai nguồn bắn tự động. Pháo đánh mạnh nhưng cần lái đúng, cung thủ đánh nhẹ nhưng chắc.

|  | Pháo | Cung thủ |
| --- | --- | --- |
| Hướng bắn | Hai mạn | Mọi phía |
| Độ chính xác | Có thể hụt, càng xa càng dễ | Gần như luôn trúng |
| Sát thương | Nặng, lan | Nhẹ, một mục tiêu |
| Tầm (bản 5.1) | 18 | 14 |
| Hợp để đánh | Tàu to, cụm đông | Tàu nhỏ, nhanh, tàu sắp chìm |

- **Pháo hụt có lý do thấy được:** đạn bay mất thời gian, địch né được, áp sát thì gần như trúng.
- **Số cung thủ** là chỉ số cố định của từng tàu, từ 2 đến 8. Cung bắn mọi phía nên cũng bù cho màn dọc hẹp.
- **Loại tên** chọn ở cảng, dùng chung cho mọi tàu và nâng phẩm một lần: tên thường (bắn nhanh), tên móc (làm chậm), tên xuyên (xuyên hai mục tiêu).

## Tàu: mỗi chiếc một cá tính

Người chơi sở hữu nhiều tàu. Không chia theo loại: mỗi chiếc có tên, chỉ số và một trait không chiếc nào có.

**Đổi tàu không phải build lại.** Tier gắn với tàu, còn súng thuộc kho chung:

- Mở một khẩu là mọi tàu dùng được, lắp bao nhiêu ô cũng được. Nâng phẩm một lần.
- Tàu mới được lắp sẵn theo bộ đang dùng, nên mua xong ra khơi được ngay.
- Mỗi tàu tự nhớ lần chỉnh cuối. Ai thích vọc thì lưu thêm bộ mẫu và áp cho tàu khác bằng một chạm.

**Tier 1 đến 5.** Lên tier bằng Vàng, mỗi tier cộng thêm 65% máu gốc và 3% tốc độ (số để thử), nên tier 5 có máu gấp 3,6 lần, bằng mức tăng sát thương của địch. Tier tối đa mở dần theo hải vực: tier 2 sau hải vực 2, tier 3 sau 4, tier 4 sau 6, tier 5 sau 8. Tàu mới vẫn bắt đầu từ tier 1, nhưng những tier mà tàu khác đã đạt được giảm nửa giá.

**Cân bằng tàu** bằng số ô, máu, tốc độ và kích thước. Tàu to lắp nhiều súng nhưng khó khép vòng, khó lách đạn. Máu và tốc độ theo thang 1 đến 5, ghi ở tier 1.

**Lý do đổi tàu:** mỗi hải vực có một điều kiện biển hợp với vài tàu, ví dụ sương mù hay gió ngược. Lần đầu qua một hải vực bằng mỗi tàu được thưởng Kim cương và Bản vẽ.

| Tàu | Ô lắp | Cung | Máu · Tốc | Trait | Lấy từ |
| --- | --- | --- | --- | --- | --- |
| Thuyền Gỗ | 2 mạn, đuôi, 1 độc nhất | 2 | 2 · 3 | Chắp vá: kiện đồ đầu tiên tăng 2 cấp | Có sẵn |
| Hải Ưng | 2 mạn, buồm, 1 độc nhất | 6 | 2 · 5 | Lướt gió: lướt sát đạn 3 lần liền thì nhấc khỏi mặt nước vài giây | Hải vực 1 |
| Phi Ngư | 2 mạn, mũi, 1 độc nhất | 8 | 1 · 5 | Rẽ sóng: đổi hướng gấp tạo sóng lật tàu nhỏ | Sổ chiến tích |
| Thiết Giáp | 4 mạn, mũi, 1 độc nhất | 2 | 5 · 2 | Vỏ sắt: đạn trúng vào mũi chỉ gây nửa sát thương | Hải vực 2 |
| Hải Tặc | 4 mạn, mũi, đuôi, 1 độc nhất | 4 | 3 · 3 | Cướp boong: khép vòng quanh tàu yếu thì cướp đồ luôn | Trùm 2 |
| Song Kình | 2 mạn, đuôi, buồm, 1 độc nhất | 5 | 3 · 3 | Hộ tống: hai tàu nhỏ đỡ đạn, bắn một loạt khi bạn lướt sát đạn | Hải vực 3 |
| Pháo Đài | 6 mạn, đuôi, 2 độc nhất | 2 | 4 · 1 | Xoay pháo: đổi hướng gấp thì hai mạn cùng khai hỏa | Hải vực 3 |
| Lôi Điểu | 2 mạn, mũi, buồm, 1 độc nhất | 5 | 2 · 4 | Gọi sấm: khép vòng thì sét đánh mọi tàu trong vòng | Hải vực 4 |
| Hỏa Long | 4 mạn, đuôi, 1 độc nhất | 3 | 3 · 3 | Kho thuốc nổ: tàu chìm trong vòng khép thì nổ lan | Hải vực 5 |
| U Linh | 2 mạn, đuôi, buồm, 1 độc nhất | 6 | 2 · 4 | Bóng ma: đổi hướng gấp thì tàng hình 1 giây, để lại bóng bắn thay | Trùm 6 |
| Dạ Xoa | 4 mạn, mũi, buồm, 1 độc nhất | 5 | 2 · 4 | Liều mạng: lướt sát đạn tăng tốc bắn, máu thấp thì gấp đôi | Sổ chiến tích |
| Hải Thần | 4 mạn, đuôi, buồm, 1 độc nhất | 4 | 3 · 3 | Thủy triều: khép vòng tạo xoáy hút địch | Trùm 7 |
| Quy Thuyền | 6 mạn, mũi, đuôi, 1 độc nhất | 2 | 5 · 1 | Mai rùa: lướt đạn sát hông thì đạn nảy ngược lại | Sổ chiến tích |
| Đô Đốc | 4 mạn, mũi, đuôi, buồm, 2 độc nhất | 6 | 3 · 2 | Hiệu lệnh: Bão pháo nạp nhanh gấp rưỡi | Hải vực 8 |
| Long Vương | 6 mạn, mũi, buồm, 2 độc nhất | 3 | 4 · 2 | Long hống: bắn gãy bộ phận trùm thì địch quanh tàu khựng lại | Trùm 8 |

**Tàu đâm và tàu thả thuyền:**

| Tàu | Ô lắp | Cung | Máu · Tốc | Trait | Lấy từ |
| --- | --- | --- | --- | --- | --- |
| Tê Giác | 2 mạn, mũi, 1 độc nhất | 3 | 5 · 3 | Lao sừng: chạy thẳng 2 giây thì tăng tốc, đâm xuyên tàu nhỏ | Hải vực 2 |
| Cá Đao | 2 mạn, buồm, 1 độc nhất | 4 | 3 · 4 | Lưỡi mạn: lướt sượt qua địch là chém, không mất máu | Hải vực 5 |
| Ong Chúa | 2 mạn, đuôi, 1 độc nhất | 4 | 3 · 2 | Đàn ong: 8 giây thả một thuyền lửa tự lao vào địch, khép vòng thì thả cả đàn | Hải vực 3 |
| Nộm Rơm | 4 mạn, đuôi, 1 độc nhất | 3 | 3 · 3 | Thế thân: đổi hướng gấp để lại tàu giả, địch bắn vào thì nổ | Sổ chiến tích |
| Lốc Xoáy | 4 mạn, buồm, 1 độc nhất | 3 | 3 · 3 | Bão đạn: khép vòng thì mọi pháo bắn tỏa ra xung quanh | Hải vực 6 |

Lúc ra mắt làm 6 tàu: Thuyền Gỗ, Hải Ưng, Tê Giác, Ong Chúa, Song Kình, Pháo Đài. Còn lại thêm theo cập nhật.

## Vũ khí độc nhất

Lắp vào ô độc nhất, là nguồn nguyên tố và những luật chơi lạ. Không bán bằng tiền và không rút ngẫu nhiên. Bốn món nguyên tố cơ bản được tặng sớm để người chơi biết kết hợp ngay từ đầu. Món mạnh hơn lấy từ trùm (lần hạ đầu chắc chắn nhận) hoặc mở từ Sổ chiến tích.

| Vũ khí | Lấy từ | Tác dụng |
| --- | --- | --- |
| Vòi dầu cháy | Ải 3, hải vực 1 | Lửa cơ bản |
| Bình sương giá | Ải 6, hải vực 1 | Băng cơ bản |
| Cột điện | Hải vực 2 | Sét cơ bản |
| Thùng độc | Hải vực 3 | Độc cơ bản |
| Súng phun lửa Phượng Hoàng | Phượng Hoàng Lửa | Quạt lửa rộng, lửa bám lâu |
| Pháo sương Hải Long | Hải Long Băng | Đóng băng cả cụm |
| Đinh Ba Sấm | Hải Thần | Giật điện lan giữa các tàu |
| Vòi Mực Kraken | Kraken | Phun độc, xúc tu giữ địch |
| Neo Vua Hải Tặc | Vua Hải Tặc | Quăng neo quét vòng, hất lệch tàu địch |
| Hàm Cá Mập | Cá Mập Khổng Lồ | Đâm chìm tàu yếu thì đồ bay thẳng lên boong |
| Đèn U Linh | Chiến Hạm U Linh | Tàu địch vừa chìm quay lại bắn giúp 10 giây |
| Vảy Leviathan | Leviathan | Kiện đồ trong chuyến tăng được tới cấp 4 |
| Thủy lôi Mẹ | Sổ chiến tích | Nổ tách thành nhiều mìn con |
| Gương Tiên Cá | Sổ chiến tích | Lướt sát đạn thì phản đạn về phía địch |
| Cờ Đầu Lâu | Sổ chiến tích | Tàu yếu đầu hàng và nộp kiện đồ |

## Vòng lặp gameplay

![Diagram: Cướp đồ nuôi ba vòng lặp lồng nhau (vòng lặp gameplay · 3 tầng)](images/chart-87f3c7353a018012.png)

+ Trong trận, lặp khoảng 30 giây
+ Một chuyến, 3 đến 6 phút
+ Săn tàu mang đồ mình muốn
+ Phá tàu
+ Nhặt kiện đồ (highlighted)
+ Súng tăng cấp
+ Qua các chặng
+ Đấu trùm
+ Mang về súng, Bản vẽ, Vàng
+ Nâng, chỉnh súng
+ Chọn ải tiếp
+ Săn tàu mang đồ mình muốn → Phá tàu
+ Phá tàu → Nhặt kiện đồ
+ Nhặt kiện đồ → Súng tăng cấp
+ Súng tăng cấp → Săn tàu mang đồ mình muốn: mạnh hơn thì săn tàu khó hơn
+ Súng tăng cấp → Qua các chặng
+ Qua các chặng → Đấu trùm
+ Đấu trùm → Mang về súng, Bản vẽ, Vàng
+ Mang về súng, Bản vẽ, Vàng → Nâng, chỉnh súng
+ Nâng, chỉnh súng → Chọn ải tiếp
+ Chọn ải tiếp → Săn tàu mang đồ mình muốn: Giữa các chuyến

Cấp tăng trong chuyến hết khi về bến, còn Bản vẽ và súng mới thì giữ. Muốn nâng gì thì ra khơi săn đúng thứ đó.

## Tiến trình và độ khó

Mỗi hải vực thêm một kiểu địch mới và một món mới cho người chơi, để khó hơn không chỉ là địch trâu hơn. Giữ 8 hải vực, 80 ải.

| Hải vực | Địch mạnh lên thế nào | Người chơi mở thêm | Trùm |
| --- | --- | --- | --- |
| 1. Vịnh San Hô | Địch chỉ có một kiểu súng | Đại bác, Liên thanh, Lửa, Băng | Vua Hải Tặc |
| 2. Quần Đảo Hoang | Tàu bám đuôi và lao đâm | Pháo chùm, súng đuôi, Sét, tier 2 | Cá Mập Khổng Lồ |
| 3. Mắt Bão | Đội hình có tàu che chở | Súng cối, Độc | Kraken |
| 4. Biển Băng | Tàu to, nhiều máu | Tinh chỉnh súng, tier 3 | Hải Long Băng |
| 5. Hỏa Ngục | Địch mang 2 loại súng | Tên xuyên | Phượng Hoàng Lửa |
| 6. Biển Ma | Phục kích trong sương | Tier 4 | Chiến Hạm U Linh |
| 7. Atlantis | Tinh anh sửa chữa cho nhau | Phẩm Cam và nhánh súng | Hải Thần |
| 8. Vực Thẳm | Đội hình đủ vai, 3 loại súng | Tier 5, toàn bộ endgame | Leviathan |

Mỗi hải vực 10 ải. Chín ải đầu ngắn, khoảng 3 phút, không có trùm. Ải thứ 10 là ải trùm, 5 đến 6 phút.

- **Chỉ số địch, giả định để thử:** mỗi hải vực tăng 35% máu và 20% sát thương. Đến hải vực 8 là khoảng 8 lần máu, 3,6 lần sát thương.
- **Sức người chơi:** đến từ phẩm súng (Thường, Lam, Tím, Cam) và 5 tier của tàu, trần mở theo hải vực. Sức súng để thử: Thường 1, Lam 2, Tím 3,5, Cam 5 lần; phần còn thiếu so với máu địch đến từ thêm ô súng và cấp tăng trong chuyến.
- **Trùm:** bắn gãy từng bộ phận, mỗi bộ phận gãy vừa tắt một đòn vừa rơi đồ.
- **Chống kẹt:** thua vẫn giữ Bản vẽ. Thua 2 lần liền thì game chỉ ra loại súng khắc chế và nơi săn nó.

## Endgame

Sau khi hạ Leviathan, mục tiêu chuyển từ qua ải sang săn đồ hiếm và thử build mới.

| Chế độ | Nhịp | Cách chơi | Phần thưởng |
| --- | --- | --- | --- |
| Biển Vô Tận | Lúc nào cũng chơi | Leo từng tầng, mỗi 5 tầng thêm một lời nguyền | Bản vẽ cấp cao, skin theo mốc |
| Lệnh truy nã | Mỗi ngày 3 lệnh | Chọn mục tiêu và luật khó đi kèm | Bản vẽ đúng loại đang cần |
| Đại trùm | Mỗi tuần | Trùm cũ nâng cấp, bắn gãy đúng bộ phận để lấy | Mảnh thức tỉnh vũ khí độc nhất |
| Thử thách ngày | Mỗi ngày | Chỉ số chuẩn hóa, vượt kỷ lục của mình | Vàng, danh hiệu |
| Mùa biển | 6 đến 8 tuần | Luật biển mới | Vé mùa, skin riêng |

- **Vũ khí độc nhất thức tỉnh:** bản nâng của đồ đã có, thêm một hiệu ứng thứ hai.
- **Sổ chiến tích:** danh sách thử thách rõ ràng, ví dụ hạ 5 tàu bằng một vòng hay thắng trùm bằng tàu 2 ô, để mở tàu và vũ khí mới.
- **Chống lạm phát:** phần thưởng endgame thiên về lựa chọn mới và giao diện hơn là chỉ số. Vàng dư dùng để đổi skin thường.
- **Thứ tự làm:** lúc ra mắt chỉ cần Biển Vô Tận và Thử thách ngày. Lệnh truy nã, Đại trùm và Mùa biển thêm theo cập nhật.

## Điều khiển một tay, màn hình dọc

Chỉ cần ngón cái: kéo ở bất kỳ đâu nửa dưới màn hình để lái, chạm nhanh hai lần để dùng kỹ năng buồm, pháo và cung tự bắn.

- **Bão pháo:** một nút lớn cạnh ngón cái, tự ngắm, đổi được sang trái cho người thuận tay trái.
- **Cướp đồ:** chỉ cần lái qua. Sơ đồ tàu nhỏ ở góc dưới cho thấy khẩu nào đang được tăng cấp.
- **Đổi hướng gấp và khép vòng:** giữ nguyên, nhưng thu nhỏ bán kính vòng cho vừa màn hình.

⚠️ **Rủi ro lớn nhất của màn dọc:** pháo mạn bắn sang hai bên, trong khi chiều ngang màn hình hẹp. Khi tàu chạy lên, địch trong tầm 18 đơn vị có thể nằm ngoài khung hình. Cần thử sớm: kéo camera cao hơn, giảm tầm bắn, và thêm mũi tên báo địch ngoài màn.

## Lý do quay lại

Người chơi quay lại khi luôn có một thứ cụ thể đang dang dở.

| Nhịp | Móc giữ chân |
| --- | --- |
| Cuối mỗi ván | Cho thấy món sắp mở khóa còn thiếu bao nhiêu |
| Mỗi ngày | Thử thách chung một bản đồ, chung tàu và súng cho sẵn, chỉ số chuẩn hóa. |
| Mỗi tuần | Một luật biển mới làm lối đánh cũ đổi giá trị |
| Dài hạn | Sổ chiến tích: thử thách chưa đạt hiện dạng bóng mờ |

Không dùng thanh năng lượng chặn lượt chơi. Bảng xếp hạng chỉ mở khi máy chủ kiểm được diễn biến trận, điều bản 5.1 chưa làm.

**Ba thứ làm mỗi chuyến đáng chơi:**

- **Tàu × súng × vũ khí độc nhất:** cùng một ải, đổi bộ này là ra lối đánh khác.
- **Tàu kho báu:** thỉnh thoảng xuất hiện, sáng vàng, bỏ chạy sau 30 giây. Hạ được thì nhận nhiều Bản vẽ, hụt cũng không mất gì.
- **Nổ dây chuyền:** nổ lan qua 5 tàu trở lên thì chậm hình ngắn và rơi thêm Vàng.

## Currency và cash shop

Shop bán Kim cương, và Kim cương đổi được ra nguyên liệu nâng cấp. Người không nạp vẫn kiếm được mọi sức mạnh bằng cách chơi.

| Currency | Kiếm bằng chơi | Mua bằng tiền | Dùng để |
| --- | --- | --- | --- |
| Vàng | Ván chơi | Đổi từ Kim cương | Mua tàu, lên tier |
| Bản vẽ | Đồ cướp được, trùm, thử thách ngày | Đổi từ Kim cương | Nâng phẩm súng và tên |
| Kim cương | Ít, qua mốc và nhiệm vụ | Có | Đổi Vàng, Bản vẽ, mua skin |

| Gói | Giá thử ban đầu (USD) |
| --- | --- |
| Gói khởi đầu, mua một lần | 1,99 |
| Kim cương nhỏ, vừa, lớn | 0,99 / 4,99 / 9,99 |
| Vé mùa | 4,99 |
| Thẻ miễn quảng cáo: nhận thưởng không cần xem | 4,99 |
| Skin tàu, buồm, vệt sóng | 0,99 đến 4,99 |

Giá trên là giả định để thử, chưa dựa trên số liệu thị trường.

**Bốn rào chắn để bán currency mà không thành pay-to-win:**

1. Cấp nâng tối đa bị khóa theo chương đã qua, nạp chỉ đi nhanh hơn chứ không vượt trần.
2. Cân bằng mọi ải theo người chơi miễn phí.
3. Thử thách ngày dùng chỉ số chuẩn hóa.
4. Tàu nào bán bằng tiền cũng kiếm được bằng chơi và chịu cùng trần tier. Bỏ rút ngẫu nhiên. Nếu giữ gacha mua được bằng Kim cương, Google Play [yêu cầu công bố tỷ lệ trước khi mua](https://support.google.com/googleplay/android-developer/answer/9858738).

**Việc kỹ thuật bắt buộc trước khi bán:** thanh toán qua hệ thống của store, xác thực hóa đơn trên máy chủ, lưu đám mây và khôi phục giao dịch. Bản 5.1 mới lưu cục bộ, mất máy là mất luôn Kim cương đã mua.

## Quảng cáo

Chỉ có quảng cáo tự nguyện đổi thưởng, không banner và không chen giữa trận. Bắt đầu với trần 3 lượt mỗi ngày, cộng 2 lượt rương Kim cương.

| Lúc hiện | Phần thưởng |
| --- | --- |
| Cuối ván | Nhân đôi Vàng |
| Chìm tàu | Hồi sinh một lần mỗi ván |
| Lúc xuất phát | Một khẩu súng được tăng sẵn một cấp (không áp dụng cho thử thách ngày) |
| Rương Kim cương ở cảng | 2 lượt mỗi ngày, tính riêng ngoài trần 3 lượt, mỗi lượt 3 Kim cương (số để thử) |

Phát hành toàn cầu cần thêm màn xin đồng ý quảng cáo (GDPR ở châu Âu, ATT trên iOS) và khai đúng độ tuổi.

## Lộ trình và rủi ro

Làm lõi trước, tiền sau. Mỗi bước chỉ đi tiếp khi qua được điều kiện của nó.

1. **Prototype:** chơi thử Pirate Twist trước, rồi làm màn dọc một tay với ba động tác, 2 tàu khác nhau, 4 súng thường, cung thủ, 2 vũ khí độc nhất, nhặt kiện đồ, ngã rẽ, 1 trùm. Qua khi đa số trong 5 đến 10 người thử tự chơi thêm ván.
2. **Vertical slice:** 1 hải vực, sổ chiến tích, chạy ổn trên điện thoại ARM thật.
3. **Soft launch ở vài thị trường nhỏ:** gắn quảng cáo, đo D1, D7, tỷ lệ xem quảng cáo.
4. **Cash shop:** thêm khi đã có máy chủ xác thực và lưu đám mây.
5. **Toàn cầu:** đa ngôn ngữ, ưu tiên tiếng Anh.

Mốc tham chiếu khi soft launch: [game trung vị giữ khoảng 22% người chơi ở ngày 1 và 4% ở ngày 7](https://investgame.net/wp-content/uploads/2026/01/2026-01-20-Mobile_retention_benchmarks_2026.pdf). Nhóm 10% đầu đạt khoảng 40% và 12%.

⚠️ Nếu mở cả ở Việt Nam, game offline (G4) cần [giấy chứng nhận và xác nhận phát hành cấp cho doanh nghiệp](https://luatvietnam.vn/linh-vuc-khac/kinh-doanh-tro-choi-dien-tu-tren-mang-883-100134-article.html) theo Nghị định 147/2024. Nên hỏi luật sư, hoặc chưa mở thị trường này ở đợt đầu.
