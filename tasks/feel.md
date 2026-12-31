# Thiết kế phản hồi chiến đấu 3.0

## Cú bắn phải đọc được từ đầu đến cuối

Phân tích của [nhóm VFX Ubisoft Toronto](https://toronto.ubisoft.com/game-dev-pov-developing-combat-systems-that-pack-a-punch-from-the-pov-of-a-vfx-artist/) nêu vai trò của dấu vết đạn và phản hồi khi phá hủy mục tiêu. Bài [Making Game Feel](https://infovore.org/archives/2013/10/22/making-game-feel) phân tích lực giật ngắn, chuyển động của vật trúng đạn và âm thanh nhiều lớp.

Trong game, nòng pháo phát lửa theo hướng bắn. Thân tàu giật ngược rồi trở về trong 155 ms. Loạt Bão pháo trải trên ba hàng, mỗi viên cách nhau 78 ms, bay 470 ms. Rơi xuống nước tạo bọt, trúng tàu bật lửa. Màu tím, xanh và cam theo loại đạn. Khi tàu vỡ, mảnh gỗ xoay và rơi theo vòng cung, khói tản dần. Một số đòn kết liễu có nhịp chậm ngắn khi bật rung.

## Thưởng cho thao tác

Né đúng lúc, lướt sát đạn, khép vòng và hạ tàu giúp nạp Bão pháo. Mốc liên hạ hút vật phẩm. Tàu chở thuốc súng có tám giây để người chơi khai thác. Sát thương nổ lan chỉ tác động đến đội tàu thường. Có thể bắn bằng Space hoặc chủ động dẫn trước chuyển động của mục tiêu bằng chuột phải. Đây là lựa chọn thiết kế cần theo dõi khi thử với người thật.

## Nhịp độ và ưu tiên thị giác

Theo [Valve, The AI Systems of Left 4 Dead, trang 81](https://steamcdn-a.akamaihd.net/apps/valve/2009/ai_systems_of_l4d_mike_booth.pdf#page=81), khoảng hạ nhiệt có thể tạo nhịp cho trận. Chỉ số áp lực trong combat.gd tăng theo sát thương nhận và số tàu hạ. Khi đủ ngưỡng, tạm ngừng gọi một số viện binh trong 5,5 giây, cách lần áp dụng kế tiếp ít nhất 35 giây. Không thay đổi chỉ số trùm.

Theo [Riot, Clarity in League](https://www.leagueoflegends.com/en-us/news/dev/clarity-in-league/), hiệu ứng thu hút sự chú ý theo tầm quan trọng. Đường viền vùng sát thương và các vạch trắng được vẽ sau lớp khói. Đường chân trời xuất hiện khi camera chuyển cảnh trùm. Mô phỏng dừng trong cảnh 2,85 giây và người chơi có thể bỏ qua. Mưa và sét trở lại khi biển động. Tham khảo [Xbox Accessibility Guideline 117](https://docs.xbox.com/build/game-principles/accessibility/xag-deep-dives/xag-117-visual-distractions-motion), người chơi có thể tắt riêng rung, sét sáng và cảnh giới thiệu. Còn hiệu ứng lửa và nháy cục bộ khi va chạm. Chưa kiểm định an toàn quang cảm.

## Thử tiếp với người chơi

Ghi nhận khi nào người chơi hiểu cách nạp pháo, bao nhiêu lần nhận ra tàu thuốc súng và có nhìn thấy đòn trùm xuyên qua khói không. Thử cách chơi chỉ bàn phím và chuột, so sánh bật và tắt rung, kiểm tra mệt mắt, khả năng đọc vùng nguy hiểm và mức chủ động trong một trận dài. Mô phỏng chỉ kiểm tra luật và độ khó với chiến thuật cụ thể.
