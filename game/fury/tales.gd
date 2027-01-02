extends RefCounted
# The painted pages of the story. Each card: picture, title, two lines, and where the picture starts and ends its slow
# drift (0 its left edge, 1 its right). A new sea adds its row here; the collection, the report and the chart read them.
# stop: the stage, counted from 0, that closes this part. gift: kind and number in fury/trim.gd. Page endN of fury/lore.gd shows row N.
const ENDINGS=[
    {"stop":99,"gift":[0,10],"cards":[
        ["story10","Mười mảnh sao gặp lại nhau","Chúng khít lại trên boong tàu vá","như chưa từng rời",.02,.85],
        ["story11","Sao Mẹ về trời","Các vua biển buông tay và ngủ","giấc đầu tiên sau trăm năm",.10,.62],
        ["story12","Lão Bạch tắt ngọn đèn","Biển đã đủ sáng để ai cũng về được nhà","Bậc Tinh anh đang chờ bạn ra khơi lần nữa",.06,.50]]},
    {"stop":109,"gift":[3,7],"cards":[
        ["story15","Ông lão ghé sát mặt kính","Ông giữ những vùng biển không còn ai nhớ","để chúng khỏi cạn",.10,.80],
        ["story16","Nút chai bật ra","Ông nghiêng chai thật chậm","và trả biển về chỗ rộng hơn",.05,.85],
        ["story17","Nước tràn lên tấm hải đồ cũ","Mực bắt đầu gợn sóng","Lão Bạch chỉ vào chỗ còn để trắng",.05,.80]]},
    {"stop":119,"gift":[2,6],"cards":[
        ["story19","Người vẽ buông thước xuống","Nó vẽ mọi bờ biển trên đời","mà chưa từng ra khơi lần nào",.10,.80],
        ["story20","Cây bút đổi chủ","Từ nay tàu chạy tới đâu","bờ biển hiện ra tới đó",.05,.85]]}]
# Told before the first stage of a sea is sailed for the first time.
const PRELUDES={10:[
    ["story14","Đêm đó có ai nhấc biển lên","Gọn trong một bàn tay","như nhấc một miếng thạch",.10,.75],
    ["story13","Và đóng nút lại","Giờ cả vùng biển nằm trên kệ","Ngoài kính có người đang ngắm ta",.05,.80]],
    11:[
    ["story18","Trước mũi tàu có ai đang vẽ","Nét mực còn ướt đã hóa thành đảo","Ta vẫn chưa thấy bàn tay cầm bút",.10,.80]]}
# What the page of a sea shows, where it is not story<number>.
const SEA_PAGE={10:"story13",11:"story18"}
static func sea_page(n):return SEA_PAGE.get(n,"story%d"%n)
