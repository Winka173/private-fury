# Pirate Fury · Danh sách polish UI/UX lên mức production

Rà ngày 31/12/2026 trên bản 0.4.0 và bản mẫu Kho trang bị mới, bằng ảnh chụp trong game và code vẽ giao diện.

**Cách đọc**
- **P0** là thứ làm game trông như prototype hoặc gây bấm nhầm. **P1** là mức cần có khi phát hành. **P2** là phần làm game nổi bật.
- **Code** là làm được bằng code và tài sản sẵn có. **Render** là chụp hình từ mô hình 3D trong game. **Art** là cần tranh mới.
- Các con số (kích thước, thời lượng) là đề xuất ban đầu, chỉnh lại khi thử trên điện thoại.

## Vì sao hiện tại trông như prototype

1. **Hai phong cách đang đánh nhau.** Game có sẵn tranh đẹp (la bàn, đe rèn, thuyền trưởng, sổ da trong `Seals52` và `Quarters52`), nhưng nút, súng và ô lắp lại là nét vẽ phẳng bằng code.
2. **Mọi thứ cùng một chất liệu.** Nút, thẻ, ô khóa, danh sách đều là hình chữ nhật vát góc màu xanh đen. Mắt không phân biệt được cái nào bấm được.
3. **Vàng kim dùng cho mọi việc.** Tiêu đề, chữ phụ, viền, icon và nút chính cùng màu, nên không có điểm nhấn.
4. **Chữ thay cho hình.** Phần thưởng, thông số, chế độ chơi đều là dòng chữ ngăn bằng dấu "·" và "/".
5. **Giao diện không phản hồi.** Nút không lún, màn chuyển tức thì, số nhảy thẳng.

## Hướng mỹ thuật đề xuất: gỗ, đồng, hải đồ

| Chất liệu | Dùng cho |
| --- | --- |
| Gỗ sẫm viền đồng, đinh tán | Khung màn, thanh dưới, ô lắp trang bị |
| Giấy hải đồ cũ | Bản đồ, sổ chiến tích, nhật ký, lệnh truy nã, thẻ mô tả |
| Men xanh đen | HUD trong trận, nền sau số liệu |
| Đồng đánh bóng | Chỉ nút hành động chính |
| Sáp đỏ | Con dấu hoàn thành, đã nhận, cảnh báo |

---

## A. Nền tảng: màu, chữ, lưới

- [ ] **A01 · P0 · Code** — Lập một file token duy nhất cho màu, cỡ chữ, khoảng cách, thời lượng. Hiện các mã màu nằm rải trong từng hàm vẽ.
- [ ] **A02 · P0 · Code** — Chỉ dùng vàng đồng đặc cho nút chính. Mỗi màn tối đa một nút loại này.
- [ ] **A03 · P0 · Code** — Xanh lá chỉ nghĩa là "nâng được" hoặc "tốt hơn". Bỏ xanh lá ở thanh máu, thanh tiến độ và chữ quà.
- [ ] **A04 · P0 · Code** — Đỏ san hô chỉ nghĩa là địch, kém hơn hoặc thiếu tiền.
- [ ] **A05 · P0 · Code** — Chốt bốn màu phẩm Thường, Lam, Tím, Cam và dùng y hệt ở thẻ, viền ô, chữ, tia sáng, kiện đồ.
- [ ] **A06 · P0 · Code** — Phẩm không chỉ phân biệt bằng màu: thêm 0, 1, 2, 3 viên đinh hoặc sao để người mù màu vẫn đọc được.
- [ ] **A07 · P0 · Code** — Thang chữ còn 6 cỡ trên khung 720: 48 tiêu đề, 36 tên, 28 số, 24 nút, 22 nội dung, 20 phụ. Hiện có cỡ 11 đến 19.
- [ ] **A08 · P0 · Code** — Cấm hàm tự co chữ xuống dưới 20. Dài quá thì xuống dòng, rút gọn hoặc đổi bố cục.
- [ ] **A09 · P0 · Code** — Lora chỉ cho tên riêng và tiêu đề, Be Vietnam Pro cho phần còn lại.
- [ ] **A10 · P1 · Code** — Dùng số có bề rộng đều cho đồng hồ, tiền, máu, để chữ không rung khi số đổi.
- [ ] **A11 · P1 · Code** — Thêm nét đậm cho Be Vietnam Pro ở nút và số quan trọng.
- [ ] **A12 · P0 · Code** — Lưới 8 điểm, lề ngoài 24, khoảng giữa thẻ 12, giữa nhóm 24. Hiện các khoảng lệch nhau 3, 5, 6, 7.
- [ ] **A13 · P0 · Code** — Bỏ chuỗi ngăn bằng "·" và "/". Mỗi dữ kiện thành một cụm icon kèm số.
- [ ] **A14 · P1 · Code** — Viết số thống nhất: 1.240 tiếng Việt, 1,240 tiếng Anh, 12,4K khi quá dài.
- [ ] **A15 · P1 · Code** — Tương phản chữ nội dung tối thiểu 4,5:1. Kiểm tra lại các chữ xám xanh trên nền tối.
- [ ] **A16 · P1 · Code** — Bóng đổ một hướng, một độ mờ cho toàn bộ giao diện, khớp hướng nắng trong cảnh 3D.

## B. Khung, nút và thành phần chung

- [ ] **B01 · P0 · Art** — Khung chính dạng 9 mảnh: gỗ sẫm, nẹp đồng, góc đúc. Hiện một ảnh khung bị kéo giãn theo từng kích thước màn.
- [ ] **B02 · P0 · Art** — Khung giấy hải đồ dạng 9 mảnh, mép sờn, có nếp gấp nhẹ.
- [ ] **B03 · P0 · Art** — Nút chính bằng đồng dập nổi, có dày cạnh, vệt sáng trên và bóng dưới.
- [ ] **B04 · P0 · Art** — Nút phụ bằng gỗ viền đồng mảnh, tối hơn nút chính rõ rệt.
- [ ] **B05 · P0 · Art** — Nút nâng cấp bằng men xanh lá viền đồng. Nút xanh trong bản mẫu quá phẳng và sáng, lạc khỏi nền.
- [ ] **B06 · P0 · Art** — Nút nguy hiểm (bỏ chuyến) màu đỏ gạch, tách xa nút tiếp tục.
- [ ] **B07 · P0 · Code** — Đủ 5 trạng thái mỗi nút: thường, đang nhấn, khóa, thiếu tiền, đang chờ.
- [ ] **B08 · P0 · Code** — Khi nhấn, nút lún 3 điểm, tối nhẹ và bật lại trong 90 ms.
- [ ] **B09 · P0 · Code** — Kích hoạt lúc nhả tay trong nút. Hiện nút chạy ngay khi chạm xuống, không rút tay ra để hủy được.
- [ ] **B10 · P0 · Code** — Vùng chạm tối thiểu 88 × 88 trên khung 720, hai nút cách nhau ít nhất 12.
- [ ] **B11 · P0 · Code** — Nút quay lại thành mũi tên đồng cố định ở góc dưới trái. Bỏ các nút "Về cảng" to ở giữa.
- [ ] **B12 · P1 · Art** — Thẻ vật phẩm chuẩn: nền theo phẩm, khay chìm, icon nổi, dải tên, góc trạng thái.
- [ ] **B13 · P1 · Art** — Ô trống có hình chìm của món cần lắp (nòng súng, mũi tàu, neo) thay vì vòng tròn rỗng.
- [ ] **B14 · P1 · Art** — Ô khóa có xích và ổ khóa đồng, kèm điều kiện mở một dòng.
- [ ] **B15 · P1 · Art** — Thanh tiến độ có rãnh chìm, đầu đồng, chất lỏng bên trong và vệt sáng chạy.
- [ ] **B16 · P1 · Art** — Tab dạng thẻ gỗ treo, tab đang chọn nhô lên và nối liền với khung.
- [ ] **B17 · P1 · Art** — Dải ruy băng vải cho tiêu đề lớn (chiến thắng, mở khóa).
- [ ] **B18 · P1 · Art** — Dấu ▲ nâng được thành huy hiệu đồng men xanh, cùng kích thước ở mọi màn.
- [ ] **B19 · P1 · Code** — Thông báo ngắn trượt từ trên xuống, tự xếp hàng, không che thanh máu trùm. Hiện thông báo nhặt đồ nằm sát ngay dưới thanh trùm.
- [ ] **B20 · P1 · Code** — Hộp xác nhận chung cho việc tốn nhiều tài nguyên hoặc bỏ chuyến.
- [ ] **B21 · P1 · Code** — Chạm giữ một chỉ số hoặc vật phẩm để xem giải thích.
- [ ] **B22 · P1 · Code** — Danh sách dài cuộn có quán tính, mờ dần ở mép. Bỏ nút lật trang "‹ 2/3 ›".
- [ ] **B23 · P2 · Code** — Vệt sáng lướt qua nút chính mỗi 6 giây khi người chơi chưa bấm.

## C. Bộ icon

- [ ] **C01 · P0 · Art** — Bốn icon súng vẽ kiểu tranh như bộ con dấu, cùng góc 3/4, cùng ánh sáng. Đề bài ở `ART-BRIEF-CODEX.md`. Hiện là nét phẳng, bốn loại nhìn gần như nhau.
- [ ] **C02 · P0 · Art** — Mỗi súng có dáng nhận ra khi chỉ còn 40 điểm: Đại bác một nòng dài, Liên thanh nhiều nòng nhỏ, Pháo chùm miệng loe, Súng cối ngắn và mập.
- [ ] **C03 · P0 · Code** — Phẩm thể hiện bằng khung, số đinh và ánh sáng quanh một tranh gốc, không vẽ 4 bản dễ lệch dáng.
- [ ] **C04 · P0 · Art** — 15 icon vũ khí độc nhất riêng, kiểu tranh vẽ như bộ con dấu có sẵn. Hiện Pháo sương Hải Long dùng hình cuốn sách.
- [ ] **C05 · P0 · Art** — Icon Vàng là đồng tiền đầu lâu. Hiện dùng hình viên kim cương trong vòng tròn, dễ nhầm với Kim cương.
- [ ] **C06 · P0 · Art** — Icon Kim cương là viên ngọc xanh lam, khác hẳn dáng đồng tiền.
- [ ] **C07 · P0 · Art** — Icon Bản vẽ là cuộn giấy, có hình súng nhỏ theo từng loại.
- [ ] **C08 · P1 · Art** — Sáu món phụ trợ: mũi đâm, pháo mũi, mìn, phao mồi, lướt né, căng gió.
- [ ] **C09 · P1 · Art** — Ba loại tên có đầu khác nhau: nhọn, móc, xuyên giáp.
- [ ] **C10 · P1 · Art** — Icon chỉ số: sát thương, nạp đạn, tầm bắn, sát thương mỗi giây, máu, tốc độ, cung thủ, ô lắp.
- [ ] **C11 · P1 · Art** — Icon trait riêng cho 20 tàu.
- [ ] **C12 · P1 · Art** — Icon 5 sự kiện: tàu mắc cạn, tàu kho báu, đoàn buôn, mắt xoáy, thuốc súng.
- [ ] **C13 · P1 · Art** — Icon thời tiết của 8 hải vực.
- [ ] **C14 · P1 · Art** — Icon chế độ: thử thách ngày, vô tận, truy nã, đại trùm, mùa biển.
- [ ] **C15 · P1 · Art** — Icon chiến tích đúng nội dung. Hiện "Khép 5 vòng" dùng ngọn hải đăng, "Lướt sát 20 viên đạn" dùng chén ngọc.
- [ ] **C16 · P1 · Art** — Icon bộ phận trùm: đuôi, pháo, mũi, vây, hàm, vòi, mắt, cánh, lõi.
- [ ] **C17 · P1 · Code** — Mọi icon có cùng độ dày viền, góc sáng, tỉ lệ lấp ô 80%.
- [ ] **C18 · P1 · Code** — Gom icon vào một atlas có mipmap để nét ở mọi cỡ.
- [ ] **C19 · P2 · Art** — Icon ứng dụng: mũi tàu lao tới, một phát pháo, không chữ. Thử ở cỡ 48.

## D. Màn tải và mở đầu

- [ ] **D01 · P0 · Art** — Logo Pirate Fury vẽ riêng, có bản Hải Chiến San Hô. Hiện là chữ Lora thường.
- [ ] **D02 · P1 · Code** — Màn tải dùng tranh hải vực sắp vào, thanh tiến độ là dây thừng kéo tàu.
- [ ] **D03 · P1 · Code** — Mẹo khi tải đổi theo thất bại gần nhất.
- [ ] **D04 · P0 · Code** — Chuẩn bị hiệu ứng ở màn mở đầu, chạy nền ở cảng, để lần ra khơi đầu không chờ. Lượt cài sạch trên giả lập từng mất khoảng 29 giây.
- [ ] **D05 · P1 · Code** — Lần mở đầu vào thẳng trận ngắn, xong mới thấy cảng.
- [ ] **D06 · P2 · Code** — Camera lướt từ biển vào cảng ở lần mở đầu tiên trong ngày.

## E. Cảng

- [ ] **E01 · P0 · Code** — Thanh tài nguyên trên cùng có Vàng và Kim cương, mỗi loại một khay có icon. Hiện chỉ có số Vàng nhỏ dưới icon.
- [ ] **E02 · P0 · Code** — Khu dưới còn ba việc: Trang bị, Ra khơi, Hải đồ. Hiện có hơn 10 nút trong một khung.
- [ ] **E03 · P0 · Code** — "Ra khơi" to nhất màn, có tên ải, icon phần thưởng chính và độ khó.
- [ ] **E04 · P0 · Code** — Chuyển tay thuận, âm thanh, ngôn ngữ vào một màn Cài đặt.
- [ ] **E05 · P1 · Code** — Nhật ký chuyển vào Cài đặt. Đây là công cụ thử nghiệm, người chơi không cần ở cảng.
- [ ] **E06 · P0 · Code** — Khung dưới thấp lại khoảng một phần ba, để tàu là nhân vật chính.
- [ ] **E07 · P1 · Code** — Ba nút tròn bên trái có nhãn và dấu báo riêng.
- [ ] **E08 · P1 · Code** — Hàng súng thành ba thẻ icon có viền phẩm, bỏ dạng danh sách chữ.
- [ ] **E09 · P1 · Code** — Dòng mục tiêu gần nhất: "Còn 3 bản vẽ để lên Lam", chạm là tới nơi săn.
- [ ] **E10 · P1 · Code** — Chạm vào tàu thì tàu nhún, thủy thủ vẫy, chuông kêu.
- [ ] **E11 · P1 · Code** — Cảng đổi ánh sáng theo giờ thật: sáng, hoàng hôn, đêm có đèn.
- [ ] **E12 · P1 · Code** — Cảng đổi cảnh theo hải vực đang chơi.
- [ ] **E13 · P1 · Code** — Về cảng sau khi thắng: thủy thủ khuân kiện đồ xuống bến.
- [ ] **E14 · P2 · Code** — Chiến lợi phẩm trùm đã hạ được treo ở cảng.
- [ ] **E15 · P2 · Code** — Hải âu, cá nhảy, khói bếp để cảnh có sự sống khi đứng yên.

## F. Kho trang bị (bản mẫu mới)

- [ ] **F01 · P0 · Code** — Thay icon nét phẳng trong thẻ bằng tranh súng (C01).
- [ ] **F02 · P0 · Art** — Thẻ súng thành khay gỗ viền phẩm, không phải ô màu trong suốt.
- [ ] **F03 · P0 · Code** — Đường nối thành dây thừng có móc đồng, cong nhẹ, đi vuông góc ra khỏi thẻ. Hiện là nét thẳng mảnh như sơ đồ kỹ thuật.
- [ ] **F04 · P0 · Code** — Đặt thẻ theo vị trí thật của khẩu pháo để dây ngắn. Thuyền Gỗ hiện có dây chéo dài vì ô khóa nằm trên.
- [ ] **F05 · P0 · Code** — Ô khóa thu nhỏ còn nửa và lùi xuống cuối, nhường chỗ cho ô dùng được.
- [ ] **F06 · P0 · Code** — Làm mờ và tối cảnh quanh tàu để thẻ nổi lên. Hiện đảo và bến tàu tranh chỗ với thẻ.
- [ ] **F07 · P1 · Code** — Đặt tàu vào ụ gỗ hoặc vùng nước phẳng riêng, không bị đảo che.
- [ ] **F08 · P1 · Code** — Sáng khẩu pháo thật khi chạm thẻ, và sáng thẻ khi chạm khẩu pháo.
- [ ] **F09 · P1 · Code** — Đổi "Trái mỗi giây 11.8" thành thanh sức mạnh hai mạn có icon.
- [ ] **F10 · P1 · Code** — Thêm một chỉ số Sức mạnh tổng, so với mức gợi ý của ải đang chọn.
- [ ] **F11 · P1 · Code** — Hàng phụ trợ to hơn và chia nhóm: phụ trợ, độc nhất, cung.
- [ ] **F12 · P1 · Code** — Nút "Lắp nhanh" chọn bộ mạnh nhất, hiện thay đổi trước khi nhận.
- [ ] **F13 · P1 · Code** — Bộ mẫu thành 3 ô có tên và hình thu nhỏ. Hiện chỉ có một bộ, lưu đè không báo.
- [ ] **F14 · P1 · Code** — Kéo thẻ từ mạn này sang mạn kia để đổi súng.
- [ ] **F15 · P1 · Code** — Vuốt ngang để đổi tàu ngay trong kho.
- [ ] **F16 · P2 · Code** — Lắp xong, khẩu pháo rơi vào vị trí, thân tàu nhún và tóe bụi gỗ.

## G. Chọn súng (bản mẫu mới)

- [ ] **G01 · P0 · Code** — Giảm mật độ: màn chính chỉ còn súng, so sánh và một nút. Tinh chỉnh nằm trong ngăn mở ra. Hiện có hơn 20 điểm chạm.
- [ ] **G02 · P0 · Code** — Thẻ súng to hơn, icon chiếm 60% thẻ, tên một dòng.
- [ ] **G03 · P0 · Code** — Chỉ số thành thanh ngang có vạch cũ và phần tăng, số đặt cuối thanh. Hiện là bốn cột chữ nhỏ.
- [ ] **G04 · P0 · Code** — Mũi tên tăng, giảm kèm màu, không chỉ đổi màu chữ.
- [ ] **G05 · P0 · Code** — Vòng tầm bắn đổi thành hình quạt vẽ trên mặt nước cạnh tàu. Vòng tròn góc trái trông như radar, lạc chủ đề.
- [ ] **G06 · P1 · Code** — "Bắn thử" có bia nổi: thùng gỗ vỡ và số sát thương bật lên.
- [ ] **G07 · P1 · Code** — Pháo chùm bắn thử tỏa 5 viên thật, Súng cối có vòng bóng rơi.
- [ ] **G08 · P1 · Code** — "Hợp đánh" thành ba icon tàu địch, sáng loại mà súng khắc chế.
- [ ] **G09 · P1 · Code** — Báo súng khắc chế trùm của ải đang chọn.
- [ ] **G10 · P1 · Render** — Nòng dài và ngắn đổi đúng hình khẩu pháo, có hình minh họa trong lựa chọn.
- [ ] **G11 · P1 · Code** — Ngắm hiện hình tâm ngắm trên ba kiểu mục tiêu.
- [ ] **G12 · P1 · Code** — Dải ô "Trái 1, Phải 1" thành sơ đồ tàu nhỏ, chạm điểm để đổi khẩu.
- [ ] **G13 · P1 · Code** — Nút "Cả hai mạn" thành công tắc cạnh nút Lắp, nhớ lựa chọn.
- [ ] **G14 · P1 · Code** — Camera bay mượt giữa hai mạn, không lia qua cột buồm.
- [ ] **G15 · P1 · Code** — Súng còn khóa hiện hình tối, ải mở và nút tới ải đó.

## H. Nâng súng

- [ ] **H01 · P0 · Render** — Búa bằng mô hình 3D hoặc tranh. Hiện là hai hình chữ nhật.
- [ ] **H02 · P0 · Code** — Tia lửa là hạt có trọng lực và nảy, không phải nét thẳng tỏa đều.
- [ ] **H03 · P0 · Art** — Bản vẽ bay là cuộn giấy có bóng, không phải ô trắng ba gạch.
- [ ] **H04 · P0 · Render** — Khẩu pháo đổi chất liệu thấy rõ theo phẩm. Lớp nhuộm màu hiện tại gần như không nhận ra.
- [ ] **H05 · P0 · Code** — Khẩu pháo to ra giữa màn khi nâng, phần khung dưới trượt xuống.
- [ ] **H06 · P1 · Code** — Ba nhịp búa mạnh dần, có rung màn và dừng hình 40 ms ở nhịp cuối.
- [ ] **H07 · P1 · Art** — Khoảnh khắc lên phẩm có nền tia sáng theo màu phẩm và ruy băng tên phẩm.
- [ ] **H08 · P1 · Code** — Lần lượt hiện từng chỉ số tăng, mỗi dòng một tiếng gõ.
- [ ] **H09 · P1 · Code** — Lên Tím và Cam dài hơn, hoành tráng hơn Lam.
- [ ] **H10 · P1 · Code** — Lên Cam chuyển thẳng sang chọn nhánh, hai thẻ lớn có đoạn bắn minh họa.
- [ ] **H11 · P1 · Code** — Lần nâng thứ ba trong phiên trở đi, hiệu ứng tự rút ngắn.
- [ ] **H12 · P1 · Code** — Thiếu bản vẽ thì nút chính là "Săn ở ải 14", dẫn thẳng tới ải.
- [ ] **H13 · P1 · Code** — Nêu rõ số khẩu hưởng lợi: "4 khẩu trên tàu này mạnh lên".

## I. Xưởng tàu và nâng tàu

- [ ] **I01 · P0 · Code** — Nút Nâng là nút nổi nhất khi đủ vàng. Hiện "Chọn tàu" màu vàng át nút Nâng.
- [ ] **I02 · P0 · Code** — Đường 5 bậc nằm ngang, mỗi mốc có icon món mở ra (thêm pháo, thêm ô).
- [ ] **I03 · P0 · Code** — Chỉ hiện ba chỉ số chính bằng thanh. Chiều dài và phần còn lại vào "Chi tiết".
- [ ] **I04 · P0 · Code** — Bỏ hàng số nhỏ màu xanh bên dưới, gộp vào thanh như màn súng.
- [ ] **I05 · P1 · Code** — Khi nâng, từng món bay vào vị trí: giáp, buồm, đèn, pháo, vương miện.
- [ ] **I06 · P1 · Code** — Giàn giáo và bụi gỗ che tàu nửa giây rồi mở ra dáng mới.
- [ ] **I07 · P1 · Code** — Sóng tỏa, chim bay lên, thủy thủ reo khi xong.
- [ ] **I08 · P1 · Code** — Thẻ so sánh trước và sau, kéo thanh giữa để xem hai dáng tàu.
- [ ] **I09 · P1 · Code** — Trait có đoạn minh họa 3 giây trên biển.
- [ ] **I10 · P1 · Code** — Tàu khóa hiện bóng tối và tiến độ mở, ví dụ "3/5 vòng".
- [ ] **I11 · P1 · Code** — Nút "Chọn tàu" kèm hiệu ứng tàu vào vị trí ở cảng.
- [ ] **I12 · P1 · Code** — Báo giảm nửa giá bằng giá cũ gạch ngang và nhãn "Đã từng đạt bậc này".
- [ ] **I13 · P2 · Code** — Chế độ ngắm tàu: ẩn giao diện, xoay và phóng tự do, chụp ảnh.

## J. Đội tàu

- [ ] **J01 · P0 · Code** — Lưới 3 cột, thẻ to hơn, cuộn dọc. Lưới 4 cột hiện tại làm tàu và chữ quá nhỏ.
- [ ] **J02 · P0 · Code** — Đổi "I · 16.3 m" thành sao bậc và icon trait. Chiều dài không giúp chọn tàu.
- [ ] **J03 · P1 · Render** — Chụp tàu to hơn trong thẻ, nền biển theo hải vực. Thuyền Gỗ hiện chỉ chiếm góc nhỏ.
- [ ] **J04 · P1 · Code** — Tàu chưa mở để bóng tối, có điều kiện và thanh tiến độ.
- [ ] **J05 · P1 · Code** — Lọc: đã có, nâng được, hợp ải này.
- [ ] **J06 · P1 · Code** — Nhãn "Hợp biển này" theo điều kiện hải vực.
- [ ] **J07 · P1 · Code** — Thanh bộ sưu tập 6/20 có quà theo mốc.
- [ ] **J08 · P2 · Code** — Bộ xem bậc I–V chuyển vào màn chi tiết, để lưới gọn.

## K. Vũ khí độc nhất

- [ ] **K01 · P0 · Art** — Lưới 15 món có tranh, thay cho 5 dòng chữ mỗi trang.
- [ ] **K02 · P0 · Code** — Chọn món thì ô trên tàu và phần mô tả đổi ngay, không rời màn.
- [ ] **K03 · P1 · Code** — Nhóm theo Lửa, Băng, Sét, Độc, Đặc biệt.
- [ ] **K04 · P1 · Code** — Gợi ý kết hợp: "Đóng băng cả cụm, hợp với Pháo chùm".
- [ ] **K05 · P1 · Code** — Đoạn minh họa ngắn cho mỗi món.
- [ ] **K06 · P1 · Code** — Món từ trùm có chân dung trùm và nút tới ải.
- [ ] **K07 · P1 · Render** — Món đang lắp thấy được trên thân tàu.
- [ ] **K08 · P1 · Code** — Thức tỉnh có ba mảnh ghép và hiệu ứng riêng.
- [ ] **K09 · P0 · Code** — Thẻ tách hẳn khỏi nền. Hiện cảng và nút cũ còn mờ mờ phía sau khung.

## L. Hải đồ

- [ ] **L01 · P0 · Code** — Ghép giấy hải đồ với 8 tranh hải vực đã có trong `regions46.png`. Hiện là vòng tròn số trên nền trống.
- [ ] **L02 · P0 · Art** — Đảo vẽ tay thay cho các mảng viền ngẫu nhiên.
- [ ] **L03 · P0 · Code** — Mốc ải là cọc gỗ, cờ hoặc đảo nhỏ. Ải đã qua đóng dấu sáp đỏ.
- [ ] **L04 · P0 · Code** — Hình tàu đang dùng nằm ở ải hiện tại và chạy theo đường khi qua ải.
- [ ] **L05 · P0 · Art** — Ải trùm to gấp đôi, có bóng trùm trồi lên từ biển.
- [ ] **L06 · P1 · Code** — Phần thưởng ải là hàng icon, không phải câu chữ.
- [ ] **L07 · P1 · Code** — Biến cố của ải là icon theo thứ tự chặng.
- [ ] **L08 · P1 · Code** — Độ khó so với sức mạnh hiện tại: vừa sức, khó, rất khó.
- [ ] **L09 · P1 · Code** — Vuốt ngang để đổi hải vực, kéo để xem bản đồ.
- [ ] **L10 · P1 · Code** — Hải vực chưa tới phủ mây hoặc sương, mở ra có hiệu ứng tan.
- [ ] **L11 · P1 · Code** — Lần đầu vào hải vực có thẻ giới thiệu: tên, thời tiết, địch mới, món mới.
- [ ] **L12 · P1 · Code** — Bố cục đường đi khác nhau giữa 8 hải vực. Hiện cùng một dáng, chỉ lệch nhẹ.
- [ ] **L13 · P2 · Code** — Sóng, la bàn, bóng mây chuyển động chậm trên giấy.

## M. HUD trong trận

- [ ] **M01 · P0 · Art** — Khay HUD trên cùng có nền men tối và viền đồng. Hiện chữ "0 kiện" đè thẳng lên mái nhà.
- [ ] **M02 · P0 · Code** — Thanh máu dài hơn, có icon thân tàu, vệt máu vừa mất và số.
- [ ] **M03 · P0 · Code** — Dưới 30% máu: mép màn đỏ, tiếng chuông, thanh máu rung.
- [ ] **M04 · P0 · Code** — Đồng hồ và chặng gộp thành thanh hành trình có mốc ngã rẽ, tinh anh, trùm.
- [ ] **M05 · P0 · Art** — Nút Bão pháo là vô lăng hoặc nòng pháo, năng lượng dâng bên trong.
- [ ] **M06 · P0 · Code** — Khi Bão pháo đầy: nút bừng sáng, phập phồng, có tiếng báo và rung ngắn.
- [ ] **M07 · P0 · Code** — Bỏ số phần trăm trên nút, dùng mức đầy.
- [ ] **M08 · P0 · Art** — Sơ đồ súng ở góc dưới vẽ lại theo dáng tàu từ trên xuống. Hiện là hai vòng tròn và một hình thuyền.
- [ ] **M09 · P0 · Code** — Nút buồm riêng có vòng hồi. Chữ "Chạm kép" trôi nổi khó hiểu.
- [ ] **M10 · P1 · Code** — Tàu có 4–6 khẩu: gom theo mạn, không chen các vòng tròn nhỏ.
- [ ] **M11 · P1 · Code** — Dải mờ trên mặt nước cho thấy tầm và mạn sắp bắn.
- [ ] **M12 · P1 · Code** — Mục tiêu đang ngắm có dấu móc nhỏ.
- [ ] **M13 · P1 · Art** — Mũi tên báo địch ngoài màn có hình loại địch, to dần khi gần.
- [ ] **M14 · P1 · Code** — Mũi tên không đè lên tàu và HUD. Chữ "Trùm" hiện đè lên cảnh cháy.
- [ ] **M15 · P1 · Code** — Thanh máu địch bo góc, chỉ hiện khi bị đánh, tinh anh có khung riêng.
- [ ] **M16 · P1 · Code** — Tàu kho báu có vòng đếm ngược thay cho chữ "Vàng · 12s".
- [ ] **M17 · P1 · Code** — Súng tinh anh rơi hiện icon súng, vòng nạp to và rõ.
- [ ] **M18 · P1 · Code** — Nhặt kiện: icon bay về đúng mạn trên sơ đồ súng, bỏ thông báo dài.
- [ ] **M19 · P1 · Code** — Số sát thương có ba cỡ, gộp khi dồn dập, tắt được trong cài đặt.
- [ ] **M20 · P1 · Code** — Khép vòng có đường sáng nối, chữ đếm số tàu trong vòng.
- [ ] **M21 · P1 · Code** — Lướt sát có vệt gió, tiếng vút và chuỗi x1, x2, x3.
- [ ] **M22 · P1 · Art** — Cờ ngã rẽ là hai cổng phao lớn: êm màu xanh có hải âu, dữ có mây đen và đầu lâu.
- [ ] **M23 · P1 · Code** — Phần thưởng ngã rẽ ghi ngay ở cổng bằng icon.
- [ ] **M24 · P1 · Code** — Cần lái có bánh lái mờ, hiện nơi chạm và mờ dần khi quen.
- [ ] **M25 · P1 · Code** — HUD mờ đi khi tàu người chơi chạy phía dưới.

## N. Trùm

- [ ] **N01 · P0 · Code** — Trùm xuất hiện có đoạn giới thiệu 1,5 giây: thanh đen, tên, tiếng gầm.
- [ ] **N02 · P0 · Art** — Thanh trùm có khung riêng, tên trùm, chân dung nhỏ. Hiện chỉ là vạch đỏ, không có tên.
- [ ] **N03 · P0 · Code** — Ba bộ phận thành ba icon có thanh nhỏ, vỡ thì nứt và tắt.
- [ ] **N04 · P1 · Code** — Bộ phận yếu sáng lên trên thân trùm khi trong tầm ngắm.
- [ ] **N05 · P1 · Code** — Vỡ bộ phận: dừng hình ngắn, mảnh văng, thanh trùm rung, đồ rơi sáng.
- [ ] **N06 · P1 · Render** — Tháo hẳn mảnh khỏi mô hình trùm. Tài liệu ghi hiện chỉ mất dấu bộ phận.
- [ ] **N07 · P1 · Code** — Vùng báo đòn thống nhất: viền đỏ đầy dần đúng lúc đòn giáng.
- [ ] **N08 · P1 · Code** — Trùm chìm: chậm hình, nổ nhiều nhịp, nhạc cắt rồi vào khúc chiến thắng.

## O. Kết quả và phần thưởng

- [ ] **O01 · P0 · Code** — Phần thưởng là hàng thẻ lật lần lượt. Hiện mở 4 món lớn chỉ hiện một dòng xanh nhỏ khó đọc.
- [ ] **O02 · P0 · Code** — Tàu mới, súng mới có màn riêng toàn cảnh với mô hình 3D xoay.
- [ ] **O03 · P0 · Code** — Vàng và bản vẽ chạy số, tiền xu bay về khay.
- [ ] **O04 · P0 · Art** — Thắng và thua khác hẳn: cờ và nắng khi thắng, mảnh buồm chìm khi thua.
- [ ] **O05 · P1 · Code** — Chỉ nêu ba thành tích nổi bật, phần còn lại vào "Chi tiết".
- [ ] **O06 · P1 · Code** — Nút "Nâng ngay" dẫn thẳng tới món đủ bản vẽ.
- [ ] **O07 · P1 · Code** — Thanh tiến độ món sắp mở nhích lên trước mắt.
- [ ] **O08 · P1 · Code** — Khi thua: cho biết bị gì đánh chìm và một gợi ý cụ thể.
- [ ] **O09 · P1 · Code** — Kỷ lục mới có dấu sáp đóng xuống.
- [ ] **O10 · P1 · Code** — Tạm dừng tách khỏi màn kết quả: Tiếp tục, Cài đặt, Bỏ chuyến.

## P. Chiến tích, hải trình, truy nã, kho báu

- [ ] **P01 · P0 · Art** — Sổ chiến tích là cuốn sổ da mở, dùng tranh sổ đã có.
- [ ] **P02 · P1 · Code** — Thử thách chưa đạt hiện bóng mờ của phần thưởng.
- [ ] **P03 · P1 · Code** — Gộp "Sổ chiến tích" và "Chiến tích tàu" vào một nơi có tab.
- [ ] **P04 · P1 · Code** — Đạt xong có nút Nhận, bấm mới bung quà.
- [ ] **P05 · P0 · Art** — Hải trình thành các tấm áp phích chế độ chơi có tranh, thay cho chồng nút.
- [ ] **P06 · P1 · Code** — Thử thách ngày cho thấy tàu và bộ súng bằng hình, có đếm ngược sang ngày mới.
- [ ] **P07 · P0 · Art** — Truy nã là ba tờ giấy ghim trên bảng gỗ, có chân dung mục tiêu.
- [ ] **P08 · P1 · Code** — Truy nã nhận xong đóng dấu "ĐÃ BẮT".
- [ ] **P09 · P1 · Art** — Mùa biển có dải phần thưởng 12 vé, thấy buồm Tinh Vân ở cuối.
- [ ] **P10 · P1 · Art** — Kho báu là quầy hàng có tranh, tách đổi tiền và giao diện.
- [ ] **P11 · P1 · Code** — Buồm mới xem trước ngay trên tàu của mình trước khi đổi.
- [ ] **P12 · P1 · Code** — Đổi tiền có xác nhận, hiện số trước và sau.

## Q. Chuyển động

- [ ] **Q01 · P0 · Code** — Chốt ba thời lượng: 90 ms phản hồi, 180 ms thẻ, 280 ms màn. Vào chậm dần, ra nhanh.
- [ ] **Q02 · P0 · Code** — Khung trượt lên khi mở, trượt xuống khi đóng. Hiện màn đổi tức thì.
- [ ] **Q03 · P0 · Code** — Thẻ trong lưới hiện lần lượt, cách nhau 30 ms, tổng không quá 300 ms.
- [ ] **Q04 · P1 · Code** — Số tiền luôn chạy từ cũ sang mới.
- [ ] **Q05 · P1 · Code** — Chọn thẻ thì thẻ nhô lên, thẻ khác lùi nhẹ.
- [ ] **Q06 · P1 · Code** — Bấm nút khóa thì ổ khóa lắc, kèm điều kiện mở.
- [ ] **Q07 · P1 · Code** — Ra khơi: khung tách ra, camera hạ xuống, tàu chạy khỏi bến rồi vào trận liền mạch.
- [ ] **Q08 · P1 · Code** — Khóa bấm trong lúc chuyển màn để không mở hai màn.
- [ ] **Q09 · P2 · Code** — Giao diện nghiêng nhẹ theo độ nghiêng máy, tắt được.

## R. Âm thanh và rung

- [ ] **R01 · P0 · Art** — Bộ âm giao diện: chạm, mở, đóng, chọn, lắp, khóa, thiếu tiền. Hiện chủ yếu dùng lại tiếng nhặt đồ.
- [ ] **R02 · P0 · Art** — Âm riêng cho bản vẽ, vàng, kim cương.
- [ ] **R03 · P1 · Art** — Búa, thép nóng, hơi nước cho nâng súng. Gỗ, dây thừng, chuông cho nâng tàu.
- [ ] **R04 · P1 · Code** — Nhạc nhỏ lại khi có khoảnh khắc mở khóa.
- [ ] **R05 · P1 · Code** — Tách âm lượng nhạc, hiệu ứng, giao diện.
- [ ] **R06 · P1 · Code** — Đổi cao độ nhẹ khi âm lặp lại liên tục.
- [ ] **R07 · P1 · Code** — Bật quyền rung trên Android, chia ba mức nhẹ, vừa, mạnh, tắt được.
- [ ] **R08 · P1 · Code** — Tiếng nền cảng: sóng, gỗ kẽo kẹt, hải âu.

## S. Hướng dẫn người mới

- [ ] **S01 · P0 · Code** — Dạy từng động tác trong trận bằng tình huống, không bằng khung chữ.
- [ ] **S02 · P0 · Code** — Bàn tay minh họa kéo lái ở lần đầu, biến mất khi người chơi làm được.
- [ ] **S03 · P0 · Code** — Lần đầu mỗi mạn bắn: chậm hình ngắn, sáng tầm bắn bên đó.
- [ ] **S04 · P1 · Code** — Mở dần các nút ở cảng theo tiến độ. Người mới chỉ thấy Ra khơi và Trang bị.
- [ ] **S05 · P1 · Code** — Lần nâng súng đầu tiên có dẫn tay từ kết quả tới lò rèn.
- [ ] **S06 · P1 · Code** — Giới thiệu từng súng mới bằng một trận bắn thử ngắn.
- [ ] **S07 · P1 · Code** — Hướng dẫn xem lại được trong Cài đặt.

## T. Màn hình, tiếp cận, ngôn ngữ

- [ ] **T01 · P0 · Code** — Chừa vùng tai thỏ và thanh cử chỉ ở màn dọc. Code hiện chỉ xử lý khi màn ngang.
- [ ] **T02 · P0 · Code** — Thử các tỉ lệ 16:9, 19,5:9, 20:9, 21:9 và máy bảng. Khung dưới co giãn theo chiều cao.
- [ ] **T03 · P1 · Code** — Các khung giữa màn dồn thao tác xuống nửa dưới trên máy dài.
- [ ] **T04 · P1 · Code** — Tay trái đảo cả nút chính ở cảng và kho, không chỉ nút Bão pháo.
- [ ] **T05 · P1 · Code** — Cỡ chữ lớn, giảm chuyển động, giảm rung màn, chế độ mù màu.
- [ ] **T06 · P0 · Code** — Rà mọi chuỗi tiếng Anh. Bản dịch hiện ghép từng cụm nên dễ sai ngữ pháp.
- [ ] **T07 · P1 · Code** — Thử tiếng Anh dài hơn 40% ở mọi nút.
- [ ] **T08 · P1 · Code** — Thống nhất thuật ngữ: Bậc cho tàu, Phẩm cho súng, Cấp cho tăng tạm trong chuyến.
- [ ] **T09 · P1 · Code** — Thống nhất tên màn: Kho trang bị, Xưởng tàu, Xưởng pháo đang chồng nghĩa.
- [ ] **T10 · P1 · Code** — Nút Back của Android lùi đúng một màn, ở cảng thì hỏi thoát.

## U. Hiệu năng giao diện

- [ ] **U01 · P0 · Code** — Chỉ vẽ lại phần thay đổi. Hiện cả giao diện cảng vẽ lại mỗi khung hình.
- [ ] **U02 · P0 · Code** — Đo trên máy ARM tầm trung, mục tiêu 60 FPS ở cảng và 30 FPS ổn định trong trận đông.
- [ ] **U03 · P1 · Code** — Giới hạn 30 FPS khi đứng yên ở cảng để đỡ nóng máy.
- [ ] **U04 · P1 · Code** — Gom ảnh giao diện, nén ASTC, bỏ khỏi gói các ảnh 5.2 không còn dùng.
- [ ] **U05 · P1 · Code** — Mức đồ họa tự chọn ở lần chạy đầu, đổi được trong Cài đặt.

## V. Kiểm tra trước khi gọi là production

- [ ] **V01 · P0 · Code** — Chụp tự động mọi màn ở 5 tỉ lệ, 2 ngôn ngữ, và so với bản trước.
- [ ] **V02 · P0 · Code** — Test tự động: không chữ dưới cỡ 20, không nút dưới 88, không hai nút chồng nhau.
- [ ] **V03 · P0 · Code** — Thử hồ sơ mới, giữa game và đã xong 80 ải cho từng màn.
- [ ] **V04 · P0** — 5 người chưa biết game tự lắp và nâng một khẩu súng, không gợi ý. Đạt khi ít nhất 4 người làm được trong 30 giây.
- [ ] **V05 · P1** — Xem ảnh màn trong 3 giây rồi hỏi "bấm gì tiếp". Đạt khi đa số chỉ đúng nút chính.
- [ ] **V06 · P1** — Thử dưới nắng và ở độ sáng thấp.

## W. Đã mắt khi nâng, mua và đổi đồ

Mỗi lần tiêu tiền phải có đủ năm nhịp: **lấy đà, trả giá, va chạm, lộ món mới, dư âm**. Hiện mua vàng hay bản vẽ chỉ trừ số và hiện một dòng chữ. Đổi màu buồm và đổi món phụ trợ gần như không có phản hồi.

### Luật chung
- [ ] **W01 · P0 · Code** — Món được nâng hoặc mua chiếm giữa màn, nền tối lại, khung và nút khác lùi đi.
- [ ] **W02 · P0 · Code** — Tiền bay từ khay tiền tới món đồ, số ở khay tụt theo từng đồng, không trừ thẳng.
- [ ] **W03 · P0 · Code** — Cú chạm chính có dừng hình 40 đến 70 ms, chớp sáng, rung màn, tiếng trầm và rung máy cùng một khung hình.
- [ ] **W04 · P0 · Code** — Sau cú chạm có 200 ms gần như yên tĩnh rồi mới lộ món mới. Bản mẫu hiện dồn mọi thứ vào 1,3 giây nên không kịp thấy.
- [ ] **W05 · P0 · Code** — Bốn mức hoành tráng: đổi 0,4 giây, mua 0,9 giây, nâng Lam 1,6 giây, Tím, Cam và bậc tàu 2,5 đến 3 giây.
- [ ] **W06 · P0 · Code** — Chạm một lần để nhảy tới kết quả. Từ lần thứ ba trong phiên tự rút còn một nửa.
- [ ] **W07 · P1 · Code** — Kết thúc luôn có một câu lợi ích lớn: "Sát thương 20 → 35", không phải "Đã nâng".
- [ ] **W08 · P1 · Code** — Dư âm: món mới còn ánh lên vài giây và mang nhãn "Mới" tới khi được xem.

### Nâng súng
- [ ] **W09 · P0 · Code** — Khẩu pháo rời tàu, bay vào đe trong cảnh lò rèn, nâng xong bay về lắp lại lên tàu.
- [ ] **W10 · P0 · Code** — Người chơi chạm theo ba nhịp búa. Không chạm thì búa tự gõ, kết quả như nhau.
- [ ] **W11 · P0 · Code** — Nòng nung đỏ dần qua từng nhịp, nhúng nước bốc hơi, tan hơi thì lộ màu phẩm mới.
- [ ] **W12 · P1 · Code** — Phát bắn mừng phá tan một bia nổi, số sát thương mới bật lên từ bia.
- [ ] **W13 · P1 · Code** — Mọi khẩu cùng loại trên tàu sáng lên lần lượt, cho thấy cả tàu mạnh hơn.

### Nâng tàu
- [ ] **W14 · P0 · Code** — Tàu vào ụ, đèn tắt, từng phần mới gắn vào theo nhịp: giáp, pháo, buồm, cờ.
- [ ] **W15 · P0 · Code** — Mỗi phần gắn vào làm một chỉ số tăng, thay vì tăng tất cả cùng lúc.
- [ ] **W16 · P0 · Code** — Cảnh kết: camera hạ thấp nhìn lên, buồm bung, pháo hai mạn cùng bắn, sóng tràn mép màn.
- [ ] **W17 · P1 · Code** — Mở ô mới thì ô đó bung khóa và mời lắp ngay.

### Mua sắm
- [ ] **W18 · P0 · Art** — Kho báu là quầy hàng có kệ và món đồ thật. Hiện là các nút chữ "3 kim cương › 120 vàng".
- [ ] **W19 · P0 · Code** — Vàng: rương bật nắp, tiền phun thành vòi rồi chảy vào khay.
- [ ] **W20 · P0 · Code** — Bản vẽ: cuộn giấy mở ra thấy hình khẩu súng, rồi bay vào đúng thẻ súng, thanh tiến độ nhích lên.
- [ ] **W21 · P0 · Code** — Buồm mới: xem trước trên tàu của mình, mua xong buồm cũ rơi xuống, buồm mới kéo lên và no gió.
- [ ] **W22 · P1 · Code** — Đủ bản vẽ sau khi mua thì hiện ngay nút "Nâng luôn".
- [ ] **W23 · P1 · Code** — Thiếu tiền: khay tiền rung, hiện số còn thiếu và nơi kiếm. Không chỉ im lặng.
- [ ] **W24 · P1 · Code** — Mua nhiều lần liên tiếp được bằng nút giữ, hiệu ứng nhanh dần.

### Đổi cấu hình tàu
- [ ] **W25 · P0 · Code** — Lắp súng: khẩu cũ kéo vào trong, khẩu mới trượt ra cửa pháo, khóa "cạch", tàu nhún.
- [ ] **W26 · P0 · Code** — Đổi nòng: ống nòng dài ra hoặc rút lại trước mắt, hình quạt tầm bắn co giãn theo.
- [ ] **W27 · P0 · Code** — Đổi cách ngắm: ba tàu mẫu trên biển, tâm ngắm nhảy sang đúng mục tiêu rồi bắn thử.
- [ ] **W28 · P0 · Code** — Đổi mìn, phao, mũi, buồm: camera lia tới đúng chỗ trên tàu và món đó tự trình diễn một lần.
- [ ] **W29 · P1 · Code** — Đổi tên cho cung: cung thủ trên boong bắn một mũi tên loại mới.
- [ ] **W30 · P1 · Code** — Áp bộ mẫu: các món bay vào tàu lần lượt trong 0,8 giây, kèm tổng sức mạnh cũ và mới.
- [ ] **W31 · P1 · Code** — Lắp vũ khí độc nhất: thân tàu nhuốm nguyên tố của món đó trong một giây.
- [ ] **W32 · P1 · Code** — Chọn tàu: tàu cũ rời bến, tàu mới lướt vào, thủy thủ chào.

---

## Thứ tự làm

| Đợt | Phạm vi | Mục | Xong khi |
| --- | --- | --- | --- |
| 1 | Bộ khung chung | P0 của A, B, Q, T01 | Một màn mẫu dùng đủ khung, nút, thẻ mới |
| 2 | Icon | C01–C07 | Nhận ra 4 súng và 3 loại tiền ở cỡ 40 |
| 3 | Trang bị, nâng cấp, mua sắm | F, G, H, I, W | Qua bài thử V04 |
| 4 | Trong trận | M, N, S | Người mới dùng được Bão pháo ngay ải 1 |
| 5 | Vòng thưởng | O, E, L | Mở món mới có khoảnh khắc riêng |
| 6 | Các màn còn lại | J, K, P, D | Không còn màn nào dùng kiểu cũ |
| 7 | Hoàn thiện | R, phần còn lại của T, U, V | Qua hết mục V |
