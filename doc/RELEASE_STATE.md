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

- [x] Đọc playbook, cài plugin, khóa tải lên, preset
- [x] Build Gradle chạy được (APK thử 372 MB, gói và quyền đúng)
- [x] Code cửa hàng + quảng cáo + đồng ý quyền riêng tư (UMP): `game/fury/market.gd`, trang Cửa hàng, nút ×2 vàng, kim cương miễn phí. Test `tools/market_test.gd`.
- [x] Văn bản cửa hàng (vi, en-US), icon 512, ảnh bìa 1024×500: `store/metadata/android/`
- [x] Trang web: nhánh `pirate-fury-pages` (commit 5a03e85) đã push ở `winka-studio`. CHƯA merge.
  - URL sau khi merge: `https://winka.top/<en|vi>/games/pirate-fury/<privacy|terms|data-deletion>/`
  - Nhánh có sửa mã chung: `src/content/routes.ts` và `src/components/kit-pages.tsx` (trang pháp lý của game nằm dưới `/games/`).
- [ ] AAB bản phát hành + thử trên trình giả lập
- [ ] Ảnh chụp cửa hàng 1080×1920 (6 ảnh mỗi ngôn ngữ)
- [ ] Play Console: tạo app, tải AAB, sản phẩm, nội dung ứng dụng, nhóm thử, gửi duyệt

## Chờ chủ app

- Duyệt merge nhánh `pirate-fury-pages` vào `main` của `winka-studio` (xuất bản winka.top). Play từ chối app nếu URL quyền riêng tư chưa sống.
- ID AdMob thật (ID ứng dụng + 2 đơn vị: thưởng, xen kẽ). Đang dùng ID thử của Google.
- Duyệt bảng giá: gỡ quảng cáo 2,99 USD · gói khởi đầu 1,99 · kim cương 0,99 / 4,99 / 9,99.
