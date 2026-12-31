# Liên minh hải cảng · Hải Chiến San Hô 5.0

Game chạy ngoại tuyến. Menu Liên minh chỉ kết nối khi bạn mở từ cảng. Không có máy chủ công cộng mặc định. Máy chủ đi kèm dành cho nhóm nhỏ tin cậy, không điều khiển trận đánh.

## Chạy trên máy cá nhân

1. Giải nén gói Server. Cài Python 3.11 trở lên nếu chưa có.
2. Trên Windows, mở Chay-May-Chu.cmd. Hoặc chạy `python -B harbor_server.py` ngay trong thư mục máy chủ. Không cần thư viện ngoài. Để cửa sổ mở khi đồng bộ.
3. Trên cùng máy, vào Cảng → Liên minh. Điền `http://127.0.0.1:8765`, đặt tên rồi chọn Tạo hồ sơ → Đưa lên. Các lần chơi tiếp theo chỉ cần chọn Đưa lên khi muốn lưu. Tên hiển thị có thể trùng.
4. Để thử trên Android qua USB với Android Platform Tools, sau khi thiết bị chấp nhận kết nối gỡ lỗi, chạy `adb -s SERIAL reverse tcp:8765 tcp:8765` với SERIAL của điện thoại. Dùng cùng địa chỉ trên điện thoại. Kết thúc thử bằng `adb -s SERIAL reverse --remove tcp:8765`. Nếu không dùng USB, địa chỉ 127.0.0.1 trên điện thoại trỏ về chính điện thoại.
5. Để kết nối từ xa, quản trị viên cần cung cấp URL HTTPS có chứng thư được thiết bị tin cậy và chuyển tiếp đường dẫn /v1/ về 127.0.0.1:8765 trên máy chủ. Chỉ mở cho nhóm riêng, giới hạn tần suất và dung lượng yêu cầu ở proxy. Game không theo chuyển hướng. Không đưa dịch vụ thử này trực tiếp lên Internet.

## Ghép thiết bị và sao lưu

- Trên máy đã có hồ sơ, chọn Lấy mã ghép máy. Trên máy mới, nhập URL của cùng máy chủ và mã một lần trong vòng 5 phút, chọn Ghép máy → Tải về. Kiểm tra màn, vàng và KC trước khi xác nhận. Chọn Hủy để giữ nguyên dữ liệu trên máy.
- Mỗi lần Đưa lên tạo một phiên bản mới. Thiết bị còn giữ bản cũ phải tải bản mới về trước khi có thể ghi tiếp. Tiến độ hai nhánh không tự gộp. Chỉ đồng bộ hồ sơ tại cảng, không chuyển trận đang đánh. Âm lượng, phím và đồ họa giữ riêng.
- Trước khi thay dữ liệu game ghi bản cũ vào `user://captain2.before-sync`. Mỗi lần thay sẽ cập nhật tệp này. Trong Windows, mở `%APPDATA%\Godot\app_userdata\Hải Chiến San Hô`. Muốn khôi phục thủ công, thoát game, sao lưu toàn bộ thư mục rồi chép tệp đó thành `captain2`. Không chia sẻ `harbor5.cfg` vì tệp này chứa khóa thiết bị.
- Ngắt máy khác thu hồi khóa trên các máy còn lại và mã ghép. Quên liên kết chỉ xóa khóa trên máy hiện tại. Giữ ít nhất một thiết bị đã ghép. Tên hiển thị không dùng để khôi phục quyền truy cập.

## Bang hội và dữ liệu

Tên bang có từ 2 đến 22 ký tự. Chọn Lập bang hoặc Gia nhập theo tên. Khi thành viên cuối rời bang, tên được giải phóng. Bảng xếp hạng hiển thị tối đa 10 thuyền trưởng, ưu tiên số ải qua rồi tới số giây Vô tận. Dữ liệu do máy người chơi báo về, chưa kiểm chứng chống gian lận. Tên, bang, số ải và kỷ lục được chia sẻ giữa những người cùng máy chủ.

Dừng dịch vụ bằng Ctrl+C. Tệp mặc định là `sanho-harbor.sqlite3` trong thư mục người dùng của máy chủ. Có thể chỉ định `--db` và `--port`. Sao lưu cơ sở dữ liệu khi dịch vụ đã dừng. Dữ liệu trò chơi trên máy chủ không được mã hóa. Chỉ dùng máy chủ tin cậy. Máy chủ lưu giá trị băm khóa thiết bị và mã ghép.
