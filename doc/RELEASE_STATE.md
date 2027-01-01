# Pirate Fury: trạng thái phát hành

Theo `C:\Users\Winka\Projects\Handy-Suite\docs\RELEASE_PLAYBOOK_FOR_AGENTS.md`, đổi cho Godot 4.7.2 (không Flutter). Cập nhật sau mỗi bước.

## Cố định

- Tên: Pirate Fury: Ship Battle · gói `com.apps.winka.piratefury` · 1.0.0 (mã 1) đang được duyệt; 1.0.1 (mã 2) đã tải lên chưa gửi; 1.0.2 (mã 3) trên main
- Không tài khoản, không máy chủ: bỏ mục 2 (Supabase) và 4 (Google Cloud) của playbook.
- Khóa tải lên: `~/.secrets/piratefury-upload.jks`, mật khẩu trong `~/.secrets/piratefury-upload.properties` (bí danh `upload`).
- Build: preset `Play` (AAB, Gradle, arm64 + armv7) và `Android test` (APK, thêm x86_64). Script `aab.sh` trong scratchpad đọc khóa qua biến môi trường.
- Plugin: AdMob Poing Studios 5.1.0 (`game/addons/admob`), Google Play Billing 3.3.0 (`game/addons/GodotGooglePlayBilling`). Bộ build Gradle ở `game/android/build` (không commit; giải nén từ `android_source.zip` của Godot 4.7.2).

## Kiếm tiền (thiết kế)

- Quảng cáo thưởng (1.0.1): nhân đôi vàng sau chuyến; kim cương miễn phí 5 lượt × 3 mỗi ngày; vàng miễn phí 3 lượt mỗi ngày (300 + 20 × số ải); hồi sinh một lần mỗi chuyến (nửa thân tàu + khiên 4 giây). Đã mua "Gỡ quảng cáo" thì nhận ngay không cần xem.
- Tàu mua bằng kim cương (1.0.1): mọi tàu chưa mở, giá 40 + 2 × số ải (làm tròn 10), tàu chiến công 150; bấm hai lần để xác nhận. Lưu trong `dock.shop.ships` (bit theo số tàu).
- Quảng cáo xen kẽ: sau mỗi 3 chuyến, không hiện trước ải 5, cách nhau ít nhất 150 giây. Mua "Gỡ quảng cáo" thì tắt.
- Mua trong ứng dụng: `piratefury_noads`, `piratefury_starter`, `piratefury_gems_s`, `piratefury_gems_m`, `piratefury_gems_l`; thêm ở 1.0.1: `piratefury_ship_pack` (tàu Hỏa Long + 100 kim cương), `piratefury_captain_pack` (300 kim cương + 10.000 vàng), `piratefury_gems_xl` (900 kim cương).
- ID AdMob: đang dùng ID thử của Google. Cần ID thật từ tài khoản AdMob của chủ app.

## Nội dung 1.0.2 (trên main, chưa lên Play)

- Điểm danh 7 ngày, nhiệm vụ ngày và tuần (`game/fury/duties.gd`), ải tinh anh (ải đã qua, địch +15 cấp, 2 hoặc 6 kim cương một lần), 5 thuyền trưởng (`loadout.gd` CAPTAINS; chân dung `art/paint/cap0..4.png` do Codex vẽ), 5 buồm mới mua bằng kim cương.
- Hải vực 9 "Biển Sao Rơi": ải 81–90, trùm Sứa Chúa (ải 85) và Rùa Đảo (ải 90). Mốc mở Biển Vô Tận và truy nã vẫn là ải 80. Cấp tàu người chơi vẫn tối đa 80.
- Test: `tools/content_test.gd` (CONTENT), `tools/market_test.gd` (MARKET). Mô tả cửa hàng trong `store/metadata` đã sửa thành 9 hải vực, 90 ải, 10 trùm (chưa đẩy lên Play).

## Tài khoản và lưu đám mây (mã xong, chưa bật)

- Client `game/fury/cloud.gd`: đăng nhập Google qua Supabase (PKCE trong trình duyệt), liên kết quay về `com.apps.winka.piratefury://login-callback` (plugin `game/addons/deeplink` thêm intent-filter; đã thử trên emulator). Ẩn khi `project.godot` chưa có `[cloud] general/url` và `general/key`.
- Backend: `backend/supabase` (bảng `saves` có RLS, hàm `delete-account`), hướng dẫn `backend/README.md`, test `tools/cloud_test.gd` (cần CLOUD_URL, CLOUD_KEY, CLOUD_EMAIL, CLOUD_PASSWORD).
- Chủ app chọn: tài khoản Supabase thứ hai bằng email studio; token đặt ở `~/.secrets/supabase-piratefury-token.txt`. Agent được làm hết Supabase, Google Cloud, Play, winka.top.
- Còn lại: tạo dự án Supabase (Singapore), chạy migration, deploy hàm, Google Cloud project + OAuth Web client (redirect `https://<ref>.supabase.co/auth/v1/callback`), bật Google provider, thêm redirect URL, điền `[cloud]`, chạy cloud_test, keep-alive, cập nhật trang riêng tư (bản nháp `F:\ship-work\release\legal\privacy.*.v2.md`) và trang xoá dữ liệu trên winka.top, sửa An toàn dữ liệu trên Play (email, mã người dùng, có tài khoản, URL xoá).

## Tiến độ

- [x] Plugin, khóa tải lên, preset, build Gradle
- [x] Code cửa hàng + quảng cáo + UMP (`game/fury/market.gd`), test `tools/market_test.gd`
- [x] Thử bản release trên trình giả lập (GPU máy chủ): chạy, không crash, quảng cáo và UMP khởi động. Lỗi crash "MobileAds.initialize must be called" đã sửa (chờ SDK báo sẵn sàng rồi mới tải quảng cáo).
- [x] Trang web: merge `pirate-fury-pages` vào `main` của `winka-studio` (0b29003). 6 URL trả 200: `https://winka.top/<en|vi>/games/pirate-fury/<privacy|terms|data-deletion>/`
- [x] Play Console: app đã tạo, appId `4975607852079715750`, Trò chơi · Miễn phí · thể loại Hành động
- [x] Nội dung ứng dụng: 11/11 mục đã xử lý (có quảng cáo; 18+; mã quảng cáo: quảng cáo, phân tích, chống gian lận; IARC game: ESRB 10+; an toàn dữ liệu: vị trí ước chừng, tương tác, nhật ký sự cố, chẩn đoán, mã thiết bị, thu thập + chia sẻ)
- [x] Trang cửa hàng vi + en-US qua `tools/play.py listing --images` (icon, ảnh bìa, 6 ảnh)
- [x] AAB 1.0.0 (1) lên kênh alpha qua `tools/play.py upload` (176 MB; cài mới 149 MB). Hai cảnh báo không chặn: thiếu tệp gỡ rối và biểu tượng gỡ lỗi mã gốc.
- [x] 5 sản phẩm ACTIVE (`F:\ship-work\release\products\make.py`): gỡ quảng cáo 2,99 USD (78.000đ) · khởi đầu 1,99 (52.000đ) · kim cương 0,99 / 4,99 / 9,99 (26.000 / 130.000 / 260.000đ)
- [x] Kênh Alpha: 178 quốc gia, nhóm `testers-community@googlegroups.com` và `winka-tester@googlegroups.com`, phản hồi về apps.winka.studio@gmail.com
- [x] Đã bấm "Gửi 18 nội dung thay đổi để được xem xét" (01/01/2027). Trạng thái: "Các thay đổi đang được xem xét"; Play chạy kiểm tra nhanh tối đa 14 phút rồi mới chuyển cho người duyệt.
- [x] 1.0.1 (2): 3 sản phẩm mới ACTIVE (4,99 / 9,99 / 19,99 USD = 130.000 / 260.000 / 520.000đ). AAB `F:\ship-work\build\PirateFury-1.0.1.aab` đã tải lên alpha và đã "Lưu" trong Console, nhưng CHƯA gửi duyệt: gửi lúc này sẽ hủy lượt duyệt 1.0.0 đang chạy. Khi 1.0.0 được duyệt, vào Tổng quan về việc xuất bản bấm "Gửi 1 nội dung thay đổi để được xem xét" (hoặc thay bằng bản mới hơn).
- Link tham gia thử (sống sau khi được duyệt): https://play.google.com/apps/testing/com.apps.winka.piratefury

## Chờ chủ app

- ID AdMob thật trước bản công khai (bản khép kín dùng ID thử, chủ app đã duyệt).
- 12 người thử trong 14 ngày trước khi xin phát hành công khai.
- Thử trên điện thoại thật: trình giả lập phần mềm báo shader vượt giới hạn uniform (261); máy thật yếu có thể gặp tương tự.
