# Pirate Fury: trạng thái phát hành

Theo `C:\Users\Winka\Projects\Handy-Suite\docs\RELEASE_PLAYBOOK_FOR_AGENTS.md`, đổi cho Godot 4.7.2 (không Flutter). Cập nhật sau mỗi bước.

## Cố định

- Tên: Pirate Fury: Ship Battle · gói `com.apps.winka.piratefury` · bản 1.0.0 (mã 1)
- Không tài khoản, không máy chủ: bỏ mục 2 (Supabase) và 4 (Google Cloud) của playbook.
- Khóa tải lên: `~/.secrets/piratefury-upload.jks`, mật khẩu trong `~/.secrets/piratefury-upload.properties` (bí danh `upload`).
- Build: preset `Play` (AAB, Gradle, arm64 + armv7) và `Android test` (APK, thêm x86_64). Script `aab.sh` trong scratchpad đọc khóa qua biến môi trường.
- Plugin: AdMob Poing Studios 5.1.0 (`game/addons/admob`), Google Play Billing 3.3.0 (`game/addons/GodotGooglePlayBilling`). Bộ build Gradle ở `game/android/build` (không commit; giải nén từ `android_source.zip` của Godot 4.7.2).

## Kiếm tiền (thiết kế)

- Quảng cáo thưởng: nhân đôi vàng sau chuyến; kim cương miễn phí mỗi ngày ở Kho báu.
- Quảng cáo xen kẽ: sau mỗi 3 chuyến, không hiện trước ải 5, cách nhau ít nhất 150 giây. Mua "Gỡ quảng cáo" thì tắt.
- Mua trong ứng dụng: `piratefury_noads`, `piratefury_starter`, `piratefury_gems_s`, `piratefury_gems_m`, `piratefury_gems_l`.
- ID AdMob: đang dùng ID thử của Google. Cần ID thật từ tài khoản AdMob của chủ app.

## Tiến độ

- [x] Plugin, khóa tải lên, preset, build Gradle
- [x] Code cửa hàng + quảng cáo + UMP (`game/fury/market.gd`), test `tools/market_test.gd`
- [x] Thử bản release trên trình giả lập (GPU máy chủ): chạy, không crash, quảng cáo và UMP khởi động. Lỗi crash "MobileAds.initialize must be called" đã sửa (chờ SDK báo sẵn sàng rồi mới tải quảng cáo).
- [x] Trang web: merge `pirate-fury-pages` vào `main` của `winka-studio` (0b29003). 6 URL trả 200: `https://winka.top/<en|vi>/games/pirate-fury/<privacy|terms|data-deletion>/`
- [x] Play Console: app đã tạo, appId `4975607852079715750`, Trò chơi · Miễn phí · thể loại Hành động
- [x] Nội dung ứng dụng: 11/11 mục đã xử lý (có quảng cáo; 18+; mã quảng cáo: quảng cáo, phân tích, chống gian lận; IARC game: ESRB 10+; an toàn dữ liệu: vị trí ước chừng, tương tác, nhật ký sự cố, chẩn đoán, mã thiết bị, thu thập + chia sẻ)
- [x] Trang cửa hàng vi + en-US qua `tools/play.py listing --images` (icon, ảnh bìa, 6 ảnh)
- [ ] AAB 1.0.0 (1) lên kênh alpha (bản nháp)
- [ ] 5 sản phẩm (`F:\ship-work\release\products\make.py`)
- [ ] Nhóm thử, quốc gia, gửi duyệt

## Chờ chủ app

- ID AdMob thật trước bản công khai (bản khép kín dùng ID thử, chủ app đã duyệt).
- 12 người thử trong 14 ngày trước khi xin phát hành công khai.
- Thử trên điện thoại thật: trình giả lập phần mềm báo shader vượt giới hạn uniform (261); máy thật yếu có thể gặp tương tự.
