# Pirate Fury: Ship Battle · 0.4.0

[Thiết kế chính thức](<Pirate Fury Ship Battle – hướng thiết kế bản mobile.md>) · [Phiếu thử](PLAN-Pirate-Fury.md) · [Video xưởng tàu](../build/PirateFury/Shipyard.mp4) · [Ảnh trong game](../build/PirateFury/Preview)

## Duyệt đội tàu và thử pháo

- Chạm tên tàu ở cảng để xem cả 20 chiếc. Chạm một tàu bất kỳ để xem 3D, kể cả tàu chưa sở hữu. Kéo ngang để xoay. Nút **Chọn tàu** quyết định tàu ra trận. **Về cảng** giữ tàu trước đó.
- **Thử lái · 60s** mở [trận thử](../build/PirateFury/Preview/sea-trial.png) ngay trên chiếc đang xem. Tàu còn khóa được cấp Đại bác và Liên thanh. Vua Hải Tặc vào từ giây 26 để thử bắn bộ phận. Hạ trùm hoặc trụ đủ 60 giây là xong. Có thể tạm dừng về xưởng sớm. Không ghi thưởng, chiến tích hoặc nhật ký và không đổi tàu chiến dịch.
- Trong **Xưởng tàu**, so sánh máu và tốc độ trước khi trả vàng. **Xem bậc** giữ nguyên góc nhìn để so kích thước. Khi lên bậc, tàu xoay trọn vòng cùng dải sáng chạy dọc thân. Trần bậc tăng sau 20, 40, 60 và 80 ải. Bậc từng đạt trên tàu khác giảm 50% chi phí.
- Chạm **Mạn trái** hoặc **Mạn phải**. Dùng **Kho trang bị** để chọn thêm các cặp pháo. Camera xoay về đúng khẩu được chọn. Đổi mẫu nòng, bấm **Bắn thử**, so sát thương, nhịp nạp, tầm bắn và chi phí. Khẩu chưa mở có nút **Thử trên biển** để thử trong trận với đúng ô đang chọn. Đạn trong xưởng bay chậm trên quãng ngắn để nhìn rõ khác biệt. Không tính sát thương hoặc tiêu hao khi bắn thử.
- **Lắp pháo** hoặc **Lưu tinh chỉnh** xác nhận lựa chọn nòng và ngắm. Thoát sẽ hủy phần xem thử. **Nâng phẩm** và **Nâng bậc** áp dụng ngay khi bấm. Phẩm dùng chung trong kho. Nhánh Cam chọn sát thương hoặc tốc độ nạp.
- Tham khảo cách [World of Warships tổ chức cảng](https://wiki.worldofwarships.com/Ship%3APort), [xem trang bị khi chưa sở hữu tàu](https://wiki.worldofwarships.com/Ship%3AUpdate_0.9.6) và [xem thông số trong kho World of Tanks](https://worldoftanks.com/en/content/guide/economy/in-game-store-and-depot/). Trên màn dọc, giữ tàu ở phía trên và đặt thao tác xác nhận dưới ngón cái.

## Ngoại hình theo bậc

Trong **Xưởng tàu**, chạm I, II, III, IV hoặc V ở bên phải tên tàu. Có thể so sánh bậc thấp hơn, xem bậc chưa mở và thử lái ở bậc đang xem. Mỗi tàu giữ dáng thân và bộ buồm chính khi nâng bậc. Trong [Đội tàu](../build/PirateFury/Preview/collection.png), chọn [V](../build/PirateFury/Preview/collection-max.png) hoặc một bậc khác ở hàng dưới để đặt cả 20 tàu lên cùng tỉ lệ. Chạm tàu để xem gần và thử lái đúng bậc đó. Chọn **Hiện tại** để xem lại các bậc đã mua. Các lớp trang trí cộng dồn theo thứ tự sau.

| Bậc | Thay đổi dễ nhận ra |
|---|---|
| I | Dáng cơ bản theo tàu. Song Kình có hai thân, Quy Thuyền có mai, Lốc Xoáy có buồm quấn trục. |
| II | Đai đồng, nẹp mạn, dải men và lỗ thoát nước viền đồng |
| III | Họa tiết buồm, đài quan sát, cờ đuôi, thêm buồm mũi hoặc dây cờ theo kiểu tàu |
| IV | Lầu lái cong, ban công, cửa sổ chia ô, đèn hai bên lái và giáp mũi |
| V | Đầu mũi chạm trổ, cờ chiến, vương miện và buồm phụ bên sườn hoặc buồm đuôi |

Xem Long Vương trên Android ở [bậc I](../build/PirateFury/Preview/android-tier1.png) và [bậc V](../build/PirateFury/Preview/android-tier5.png). Ảnh dưới đây dựng từ chính mô hình trong game. Mỗi hàng là một tàu, mỗi cột là một bậc. Giữ cùng góc nhìn để so sánh.

[01–05](../build/PirateFury/Preview/fleet-1.png) · [06–10](../build/PirateFury/Preview/fleet-2.png) · [11–15](../build/PirateFury/Preview/fleet-3.png) · [16–20](../build/PirateFury/Preview/fleet-4.png)

## 20 tàu

Mỗi mẫu có một thân 3D riêng, bốn lớp nâng cấp cộng dồn và ảnh phản chiếu thân theo 64 góc. Hình thu nhỏ dựng lại từ 100 cấu hình. Tàu mở tự động theo mốc hoặc chiến tích. Ảnh và video dùng hồ sơ thử.

- Chiều dài là khoảng cách giữa hai đầu boong, quy ước 1 đơn vị thế giới bằng 5 m trong game. Mũi đâm, hình chạm, cờ và buồm có thể vượt ra ngoài. Bậc I–V đạt lần lượt 74%, 80%, 87%, 93,5% và 100% chiều dài tối đa. Đây là tỷ lệ thiết kế cho trò chơi. Va chạm đạn tính theo kích thước thân, vùng va chạm vẫn là hình gần đúng. Cảng chính và xưởng pháo có góc cận cảnh riêng.
- Ô lắp tính cả từng khẩu pháo, ô độc nhất I và các ô phụ đã mở trên thân tàu. Bậc I có 4 ô, gồm 2 pháo, 1 ô độc nhất và 1 ô phụ. Món chưa kiếm được vẫn cần đủ điều kiện để lắp. Cung thủ không chiếm ô. Số cung thủ không đổi theo bậc.
- Tàu có 6 pháo mở cặp thứ hai ở II và thứ ba ở IV. Các tàu còn lại mở cặp thứ hai ở III hoặc V. Ô độc nhất II chỉ có ở bậc V của Pháo Đài, Đô Đốc và Long Vương. Cấu hình cũ ở ô chưa mở vẫn được giữ nhưng không tham chiến.
- Các mốc ô và chiều dài là phương án thử mới, có điều chỉnh số pháo và ô phụ so với bảng gốc. Các cột dãy số đi theo thứ tự I → V. Máu và tốc độ là điểm nền trên thang 5.

| Tàu | Dài I → V (m) | Pháo I–V | Tổng ô I–V | Cung | Máu · Tốc | Ô phụ ở V | Đặc tính | Mở khóa |
|---|---:|---|---|---:|---|---|---|---|
| Thuyền Gỗ | 16.3 → 22 | 2·2·2·2·4 | 4·4·5·5·7 | 2 | 2 · 3 | đuôi, buồm | Chắp vá  ·  Kiện đầu tăng hai cấp | Có sẵn |
| Hải Ưng | 20.7 → 28 | 2·2·2·2·4 | 4·4·5·5·7 | 6 | 2 · 5 | buồm, mũi | Lướt gió  ·  Lướt sát 3 lần để bay | Ải 2 |
| Tê Giác | 21.5 → 29 | 2·2·2·2·4 | 4·4·5·5·7 | 3 | 5 · 3 | mũi, buồm | Lao sừng  ·  Lái thẳng 2 giây để đâm xuyên tàu nhỏ | Ải 12 |
| Ong Chúa | 20.0 → 27 | 2·2·2·2·4 | 4·4·5·5·7 | 4 | 3 · 2 | đuôi, buồm | Đàn ong  ·  Thả thuyền lửa mỗi 8 giây và khi khép vòng | Ải 23 |
| Song Kình | 22.9 → 31 | 2·2·2·2·4 | 4·4·5·5·7 | 5 | 3 · 3 | đuôi, buồm | Hộ tống  ·  Hai tàu đỡ đạn và bắn khi lướt sát | Ải 24 |
| Pháo Đài | 26.6 → 36 | 2·4·4·6·6 | 4·6·6·9·10 | 2 | 4 · 1 | đuôi, buồm, độc nhất II | Xoay pháo  ·  Bẻ lái gấp khai hỏa cả hai mạn | Ải 27 |
| Phi Ngư | 17.0 → 23 | 2·2·2·2·4 | 4·4·5·5·7 | 8 | 1 · 5 | mũi, buồm | Rẽ sóng  ·  Bẻ lái gấp lật tàu nhỏ | Thắng với 5 vòng |
| Thiết Giáp | 23.7 → 32 | 2·2·4·4·4 | 4·4·6·7·7 | 2 | 5 · 2 | mũi, buồm | Vỏ sắt  ·  Đạn vào mũi giảm nửa sát thương | Ải 18 |
| Hải Tặc | 22.9 → 31 | 2·2·4·4·4 | 4·4·7·7·7 | 4 | 3 · 3 | mũi, đuôi | Cướp boong  ·  Khép vòng cướp kiện từ tàu yếu | Ải 20 |
| Lôi Điểu | 21.5 → 29 | 2·2·2·2·4 | 4·4·5·5·7 | 5 | 2 · 4 | mũi, buồm | Gọi sấm  ·  Khép vòng giật sét cả cụm | Ải 34 |
| Hỏa Long | 23.7 → 32 | 2·2·4·4·4 | 4·4·6·7·7 | 3 | 3 · 3 | đuôi, buồm | Kho thuốc nổ  ·  Tàu chìm khi khép vòng nổ lan | Ải 45 |
| U Linh | 21.5 → 29 | 2·2·2·2·4 | 4·4·5·5·7 | 6 | 2 · 4 | đuôi, buồm | Bóng ma  ·  Bẻ lái ẩn mình và để bóng bắn thay | Ải 60 |
| Dạ Xoa | 20.7 → 28 | 2·2·4·4·4 | 4·4·7·7·7 | 5 | 2 · 4 | mũi, buồm | Liều mạng  ·  Lướt sát bắn nhanh hơn, máu thấp gấp đôi | Thắng với 30 lượt lướt sát |
| Hải Thần | 25.2 → 34 | 2·2·4·4·4 | 4·4·7·7·7 | 4 | 3 · 3 | đuôi, buồm | Thủy triều  ·  Khép vòng tạo xoáy hút địch | Ải 70 |
| Quy Thuyền | 23.7 → 32 | 2·4·4·6·6 | 4·6·7·9·9 | 2 | 5 · 1 | mũi, đuôi | Mai rùa  ·  Lướt sát hông phản đạn | Thắng trùm bằng tàu 2 ô pháo |
| Đô Đốc | 27.4 → 37 | 2·2·4·4·4 | 4·4·7·8·9 | 6 | 3 · 2 | mũi, đuôi, buồm, độc nhất II | Hiệu lệnh  ·  Nạp Bão pháo nhanh gấp rưỡi | Ải 75 |
| Long Vương | 28.1 → 38 | 2·4·4·6·6 | 4·6·7·9·10 | 3 | 4 · 2 | mũi, buồm, độc nhất II | Long hống  ·  Phá bộ phận trùm làm choáng địch | Ải 80 |
| Cá Đao | 18.5 → 25 | 2·2·2·2·4 | 4·4·5·5·7 | 4 | 3 · 4 | buồm, mũi | Lưỡi mạn  ·  Lướt sượt chém địch và né va chạm | Ải 48 |
| Nộm Rơm | 19.2 → 26 | 2·2·4·4·4 | 4·4·6·7·7 | 3 | 3 · 3 | đuôi, buồm | Thế thân  ·  Bẻ lái để lại tàu giả phát nổ | Hạ 5 tàu trong một vòng và thắng |
| Lốc Xoáy | 22.2 → 30 | 2·2·4·4·4 | 4·4·6·7·7 | 3 | 3 · 3 | buồm, mũi | Bão đạn  ·  Khép vòng bắn tỏa mọi hướng | Ải 55 |

## Hải trình 80 ải

Mỗi vùng có chín ải sinh tồn 180 giây. Ải thứ mười có ba chặng rồi trùm vào trận từ phút thứ tư. Mỗi trùm có ba vị trí phá hủy. Các ải phối lại sáu địa hình gốc với hướng, thời điểm xuất hiện, đội hình, sự kiện và phần thưởng khác nhau.

### 1. Vịnh San Hô

Vùng nước êm. Bộ phận trùm gồm Đuôi, Pháo, Mũi.

| Ải | Tên | Trọng tâm bản vẽ | Biến cố | Quà lần đầu |
|---:|---|---|---|---|
| 1 | Cửa vịnh | Đại bác | Tàu mắc cạn → Tàu kho báu | Liên thanh |
| 2 | Bãi cát vàng | Liên thanh | Tàu kho báu → Tàu mắc cạn | Hải Ưng |
| 3 | Bến dầu | Đại bác | Đoàn buôn → Kho thuốc súng | Vòi dầu cháy |
| 4 | Đường buôn | Liên thanh | Tàu kho báu → Đoàn buôn | +4 bản vẽ Liên thanh |
| 5 | Eo gió | Đại bác | Mắt xoáy → Tàu mắc cạn | +4 bản vẽ Đại bác |
| 6 | Rạn sương | Liên thanh | Tàu mắc cạn → Mắt xoáy | Bình sương giá |
| 7 | Hạm đội đỏ | Đại bác | Kho thuốc súng → Đoàn buôn | +6 bản vẽ Đại bác |
| 8 | Lạch ngầm | Liên thanh | Mắt xoáy → Tàu kho báu | +6 bản vẽ Liên thanh |
| 9 | Tiền đồn | Đại bác | Đoàn buôn → Mắt xoáy | +8 bản vẽ Đại bác |
| 10 | Vua Hải Tặc | Liên thanh | Tàu kho báu → Kho thuốc súng → Đoàn buôn | Neo Vua Hải Tặc |

### 2. Quần Đảo Hoang

Gió ngược · tàu truy đuổi. Bộ phận trùm gồm Đuôi, Vây, Hàm.

| Ải | Tên | Trọng tâm bản vẽ | Biến cố | Quà lần đầu |
|---:|---|---|---|---|
| 11 | Cánh buồm lạ | Đại bác | Đoàn buôn → Kho thuốc súng | Pháo chùm |
| 12 | Bãi xương | Liên thanh | Mắt xoáy → Tàu kho báu | Tê Giác |
| 13 | Lạch cá kiếm | Pháo chùm | Kho thuốc súng → Mắt xoáy | Phao mồi |
| 14 | Sườn đá | Đại bác | Tàu mắc cạn → Tàu kho báu | Pháo mũi |
| 15 | Đảo sấm | Liên thanh | Tàu kho báu → Mắt xoáy | Cột điện |
| 16 | Cửa hẹp | Pháo chùm | Đoàn buôn → Tàu mắc cạn | Tên móc |
| 17 | Mũi săn | Đại bác | Mắt xoáy → Đoàn buôn | Căng gió |
| 18 | Bến hoang | Liên thanh | Kho thuốc súng → Tàu mắc cạn | +6 bản vẽ Liên thanh · Thiết Giáp |
| 19 | Biển đỏ | Pháo chùm | Tàu mắc cạn → Đoàn buôn | +6 bản vẽ Pháo chùm |
| 20 | Cá Mập Khổng Lồ | Đại bác | Tàu kho báu → Kho thuốc súng → Tàu kho báu | Hàm Cá Mập · Hải Tặc |

### 3. Mắt Bão

Bão · đoàn hộ vệ. Bộ phận trùm gồm Vòi, Mắt, Mỏ.

| Ải | Tên | Trọng tâm bản vẽ | Biến cố | Quà lần đầu |
|---:|---|---|---|---|
| 21 | Gió đổi chiều | Súng cối | Kho thuốc súng → Đoàn buôn | Súng cối |
| 22 | Vành đai thép | Đại bác | Tàu mắc cạn → Kho thuốc súng | +7 bản vẽ Đại bác |
| 23 | Đảo tổ ong | Liên thanh | Tàu kho báu → Đoàn buôn | Ong Chúa |
| 24 | Dòng song sinh | Pháo chùm | Đoàn buôn → Kho thuốc súng | Song Kình |
| 25 | Đầm độc | Súng cối | Mắt xoáy → Tàu kho báu | Thùng độc |
| 26 | Vách chắn | Đại bác | Kho thuốc súng → Mắt xoáy | +7 bản vẽ Đại bác |
| 27 | Trạm pháo | Liên thanh | Tàu mắc cạn → Tàu kho báu | Pháo Đài |
| 28 | Sóng chéo | Pháo chùm | Tàu kho báu → Mắt xoáy | +7 bản vẽ Pháo chùm |
| 29 | Vòng xoáy | Súng cối | Đoàn buôn → Tàu mắc cạn | +7 bản vẽ Súng cối |
| 30 | Kraken | Đại bác | Mắt xoáy → Đoàn buôn → Kho thuốc súng | Vòi Mực Kraken |

### 4. Biển Băng

Băng trôi · giáp dày. Bộ phận trùm gồm Đuôi, Vảy, Sừng.

| Ải | Tên | Trọng tâm bản vẽ | Biến cố | Quà lần đầu |
|---:|---|---|---|---|
| 31 | Cảng tuyết | Pháo chùm | Tàu kho báu → Tàu mắc cạn | Tinh chỉnh súng |
| 32 | Lưỡi băng | Súng cối | Đoàn buôn → Mắt xoáy | +8 bản vẽ Súng cối |
| 33 | Thung lũng trắng | Đại bác | Mắt xoáy → Tàu mắc cạn | +8 bản vẽ Đại bác |
| 34 | Đảo kính | Liên thanh | Kho thuốc súng → Đoàn buôn | +8 bản vẽ Liên thanh · Lôi Điểu |
| 35 | Băng trôi | Pháo chùm | Tàu mắc cạn → Kho thuốc súng | +8 bản vẽ Pháo chùm |
| 36 | Cực quang | Súng cối | Tàu kho báu → Đoàn buôn | +8 bản vẽ Súng cối |
| 37 | Hồ sâu | Đại bác | Đoàn buôn → Kho thuốc súng | +8 bản vẽ Đại bác |
| 38 | Cửa bắc | Liên thanh | Mắt xoáy → Tàu kho báu | +8 bản vẽ Liên thanh |
| 39 | Răng rồng | Pháo chùm | Kho thuốc súng → Mắt xoáy | +8 bản vẽ Pháo chùm |
| 40 | Hải Long Băng | Súng cối | Tàu mắc cạn → Tàu kho báu → Mắt xoáy | Pháo sương Hải Long |

### 5. Hỏa Ngục

Tro nóng · hỏa lực kép. Bộ phận trùm gồm Cánh, Lõi, Mỏ.

| Ải | Tên | Trọng tâm bản vẽ | Biến cố | Quà lần đầu |
|---:|---|---|---|---|
| 41 | Bãi tro | Liên thanh | Mắt xoáy → Kho thuốc súng | +9 bản vẽ Liên thanh |
| 42 | Đá nóng | Pháo chùm | Kho thuốc súng → Tàu kho báu | +9 bản vẽ Pháo chùm |
| 43 | Lưỡi xuyên | Súng cối | Tàu mắc cạn → Mắt xoáy | Tên xuyên |
| 44 | Vịnh lửa | Đại bác | Tàu kho báu → Tàu mắc cạn | +9 bản vẽ Đại bác |
| 45 | Dung nham | Liên thanh | Đoàn buôn → Mắt xoáy | +9 bản vẽ Liên thanh · Hỏa Long |
| 46 | Sông lưu huỳnh | Pháo chùm | Mắt xoáy → Tàu mắc cạn | +9 bản vẽ Pháo chùm |
| 47 | Bến than | Súng cối | Kho thuốc súng → Đoàn buôn | +9 bản vẽ Súng cối |
| 48 | Rừng cột đá | Đại bác | Tàu mắc cạn → Kho thuốc súng | +9 bản vẽ Đại bác · Cá Đao |
| 49 | Tổ lửa | Liên thanh | Tàu kho báu → Đoàn buôn | +9 bản vẽ Liên thanh |
| 50 | Phượng Hoàng Lửa | Pháo chùm | Đoàn buôn → Kho thuốc súng → Tàu kho báu | Súng phun lửa Phượng Hoàng |

### 6. Biển Ma

Sương mù · phục kích. Bộ phận trùm gồm Đuôi, Đèn, Mũi.

| Ải | Tên | Trọng tâm bản vẽ | Biến cố | Quà lần đầu |
|---:|---|---|---|---|
| 51 | Sương xám | Đại bác | Tàu mắc cạn → Đoàn buôn | +10 bản vẽ Đại bác |
| 52 | Cảng câm | Liên thanh | Tàu kho báu → Kho thuốc súng | +10 bản vẽ Liên thanh |
| 53 | Tháp đổ | Pháo chùm | Đoàn buôn → Tàu kho báu | +10 bản vẽ Pháo chùm |
| 54 | Con tàu mất tích | Súng cối | Mắt xoáy → Kho thuốc súng | +10 bản vẽ Súng cối |
| 55 | Vầng trăng khuyết | Đại bác | Kho thuốc súng → Tàu kho báu | +10 bản vẽ Đại bác · Lốc Xoáy |
| 56 | San hô đen | Liên thanh | Tàu mắc cạn → Mắt xoáy | +10 bản vẽ Liên thanh |
| 57 | Đèn lạc | Pháo chùm | Tàu kho báu → Tàu mắc cạn | +10 bản vẽ Pháo chùm |
| 58 | Vịnh quên | Súng cối | Đoàn buôn → Mắt xoáy | +10 bản vẽ Súng cối |
| 59 | Nghĩa địa tàu | Đại bác | Mắt xoáy → Tàu mắc cạn | +10 bản vẽ Đại bác |
| 60 | Chiến Hạm U Linh | Liên thanh | Kho thuốc súng → Đoàn buôn → Kho thuốc súng | Đèn U Linh |

### 7. Atlantis

Thủy triều · tàu sửa chữa. Bộ phận trùm gồm Sóng, Giáp, Đinh ba.

| Ải | Tên | Trọng tâm bản vẽ | Biến cố | Quà lần đầu |
|---:|---|---|---|---|
| 61 | Trụ đá | Súng cối | Đoàn buôn → Tàu mắc cạn | Phẩm Cam và nhánh súng |
| 62 | Đền sóng | Đại bác | Mắt xoáy → Đoàn buôn | +11 bản vẽ Đại bác |
| 63 | Mạch vàng | Liên thanh | Kho thuốc súng → Tàu mắc cạn | +11 bản vẽ Liên thanh |
| 64 | Cổng ngọc | Pháo chùm | Tàu mắc cạn → Đoàn buôn | +11 bản vẽ Pháo chùm |
| 65 | Tháp triều | Súng cối | Tàu kho báu → Kho thuốc súng | +11 bản vẽ Súng cối |
| 66 | Hành lang đá | Đại bác | Đoàn buôn → Tàu kho báu | +11 bản vẽ Đại bác |
| 67 | Cầu nước | Liên thanh | Mắt xoáy → Kho thuốc súng | +11 bản vẽ Liên thanh |
| 68 | Bến vương miện | Pháo chùm | Kho thuốc súng → Tàu kho báu | +11 bản vẽ Pháo chùm |
| 69 | Điện sâu | Súng cối | Tàu mắc cạn → Mắt xoáy | +11 bản vẽ Súng cối |
| 70 | Hải Thần | Đại bác | Tàu kho báu → Tàu mắc cạn → Đoàn buôn | Đinh Ba Sấm · Hải Thần |

### 8. Vực Thẳm

Dòng xiết · hỏa lực ba lớp. Bộ phận trùm gồm Đuôi, Lõi, Hàm.

| Ải | Tên | Trọng tâm bản vẽ | Biến cố | Quà lần đầu |
|---:|---|---|---|---|
| 71 | Tầng tối | Pháo chùm | Kho thuốc súng → Mắt xoáy | +12 bản vẽ Pháo chùm |
| 72 | Vách vực | Súng cối | Tàu mắc cạn → Tàu kho báu | +12 bản vẽ Súng cối |
| 73 | Dòng ngược | Đại bác | Tàu kho báu → Mắt xoáy | +12 bản vẽ Đại bác |
| 74 | Rãnh đen | Liên thanh | Đoàn buôn → Tàu mắc cạn | +12 bản vẽ Liên thanh |
| 75 | Thềm sâu | Pháo chùm | Mắt xoáy → Đoàn buôn | +12 bản vẽ Pháo chùm · Đô Đốc |
| 76 | Màn đêm | Súng cối | Kho thuốc súng → Tàu mắc cạn | +12 bản vẽ Súng cối |
| 77 | Nanh biển | Đại bác | Tàu mắc cạn → Đoàn buôn | +12 bản vẽ Đại bác |
| 78 | Đáy đại dương | Liên thanh | Tàu kho báu → Kho thuốc súng | +12 bản vẽ Liên thanh |
| 79 | Bình minh cuối | Pháo chùm | Đoàn buôn → Tàu kho báu | +12 bản vẽ Pháo chùm |
| 80 | Leviathan | Súng cối | Mắt xoáy → Kho thuốc súng → Tàu kho báu | Vảy Leviathan và Biển Vô Tận · Long Vương |

## 15 vũ khí độc nhất

| Vũ khí | Hiệu ứng | Mốc |
|---|---|---|
| Vòi dầu cháy | Đốt cụm tàu | Ải 3 |
| Bình sương giá | Đóng băng mục tiêu và tàu bên cạnh | Ải 6 |
| Neo Vua Hải Tặc | Quét neo quanh thân tàu, hất lệch địch | Ải 10 |
| Thủy lôi Mẹ | Nổ tách thành 5 quả mìn con | Khép 5 vòng |
| Gương Tiên Cá | Lướt sát để phản đạn | Lướt sát 20 viên đạn |
| Cờ Đầu Lâu | Tàu yếu đầu hàng và nộp kiện | Hạ 3 tàu kho báu |
| Cột điện | Phóng sét qua 3 mục tiêu | Ải 15 |
| Thùng độc | Đầu độc cả cụm | Ải 25 |
| Hàm Cá Mập | Đâm chìm tự lấy kiện | Ải 20 |
| Vòi Mực Kraken | Trói bằng xúc tu và gây độc | Ải 30 |
| Pháo sương Hải Long | Đóng băng diện rộng | Ải 40 |
| Súng phun lửa Phượng Hoàng | Quạt lửa bám lâu ở phía mũi | Ải 50 |
| Đèn U Linh | Tàu chìm quay lại giúp 10 giây | Ải 60 |
| Đinh Ba Sấm | Sét lan qua 7 mục tiêu | Ải 70 |
| Vảy Leviathan | Kiện nâng pháo tới cấp 4 | Ải 80 |

## Hoạt động lặp lại

| Hoạt động | Luật và phần thưởng hiện có |
|---|---|
| Thử thách ngày | Chuẩn hóa tàu, bộ súng và phẩm. Lần thắng đầu ngày nhận thêm 120 vàng và 6 bản vẽ. Danh hiệu ở mốc 1, 7 và 30 ngày thắng. |
| Biển Vô Tận | Sau Leviathan. Mỗi tầng 45 giây, thêm 6 bản vẽ và 50 vàng. Lời nguyền tích lũy sau mỗi 5 tầng. Qua tầng 5 mở buồm Ánh Trăng. |
| Truy nã | Ba lệnh mỗi ngày, mỗi lệnh 24 bản vẽ theo loại đã ghi. Cần đạt cả mục tiêu và thắng. |
| Đại trùm tuần | Hạ trùm và bắn gãy đúng bộ phận được chỉ định. Ba mảnh thức tỉnh dùng cho ô độc nhất I. Hiện mọi món thức tỉnh cùng thêm hiệu ứng nhặt kiện nhận khiên. |
| Mùa biển | Chu kỳ sáu tuần, đổi luật mỗi tuần. Đủ 12 vé mở màu Tinh Vân vĩnh viễn. Vé và thử thách lưu ngoại tuyến theo UTC. |

## Bản cài thử

- [Android APK](../build/PirateFury/PirateFury-Prototype.apk) 0.4.0, mã 5. Đã xác minh chữ ký debug v2 và v3, cài bản mới trên giả lập x86_64. Gói có đủ 100 tệp mô hình thân và trang trí, cùng 20 bản phản chiếu riêng. Kiểm tra bằng chạm ở [cảng](../build/PirateFury/Preview/android-port.png), [xem tàu Long Vương](../build/PirateFury/Preview/android-inspect.png), [thử Pháo chùm](../build/PirateFury/Preview/android-gun.png), [thử lái Long Vương bậc V](../build/PirateFury/Preview/android-play.png), tạm dừng và về cảng. Trên giả lập, lần đầu vào trận có thể đợi biên dịch shader.
- [Windows x64](../build/PirateFury/PirateFury-Windows.zip). Đã kiểm tra tính toàn vẹn ZIP, mở và đóng bản xuất. Giữ EXE và PCK cùng thư mục.
- [Clip](../build/PirateFury/Shipyard.mp4) từ mô hình trong Godot, 720 × 1280, 30 fps, tốc độ 1×, không âm thanh. Dùng kịch bản điều khiển trong `tools/fury_reel.gd` trên hồ sơ mở đủ tàu. Hiệu năng quay dựng độc lập với FPS điện thoại.
- Để xem trên hồ sơ mới, chạm tên Thuyền Gỗ rồi chọn hình tàu. [Danh sách đầu game](../build/PirateFury/Preview/collection-locked.png) ghi rõ mốc mở từng tàu.

## Kiểm thử và giới hạn

- Godot 4.7.2, bộ kiểm tra P0 có 113 dòng OK khi chạy đồ họa. Đã kiểm tra xưởng, đổi tàu, hủy xem thử, nâng phẩm, đổi mạn, sáu khẩu, hai ô độc nhất và chụp lại từng tàu. Đã kiểm tra 100 tổ hợp tàu và bậc, gồm chiều dài theo tỷ lệ, số khẩu hiển thị, số ô tăng theo bậc, đúng các lớp nâng cấp và xem trước không tự mua. Bài thử lái chạy cả 20 tàu kể cả khi còn khóa và kiểm tra không trao tài nguyên vào chiến dịch. Bài thử lịch kiểm tra chuyển hồ sơ cũ, điều kiện và chống nhận lặp, đổi ngày, mùa, lưu và đọc lại. Bài này chủ động đặt mục tiêu để kiểm tra kết sổ.
- Mô phỏng tiến trình chạy qua 80/80 ải với khiên và sát thương hỗ trợ sau giây 320. Kiểm tra lắp đúng số pháo, cung trên 20 tàu sử dụng hồ sơ đã cấp các chiến tích để duyệt đội tàu.
- Mô phỏng lái vòng riêng thắng 73/80 ải. Thua các ải 10, 30, 60, 72, 74, 75 và 80. Để khảo sát các ải sau, bài thử vẫn mở ải kế tiếp khi thua. Chưa xác nhận cân bằng hay thời gian hoàn thành của người chơi. Cần thử kỹ các trận trùm 10, 30, 60, 80 và ba ải 72, 74, 75.
- Ngưỡng mở tàu trong từng vùng, giá nâng, tỉ lệ rơi, các mốc danh hiệu và phần thưởng là giá trị thử. Có chuyển ngữ giao diện chính Việt và Anh. Một số chuỗi phụ và kết hợp từ chưa được kiểm tra hết.
- Chưa đối chiếu bằng buổi chơi Pirate Twist trực tiếp hoặc thử tự nguyện chơi lại với 5–10 người. Số liệu lưu tại máy không đo được D1, D7 của cộng đồng. Chưa đo trên máy ARM thật.
- Bản này tắt quyền Internet trên Android. Chưa triển khai quảng cáo, đồng ý theo thị trường, giao dịch thật, hóa đơn phía máy chủ, phục hồi mua hàng, đồng bộ đám mây, bảng xếp hạng xác thực hoặc phát hành lên store. Cần tài khoản, cấu hình dịch vụ, thiết bị và quyết định phát hành tương ứng các cổng thử trong thiết kế.
