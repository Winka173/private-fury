# Trạng thái danh sách polish UI/UX

Rà ngày 01/01/2027 trên nhánh ui2, theo mã nguồn và ảnh chụp từ tools/ui_tour.gd, tools/moments.gd, tools/first_voyage.gd.

- Tổng: Xong 189, Một phần 11, Bỏ 13, Còn thiếu 85.
- **Xong**: có trong bản này. **Một phần**: chạy được nhưng thiếu chi tiết ghi kèm. **Bỏ**: không hợp hướng đã duyệt. **Còn thiếu**: chưa làm hoặc chưa kiểm chứng.
- Mục xong từ bản trước được xác nhận bằng ảnh và mã, không đo lại trên điện thoại thật.

| Mục | Mức | Trạng thái | Nội dung | Ghi chú |
| --- | --- | --- | --- | --- |
| A01 | P0 | Xong | Lập một file token duy nhất cho màu, cỡ chữ, khoảng cách, thời lượng. |  |
| A02 | P0 | Xong | Chỉ dùng vàng đồng đặc cho nút chính. |  |
| A03 | P0 | Xong | Xanh lá chỉ nghĩa là "nâng được" hoặc "tốt hơn". |  |
| A04 | P0 | Xong | Đỏ san hô chỉ nghĩa là địch, kém hơn hoặc thiếu tiền. |  |
| A05 | P0 | Xong | Chốt bốn màu phẩm Thường, Lam, Tím, Cam và dùng y hệt ở thẻ, viền ô, chữ, tia sáng, kiện đồ. |  |
| A06 | P0 | Xong | Phẩm không chỉ phân biệt bằng màu: thêm 0, 1, 2, 3 viên đinh hoặc sao để người mù màu vẫn đọc được. | viên đinh theo số lượng ở kho, sơ đồ boong, thẻ súng, cảnh nâng |
| A07 | P0 | Xong | Thang chữ còn 6 cỡ trên khung 720: 48 tiêu đề, 36 tên, 28 số, 24 nút, 22 nội dung, 20 phụ. |  |
| A08 | P0 | Xong | Cấm hàm tự co chữ xuống dưới 20. | tour kiểm mọi chữ, kể cả nhãn trên biển và cảnh toàn màn hình |
| A09 | P0 | Xong | Lora chỉ cho tên riêng và tiêu đề, Be Vietnam Pro cho phần còn lại. |  |
| A10 | P1 | Còn thiếu | Dùng số có bề rộng đều cho đồng hồ, tiền, máu, để chữ không rung khi số đổi. |  |
| A11 | P1 | Xong | Thêm nét đậm cho Be Vietnam Pro ở nút và số quan trọng. |  |
| A12 | P0 | Xong | Lưới 8 điểm, lề ngoài 24, khoảng giữa thẻ 12, giữa nhóm 24. |  |
| A13 | P0 | Bỏ | Bỏ chuỗi ngăn bằng "·" và "/". | dấu · vẫn dùng ở dòng phụ, dữ kiện chính đã thành hình và số |
| A14 | P1 | Xong | Viết số thống nhất: 1.240 tiếng Việt, 1,240 tiếng Anh, 12,4K khi quá dài. |  |
| A15 | P1 | Xong | Tương phản chữ nội dung tối thiểu 4,5:1. | đo lại: thấp nhất 4,3 trên ô đang chọn, còn lại từ 4,9; chữ trên nước có viền tối |
| A16 | P1 | Xong | Bóng đổ một hướng, một độ mờ cho toàn bộ giao diện, khớp hướng nắng trong cảnh 3D. |  |
| B01 | P0 | Bỏ | Khung chính dạng 9 mảnh: gỗ sẫm, nẹp đồng, góc đúc. | khung gỗ đã bỏ theo hướng ít khung, nhiều tàu |
| B02 | P0 | Xong | Khung giấy hải đồ dạng 9 mảnh, mép sờn, có nếp gấp nhẹ. | dùng parchment.png nếu có |
| B03 | P0 | Xong | Nút chính bằng đồng dập nổi, có dày cạnh, vệt sáng trên và bóng dưới. |  |
| B04 | P0 | Xong | Nút phụ bằng gỗ viền đồng mảnh, tối hơn nút chính rõ rệt. |  |
| B05 | P0 | Xong | Nút nâng cấp bằng men xanh lá viền đồng. |  |
| B06 | P0 | Bỏ | Nút nguy hiểm (bỏ chuyến) màu đỏ gạch, tách xa nút tiếp tục. | nút bỏ chuyến là chữ, bấm hai lần |
| B07 | P0 | Xong | Đủ 5 trạng thái mỗi nút: thường, đang nhấn, khóa, thiếu tiền, đang chờ. |  |
| B08 | P0 | Xong | Khi nhấn, nút lún 3 điểm, tối nhẹ và bật lại trong 90 ms. |  |
| B09 | P0 | Xong | Kích hoạt lúc nhả tay trong nút. |  |
| B10 | P0 | Xong | Vùng chạm tối thiểu 88 × 88 trên khung 720, hai nút cách nhau ít nhất 12. |  |
| B11 | P0 | Xong | Nút quay lại thành mũi tên đồng cố định ở góc dưới trái. |  |
| B12 | P1 | Xong | Thẻ vật phẩm chuẩn: nền theo phẩm, khay chìm, icon nổi, dải tên, góc trạng thái. |  |
| B13 | P1 | Xong | Ô trống có hình chìm của món cần lắp (nòng súng, mũi tàu, neo) thay vì vòng tròn rỗng. |  |
| B14 | P1 | Xong | Ô khóa có xích và ổ khóa đồng, kèm điều kiện mở một dòng. |  |
| B15 | P1 | Xong | Thanh tiến độ có rãnh chìm, đầu đồng, chất lỏng bên trong và vệt sáng chạy. |  |
| B16 | P1 | Xong | Tab dạng thẻ gỗ treo, tab đang chọn nhô lên và nối liền với khung. |  |
| B17 | P1 | Bỏ | Dải ruy băng vải cho tiêu đề lớn (chiến thắng, mở khóa). | tiêu đề lớn không cần ruy băng |
| B18 | P1 | Xong | Dấu ▲ nâng được thành huy hiệu đồng men xanh, cùng kích thước ở mọi màn. |  |
| B19 | P1 | Xong | Thông báo ngắn trượt từ trên xuống, tự xếp hàng, không che thanh máu trùm. | nhặt kiện không còn dùng thông báo dài |
| B20 | P1 | Xong | Hộp xác nhận chung cho việc tốn nhiều tài nguyên hoặc bỏ chuyến. | mua cần chọn rồi mới bấm Mua, bỏ chuyến bấm hai lần |
| B21 | P1 | Còn thiếu | Chạm giữ một chỉ số hoặc vật phẩm để xem giải thích. |  |
| B22 | P1 | Bỏ | Danh sách dài cuộn có quán tính, mờ dần ở mép. | không còn danh sách dài cần cuộn |
| B23 | P2 | Còn thiếu | Vệt sáng lướt qua nút chính mỗi 6 giây khi người chơi chưa bấm. |  |
| C01 | P0 | Xong | Bốn icon súng vẽ kiểu tranh như bộ con dấu, cùng góc 3/4, cùng ánh sáng. |  |
| C02 | P0 | Xong | Mỗi súng có dáng nhận ra khi chỉ còn 40 điểm: Đại bác một nòng dài, Liên thanh nhiều nòng nhỏ, Pháo chùm miệng loe, Súng cối ngắn và mập. |  |
| C03 | P0 | Xong | Phẩm thể hiện bằng khung, số đinh và ánh sáng quanh một tranh gốc, không vẽ 4 bản dễ lệch dáng. |  |
| C04 | P0 | Xong | 15 icon vũ khí độc nhất riêng, kiểu tranh vẽ như bộ con dấu có sẵn. |  |
| C05 | P0 | Xong | Icon Vàng là đồng tiền đầu lâu. |  |
| C06 | P0 | Xong | Icon Kim cương là viên ngọc xanh lam, khác hẳn dáng đồng tiền. |  |
| C07 | P0 | Xong | Icon Bản vẽ là cuộn giấy, có hình súng nhỏ theo từng loại. |  |
| C08 | P1 | Xong | Sáu món phụ trợ: mũi đâm, pháo mũi, mìn, phao mồi, lướt né, căng gió. |  |
| C09 | P1 | Xong | Ba loại tên có đầu khác nhau: nhọn, móc, xuyên giáp. |  |
| C10 | P1 | Còn thiếu | Icon chỉ số: sát thương, nạp đạn, tầm bắn, sát thương mỗi giây, máu, tốc độ, cung thủ, ô lắp. |  |
| C11 | P1 | Còn thiếu | Icon trait riêng cho 20 tàu. |  |
| C12 | P1 | Xong | Icon 5 sự kiện: tàu mắc cạn, tàu kho báu, đoàn buôn, mắt xoáy, thuốc súng. | hình trên tàu và ở mép màn |
| C13 | P1 | Còn thiếu | Icon thời tiết của 8 hải vực. |  |
| C14 | P1 | Còn thiếu | Icon chế độ: thử thách ngày, vô tận, truy nã, đại trùm, mùa biển. |  |
| C15 | P1 | Còn thiếu | Icon chiến tích đúng nội dung. |  |
| C16 | P1 | Còn thiếu | Icon bộ phận trùm: đuôi, pháo, mũi, vây, hàm, vòi, mắt, cánh, lõi. |  |
| C17 | P1 | Xong | Mọi icon có cùng độ dày viền, góc sáng, tỉ lệ lấp ô 80%. |  |
| C18 | P1 | Xong | Gom icon vào một atlas có mipmap để nét ở mọi cỡ. |  |
| C19 | P2 | Còn thiếu | Icon ứng dụng: mũi tàu lao tới, một phát pháo, không chữ. |  |
| D01 | P0 | Xong | Logo Pirate Fury vẽ riêng, có bản Hải Chiến San Hô. | nhận tranh bìa nếu có tệp title.png |
| D02 | P1 | Xong | Màn tải dùng tranh hải vực sắp vào, thanh tiến độ là dây thừng kéo tàu. | nhận tranh 8 biển nếu có tệp |
| D03 | P1 | Còn thiếu | Mẹo khi tải đổi theo thất bại gần nhất. |  |
| D04 | P0 | Còn thiếu | Chuẩn bị hiệu ứng ở màn mở đầu, chạy nền ở cảng, để lần ra khơi đầu không chờ. |  |
| D05 | P1 | Còn thiếu | Lần mở đầu vào thẳng trận ngắn, xong mới thấy cảng. |  |
| D06 | P2 | Còn thiếu | Camera lướt từ biển vào cảng ở lần mở đầu tiên trong ngày. |  |
| E01 | P0 | Xong | Thanh tài nguyên trên cùng có Vàng và Kim cương, mỗi loại một khay có icon. |  |
| E02 | P0 | Xong | Khu dưới còn ba việc: Trang bị, Ra khơi, Hải đồ. |  |
| E03 | P0 | Xong | "Ra khơi" to nhất màn, có tên ải, icon phần thưởng chính và độ khó. |  |
| E04 | P0 | Xong | Chuyển tay thuận, âm thanh, ngôn ngữ vào một màn Cài đặt. |  |
| E05 | P1 | Xong | Nhật ký chuyển vào Cài đặt. |  |
| E06 | P0 | Xong | Khung dưới thấp lại khoảng một phần ba, để tàu là nhân vật chính. |  |
| E07 | P1 | Còn thiếu | Ba nút tròn bên trái có nhãn và dấu báo riêng. |  |
| E08 | P1 | Xong | Hàng súng thành ba thẻ icon có viền phẩm, bỏ dạng danh sách chữ. |  |
| E09 | P1 | Xong | Dòng mục tiêu gần nhất: "Còn 3 bản vẽ để lên Lam", chạm là tới nơi săn. | có thêm nhắc lắp vũ khí còn trống |
| E10 | P1 | Xong | Chạm vào tàu thì tàu nhún, thủy thủ vẫy, chuông kêu. |  |
| E11 | P1 | Còn thiếu | Cảng đổi ánh sáng theo giờ thật: sáng, hoàng hôn, đêm có đèn. |  |
| E12 | P1 | Còn thiếu | Cảng đổi cảnh theo hải vực đang chơi. |  |
| E13 | P1 | Còn thiếu | Về cảng sau khi thắng: thủy thủ khuân kiện đồ xuống bến. |  |
| E14 | P2 | Xong | Chiến lợi phẩm trùm đã hạ được treo ở cảng. |  |
| E15 | P2 | Xong | Hải âu, cá nhảy, khói bếp để cảnh có sự sống khi đứng yên. |  |
| F01 | P0 | Xong | Thay icon nét phẳng trong thẻ bằng tranh súng (C01). |  |
| F02 | P0 | Xong | Thẻ súng thành khay gỗ viền phẩm, không phải ô màu trong suốt. | đổi hướng: bỏ khung, chỉ còn tranh và ánh sáng phẩm |
| F03 | P0 | Xong | Đường nối thành dây thừng có móc đồng, cong nhẹ, đi vuông góc ra khỏi thẻ. |  |
| F04 | P0 | Xong | Đặt thẻ theo vị trí thật của khẩu pháo để dây ngắn. |  |
| F05 | P0 | Xong | Ô khóa thu nhỏ còn nửa và lùi xuống cuối, nhường chỗ cho ô dùng được. |  |
| F06 | P0 | Xong | Làm mờ và tối cảnh quanh tàu để thẻ nổi lên. |  |
| F07 | P1 | Bỏ | Đặt tàu vào ụ gỗ hoặc vùng nước phẳng riêng, không bị đảo che. | cảnh cảng mở là hướng đã duyệt |
| F08 | P1 | Còn thiếu | Sáng khẩu pháo thật khi chạm thẻ, và sáng thẻ khi chạm khẩu pháo. |  |
| F09 | P1 | Xong | Đổi "Trái mỗi giây 11.8" thành thanh sức mạnh hai mạn có icon. |  |
| F10 | P1 | Còn thiếu | Thêm một chỉ số Sức mạnh tổng, so với mức gợi ý của ải đang chọn. |  |
| F11 | P1 | Bỏ | Hàng phụ trợ to hơn và chia nhóm: phụ trợ, độc nhất, cung. | một hàng phụ trợ gọn hơn |
| F12 | P1 | Còn thiếu | Nút "Lắp nhanh" chọn bộ mạnh nhất, hiện thay đổi trước khi nhận. |  |
| F13 | P1 | Còn thiếu | Bộ mẫu thành 3 ô có tên và hình thu nhỏ. |  |
| F14 | P1 | Còn thiếu | Kéo thẻ từ mạn này sang mạn kia để đổi súng. |  |
| F15 | P1 | Còn thiếu | Vuốt ngang để đổi tàu ngay trong kho. |  |
| F16 | P2 | Xong | Lắp xong, khẩu pháo rơi vào vị trí, thân tàu nhún và tóe bụi gỗ. | khẩu pháo bay từ kệ xuống boong rồi trượt ra cửa |
| G01 | P0 | Xong | Giảm mật độ: màn chính chỉ còn súng, so sánh và một nút. |  |
| G02 | P0 | Xong | Thẻ súng to hơn, icon chiếm 60% thẻ, tên một dòng. |  |
| G03 | P0 | Xong | Chỉ số thành thanh ngang có vạch cũ và phần tăng, số đặt cuối thanh. |  |
| G04 | P0 | Xong | Mũi tên tăng, giảm kèm màu, không chỉ đổi màu chữ. |  |
| G05 | P0 | Xong | Vòng tầm bắn đổi thành hình quạt vẽ trên mặt nước cạnh tàu. |  |
| G06 | P1 | Còn thiếu | "Bắn thử" có bia nổi: thùng gỗ vỡ và số sát thương bật lên. |  |
| G07 | P1 | Xong | Pháo chùm bắn thử tỏa 5 viên thật, Súng cối có vòng bóng rơi. |  |
| G08 | P1 | Bỏ | "Hợp đánh" thành ba icon tàu địch, sáng loại mà súng khắc chế. | dòng mô tả vai trò đủ rõ |
| G09 | P1 | Còn thiếu | Báo súng khắc chế trùm của ải đang chọn. |  |
| G10 | P1 | Còn thiếu | Nòng dài và ngắn đổi đúng hình khẩu pháo, có hình minh họa trong lựa chọn. |  |
| G11 | P1 | Xong | Ngắm hiện hình tâm ngắm trên ba kiểu mục tiêu. |  |
| G12 | P1 | Xong | Dải ô "Trái 1, Phải 1" thành sơ đồ tàu nhỏ, chạm điểm để đổi khẩu. | sơ đồ boong chụp từ đúng mô hình tàu, đúng bậc |
| G13 | P1 | Bỏ | Nút "Cả hai mạn" thành công tắc cạnh nút Lắp, nhớ lựa chọn. | đã có nút Cả hai mạn; công tắc làm tăng điểm chạm |
| G14 | P1 | Còn thiếu | Camera bay mượt giữa hai mạn, không lia qua cột buồm. |  |
| G15 | P1 | Xong | Súng còn khóa hiện hình tối, ải mở và nút tới ải đó. |  |
| H01 | P0 | Xong | Búa bằng mô hình 3D hoặc tranh. |  |
| H02 | P0 | Xong | Tia lửa là hạt có trọng lực và nảy, không phải nét thẳng tỏa đều. |  |
| H03 | P0 | Xong | Bản vẽ bay là cuộn giấy có bóng, không phải ô trắng ba gạch. |  |
| H04 | P0 | Xong | Khẩu pháo đổi chất liệu thấy rõ theo phẩm. |  |
| H05 | P0 | Xong | Khẩu pháo to ra giữa màn khi nâng, phần khung dưới trượt xuống. | camera sát khẩu pháo thật |
| H06 | P1 | Xong | Ba nhịp búa mạnh dần, có rung màn và dừng hình 40 ms ở nhịp cuối. |  |
| H07 | P1 | Xong | Khoảnh khắc lên phẩm có nền tia sáng theo màu phẩm và ruy băng tên phẩm. | tia sáng theo phẩm và số viên đinh; không dùng ruy băng |
| H08 | P1 | Xong | Lần lượt hiện từng chỉ số tăng, mỗi dòng một tiếng gõ. |  |
| H09 | P1 | Một phần | Lên Tím và Cam dài hơn, hoành tráng hơn Lam. | Tím và Cam chạy chậm hơn 16% |
| H10 | P1 | Còn thiếu | Lên Cam chuyển thẳng sang chọn nhánh, hai thẻ lớn có đoạn bắn minh họa. |  |
| H11 | P1 | Xong | Lần nâng thứ ba trong phiên trở đi, hiệu ứng tự rút ngắn. |  |
| H12 | P1 | Xong | Thiếu bản vẽ thì nút chính là "Săn ở ải 14", dẫn thẳng tới ải. | chạm thanh bản vẽ để tới ải săn |
| H13 | P1 | Xong | Nêu rõ số khẩu hưởng lợi: "4 khẩu trên tàu này mạnh lên". |  |
| I01 | P0 | Xong | Nút Nâng là nút nổi nhất khi đủ vàng. |  |
| I02 | P0 | Xong | Đường 5 bậc nằm ngang, mỗi mốc có icon món mở ra (thêm pháo, thêm ô). |  |
| I03 | P0 | Xong | Chỉ hiện ba chỉ số chính bằng thanh. |  |
| I04 | P0 | Xong | Bỏ hàng số nhỏ màu xanh bên dưới, gộp vào thanh như màn súng. |  |
| I05 | P1 | Xong | Khi nâng, từng món bay vào vị trí: giáp, buồm, đèn, pháo, vương miện. |  |
| I06 | P1 | Còn thiếu | Giàn giáo và bụi gỗ che tàu nửa giây rồi mở ra dáng mới. |  |
| I07 | P1 | Xong | Sóng tỏa, chim bay lên, thủy thủ reo khi xong. |  |
| I08 | P1 | Một phần | Thẻ so sánh trước và sau, kéo thanh giữa để xem hai dáng tàu. | tên bậc cũ và mới đặt cạnh nhau; không có thanh kéo |
| I09 | P1 | Còn thiếu | Trait có đoạn minh họa 3 giây trên biển. |  |
| I10 | P1 | Còn thiếu | Tàu khóa hiện bóng tối và tiến độ mở, ví dụ "3/5 vòng". |  |
| I11 | P1 | Xong | Nút "Chọn tàu" kèm hiệu ứng tàu vào vị trí ở cảng. |  |
| I12 | P1 | Xong | Báo giảm nửa giá bằng giá cũ gạch ngang và nhãn "Đã từng đạt bậc này". |  |
| I13 | P2 | Còn thiếu | Chế độ ngắm tàu: ẩn giao diện, xoay và phóng tự do, chụp ảnh. |  |
| J01 | P0 | Xong | Lưới 3 cột, thẻ to hơn, cuộn dọc. |  |
| J02 | P0 | Xong | Đổi "I · 16.3 m" thành sao bậc và icon trait. |  |
| J03 | P1 | Xong | Chụp tàu to hơn trong thẻ, nền biển theo hải vực. |  |
| J04 | P1 | Xong | Tàu chưa mở để bóng tối, có điều kiện và thanh tiến độ. |  |
| J05 | P1 | Còn thiếu | Lọc: đã có, nâng được, hợp ải này. |  |
| J06 | P1 | Còn thiếu | Nhãn "Hợp biển này" theo điều kiện hải vực. |  |
| J07 | P1 | Còn thiếu | Thanh bộ sưu tập 6/20 có quà theo mốc. |  |
| J08 | P2 | Còn thiếu | Bộ xem bậc I–V chuyển vào màn chi tiết, để lưới gọn. |  |
| K01 | P0 | Xong | Lưới 15 món có tranh, thay cho 5 dòng chữ mỗi trang. |  |
| K02 | P0 | Xong | Chọn món thì ô trên tàu và phần mô tả đổi ngay, không rời màn. |  |
| K03 | P1 | Còn thiếu | Nhóm theo Lửa, Băng, Sét, Độc, Đặc biệt. |  |
| K04 | P1 | Còn thiếu | Gợi ý kết hợp: "Đóng băng cả cụm, hợp với Pháo chùm". |  |
| K05 | P1 | Còn thiếu | Đoạn minh họa ngắn cho mỗi món. |  |
| K06 | P1 | Còn thiếu | Món từ trùm có chân dung trùm và nút tới ải. |  |
| K07 | P1 | Còn thiếu | Món đang lắp thấy được trên thân tàu. |  |
| K08 | P1 | Còn thiếu | Thức tỉnh có ba mảnh ghép và hiệu ứng riêng. |  |
| K09 | P0 | Xong | Thẻ tách hẳn khỏi nền. |  |
| L01 | P0 | Xong | Ghép giấy hải đồ với 8 tranh hải vực đã có trong `regions46.png`. |  |
| L02 | P0 | Xong | Đảo vẽ tay thay cho các mảng viền ngẫu nhiên. |  |
| L03 | P0 | Xong | Mốc ải là cọc gỗ, cờ hoặc đảo nhỏ. |  |
| L04 | P0 | Xong | Hình tàu đang dùng nằm ở ải hiện tại và chạy theo đường khi qua ải. |  |
| L05 | P0 | Xong | Ải trùm to gấp đôi, có bóng trùm trồi lên từ biển. |  |
| L06 | P1 | Xong | Phần thưởng ải là hàng icon, không phải câu chữ. |  |
| L07 | P1 | Xong | Biến cố của ải là icon theo thứ tự chặng. |  |
| L08 | P1 | Còn thiếu | Độ khó so với sức mạnh hiện tại: vừa sức, khó, rất khó. |  |
| L09 | P1 | Xong | Vuốt ngang để đổi hải vực, kéo để xem bản đồ. |  |
| L10 | P1 | Xong | Hải vực chưa tới phủ mây hoặc sương, mở ra có hiệu ứng tan. |  |
| L11 | P1 | Còn thiếu | Lần đầu vào hải vực có thẻ giới thiệu: tên, thời tiết, địch mới, món mới. |  |
| L12 | P1 | Xong | Bố cục đường đi khác nhau giữa 8 hải vực. |  |
| L13 | P2 | Xong | Sóng, la bàn, bóng mây chuyển động chậm trên giấy. |  |
| M01 | P0 | Xong | Khay HUD trên cùng có nền men tối và viền đồng. |  |
| M02 | P0 | Xong | Thanh máu dài hơn, có icon thân tàu, vệt máu vừa mất và số. | có vệt máu mất, số cộng trừ, rung |
| M03 | P0 | Xong | Dưới 30% máu: mép màn đỏ, tiếng chuông, thanh máu rung. |  |
| M04 | P0 | Xong | Đồng hồ và chặng gộp thành thanh hành trình có mốc ngã rẽ, tinh anh, trùm. | thanh hành trình có ngã rẽ và trùm |
| M05 | P0 | Xong | Nút Bão pháo là vô lăng hoặc nòng pháo, năng lượng dâng bên trong. | thuốc súng dâng trong nút |
| M06 | P0 | Xong | Khi Bão pháo đầy: nút bừng sáng, phập phồng, có tiếng báo và rung ngắn. |  |
| M07 | P0 | Xong | Bỏ số phần trăm trên nút, dùng mức đầy. |  |
| M08 | P0 | Xong | Sơ đồ súng ở góc dưới vẽ lại theo dáng tàu từ trên xuống. |  |
| M09 | P0 | Xong | Nút buồm riêng có vòng hồi. | nhãn có hình buồm và giây hồi |
| M10 | P1 | Còn thiếu | Tàu có 4–6 khẩu: gom theo mạn, không chen các vòng tròn nhỏ. |  |
| M11 | P1 | Còn thiếu | Dải mờ trên mặt nước cho thấy tầm và mạn sắp bắn. |  |
| M12 | P1 | Còn thiếu | Mục tiêu đang ngắm có dấu móc nhỏ. |  |
| M13 | P1 | Xong | Mũi tên báo địch ngoài màn có hình loại địch, to dần khi gần. | có vòng báo đòn sắp bắn |
| M14 | P1 | Xong | Mũi tên không đè lên tàu và HUD. |  |
| M15 | P1 | Xong | Thanh máu địch bo góc, chỉ hiện khi bị đánh, tinh anh có khung riêng. |  |
| M16 | P1 | Xong | Tàu kho báu có vòng đếm ngược thay cho chữ "Vàng · 12s". |  |
| M17 | P1 | Xong | Súng tinh anh rơi hiện icon súng, vòng nạp to và rõ. |  |
| M18 | P1 | Xong | Nhặt kiện: icon bay về đúng mạn trên sơ đồ súng, bỏ thông báo dài. | hình cuộn giấy và số cộng ngay cạnh khẩu súng |
| M19 | P1 | Xong | Số sát thương có ba cỡ, gộp khi dồn dập, tắt được trong cài đặt. | ba cỡ, có công tắc |
| M20 | P1 | Một phần | Khép vòng có đường sáng nối, chữ đếm số tàu trong vòng. | có vòng gợi ý lần đầu; chưa đếm số tàu trong vòng |
| M21 | P1 | Một phần | Lướt sát có vệt gió, tiếng vút và chuỗi x1, x2, x3. | chuỗi nhân số và thời gian còn lại; thiếu vệt gió |
| M22 | P1 | Một phần | Cờ ngã rẽ là hai cổng phao lớn: êm màu xanh có hải âu, dữ có mây đen và đầu lâu. | cờ có hình thưởng; chưa phải cổng phao |
| M23 | P1 | Xong | Phần thưởng ngã rẽ ghi ngay ở cổng bằng icon. |  |
| M24 | P1 | Xong | Cần lái có bánh lái mờ, hiện nơi chạm và mờ dần khi quen. |  |
| M25 | P1 | Còn thiếu | HUD mờ đi khi tàu người chơi chạy phía dưới. |  |
| N01 | P0 | Xong | Trùm xuất hiện có đoạn giới thiệu 1,5 giây: thanh đen, tên, tiếng gầm. |  |
| N02 | P0 | Xong | Thanh trùm có khung riêng, tên trùm, chân dung nhỏ. | có tranh khi trùm xuất hiện |
| N03 | P0 | Xong | Ba bộ phận thành ba icon có thanh nhỏ, vỡ thì nứt và tắt. |  |
| N04 | P1 | Còn thiếu | Bộ phận yếu sáng lên trên thân trùm khi trong tầm ngắm. |  |
| N05 | P1 | Xong | Vỡ bộ phận: dừng hình ngắn, mảnh văng, thanh trùm rung, đồ rơi sáng. |  |
| N06 | P1 | Còn thiếu | Tháo hẳn mảnh khỏi mô hình trùm. |  |
| N07 | P1 | Xong | Vùng báo đòn thống nhất: viền đỏ đầy dần đúng lúc đòn giáng. |  |
| N08 | P1 | Còn thiếu | Trùm chìm: chậm hình, nổ nhiều nhịp, nhạc cắt rồi vào khúc chiến thắng. |  |
| O01 | P0 | Xong | Phần thưởng là hàng thẻ lật lần lượt. |  |
| O02 | P0 | Xong | Tàu mới, súng mới có màn riêng toàn cảnh với mô hình 3D xoay. | tàu mới chiếm khung hình |
| O03 | P0 | Xong | Vàng và bản vẽ chạy số, tiền xu bay về khay. |  |
| O04 | P0 | Xong | Thắng và thua khác hẳn: cờ và nắng khi thắng, mảnh buồm chìm khi thua. |  |
| O05 | P1 | Còn thiếu | Chỉ nêu ba thành tích nổi bật, phần còn lại vào "Chi tiết". |  |
| O06 | P1 | Xong | Nút "Nâng ngay" dẫn thẳng tới món đủ bản vẽ. |  |
| O07 | P1 | Xong | Thanh tiến độ món sắp mở nhích lên trước mắt. |  |
| O08 | P1 | Còn thiếu | Khi thua: cho biết bị gì đánh chìm và một gợi ý cụ thể. |  |
| O09 | P1 | Còn thiếu | Kỷ lục mới có dấu sáp đóng xuống. |  |
| O10 | P1 | Xong | Tạm dừng tách khỏi màn kết quả: Tiếp tục, Cài đặt, Bỏ chuyến. |  |
| P01 | P0 | Bỏ | Sổ chiến tích là cuốn sổ da mở, dùng tranh sổ đã có. | sổ dùng kệ tối chung một phong cách |
| P02 | P1 | Còn thiếu | Thử thách chưa đạt hiện bóng mờ của phần thưởng. |  |
| P03 | P1 | Xong | Gộp "Sổ chiến tích" và "Chiến tích tàu" vào một nơi có tab. |  |
| P04 | P1 | Còn thiếu | Đạt xong có nút Nhận, bấm mới bung quà. |  |
| P05 | P0 | Xong | Hải trình thành các tấm áp phích chế độ chơi có tranh, thay cho chồng nút. |  |
| P06 | P1 | Còn thiếu | Thử thách ngày cho thấy tàu và bộ súng bằng hình, có đếm ngược sang ngày mới. |  |
| P07 | P0 | Xong | Truy nã là ba tờ giấy ghim trên bảng gỗ, có chân dung mục tiêu. |  |
| P08 | P1 | Xong | Truy nã nhận xong đóng dấu "ĐÃ BẮT". |  |
| P09 | P1 | Xong | Mùa biển có dải phần thưởng 12 vé, thấy buồm Tinh Vân ở cuối. |  |
| P10 | P1 | Xong | Kho báu là quầy hàng có tranh, tách đổi tiền và giao diện. |  |
| P11 | P1 | Xong | Buồm mới xem trước ngay trên tàu của mình trước khi đổi. |  |
| P12 | P1 | Xong | Đổi tiền có xác nhận, hiện số trước và sau. | chọn rồi mới mua |
| Q01 | P0 | Xong | Chốt ba thời lượng: 90 ms phản hồi, 180 ms thẻ, 280 ms màn. |  |
| Q02 | P0 | Xong | Khung trượt lên khi mở, trượt xuống khi đóng. |  |
| Q03 | P0 | Một phần | Thẻ trong lưới hiện lần lượt, cách nhau 30 ms, tổng không quá 300 ms. | chỉ ở đội tàu và kết quả |
| Q04 | P1 | Xong | Số tiền luôn chạy từ cũ sang mới. |  |
| Q05 | P1 | Xong | Chọn thẻ thì thẻ nhô lên, thẻ khác lùi nhẹ. |  |
| Q06 | P1 | Còn thiếu | Bấm nút khóa thì ổ khóa lắc, kèm điều kiện mở. |  |
| Q07 | P1 | Còn thiếu | Ra khơi: khung tách ra, camera hạ xuống, tàu chạy khỏi bến rồi vào trận liền mạch. |  |
| Q08 | P1 | Xong | Khóa bấm trong lúc chuyển màn để không mở hai màn. |  |
| Q09 | P2 | Bỏ | Giao diện nghiêng nhẹ theo độ nghiêng máy, tắt được. | gây chóng mặt, lợi ích nhỏ |
| R01 | P0 | Còn thiếu | Bộ âm giao diện: chạm, mở, đóng, chọn, lắp, khóa, thiếu tiền. |  |
| R02 | P0 | Còn thiếu | Âm riêng cho bản vẽ, vàng, kim cương. |  |
| R03 | P1 | Còn thiếu | Búa, thép nóng, hơi nước cho nâng súng. |  |
| R04 | P1 | Còn thiếu | Nhạc nhỏ lại khi có khoảnh khắc mở khóa. |  |
| R05 | P1 | Còn thiếu | Tách âm lượng nhạc, hiệu ứng, giao diện. |  |
| R06 | P1 | Còn thiếu | Đổi cao độ nhẹ khi âm lặp lại liên tục. |  |
| R07 | P1 | Xong | Bật quyền rung trên Android, chia ba mức nhẹ, vừa, mạnh, tắt được. |  |
| R08 | P1 | Còn thiếu | Tiếng nền cảng: sóng, gỗ kẽo kẹt, hải âu. |  |
| S01 | P0 | Xong | Dạy từng động tác trong trận bằng tình huống, không bằng khung chữ. | 11 bài học, mỗi bài hiện một lần đúng lúc |
| S02 | P0 | Xong | Bàn tay minh họa kéo lái ở lần đầu, biến mất khi người chơi làm được. |  |
| S03 | P0 | Một phần | Lần đầu mỗi mạn bắn: chậm hình ngắn, sáng tầm bắn bên đó. | tô sáng tầm bắn mỗi mạn ở phát đầu; không chậm hình |
| S04 | P1 | Xong | Mở dần các nút ở cảng theo tiến độ. |  |
| S05 | P1 | Xong | Lần nâng súng đầu tiên có dẫn tay từ kết quả tới lò rèn. |  |
| S06 | P1 | Còn thiếu | Giới thiệu từng súng mới bằng một trận bắn thử ngắn. |  |
| S07 | P1 | Xong | Hướng dẫn xem lại được trong Cài đặt. | nút Xem lại chỉ dẫn |
| T01 | P0 | Xong | Chừa vùng tai thỏ và thanh cử chỉ ở màn dọc. |  |
| T02 | P0 | Xong | Thử các tỉ lệ 16:9, 19,5:9, 20:9, 21:9 và máy bảng. |  |
| T03 | P1 | Xong | Các khung giữa màn dồn thao tác xuống nửa dưới trên máy dài. |  |
| T04 | P1 | Còn thiếu | Tay trái đảo cả nút chính ở cảng và kho, không chỉ nút Bão pháo. |  |
| T05 | P1 | Xong | Cỡ chữ lớn, giảm chuyển động, giảm rung màn, chế độ mù màu. | chữ lớn, giảm chuyển động, số sát thương; phẩm đọc được không cần màu |
| T06 | P0 | Xong | Rà mọi chuỗi tiếng Anh. |  |
| T07 | P1 | Còn thiếu | Thử tiếng Anh dài hơn 40% ở mọi nút. |  |
| T08 | P1 | Xong | Thống nhất thuật ngữ: Bậc cho tàu, Phẩm cho súng, Cấp cho tăng tạm trong chuyến. |  |
| T09 | P1 | Xong | Thống nhất tên màn: Kho trang bị, Xưởng tàu, Xưởng pháo đang chồng nghĩa. |  |
| T10 | P1 | Xong | Nút Back của Android lùi đúng một màn, ở cảng thì hỏi thoát. |  |
| U01 | P0 | Còn thiếu | Chỉ vẽ lại phần thay đổi. |  |
| U02 | P0 | Còn thiếu | Đo trên máy ARM tầm trung, mục tiêu 60 FPS ở cảng và 30 FPS ổn định trong trận đông. |  |
| U03 | P1 | Còn thiếu | Giới hạn 30 FPS khi đứng yên ở cảng để đỡ nóng máy. |  |
| U04 | P1 | Còn thiếu | Gom ảnh giao diện, nén ASTC, bỏ khỏi gói các ảnh 5.2 không còn dùng. |  |
| U05 | P1 | Xong | Mức đồ họa tự chọn ở lần chạy đầu, đổi được trong Cài đặt. |  |
| V01 | P0 | Một phần | Chụp tự động mọi màn ở 5 tỉ lệ, 2 ngôn ngữ, và so với bản trước. | 5 cỡ màn, 2 ngôn ngữ, thêm chế độ chữ lớn; chưa so ảnh với bản trước |
| V02 | P0 | Xong | Test tự động: không chữ dưới cỡ 20, không nút dưới 88, không hai nút chồng nhau. |  |
| V03 | P0 | Xong | Thử hồ sơ mới, giữa game và đã xong 80 ải cho từng màn. |  |
| V04 | P0 | Còn thiếu | 5 người chưa biết game tự lắp và nâng một khẩu súng, không gợi ý. |  |
| V05 | P1 | Còn thiếu | Xem ảnh màn trong 3 giây rồi hỏi "bấm gì tiếp". |  |
| V06 | P1 | Còn thiếu | Thử dưới nắng và ở độ sáng thấp. |  |
| W01 | P0 | Xong | Món được nâng hoặc mua chiếm giữa màn, nền tối lại, khung và nút khác lùi đi. |  |
| W02 | P0 | Xong | Tiền bay từ khay tiền tới món đồ, số ở khay tụt theo từng đồng, không trừ thẳng. | đồng tiền và kim cương bay từ khay vào món đồ |
| W03 | P0 | Xong | Cú chạm chính có dừng hình 40 đến 70 ms, chớp sáng, rung màn, tiếng trầm và rung máy cùng một khung hình. |  |
| W04 | P0 | Xong | Sau cú chạm có 200 ms gần như yên tĩnh rồi mới lộ món mới. |  |
| W05 | P0 | Xong | Bốn mức hoành tráng: đổi 0,4 giây, mua 0,9 giây, nâng Lam 1,6 giây, Tím, Cam và bậc tàu 2,5 đến 3 giây. |  |
| W06 | P0 | Xong | Chạm một lần để nhảy tới kết quả. |  |
| W07 | P1 | Xong | Kết thúc luôn có một câu lợi ích lớn: "Sát thương 20 → 35", không phải "Đã nâng". |  |
| W08 | P1 | Còn thiếu | Dư âm: món mới còn ánh lên vài giây và mang nhãn "Mới" tới khi được xem. |  |
| W09 | P0 | Bỏ | Khẩu pháo rời tàu, bay vào đe trong cảnh lò rèn, nâng xong bay về lắp lại lên tàu. | súng được rèn ngay trên boong, không rời tàu |
| W10 | P0 | Xong | Người chơi chạm theo ba nhịp búa. |  |
| W11 | P0 | Xong | Nòng nung đỏ dần qua từng nhịp, nhúng nước bốc hơi, tan hơi thì lộ màu phẩm mới. |  |
| W12 | P1 | Còn thiếu | Phát bắn mừng phá tan một bia nổi, số sát thương mới bật lên từ bia. |  |
| W13 | P1 | Còn thiếu | Mọi khẩu cùng loại trên tàu sáng lên lần lượt, cho thấy cả tàu mạnh hơn. |  |
| W14 | P0 | Bỏ | Tàu vào ụ, đèn tắt, từng phần mới gắn vào theo nhịp: giáp, pháo, buồm, cờ. | tàu nâng ngay tại cảng |
| W15 | P0 | Xong | Mỗi phần gắn vào làm một chỉ số tăng, thay vì tăng tất cả cùng lúc. |  |
| W16 | P0 | Xong | Cảnh kết: camera hạ thấp nhìn lên, buồm bung, pháo hai mạn cùng bắn, sóng tràn mép màn. |  |
| W17 | P1 | Còn thiếu | Mở ô mới thì ô đó bung khóa và mời lắp ngay. |  |
| W18 | P0 | Xong | Kho báu là quầy hàng có kệ và món đồ thật. | kệ gỗ, hàng không khung |
| W19 | P0 | Xong | Vàng: rương bật nắp, tiền phun thành vòi rồi chảy vào khay. |  |
| W20 | P0 | Xong | Bản vẽ: cuộn giấy mở ra thấy hình khẩu súng, rồi bay vào đúng thẻ súng, thanh tiến độ nhích lên. |  |
| W21 | P0 | Một phần | Buồm mới: xem trước trên tàu của mình, mua xong buồm cũ rơi xuống, buồm mới kéo lên và no gió. | xem trước trên tàu; chưa có cảnh hạ buồm cũ |
| W22 | P1 | Xong | Đủ bản vẽ sau khi mua thì hiện ngay nút "Nâng luôn". | nút Nâng luôn |
| W23 | P1 | Xong | Thiếu tiền: khay tiền rung, hiện số còn thiếu và nơi kiếm. |  |
| W24 | P1 | Còn thiếu | Mua nhiều lần liên tiếp được bằng nút giữ, hiệu ứng nhanh dần. |  |
| W25 | P0 | Xong | Lắp súng: khẩu cũ kéo vào trong, khẩu mới trượt ra cửa pháo, khóa "cạch", tàu nhún. |  |
| W26 | P0 | Xong | Đổi nòng: ống nòng dài ra hoặc rút lại trước mắt, hình quạt tầm bắn co giãn theo. |  |
| W27 | P0 | Một phần | Đổi cách ngắm: ba tàu mẫu trên biển, tâm ngắm nhảy sang đúng mục tiêu rồi bắn thử. | ba mục tiêu mẫu và tâm ngắm nhảy; không bắn thử theo từng kiểu |
| W28 | P0 | Xong | Đổi mìn, phao, mũi, buồm: camera lia tới đúng chỗ trên tàu và món đó tự trình diễn một lần. |  |
| W29 | P1 | Còn thiếu | Đổi tên cho cung: cung thủ trên boong bắn một mũi tên loại mới. |  |
| W30 | P1 | Một phần | Áp bộ mẫu: các món bay vào tàu lần lượt trong 0,8 giây, kèm tổng sức mạnh cũ và mới. | chưa hiện tổng sức mạnh cũ và mới |
| W31 | P1 | Còn thiếu | Lắp vũ khí độc nhất: thân tàu nhuốm nguyên tố của món đó trong một giây. |  |
| W32 | P1 | Còn thiếu | Chọn tàu: tàu cũ rời bến, tàu mới lướt vào, thủy thủ chào. |  |
