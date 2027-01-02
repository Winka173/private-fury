# Pirate Fury: trạng thái phát hành

Theo `C:\Users\Winka\Projects\Handy-Suite\docs\RELEASE_PLAYBOOK_FOR_AGENTS.md`, đổi cho Godot 4.7.2 (không Flutter). Cập nhật sau mỗi bước.

## Cố định

- Tên: Pirate Fury: Ship Battle · gói `com.apps.winka.piratefury` · 1.0.0 (mã 1) đã duyệt và phát hành cho nhóm thử 01/01/2027; 1.0.3 (mã 4) đã tải lên và gửi duyệt (thay 1.0.1, 1.0.2)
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

## Nội dung 1.0.2 (nằm trong bản 1.0.3)

- Điểm danh 7 ngày, nhiệm vụ ngày và tuần (`game/fury/duties.gd`), ải tinh anh (ải đã qua, địch +15 cấp, 2 hoặc 6 kim cương một lần), 5 thuyền trưởng (`loadout.gd` CAPTAINS; chân dung `art/paint/cap0..4.png` do Codex vẽ), 5 buồm mới mua bằng kim cương.
- Hải vực 9 "Biển Sao Rơi": ải 81–90, trùm Sứa Chúa (ải 85) và Rùa Đảo (ải 90). Mốc mở Biển Vô Tận và truy nã vẫn là ải 80. Cấp tàu người chơi vẫn tối đa 80.
- Test: `tools/content_test.gd` (CONTENT), `tools/market_test.gd` (MARKET). Mô tả cửa hàng trong `store/metadata` đã sửa thành 9 hải vực, 90 ải, 10 trùm (đã đẩy lên Play).

## Tài khoản và lưu đám mây (bật từ 1.0.3)

- Client `game/fury/cloud.gd`: đăng nhập Google qua Supabase (PKCE trong trình duyệt), liên kết quay về `com.apps.winka.piratefury://login-callback` (plugin `game/addons/deeplink`). Cấu hình ở `game/project.godot` mục `[cloud]` (địa chỉ và khoá công khai; xoá hai dòng đó là ẩn tính năng).
- Supabase: tài khoản studio (apps.winka.studio), dự án "Pirate Fury" ref `ahohefbaooazkflbzvxq`, Singapore, gói Free. Token quản trị `~/.secrets/supabase-piratefury-token.txt` (không hết hạn, chủ app tạo 01/01/2027); mật khẩu DB `~/.secrets/piratefury-supabase-db.txt`. Bảng `public.saves` (RLS), hàm `public.ping()`, Edge Function `delete-account` (tự kiểm tra thẻ đăng nhập). Chỉ bật Google; đăng nhập email đã tắt (bật lại tạm khi chạy `tools/cloud_test.gd`, cần một tài khoản mật khẩu tạo bằng admin API).
- Google Cloud: dự án `pirate-fury` (tài khoản studio), màn hình chấp thuận "Pirate Fury", External, In production, miền winka.top + miền Supabase; Web client "Pirate Fury Supabase Auth", id và secret ở `~/.secrets/piratefury-google-oauth.env`.
- Giữ dự án không bị tạm dừng: `.github/workflows/supabase-keepalive.yml` gọi `rpc/ping` hai ngày một lần.
- Web: winka.top `/games/pirate-fury/privacy` (có mục tài khoản) và `/data-deletion` (trang riêng), merge 225d488.
- Play: An toàn dữ liệu đã nhập qua API (`F:\ship-work\release\data_safety_account.csv`): thêm email và mã người dùng (thu thập, không chia sẻ, tùy chọn, mục đích chức năng + quản lý tài khoản), tạo tài khoản bằng OAuth, URL xoá tài khoản.
- Đã thử: `tools/cloud_test.gd` với backend thật (CLOUD failed=0: RLS, lưu, tải, hỏi khi lệch, xoá tài khoản); trên emulator liên kết quay về nhận đúng và nút đăng nhập mở trang Google. Đăng nhập Google trọn vòng đã thử 01/01/2027 trên emulator HandyTest_Phone2 (chạy ẩn, chỉ đọc) bằng tài khoản Google có sẵn: trình duyệt quay về game, hiện email, "Đã lưu lên mây"; backend có 1 tài khoản + 1 bản lưu, xoá tài khoản trong game thì về 0. CHƯA thử trên điện thoại thật.
- Dự án mặc định thừa ở eu-west-1 đã xoá theo lời chủ app (01/01/2027).

## Tiến độ

- [x] Plugin, khóa tải lên, preset, build Gradle; cửa hàng + quảng cáo + UMP (`game/fury/market.gd`); 8 sản phẩm ACTIVE (`F:\ship-work\release\products\make.py`): 2,99 / 1,99 / 4,99 / 9,99 (gói) và 0,99 / 4,99 / 9,99 / 19,99 USD (kim cương).
- [x] Play Console: appId `4975607852079715750`, Trò chơi · Miễn phí · Hành động; nội dung ứng dụng 11/11; trang cửa hàng vi + en-US; kênh Alpha 178 quốc gia, nhóm `testers-community@googlegroups.com` và `winka-tester@googlegroups.com`.
- [x] 1.0.0 (1) được duyệt 01/01/2027. Link tham gia thử: https://play.google.com/apps/testing/com.apps.winka.piratefury
- [x] 1.0.3 (4): AAB `F:\ship-work\build\PirateFury-1.0.3.aab`, APK thử `F:\ship-work\build\PirateFury-1.0.3-test.apk`; đã tải lên alpha và gửi duyệt 01/01/2027.
- [x] 1.0.4 (5) đã build và thử trên emulator ẩn 01/01/2027, CHƯA tải lên: AAB `F:\ship-work\build\PirateFury-1.0.4.aab`, APK thử `F:\ship-work\build\PirateFury-1.0.4-test.apk`, ký hiệu gỡ lỗi `F:\ship-work\dl\symbols\native-debug-symbols.zip`, ghi chú `F:\ship-work\release\notes104.json`. Gồm: buồm giữ màu ở mọi hướng, Song Kình đổi màu, đâm trùm không kẹt, chữ mốc bậc V (ải 70), bỏ file thừa khỏi bản build (nhẹ hơn 6 MB), 8 ảnh cửa hàng có chú thích mỗi ngôn ngữ (đã ở `store/metadata`, chưa đẩy lên Play). Giữ lại để gộp với bản sau, tránh làm lượt duyệt 1.0.3 chạy lại.
- [x] 3 tàu chỉ mua bằng kim cương (Bạch Hổ 300, Kỳ Lân 400, Chu Tước 500) đã gộp và lên main 01/01/2027, bản 1.0.5 (mã 6) chưa build. Chữ cửa hàng và chú thích ảnh đã ghi 23 tàu; còn phải chụp lại ảnh cửa hàng và dựng lại hồ sơ gameplay (`doc/gameplay`).
- [ ] Làm lại trùm thủy quái: chủ app KHÔNG nhận model tạo bằng Tripo/Meshy ("art không khớp"), chỉ dùng animation từ `F:\RigLibrary`. Nhánh `beasts2` (5 con dùng model Tripo, 180 credit) bị bỏ, chỉ giữ để tham khảo phần chuyển động có lò xo. Đang thử lại trên nhánh `beasts3` (Cá Mập và Hải Thần): model tự dựng theo nét của tàu, gắn xương và clip từ kho; cách làm sẽ ghi ở `F:\ship-work\beasts3_files\PIPELINE.md`.
- [x] Nội dung lên main tới 02/01/2027 (commit `b6791d8`): 12 hải vực, 120 ải × 3 bậc độ khó, 25 tàu, 9 ngôn ngữ, 3 chế độ thêm (hỗn chiến hạm đội, săn trùm, pháo đài), thành tựu + bảng xếp hạng, bộ sưu tập, trang trí; sóng và băng làm lại, hiệu ứng riêng cho từng vũ khí và trùm, giao diện gọn, đảo + cảng + pháo đài dựng lại sau đợt rà 146 mục (`F:\ship-work\audit_files\AUDIT.md`).
- [ ] Đang làm (chưa lên main): gỡ các cơ chế chủ app bỏ (lướt sát, khép vòng, né, xuôi gió, cướp tàu, dòng chảy xiết, thùng tăng lực, cờ tuyến, ưu đãi, Pháo cá kiếm, Pháo bong bóng, Tên móc, Tên xuyên), mỗi tàu một kỹ năng riêng; sau đó 25 bộ nội tại + kỹ năng mới và 10–12 thuyền trưởng; rồi 4 tàu, 2 pháo, 9 vật độc nhất, 1 công cụ mới (mục tiêu 29 tàu, 8 pháo, 27 vật độc nhất); các đợt sửa sau rà soát (mặt biển, vạch báo nguy, tàu và chi tiết nhỏ).
- [ ] Trước bản 1.1.0 (mã 7, bỏ qua 1.0.4/1.0.5): bổ sung 7 ngôn ngữ cho chữ mới, sửa thành tựu Play Games theo cơ chế đã bỏ, viết lại chữ cửa hàng 9 ngôn ngữ, chụp lại ảnh, dựng lại hồ sơ gameplay, quay lại video, build AAB + thử emulator, hỏi chủ app trước khi tải lên.
- Hồ sơ gameplay: `output/pdf/Pirate-Fury-1.0.4-Tong-quan-gameplay.pdf`, dựng bằng `doc/gameplay/build.py`.
- Lưu ý: `tools/play.py` commit sẽ tự gửi các thay đổi đang chờ đi duyệt; gửi khi đang có lượt duyệt thì Play hủy lượt cũ và bắt đầu lại.

## Chờ chủ app

- ID AdMob thật trước bản công khai (bản khép kín dùng ID thử, chủ app đã duyệt).
- 12 người thử trong 14 ngày trước khi xin phát hành công khai.
- Thử trên điện thoại thật. Màn hình đen trên emulator `-gpu swiftshader_indirect` đã được xét (01/01/2027): là lỗi của SwiftShader 4.0 cũ (đếm khối 256 biến toàn cục của Godot vào giới hạn uniform); game chỉ dùng khoảng 88/224 vector, `-gpu host` 0 lỗi. Không sửa gì trong game; đừng dùng swiftshader làm cổng kiểm tra. Vẫn cần một máy thật Mali/Adreno rẻ.
