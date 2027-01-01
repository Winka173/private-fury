"""Chữ của hồ sơ. Mỗi trang là một lời gọi page(mã, mục, tiêu đề, câu dẫn, thân, nguồn, nhãn mục lục)."""
from build import *

F = FACTS
SHIPS, STAGES = F["ships"], F["stages"]
GUNS = F["gun"]
W = 516     # bề rộng vùng chữ, tính bằng pt

# ---- bìa ---------------------------------------------------------------------------------------
raw_page("bia", f'''{picture("paint/title", 600, 540, pos=.56)}<div class="line"></div><div class="in">
<div class="kick">HỒ SƠ GAMEPLAY&nbsp;&nbsp;/&nbsp;&nbsp;BẢN {VERSION}</div><h1>Pirate Fury</h1><div class="sub">Ship Battle</div>
<p class="say">Bạn chỉ cầm lái. Pháo hai bên mạn tự bắn. Chín vùng biển, chín mươi ải, mười trùm biển và hai mươi con tàu đang chờ ở cảng.</p>
<div class="row"><div><b>Chưa từng chơi</b>Năm phút đầu<br>{ref("nam-phut")}</div><div><b>Muốn tra cứu</b>Mục lục bấm được<br>{ref("muc-luc")}</div><div><b>Sắp chơi thử</b>Kịch bản và phiếu<br>{ref("choi-thu")}</div></div></div>''', "cover")

# ---- mục lục --------------------------------------------------------------------------------------
def contents():
    rows = "".join(f'<a href="#{pid}"><i>{number(pid):02d}</i><span>{label}</span><u>›</u></a>' for pid, label in toc)
    return f'''{strip([("9", "vùng biển"), ("90", "ải chiến dịch"), ("10", "trùm biển"), ("20", "con tàu"), ("15", "vũ khí độc nhất")])}
<h3 style="margin-top:12pt">Bấm vào một dòng để mở trang</h3><div class="toc">{rows}</div>'''
page("muc-luc", "ĐỊNH HƯỚNG", "Cách dùng hồ sơ",
     "Hồ sơ này kể đủ những gì người chơi làm và gặp trong game, viết cho người chưa chơi bao giờ. Mọi con số lấy từ bản 1.0.4.",
     "", "Ảnh chụp giao diện tiếng Việt. Mỗi trang có lối về mục lục ở góc trái.")

# ---- 01 bắt đầu -------------------------------------------------------------------------------------
page("tong-quan", "01 / TỔNG QUAN", "Trò chơi trong một trang",
     "Pirate Fury là game hải chiến một người chơi trên điện thoại Android, cầm dọc. Mỗi chuyến đi kéo dài khoảng ba phút, chuyến gặp trùm năm đến sáu phút.",
     picture("paint/store", W, 184) + '<div style="margin-top:10pt">' + strip([("3 phút", "một chuyến thường"), ("1 nút", "kỹ năng duy nhất, Bão pháo"), ("80 cấp", "trần của mỗi con tàu"), ("0 đồng", "để chơi trọn nội dung")]) + "</div>" +
     cols('''<h2>Bạn làm gì</h2><p>Bạn kéo ngón tay để lái một con tàu buồm nhìn từ trên cao. Pháo ở hai bên mạn tự bắn khi có địch lọt vào tầm. Vì vậy câu hỏi luôn là: lái thế nào để mạn tàu quay về phía địch, còn đạn của địch thì trượt qua.</p>
<p>Ngoài lái tàu chỉ có một nút: <b>Bão pháo</b>, đòn mạnh phải nạp bằng cách lái khéo.</p>''',
     '''<h2>Bạn được gì</h2><p>Mỗi chuyến đem về <b>vàng</b>, <b>bản vẽ</b> súng và <b>kinh nghiệm</b> cho con tàu đã đi. Ở cảng, chúng biến thành tàu lớn hơn, súng mạnh hơn và cấp cao hơn.</p>
<p>Thắng một ải thì mở ải sau. Cứ mười ải là hết một vùng biển, và một trùm biển chặn ở cửa.</p>''') +
     "<h2>Vòng lặp của trò chơi</h2>" +
     table(["Bước", "Việc người chơi làm", "Kết quả"], [
         ["1. Ở cảng", "Chọn tàu, lắp súng, chọn ải trên hải đồ", "Biết cấp của địch và phần thưởng trước khi đi"],
         ["2. Ra khơi", "Lái, nhặt kiện đồ, chọn luồng êm hoặc luồng dữ", "Súng mạnh dần trong chuyến, túi bản vẽ đầy dần"],
         ["3. Kết chuyến", "Sống đủ giờ, hoặc hạ trùm", "Thắng giữ mọi thứ. Chìm vẫn giữ bản vẽ và một nửa số vàng"],
         ["4. Nâng cấp", "Nâng bậc tàu, nâng phẩm súng, luyện cấp", "Đủ sức cho vùng biển kế tiếp"]], [78, 232, 206]) +
     note("Chơi được ngay, không cần gì thêm", "Không bắt đăng nhập, không có thanh năng lượng giới hạn số lượt, không cần mạng để ra khơi. Mạng chỉ cần cho cửa hàng, quảng cáo nhận thưởng và bản lưu trên mây."),
     "Luật chuyến đi, cảng và hải đồ của bản 1.0.4", "Trò chơi trong một trang")

page("nam-phut", "01 / TỔNG QUAN", "Năm phút đầu",
     "Lần mở đầu tiên, cảng chỉ có một nút Ra khơi. Các phần còn lại mở dần sau từng ải để người mới không bị ngợp.",
     cols(figure("tour/port-new", 168, caption="Cảng lúc mới chơi: một con tàu, một nút bấm."),
          steps([("Bấm Ra khơi", "Bạn có Thuyền Gỗ với hai khẩu Đại bác, mỗi mạn một khẩu. Ải 1 tên là Cửa vịnh, địch cấp 1."),
                 ("Kéo nửa dưới màn hình", "Tàu quay mũi theo hướng ngón tay. Đồng hồ chỉ chạy từ lúc bạn bắt đầu lái. Nhả tay thì tàu chậm lại."),
                 ("Xoay mạn về phía địch", "Khi địch nằm bên hông tàu và trong tầm, pháo ở mạn đó tự bắn. Địch nằm ngay trước mũi thì không khẩu nào bắn được."),
                 ("Lái qua kiện đồ", "Tàu địch chìm để lại một kiện đồ. Lái qua kiện ở bên nào, súng mạn bên đó mạnh lên đến hết chuyến."),
                 ("Tránh vùng đỏ", "Mặt nước nhuộm đỏ là nơi đạn sắp rơi. Bẻ lái ra ngoài trước khi nó rơi xuống."),
                 ("Sống đủ ba phút", "Hết ba phút là thắng. Bạn nhận súng Liên thanh và được về cảng lắp nó lên tàu.")]), widths=[168, None]) +
     "<h2>Cái gì mở ra lúc nào</h2>" +
     table(["Qua ải", "Mở thêm"], [
         ["1", "Súng Liên thanh. Hai nút Trang bị và Hải đồ. Cột nút bên trái: Sổ chiến tích, Nhật ký, Quà và nhiệm vụ, Thuyền trưởng"],
         ["2", "Tàu Hải Ưng, con tàu thứ hai. Nút Kho báu"],
         ["3", "Vòi dầu cháy, vũ khí độc nhất đầu tiên, tự lắp cho cả đội. Nút Hải trình với Thử thách ngày"],
         ["10", "Hạ Vua Hải Tặc: Neo Vua Hải Tặc, 5 kim cương và vùng biển thứ hai"],
         ["20", "Bậc II của tàu. Tàu Hải Tặc. Từ đây phẩm Tím của súng cũng sắp mở (qua ải 21)"],
         ["80", "Biển Vô Tận, Truy nã, Đại trùm tuần và Mùa biển"]], [52, 464], "slim") +
     note("Game dạy từng mẹo đúng lúc cần", "Khi một tình huống xuất hiện lần đầu, một dòng chỉ dẫn hiện lên khoảng năm giây rồi không lặp lại. Muốn xem lại từ đầu, vào Cài đặt và bấm Xem lại chỉ dẫn."),
     "Cảng, chỉ dẫn lần đầu và danh sách phần thưởng ải", "Năm phút đầu và những gì mở dần")

# ---- 02 trận đánh ---------------------------------------------------------------------------------------
def wheel():
    """Tầm bắn hai mạn nhìn từ trên."""
    return '''<svg style="width:240pt;height:176pt" viewBox="0 0 240 176"><rect width="240" height="176" rx="3" fill="#0b2530"/>
<path d="M120 88 L71.5 15.9 A87 87 0 0 0 71.5 160.1Z" fill="#efc46f" opacity=".30" stroke="#efc46f" stroke-width=".8"/>
<path d="M120 88 L168.5 15.9 A87 87 0 0 1 168.5 160.1Z" fill="#8fd8c9" opacity=".30" stroke="#8fd8c9" stroke-width=".8"/>
<path d="M120 52 C130 66 131 84 129 116 L111 116 C109 84 110 66 120 52Z" fill="#fff"/><path d="M120 62 L120 110 M113 84 L127 84 M113 98 L127 98" stroke="#0b2530" stroke-width="1.4"/>
<text x="62" y="92" fill="#fff" font-size="8.4" font-weight="600" text-anchor="middle">Mạn trái bắn</text><text x="178" y="92" fill="#fff" font-size="8.4" font-weight="600" text-anchor="middle">Mạn phải bắn</text>
<text x="120" y="24" fill="#f3b9a9" font-size="7.6" text-anchor="middle">Trước mũi:</text><text x="120" y="34" fill="#f3b9a9" font-size="7.6" text-anchor="middle">không súng</text>
<text x="120" y="146" fill="#f3b9a9" font-size="7.6" text-anchor="middle">Sau đuôi:</text><text x="120" y="156" fill="#f3b9a9" font-size="7.6" text-anchor="middle">không súng</text></svg>'''

page("dieu-khien", "02 / TRẬN ĐÁNH", "Một tay lái, hai mạn pháo",
     "Người chơi không ngắm và không bấm bắn. Hướng của con tàu quyết định khẩu nào nổ và địch nào trúng đạn.",
     cols(figure("tour/hud-4", 178, caption="Một khoảnh khắc trong trận, tàu Pháo Đài cấp 26. Ảnh dàn cảnh để thấy đủ các loại địch."),
          table(["Vị trí", "Ý nghĩa"], [
              ["Trên, trái", "Thân tàu (lượng máu) và cấp của tàu bạn"],
              ["Trên, giữa", "Đồng hồ và thanh hành trình. Chấm tròn là mốc đổi chặng, lá cờ là đích"],
              ["Trên, phải", "Số kiện đồ đã nhặt và nút tạm dừng"],
              ["Số trên tàu địch", "Cấp của địch. Chữ đỏ: cao hơn bạn từ 6 cấp. Chữ xanh: thấp hơn từ 6 cấp"],
              ["Dưới, trái", "Súng từng mạn, mức nạp đạn và các vạch cường hóa đã nhặt"],
              ["Dưới, phải", "Nút Bão pháo. Đầy thì sáng vàng và hiện chữ BẮN"],
              ["Nửa dưới", "Vùng kéo để lái, đặt ngón tay ở đâu cũng được"]], [74, 248]) +
          note("Người thuận tay trái", "Cài đặt cho phép chuyển nút Bão pháo sang bên trái. Cụm súng tự đổi sang bên phải."), widths=[178, None], gap=16) +
     cols(wheel() + '<p class="cap" style="font-size:7pt;line-height:10pt;color:#6d8087;margin-top:4pt">Sơ đồ nhìn từ trên. Mỗi mạn phủ một hình quạt rộng khoảng 112 độ.</p>',
          '''<h2>Loạt pháo mạn</h2><p>Loạt pháo mạn là lúc các khẩu ở cùng một bên tàu lần lượt nổ từ mũi về đuôi. Mỗi khẩu tự chọn mục tiêu gần nhất trong hình quạt của nó, tự nạp đạn rồi bắn tiếp.</p>
<p>Chạy song song với địch là cách bắn nhiều nhất. Lao thẳng vào địch thì cả hai mạn đều im, và bạn chỉ còn cú húc của mũi tàu.</p>
<p>Cung thủ trên boong bắn xen giữa các loạt pháo, mọi hướng, trong tầm ngắn hơn. Người chơi không điều khiển họ.</p>''', widths=[240, None], gap=16),
     "Màn hình trận đánh và luật bắn của súng", "Điều khiển, màn hình và pháo hai mạn")

page("kien-do", "02 / TRẬN ĐÁNH", "Kiện đồ và các ngón lái",
     "Kiện đồ làm súng mạnh lên trong chuyến. Các ngón lái bên dưới không có nút bấm: lái đúng cách là có.",
     cols(figure("tour/hud-prize", 232, 262, "Thẻ Cướp hiện trên tàu kiệt sức. Kiện đồ, tàu chở vàng và chuỗi Liên hoàn ×5 cùng lúc.", crop=(0, .14, 1, .79)),
          '''<h2>Kiện đồ cường hóa theo mạn</h2><p>Mỗi kiện cho một khẩu ở mạn phía kiện thêm một vạch. Một vạch là <b>+32% sát thương</b>, tối đa ba vạch mỗi khẩu, tức gần gấp đôi. Mạn đó đầy rồi thì vạch sang khẩu còn yếu nhất.</p>
<p>Mỗi kiện còn cho 6 vàng (10 vàng ở luồng dữ), một ít máu và ít nhất một bản vẽ. Vạch cường hóa mất khi hết chuyến, bản vẽ thì giữ mãi.</p>
<p>Kiện của <b>tàu tinh nhuệ</b> có biểu tượng súng: đứng cạnh một giây để lấy. Khẩu ở mạn đó đổi thành loại súng trong kiện đến hết chuyến.</p>''', widths=[232, None], gap=16) +
     table(["Ngón lái", "Làm thế nào", "Được gì"], [
         ["Lái thẳng", "Giữ nguyên hướng quá 2 giây", "Nhanh hơn 32% cho tới khi đổi hướng"],
         ["Né", "Bẻ lái gấp, khoảng 90 độ trở lên", "Gần nửa giây không trúng đòn nào, hiện chữ Né! Ba giây sau mới dùng lại được"],
         ["Xuôi gió", "Chạy theo các vệt gió trên mặt nước", "Nhanh hơn tới 13%. Ngược gió chậm đi tới 5%"],
         ["Húc", "Đưa mũi tàu vào hông địch ở tốc độ cao", "Gây sát thương lớn, trúng hông mạnh hơn 30%. Để địch húc lại thì bạn mất máu"],
         ["Cướp tàu", "Áp sát một tàu còn khoảng một phần ba thân", "Lấy trọn con tàu: gấp đôi bản vẽ, thêm vàng (8 ở biển đầu, mỗi biển sau thêm 2) và hồi 3,5% thân tàu"],
         ["Dòng chảy xiết", "Lái vào dải nước chảy nhanh có đồng vàng", "Trôi nhanh và nhặt tới 5 đồng, mỗi đồng 4 vàng ở biển đầu, mỗi biển sau thêm 1. Dòng tồn tại 12 giây"]], [70, 192, 254]) +
     note("Không cướp được mọi tàu", "Trùm biển và thuyền chở thuốc súng không thể bị cướp. Với thuyền thuốc súng, hãy bắn từ xa cho nổ."),
     "Luật kiện đồ, va chạm và tốc độ", "Kiện đồ, cướp tàu và các ngón lái")

def moves():
    return '''<svg style="width:516pt;height:150pt" viewBox="0 0 516 150"><rect width="516" height="150" rx="3" fill="#0b2530"/><path d="M172 14V136M344 14V136" stroke="#33505b"/>
<g font-size="9" font-weight="600" fill="#efc46f" text-anchor="middle"><text x="86" y="22">1. Lướt sát</text><text x="258" y="22">2. Khép vòng</text><text x="430" y="22">3. Bão pháo</text></g>
<g fill="#8fd8c9"><path d="M86 62 C93 72 94 84 92 104 L80 104 C78 84 79 72 86 62Z"/></g>
<path d="M110 126 L110 46" stroke="#f0805f" stroke-width="1.6" stroke-dasharray="4 3"/><circle cx="110" cy="50" r="4.5" fill="#f0805f"/><path d="M92 84h16" stroke="#efc46f" stroke-width="1.2"/><text x="86" y="139" fill="#fff" font-size="7.4" text-anchor="middle">Đạn bay sượt qua, không trúng: +9</text>
<path d="M258 118 C306 118 312 44 258 44 C208 44 206 112 250 117" fill="#8fd8c9" fill-opacity=".14" stroke="#8fd8c9" stroke-width="1.8"/><path d="M250 112 L262 118 L250 123Z" fill="#8fd8c9"/>
<g fill="#f0805f"><path d="M240 70h20l6 5-6 5h-20z"/><path d="M250 92h20l6 5-6 5h-20z"/></g><text x="258" y="139" fill="#fff" font-size="7.4" text-anchor="middle">Cắt lại vệt nước của mình: +25</text>
<circle cx="430" cy="78" r="33" fill="none" stroke="#33505b" stroke-width="7"/><circle cx="430" cy="78" r="33" fill="none" stroke="#efc46f" stroke-width="7"/><text x="430" y="82" fill="#fff" font-size="11" font-weight="600" text-anchor="middle">BẮN</text><text x="430" y="139" fill="#fff" font-size="7.4" text-anchor="middle">Đủ 100 thì nút sáng, chạm để bắn</text></svg>'''

page("bao-phao", "02 / TRẬN ĐÁNH", "Lướt sát, khép vòng, Bão pháo",
     "Nút kỹ năng duy nhất không tự nạp theo thời gian. Nó chỉ nạp khi bạn lái khéo, nên người liều và chính xác được dùng nhiều hơn.",
     moves() +
     cols('''<h2>Lướt sát</h2><p>Để một viên đạn pháo bay sượt qua tàu mà không trúng. Mỗi viên nạp 9 điểm và khiến cung thủ bắn bồi một loạt. Tên bắn không tính. Lướt tiếp trong vòng 6 giây thì con số trên màn hình tăng dần.</p>''',
          '''<h2>Khép vòng</h2><p>Lái một vòng kín cắt lại vệt nước của chính mình trong khoảng 7,5 giây. Mọi địch nằm trong vòng ăn một đòn rất nặng, tàu nhỏ thường chìm luôn. Được 25 điểm nạp. Năm giây sau mới khép được vòng nữa.</p>''') +
     cols(figure("probe/salvoC_a", 168, 240, "Pháo Đài vừa tung Bão pháo ở Biển Băng. Chữ Toàn mạn là tên chiêu riêng. Hình quạt sáng là tầm của mạn phải.", crop=(0, .1, 1, .92)),
          '''<h2>Bão pháo</h2><p>Khi đủ 100 điểm, chạm nút ở góc dưới. Chín quả đạn lớn rơi thành ba đợt quanh mục tiêu gần nhất. Nếu không có địch trong tầm, game báo và giữ nguyên lượng nạp.</p>
<p>Cùng lúc đó, mỗi con tàu thêm một chiêu của riêng nó: Thuyền Gỗ vá lại 15% thân, Hải Ưng bay lên khỏi làn đạn, Long Vương làm choáng mọi địch. Xem đủ hai mươi chiêu ở ''' + ref("doi-tau") + '''.</p>
<h2>Liên hoàn</h2><p>Hạ các tàu cách nhau không quá 2,8 giây thì hiện chữ Liên hoàn kèm số đếm. Đây là lời khen, không cộng thưởng. Đừng nhầm với <b>Nổ liên hoàn</b>: làm năm thuyền thuốc súng nổ dây chuyền, được thêm 60 vàng.</p>''' +
          table(["Nguồn nạp", "Điểm"], [["Lướt sát một viên đạn", "9"], ["Khép một vòng", "25"], ["Xong một lời mời trên biển", "20, riêng ba cổng hoặc ba chuông: 50"], ["Hạ tàu, thời gian trôi", "0"]], [172, 160], "slim"), widths=[168, None], gap=16) +
     note("Mẹo", "Tàu Đô Đốc nạp nhanh gấp rưỡi: mỗi lần lướt sát 13,5 điểm, mỗi vòng 37,5 điểm. Thanh nạp bắt đầu mỗi chuyến từ số không."),
     "Luật nạp và tung Bão pháo", "Lướt sát, khép vòng, liên hoàn và Bão pháo")

def line(y, end, marks, head):
    x = lambda t: 24+t*(468/end)
    s = f'<text x="14" y="{y-31}" font-size="8.6" font-weight="600" fill="#efc46f">{head}</text><path d="M{x(0)} {y}H{x(end)}" stroke="#8fd8c9" stroke-width="2"/>'
    for t, text, kind, up in marks:
        col = {"e": "#efc46f", "o": "#8fd8c9", "f": "#f0805f", "k": "#fff"}[kind]
        anchor = "start" if t == 0 else ("end" if t == end else "middle")
        s += f'<circle cx="{x(t):.1f}" cy="{y}" r="4" fill="{col}"/><text x="{x(t):.1f}" y="{y-9 if up else y+15}" font-size="6.9" fill="#fff" text-anchor="{anchor}">{text}</text>'
    return s
def clock_lines():
    a = line(54, 180, [(0, "0:00", "k", 1), (23, "0:23 biến cố", "e", 0), (35, "0:35 lời mời", "o", 1), (72, "1:12 hai lá cờ", "f", 0), (90, "1:30 chặng 2", "k", 1), (116, "1:56 biến cố", "e", 0), (124, "2:02 lời mời", "o", 1), (180, "3:00 thắng", "k", 1)], "Chuyến thường: 3 phút, hai chặng")
    b = line(136, 240, [(0, "0:00", "k", 1), (23, "0:23 biến cố", "e", 0), (35, "0:35 lời mời", "o", 1), (62, "1:02 cờ", "f", 0), (80, "1:20 chặng 2", "k", 1), (106, "1:46 biến cố", "e", 0), (114, "1:52 lời mời", "o", 1), (142, "2:22 cờ", "f", 0), (160, "2:40 chặng 3", "k", 1), (186, "3:06 biến cố", "e", 0), (194, "3:10 lời mời", "o", 1), (240, "4:00 trùm", "k", 1)], "Chuyến có trùm: 4 phút, ba chặng, rồi đến trùm")
    return f'<svg style="width:516pt;height:168pt" viewBox="0 0 516 168"><rect width="516" height="168" rx="3" fill="#0b2530"/>{a}{b}</svg>'

page("mot-chuyen", "02 / TRẬN ĐÁNH", "Diễn biến một chuyến",
     "Chuyến nào cũng theo một khung giờ cố định. Biết khung giờ thì biết lúc nào nên giữ máu, lúc nào nên đi tìm quà.",
     clock_lines() +
     cols('''<h2>Hai lá cờ</h2><p>Mười tám giây trước khi đổi chặng, hai lá cờ nổi lên hai bên. Lái qua một lá để chọn chặng sau. Không chọn thì tàu tự vào luồng êm.</p>''' +
          table(["", "Luồng êm", "Luồng dữ"], [
              ["Địch", "Nhịp thường", "Tới dồn hơn, kèm ngay một tàu tinh nhuệ"],
              ["Bản vẽ", "Như thường", "Gấp đôi từ mọi kiện"],
              ["Vàng mỗi kiện", "6", "10"]], [62, 88, 156]) +
          '''<h2>Biến cố và lời mời</h2><p><b>Biến cố</b> là sự kiện riêng của ải, ghi sẵn trên hải đồ. <b>Lời mời</b> là hai việc hiện cùng lúc ở hai bên mũi tàu. Nhận một việc thì việc kia trôi đi sau 5 giây. Ở hai ải đầu chỉ có một lời mời. Xem ''' + ref("bien-co") + '''.</p>
<h2>Nhịp của sóng địch</h2><p>Địch tới từng tốp. Từ ải 3, sau mỗi bốn tốp biển lặng vài giây để bạn thở. Từ ải 4, chặng hai luôn có một tàu tinh nhuệ.</p>''',
          figure("tour/hud-fork", 190, 292, "1 phút 20 giây: cờ xanh ÊM bên trái, cờ đỏ DỮ bên phải với dấu ×2 bản vẽ.", crop=(0, .0, 1, .86)), widths=[None, 190], gap=16) +
     note("Biển không có bờ tường", "Đại dương trải ra mãi theo hướng bạn đi. Đảo là vật cản, không phải nơi lên bờ. Địch bị bỏ lại phía sau sẽ tìm đường vòng lên trước mặt bạn."),
     "Khung giờ của chuyến đi. Mốc lời mời có thể trễ vài giây nếu đang chọn cờ", "Khung giờ một chuyến, luồng êm và luồng dữ")

page("ket-chuyen", "02 / TRẬN ĐÁNH", "Kết chuyến và hồi sinh",
     "Thắng khi sống đủ ba phút, hoặc khi trùm chìm. Thua khi thân tàu về không. Cả hai trường hợp đều có quà mang về.",
     cols(figure("tour/win-gift", 160, caption="Khải hoàn ở ải 48: vàng, bản vẽ, quà của ải và kinh nghiệm lên cấp 49."),
          figure("tour/loss", 160, caption="Tàu đã chìm ở ải 25: vẫn có vàng, bản vẽ và lên cấp 26."),
          figure("tour/rescue", 160, caption="Thẻ hồi sinh, tối đa một lần mỗi chuyến."), gap=18) +
     table(["Kết thúc", "Vàng trong chuyến", "Bản vẽ", "Kinh nghiệm tàu", "Quà của ải"], [
         ["Thắng", "Giữ tất cả", "Giữ tất cả", "40 + 12 × cấp địch", "Có, lần đầu"],
         ["Chìm", "Giữ một nửa", "Giữ tất cả", "40% mức thắng", "Không"],
         ["Tự bỏ chuyến", "Mất hết", "Mất hết", "Không", "Không"],
         ["Chìm ở Biển Vô Tận", "Giữ tất cả", "Giữ tất cả", "40% mức thắng", "Không có ải"]], [106, 104, 84, 124, 98]) +
     cols('''<h2>Hồi sinh</h2><p>Khi tàu sắp chìm, game hỏi bạn có muốn xem một quảng cáo để vá tàu không. Nhận lời thì tàu hồi nửa thân, có khiên 4 giây và đánh tiếp tại chỗ. Mỗi chuyến chỉ một lần.</p>
<p>Thẻ chỉ hiện khi đã có sẵn quảng cáo. Ai đã mua Gỡ quảng cáo thì bấm là hồi sinh ngay.</p>''',
          '''<h2>Nhân đôi vàng</h2><p>Ở màn hình kết quả có nút xem quảng cáo để nhận thêm đúng số vàng vừa mang về. Mỗi chuyến một lần, thắng hay chìm đều được.</p>
<p>Ví dụ: thắng ở ải 25 thì tàu nhận 40 + 12 × 25 = 340 kinh nghiệm. Chìm thì nhận 136.</p>''') +
     note("Thua nhiều lần cùng một ải", "Từ lần chìm thứ hai liên tiếp ở một ải, màn hình kết quả đổi sang một lời khuyên cụ thể, như nên dùng súng nào hoặc nhận nó ở ải nào.", "gold"),
     "Luật kết chuyến và hồi sinh", "Thắng, thua, hồi sinh và phần mang về")

# ---- 03 thế giới ----------------------------------------------------------------------------------------
SEA = [
    ("Nước êm. Nơi học lái, không có đòn nào từ biển.", "Tàu pháo nhỏ. Ba ải đầu đạn nhẹ."),
    ("Gió ngược đẩy tàu trôi xuống phía dưới màn hình.", "Nhiều tàu đâm: nhắm, rúc còi rồi lao tới."),
    ("Bão thường trực, sóng to, trời tối.", "Tàu lớn đi cùng hai tàu hộ vệ. Hộ vệ ăn chưa tới nửa sát thương trong 12 giây đầu, trừ khi bị khép vòng."),
    ("Cứ 13 giây một mảng băng rơi vào chỗ bạn sắp tới. Trúng thì mất máu và chạy chậm.", "Giáp dày hơn 20% so với biển khác."),
    ("Cứ 13 giây tro nóng rơi trước mũi tàu.", "Hỏa lực kép: thêm loạt ba viên xen giữa các loạt pháo."),
    ("Sương mù che tầm nhìn.", "Phục kích: địch ẩn dưới mặt nước hơn hai giây rồi trồi lên gần bạn."),
    ("Thủy triều kéo tàu qua lại hai bên.", "Có tàu sửa chữa, mỗi lần vá 25 máu cho tàu quanh nó. Hãy hạ nó trước."),
    ("Dòng xiết kéo tàu theo một hướng đổi dần.", "Hỏa lực ba lớp: loạt pháo, loạt ba viên và đạn rơi từ trên cao."),
    ("Cứ 13 giây ba ngôi sao rơi, một ngôi nhắm vào bạn. Rời vệt sáng trước khi sao chạm nước.", "Đủ loại: tàu pháo, tàu lớn, tàu sửa chữa."),
]
page("chin-bien", "03 / THẾ GIỚI", "Chín vùng biển",
     "Mỗi vùng có mười ải, một thời tiết và một kiểu địch. Hạ trùm ở cuối vùng thì vùng sau mở ra. Vùng cuối có tới hai trùm.",
     table(["", "Vùng biển", "Thời tiết và biển", "Địch ở đây", "Trùm"], [
         [picture(f"paint/sea{i}", 58, 50, crop=(0, .3, 1, .8)), f'<b style="font-size:8.6pt">{F["seas"][i]}</b><br><span style="color:#a9631f">Ải {i*10+1} đến {i*10+10}</span>', a, b,
          (f'{F["bosses"][i]}' if i < 8 else "Sứa Chúa (ải 85), Rùa Đảo (ải 90)")] for i, (a, b) in enumerate(SEA)], [70, 88, 142, 142, 74], "mid") +
     note("Khi trùm xuất hiện", "Băng, tro và sao ngừng rơi để bạn tập trung vào đòn của trùm. Gió và dòng chảy vẫn còn."),
     "Dữ liệu vùng biển và luật thời tiết", "Chín vùng biển, thời tiết và địch")

def gold(base, zone):
    return round(base*(1+.22*zone))
OFF = [
    (0, "Rương trôi theo dòng", "Chặn đầu cái rương đang bị nước cuốn đi", 34, 2, ""),
    (0, "Chai thư giữa biển", "Nhặt chai, rồi theo dấu vàng tới kho báu trên bãi", 46, 4, ""),
    (1, "Đàn cá voi bị săn", "Đi cạnh đàn cá đủ 6,5 giây trong khi hai tàu đâm lao tới", 24, 2, "hồi 10% thân"),
    (1, "Người trôi dạt", "Vớt người trên ba chiếc bè", 26, 2, "hồi khoảng 13% thân"),
    (2, "Ô bão có kho báu", "Lấy ba rương giữa vùng sét đánh", 36, 4, ""),
    (2, "Tàu buôn sắp chìm", "Neo cạnh con tàu gần 2 giây trước khi nó chìm", 30, 2, "hồi 12% thân"),
    (3, "Thùng hàng kẹt băng", "Phá vòng băng để lấy thùng ở giữa", 34, 4, ""),
    (3, "Kỳ lân biển dẫn đường", "Bám theo nó 6 giây, nhặt đồng vàng nó để lại", 30, 3, ""),
    (4, "Miệng lửa phun vàng", "Nhặt vàng quanh miệng lửa, né lúc nó phun", 16, 2, "và đồng vàng"),
    (4, "Tàu cháy sắp nổ", "Lấy thùng hàng rồi chạy. Vụ nổ hất chìm địch ở gần", None, 3, ""),
    (5, "Đèn ma dẫn lối", "Bám theo ngọn đèn 6 giây", 30, 3, ""),
    (5, "Ba chuông sương", "Chạy qua ba quả chuông theo thứ tự", 30, 3, "nạp mạnh Bão pháo"),
    (6, "Ba cổng đền", "Chạy qua ba cổng theo thứ tự", 30, 3, "nạp mạnh Bão pháo"),
    (6, "Ngọc biển", "Lấy ngọc lúc con trai mở miệng, khép là bị cắn", 42, 3, ""),
    (7, "Kẻ cướp thùng hàng", "Đuổi và hạ con tàu đang chạy trốn trong 26 giây", -1, 6, ""),
    (7, "Miệng vực đầy vàng", "Lượn vào giữa xoáy nước để lấy rương", 40, 4, ""),
    (8, "Ngôi sao còn ấm", "Vớt ngôi sao đang bị nước cuốn đi", 34, 2, ""),
    (8, "Đàn sứa dẫn lối", "Bám theo đàn sứa 6 giây", 30, 3, ""),
]
def offers():
    rows = []
    for z, n, how, g, p, more in OFF:
        sum_ = 20+5*z if g is None else (45+5*z if g == -1 else gold(g, z))
        rows.append([n, F["seas"][z], how, f"{sum_} vàng, {p} bản vẽ" + (f", {more}" if more else "")])
    return rows
page("bien-co", "03 / THẾ GIỚI", "Biến cố và lời mời trên biển",
     "Năm biến cố được sắp sẵn theo từng ải. Mười tám lời mời thuộc về từng vùng biển, mỗi vùng hai việc. Bỏ qua việc nào cũng không bị phạt.",
     table(["Biến cố", "Chuyện gì xảy ra", "Phần thưởng"], [
         ["Tàu mắc cạn", "Một xác tàu có người kêu cứu. Lái tới nơi là cứu được", "Hồi từ 65 máu, càng cao khi tàu cấp cao, và 4 bản vẽ"],
         ["Tàu kho báu", "Một tàu chở vàng bỏ chạy. Hạ nó trong 30 giây", "45 vàng ở biển đầu, mỗi biển sau thêm 5, và 6 bản vẽ"],
         ["Đoàn buôn", "Tàu buôn đi giữa hai tàu hộ tống", "5 bản vẽ khi hạ tàu buôn"],
         ["Mắt xoáy", "Xoáy nước 17 giây hút cả địch lẫn bạn, có rương nằm giữa", "5 bản vẽ từ rương. Dùng xoáy để gom địch"],
         ["Kho thuốc súng", "Năm thuyền chở thuốc súng đi sát nhau", "24 vàng mỗi thuyền nổ, thêm 60 vàng nếu cả năm nổ dây chuyền"]], [78, 224, 214], "slim") +
     table(["Lời mời", "Vùng biển", "Việc phải làm", "Nhận được"], offers(), [104, 78, 206, 128], "slim") +
     '<div style="display:flex;gap:9pt;margin-top:10pt">' + "".join(figure(f"king/{n}", 122, 74, t, crop=(.1, .27, .9, .57)) for n, t in [
         ("storm_near", "Ô bão có kho báu"), ("gates_near", "Ba cổng đền"), ("pod_first", "Đàn cá voi bị săn"), ("icelock_first", "Thùng hàng kẹt băng")]) + '</div>' +
     '<p style="font-size:7.4pt;line-height:11pt;margin-top:6pt;color:#526a72">Vàng trong bảng là số nhận ở đúng vùng biển đó. Mỗi vùng sau tăng thêm 22% so với mức gốc ở Vịnh San Hô.</p>',
     "Danh sách biến cố và lời mời của bản 1.0.4", "Biến cố và lời mời trên biển")

EVC = {"Tàu mắc cạn": ("#2f9e8c", "Tàu mắc cạn"), "Tàu kho báu": ("#d9a53a", "Tàu kho báu"), "Đoàn buôn": ("#3f78b5", "Đoàn buôn"), "Mắt xoáy": ("#8a63c4", "Mắt xoáy"), "Kho thuốc súng": ("#cf5233", "Kho thuốc súng")}
def dot(e):
    return f'<span class="ev" style="background:{EVC[e][0]}"></span>'
def stage_grid():
    out = ""
    for z in range(9):
        rows = ""
        for i in range(z*10, z*10+10):
            s = STAGES[i]
            gift = s["gift"].replace("bản vẽ ", "").replace("  ·  ", ", ").replace("Phẩm Cam và nhánh súng", "Phẩm Cam, nhánh súng").replace(" và Biển Vô Tận", ", Biển Vô Tận")
            rows += f'<div><i>{i+1}</i><span class="{"king" if s["boss"] else ""}">{s["name"]}</span><span>{"".join(dot(e) for e in s["events"])}</span><span>{gift}</span></div>'
        out += f'<div class="sea"><b>{F["seas"][z]}</b>{rows}</div>'
    return f'<div class="stages">{out}</div>'
page("chin-muoi-ai", "03 / THẾ GIỚI", "Chín mươi ải trên hải đồ",
     "Tên ải, biến cố theo thứ tự gặp và quà nhận khi thắng lần đầu. Tên đỏ là ải trùm. Dấu + là số bản vẽ của loại súng ghi bên cạnh.",
     '<p style="font-size:7.3pt;line-height:10pt;margin-bottom:5pt">' + " &nbsp;&nbsp; ".join(dot(e)+" "+n for e, (c, n) in EVC.items()) + "</p>" + stage_grid(),
     "Bảng ải của bản 1.0.4. Ải thường dài 3 phút, ải trùm 5 đến 6 phút", "Bảng chín mươi ải và phần thưởng")

# ---- 04 địch và trùm ------------------------------------------------------------------------------------
page("dich", "04 / ĐỊCH VÀ TRÙM", "Kẻ địch, cấp và luật của trùm",
     "Địch có cấp, tàu của bạn cũng có cấp. Chênh lệch cấp cho biết trước một ải dễ hay khó. Mọi đòn mạnh đều được báo trước trên mặt nước.",
     cols('''<h2>Cấp của địch</h2><p>Cấp địch bằng đúng số của ải: ải 25 có địch cấp 25. Ở ải tinh anh và truy nã, địch cao hơn 15 cấp. Biển Vô Tận bắt đầu từ cấp 80 và mỗi tầng thêm 2, trần là 150.</p>
<p>Cứ hơn 10 cấp thì thân tàu địch dày thêm 35% và đạn địch đau thêm 20%. Tàu bạn cao nhất là cấp 80, nên ở ải 81 đến 90 địch luôn nhỉnh hơn.</p>''' +
          table(["Loại tàu địch", "Cách đánh của nó"], [
              ["Tàu pháo", "Xoay mạn rồi bắn cả loạt. Làn đạn hiện đỏ trước khi nổ gần một giây"],
              ["Tàu đâm", "Khựng lại, rúc còi, rồi lao thẳng. Né sang bên. Nó húc trượt mà trúng tàu cùng phe thì tàu kia mất máu"],
              ["Tàu lớn", "Chậm, thân dày, nhiều súng. Đáng để khép vòng"],
              ["Tàu sửa chữa", "Vá tàu quanh nó. Chỉ có ở Atlantis, Vực Thẳm và Biển Sao Rơi"],
              ["Tàu tinh nhuệ", "Thẻ cấp hình thoi viền vàng. Hạ nó để đổi súng trong chuyến"]], [72, 190], "slim"),
          '''<h2>Luật chung của trùm</h2><p>Trùm tới khi đồng hồ chỉ 4 phút, được giới thiệu bằng một tấm thẻ. Máu trùm chia làm ba pha. Còn 67% và còn 34%, trùm nổi giận: thêm đòn mới, ra đòn nhanh hơn, và rơi một kiện đồ 3 bản vẽ.</p>''' +
          '<div style="height:7pt"></div>' + figure("tour/boss-card", 218, 150, "Thẻ giới thiệu Kraken ở ải 30.", crop=(0, .36, 1, .76)) +
          '''<p style="margin-top:6pt">Khi màn hình hiện <b>Trùm sơ hở</b> và một vòng vàng quanh nó, mọi đòn của bạn mạnh gấp 1,8 lần. Trùm thường sơ hở sau khi lao hụt hoặc sau đòn lớn. Nên để dành Bão pháo cho lúc đó.</p>
<p>Bắn từ phía trước mặt trùm cũng được thêm 38%.</p>''', widths=[278, None], gap=20) +
     "<h2>Đọc màu trên mặt nước</h2>" +
     table(["Màu", "Ý nghĩa", "Nên làm"], [
         ['<span class="r">Đỏ</span>', "Vùng sắp trúng đòn. Vạch mũi tên chỉ hướng đòn chạy", "Ra khỏi vùng, thường chỉ cần một thân tàu"],
         ['<span class="g">Xanh lá</span>', "Khe an toàn của tường sóng, vòng lửa hoặc vòng sóng", "Lái vào đúng khe xanh và ở trong đó tới khi sóng qua"],
         ["Xanh băng", "Đòn băng: trúng thì vừa mất máu vừa chạy chậm", "Né như vùng đỏ, ưu tiên hơn"],
         ['<span style="color:#8a4fc0">Tím</span>', "Đường chạy của bóng tàu ma, chỉ gặp ở Chiến Hạm U Linh", "Né như vùng đỏ"],
         ['<span class="o">Vòng vàng</span>', "Trùm đang sơ hở, hoặc món quà trên biển", "Áp mạn và dồn hỏa lực"]], [70, 242, 204]) +
     note("Phần thưởng hạ trùm", "Mỗi lần thắng trùm được thêm 50 vàng và vài bản vẽ. Lần đầu qua ải trùm cuối vùng mở một vũ khí độc nhất (trừ vùng chín). Mỗi con tàu hạ một trùm cuối vùng lần đầu còn nhận 5 kim cương và 8 bản vẽ, nên đổi tàu đánh lại trùm cũ rất đáng."),
     "Luật cấp độ, vai trò tàu địch và luật của trùm", "Kẻ địch, cấp độ và luật chung của trùm")

BOSS = [
    (0, "Vua Hải Tặc", "Ải 10, Vịnh San Hô. Quà: Neo Vua Hải Tặc", "0_keg_ring_blow", "Vòng thùng nổ ở pha 3: lối thoát là vệt xanh bên phải.",
     "Chiến hạm buồm đen, chậm nhưng nhiều pháo. Bài học đầu tiên về né làn đạn.",
     [["Loạt rẻ quạt", "Một quạt đỏ mở từ mạn tàu. Lái ngang ra khỏi quạt, hoặc áp sát đuôi trùm"],
      ["Lao đâm", "Dải đỏ thẳng về phía bạn. Né sang bên. Trùm lao hụt thì sơ hở 2,6 giây"],
      ["Thả thùng nổ", "Bốn vòng đỏ dọc đường trước mũi. Đổi hướng là tránh hết"],
      ["Pha 2", "Gọi hai tàu đồng bọn. Loạt rẻ quạt thành hai loạt liên tiếp, loạt sau nhắm lại"],
      ["Pha 3", "Vòng thùng nổ vây quanh bạn, chừa một cửa. Thoát qua khe hở"]]),
    (1, "Cá Mập Khổng Lồ", "Ải 20, Quần Đảo Hoang. Quà: Hàm Cá Mập", "1_fins_warn", "Hai vây cá rẽ nước, hai dải đỏ cắt nhau trên đường tàu.",
     "Nhanh nhất trong các trùm đầu. Nó thưởng cho người bình tĩnh đổi hướng muộn.",
     [["Lao đâm", "Dải đỏ rộng. Né sang bên ngay khi dải hiện, nó quay lại sẽ sơ hở"],
      ["Vây cá", "Hai dải đỏ bắt chéo, pha 3 là ba dải. Dừng trước chỗ giao nhau"],
      ["Quật đuôi", "Ở gần: vòng đỏ quanh thân cá. Ở xa: vòng sóng loang ra, lọt qua khe xanh"],
      ["Pha 2", "Lao hai lần liền. Né xong lần đầu đừng vội áp mạn"],
      ["Pha 3", "Lặn mất, rồi trồi lên đúng dưới tàu bạn. Đừng đứng yên. Các cú lao nối nhau tới ba lần"]]),
    (2, "Kraken", "Ải 30, Mắt Bão. Quà: Vòi Mực Kraken", "2_grasp_warn", "Vòng xúc tu khép lại, lối ra màu xanh ở bên phải.",
     "Quái vật xúc tu khóa chỗ đứng. Luôn giữ một hướng để thoát.",
     [["Vòng xúc tu", "Các vòng đỏ vây quanh, hở một phía. Thoát qua khe hở. Từ pha 2 có thêm nhát đập vào giữa"],
      ["Phun mực", "Quạt đỏ, rồi ba vũng mực làm tàu chậm. Trùm sơ hở ngay sau đó"],
      ["Xoáy nước", "Hơn 3 giây hút bạn vào miệng. Lái ra xa liên tục, hết xoáy trùm sơ hở 2,8 giây"],
      ["Pha 3", "Ba xúc tu khổng lồ đập xuống lần lượt theo ba dải song song. Đứng giữa hai dải"]]),
    (3, "Hải Long Băng", "Ải 40, Biển Băng. Quà: Pháo sương Hải Long", "3_ice_charge_warn", "Cú lao ở pha 2. Kéo nó đâm vào tảng băng để nó choáng.",
     "Rồng băng tự tạo ra vũ khí đánh bại nó: những tảng băng trôi.",
     [["Hơi thở băng", "Quạt băng rộng, để lại băng trôi. Trùm sơ hở khoảng 2 giây sau khi thở"],
      ["Gai băng", "Sáu vòng nối nhau chạy thẳng về phía bạn. Bước sang bên"],
      ["Quật đuôi", "Như Cá Mập, nhưng trúng thì bị chậm"],
      ["Pha 2: lao qua băng", "Đứng sau một tảng băng. Rồng đâm vào sẽ choáng 3,8 giây, cơ hội tốt nhất của trận"],
      ["Pha 3", "Mưa băng: một vòng giữa rồi sáu vòng quanh. Hơi thở băng thành hai lần liền"]]),
    (4, "Phượng Hoàng Lửa", "Ải 50, Hỏa Ngục. Quà: Súng phun lửa Phượng Hoàng", "4_wings_warn", "Hai vệt lửa sắp cháy. Chỗ an toàn là khoảng giữa.",
     "Chim lửa đốt mặt nước. Hạ xong lần đầu vẫn chưa thắng.",
     [["Đôi cánh lửa", "Hai dải đỏ song song. Giữ giữa hai vệt lửa. Từ pha 2, khoảng giữa cháy sau đó 2 giây, nên rời ra"],
      ["Vòng lửa", "Vòng loang ra có hai khe. Lọt qua khe lửa. Từ pha 2 là hai vòng nối nhau, khe lệch đi"],
      ["Bổ nhào", "Bay khuất rồi lao xuống bóng đỏ dưới tàu bạn. Chạy tiếp, nó đáp hụt thì sơ hở"],
      ["Pha 3: mưa tàn lửa", "Bảy đốm lửa rơi quanh đường đi. Đổi hướng sớm"],
      ["Trứng lửa", "Khi bị hạ, nó hóa trứng. Phá trứng trong 6 giây, nếu không nó sống lại với 44% máu"]]),
    (5, "Chiến Hạm U Linh", "Ải 60, Biển Ma. Quà: Đèn U Linh", "5_phantoms_warn", "Hai bóng tàu ma chạy theo hai dải tím. Giữa hai dải là chỗ an toàn lúc đầu.",
     "Con tàu ma giấu mình trong sương. Ở pha 1 nó chỉ ăn khoảng nửa sát thương cho tới khi bạn soi được nó.",
     [["Tan vào sương", "Một ngọn đèn nổi lên gần bạn. Chạm đèn để lộ mặt nó: trùm sơ hở 3,4 giây. Không chạm kịp thì nó lao vào bạn"],
      ["Vòng hồn", "Mười mấy viên đạn tỏa ra mọi hướng, hở một khoảng. Đi vào khoảng hở, lướt sát để nạp Bão pháo"],
      ["Lao đâm", "Dải đỏ thẳng. Né sang bên"],
      ["Pha 2: bóng tàu", "Hai bóng tàu chạy hai bên, rồi bóng thứ ba chạy chính giữa. Đổi chỗ sau nhịp đầu"],
      ["Pha 3", "Mở đầu bằng bóng tàu, rồi lặp lại mọi đòn nhanh hơn"]]),
    (6, "Hải Thần", "Ải 70, Atlantis. Quà: Đinh Ba Sấm", "6_tidal_blow", "Tường sóng đỏ với một khe xanh. Lái vào khe rồi để sóng qua.",
     "Vị thần khổng lồ điều khiển nước. Đòn của ông rộng nhưng luôn có cửa.",
     [["Tường sóng", "Cả bức tường nước chạy tới, chỉ hở một khe. Lái vào khe sóng"],
      ["Đinh ba sét", "Ba dải đỏ tỏa ra từ trùm. Đứng giữa hai tia. Sau đó đinh ba mắc dưới đáy, trùm sơ hở 2,7 giây"],
      ["Cột nước", "Năm vòng đỏ quanh bạn. Từ pha 2 có thêm bốn vòng ở chỗ vừa né, nên đổi chỗ hai lần"],
      ["Pha 3", "Hai tường sóng từ hai hướng, cái sau cách cái trước khoảng 3 giây"]]),
    (7, "Leviathan", "Ải 80, Vực Thẳm. Quà: Vảy Leviathan, mở Biển Vô Tận", "7_coils_warn", "Thân Leviathan sắp trồi lên theo các dải song song.",
     "Rồng vực thẳm, cửa ải cuối của tám vùng biển đầu.",
     [["Thân cuộn", "Ba dải song song đập lần lượt, pha 3 là bốn. Luồn giữa các vòng"],
      ["Miệng vực", "Ba giây hút bạn vào một miệng đỏ. Thoát ra bằng hết tốc độ, sau đó trùm sơ hở 3 giây"],
      ["Xung vực", "Vòng tím loang ra có hai khe. Từ pha 2 là hai vòng, khe lệch nhau"],
      ["Pha 3", "Tường sóng, rồi thân cuộn ngay sau. Vừa qua khe sóng là phải tìm khoảng giữa hai dải"]]),
    (9, "Sứa Chúa", "Ải 85, giữa Biển Sao Rơi. Quà: 13 bản vẽ Đại bác", "9_stings_warn", "Sáu tua quét như nan hoa. Mỗi lượt xoay đi một chút.",
     "Nữ hoàng của biển sao, trùm giữa vùng duy nhất trong game. Không có 5 kim cương hạ lần đầu như các trùm khác.",
     [["Tua quét", "Sáu dải đỏ tỏa từ thân, đập hai lượt, từ pha 2 ba lượt, mỗi lượt xoay thêm. Đứng giữa các tua và xoay theo. Sau đó trùm sơ hở khoảng 2 giây"],
      ["Đàn sứa con", "Bốn con, từ pha 2 sáu con, trôi lại gần, phồng lên rồi nổ. Tránh xa chúng"],
      ["Pha 3: nở hoa", "Một vòng sóng có hai khe, rồi đàn sứa con tràn theo sau. Lọt khe rồi chạy tiếp, đừng dừng lại"]]),
    (8, "Rùa Đảo", "Ải 90, cuối Biển Sao Rơi. Quà: 13 bản vẽ Liên thanh", "8_landslide_warn", "Lở đảo ở pha 3: đá rơi khắp phía, trừ một lối xanh.",
     "Con rùa mang cả hòn đảo trên lưng. Trùm cuối của chiến dịch.",
     [["Xoay mai", "Rùa thu mình, quay tròn và hất ra một vòng sóng có hai khe. Từ pha 2 là hai vòng. Quay xong nó sơ hở 2,2 giây"],
      ["Mổ", "Dải đỏ ngắn rồi cú lao của cái đầu. Né sang bên"],
      ["Ném đá", "Bốn tảng đá, từ pha 2 là sáu. Rời khỏi bóng đá rơi, đừng chạy thẳng vì có tảng rơi trước mũi"],
      ["Pha 3: lở đảo", "Đá rơi quanh bạn, chừa một cửa. Ngay sau đó một vòng sóng chạy tới, khe của nó nằm đúng hướng cửa ấy"]]),
]
# Hai đòn nữa của mỗi trùm: ảnh, mép trên của khung cắt, lời chú.
MORE = {0: [("0_broadside_warn", .3, "Loạt rẻ quạt sắp nổ"), ("0_charge_warn", .36, "Dải đỏ của cú lao")], 1: [("1_charge_warn", .33, "Lao đâm"), ("1_breach_warn", .38, "Bóng đỏ trước khi nó trồi lên")],
        2: [("2_whirl_warn", .27, "Xoáy nước"), ("2_arms_warn", .4, "Ba xúc tu ở pha 3")], 3: [("3_spikes_warn", .46, "Gai băng nối nhau"), ("3_hail_warn", .38, "Mưa băng ở pha 3")],
        4: [("4_swoop_warn", .36, "Bóng đỏ của cú bổ nhào"), ("4_fire_rings_warn", .28, "Vòng lửa và khe xanh")], 5: [("5_souls_warn", .3, "Vòng hồn sắp tỏa"), ("5_charge_warn", .33, "Lao đâm")],
        6: [("6_trident_warn", .36, "Đinh ba sét"), ("6_pillars_warn", .38, "Cột nước")], 7: [("7_devour_warn", .34, "Miệng vực"), ("7_abyss_warn", .32, "Tường sóng ở pha 3")],
        9: [("9_brood_blow", .38, "Đàn sứa con"), ("9_bloom_warn", .3, "Nở hoa ở pha 3")], 8: [("8_shell_spin_warn", .28, "Xoay mai"), ("8_boulders_warn", .36, "Ném đá")]}
def boss(b):
    i, name, meta, shot, cap, intro, rows = b
    return f'''<div class="boss"><div>{picture(f"paint/boss{i}", 158, 118, pos=.3)}{picture("king/"+shot, 158, 146, crop=(0, .17, 1, .75), pos=.3)}<p class="cap">{cap}</p></div>
<div><h2>{name}</h2><p class="meta">{meta}</p><p>{intro}</p>{table(["Đòn", "Dấu hiệu và cách né"], rows, [82, 260], "slim")}<div class="duo">{"".join(figure("king/"+f, 165, 72, t, crop=(0, top, 1, min(1, top+.246))) for f, top, t in MORE[i])}</div></div></div>'''
TITLES = [("trum-1", "Trùm 1 và 2: cướp biển và cá mập", "Hai trùm đầu dạy hai phản xạ cơ bản: rời làn đạn và né cú lao. Trong bảng, tên đòn do hồ sơ đặt cho dễ gọi.", "Vua Hải Tặc và Cá Mập Khổng Lồ"),
          ("trum-2", "Trùm 3 và 4: vây hãm và băng giá", "Từ đây trùm khóa chỗ đứng của bạn. Tìm vệt xanh trước, rồi mới nghĩ tới chuyện bắn.", "Kraken và Hải Long Băng"),
          ("trum-3", "Trùm 5 và 6: lửa và bóng ma", "Hai trận có luật riêng: một con sống lại được, một con gần như không đau khi còn trong sương.", "Phượng Hoàng Lửa và Chiến Hạm U Linh"),
          ("trum-4", "Trùm 7 và 8: thần biển và vực thẳm", "Đòn phủ gần kín mặt nước nhưng luôn có khe. Lái tới khe sớm quan trọng hơn lái nhanh.", "Hải Thần và Leviathan"),
          ("trum-5", "Trùm 9 và 10: biển sao rơi", "Vùng biển cuối có hai trùm. Địch ở đây hơn cấp 80, cao hơn trần cấp của mọi con tàu.", "Sứa Chúa và Rùa Đảo")]
for k, (pid, title, lead, label) in enumerate(TITLES):
    page(pid, "04 / ĐỊCH VÀ TRÙM", title, lead, boss(BOSS[2*k])+boss(BOSS[2*k+1]), "Kịch bản ra đòn của trùm. Ảnh dàn cảnh bằng chính game, tàu có khiên thử", "Trùm: "+label)

# ---- 05 đội tàu ---------------------------------------------------------------------------------------------
def way(s):
    return f'Qua ải {s["open"]}' if s["open"] > 0 else ("Có sẵn" if s["open"] == 0 else s["req"])
page("doi-tau", "05 / ĐỘI TÀU VÀ TRANG BỊ", "Hai mươi con tàu",
     "Mỗi tàu có một tài riêng luôn hoạt động và một chiêu thêm vào Bão pháo. Mười sáu tàu đến theo chiến dịch, bốn tàu đến từ kỳ tích.",
     table(["", "Tàu", "Nhận khi / mua", "Tài riêng", "Chiêu kèm Bão pháo", "Thân", "Nhanh"], [
         [ship(i, 27), s["name"], way(s) + (f'<br><span class="o">{s["gems"]} KC</span>' if i else ""), f'<b>{s["trait"]}</b>: {s["skill"][0].lower()+s["skill"][1:]}', f'<b>{s["salvo"]}</b>: {s["salvo_does"][0].lower()+s["salvo_does"][1:]}', num(s["hp1"]), f'{100+(s["speed"]-3)*9}%'] for i, s in enumerate(SHIPS)],
         [33, 53, 84, 142, 138, 31, 35], "slim mid ships") +
     '<p style="font-size:7.2pt;line-height:10.4pt;margin-top:5pt;color:#526a72">KC là kim cương, giá mua sớm một tàu chưa nhận được. Thân là lượng máu ở cấp 1, tới cấp 80 thành 3,6 lần. Nhanh là tốc độ ở bậc I so với tàu trung bình, mỗi bậc sau thêm 3%.</p>',
     "Bảng tàu của bản 1.0.4. Hình tàu ở bậc V", "Hai mươi con tàu: cách nhận, tài riêng, Bão pháo")

def tier_rows():
    def row(k):
        out = []
        for name in ["Pháo Đài", "Long Vương", "Hải Tặc", "Hải Ưng"]:
            s = next(s for s in SHIPS if s["name"] == name)
            out.append([f'{t["guns"]} / {t["slots"]}' for t in s["tiers"]])
        return [o[k] for o in out]
    price = ["Có sẵn", "420 vàng", "1.100 vàng", "2.400 vàng", "4.500 vàng"]
    need = ["Từ đầu", "Qua ải 20", "Qua ải 40", "Qua ải 60", "Qua ải 70"]
    return [[f"Bậc {r}", need[k], price[k], str(F["caps"][k])] + row(k) for k, r in enumerate(["I", "II", "III", "IV", "V"])]
page("bac-cap", "05 / ĐỘI TÀU VÀ TRANG BỊ", "Bậc, cấp và dụng cụ của tàu",
     "Bậc quyết định tàu to cỡ nào và mang được mấy khẩu súng. Cấp quyết định thân tàu dày cỡ nào. Bậc mua bằng vàng, cấp đến từ các chuyến đi.",
     cols(table(["Bậc", "Mở khi", "Giá nâng", "Trần cấp", "Pháo Đài", "Long Vương", "Hải Tặc", "Hải Ưng"], tier_rows(), [38, 50, 54, 34, 42, 42, 38, 38], "slim") +
          '''<p style="margin-top:6pt;font-size:7.6pt;line-height:11.4pt;color:#526a72">Bốn cột cuối ghi số súng / tổng số ô lắp. Ô lắp gồm súng, vũ khí độc nhất và dụng cụ. Tàu nặng có tới 6 súng và 10 ô, tàu nhẹ tới bậc V mới có cặp súng thứ hai.</p>
<h2>Cấp tàu</h2><p>Tàu nào ra khơi thì tàu đó nhận kinh nghiệm. Từ cấp n lên cấp sau cần 40 + 12 × n. Lên cấp làm thân tàu dày hơn, cú húc, khép vòng, Bão pháo và cung tên mạnh hơn. Súng mạn thì không: súng mạnh lên nhờ phẩm (''' + ref("sung") + ''').</p>
<p>Đầy trần cấp của bậc thì phải nâng bậc mới lên tiếp. Cấp cao nhất là 80.</p>''',
          figure("tour/yard-train", 162, caption="Xưởng tàu: Pháo Đài bậc III, cấp 47. Nút Luyện đổi vàng lấy cấp ngay."), widths=[336, None], gap=18) +
     cols('''<h2>Luyện</h2><p>Bấm Luyện để mua phần kinh nghiệm còn thiếu, một vàng một điểm, và lên một cấp. Tàu kém cấp hơn con giỏi nhất chỉ trả nửa giá.</p>''',
          '''<h2>Cả đội cùng tiến</h2><p>Không con tàu nào của bạn bị bỏ lại quá 10 cấp so với con cao nhất, miễn là bậc của nó cho phép. Nâng bậc cũng giảm nửa giá khi đã có một tàu bậc cao hơn.</p>''') +
     "<h2>Dụng cụ</h2>" +
     table(["Chỗ lắp", "Loại có sẵn", "Loại mở sau"], [
         ["Mũi", "<b>Mũi đâm</b>: giữ hướng quá 2 giây rồi lao xuyên qua địch trước mũi", "<b>Pháo mũi</b> (ải 14): bắn phía trước khi rượt đuổi"],
         ["Đuôi", "<b>Mìn</b>: cứ 7 giây thả một quả sau đuôi", "<b>Phao mồi</b> (ải 13): thả tàu giả hút đạn địch"],
         ["Buồm", "<b>Lướt né</b>: vừa trúng đạn là tự lách đi hơn 1 giây", "<b>Căng gió</b> (ải 17): lướt sát đạn thì tự tăng tốc hơn 2 giây"]], [46, 236, 234], "slim") +
     '<p style="margin-top:5pt;font-size:7.6pt;line-height:11.4pt;color:#526a72">Mỗi tàu chỉ có một vài chỗ lắp, mở dần theo bậc. Buồm nghỉ 6 giây giữa hai lần. Dụng cụ miễn phí và đổi lúc nào cũng được.</p>',
     "Luật bậc, cấp, luyện và ô lắp", "Bậc, cấp, luyện và dụng cụ")

def gun_rows():
    use = ["Tàu to ở xa", "Tàu nhỏ, nhanh", "Cụm địch áp sát", "Đội hình chậm, đông"]
    how = ["Một viên thẳng", "Đạn nhỏ liên tục", "Năm viên hình quạt", "Đạn cầu vồng, nổ lan"]
    got = ["Có sẵn", "Qua ải 1", "Qua ải 11", "Qua ải 21"]
    out = []
    for i, g in enumerate(GUNS):
        many = 5 if i == 2 else 1
        out.append([icon(f"gun{i}", 30), f"<b>{g}</b>", got[i], how[i]+"<br>"+f'<span style="color:#a9631f">{use[i]}</span>', (f'5 × {dec(F["power"][i])}' if many > 1 else dec(F["power"][i])), dec(F["reload"][i])+" giây", dec(F["reach"][i]), dec(F["power"][i]*many/F["reload"][i])])
    return out
page("sung", "05 / ĐỘI TÀU VÀ TRANG BỊ", "Súng, phẩm và bản vẽ",
     "Có bốn loại súng. Nâng phẩm một loại thì mọi khẩu loại đó trên mọi con tàu cùng mạnh lên, nên bản vẽ không bao giờ phí khi đổi tàu.",
     table(["", "Súng", "Nhận khi", "Cách bắn và sở trường", "Sát thương", "Nạp đạn", "Tầm", "Mỗi giây"], gun_rows(), [40, 64, 58, 146, 60, 54, 38, 56], "mid") +
     cols("<h2>Bốn phẩm</h2>" + table(["Phẩm", "Sức mạnh", "Giá nâng", "Mở khi"], [
              ["Thường", "× 1", "Có sẵn", "Từ đầu"], ['<span style="color:#2f7fc0">Lam</span>', "× 2", "12 bản vẽ", "Từ đầu"],
              ['<span style="color:#8a4fc0">Tím</span>', "× 3,5", "56 bản vẽ", "Qua ải 21"], ['<span style="color:#cf6a1c">Cam</span>', "× 5", "120 bản vẽ", "Qua ải 61"]], [56, 56, 66, 72]) +
          '''<p style="margin-top:7pt">Bản vẽ thuộc về từng loại súng. Nâng một loại từ Thường tới Cam tốn 188 bản vẽ.</p>
<h2>Nhánh của phẩm Cam</h2><p>Súng phẩm Cam chọn một trong hai nhánh và đổi qua lại tự do: <b>Uy lực</b> cho thêm 25% sát thương, <b>Thần tốc</b> cho bắn nhanh hơn 28%.</p>''' +
          "<h2>Cung tên dùng chung</h2>" + table(["Loại tên", "Mở khi", "Tác dụng"], [
              ["Tên thường", "Có sẵn", "Bắn nhanh nhất"], ["Tên móc", "Qua ải 16", "Làm địch chậm lại 1,5 giây"], ["Tên xuyên", "Qua ải 43", "Xuyên hai tàu"]], [62, 62, 126], "slim") +
          '<p style="margin-top:5pt">Phẩm của tên nâng như súng, cùng giá và cùng mốc mở, trả bằng bản vẽ Liên thanh.</p>',
          figure("tour/gun-tune", 246, 232, "Tinh chỉnh một khẩu Đại bác phẩm Lam: nòng dài, ngắm tàu gần nhất.", crop=(0, .5, 1, 1)) +
          "<h2>Tinh chỉnh từng khẩu (qua ải 31)</h2>" + table(["Lựa chọn", "Tác dụng"], [
              ["Nòng chuẩn", "Cân bằng"], ["Nòng dài", "Tầm +22%, nạp chậm hơn 17%"], ["Nòng ngắn", "Nạp nhanh hơn 22%, tầm −20%"],
              ["Ngắm", "Gần nhất, yếu nhất, hoặc trùm trước"]], [66, 180], "slim"), widths=[250, 246], gap=20) +
     note("Bản vẽ đến từ đâu", "Mỗi kiện đồ cho ít nhất một bản vẽ. Hải đồ ghi loại súng chủ đạo của từng ải: khoảng ba phần tư số kiện ở ải đó cho đúng loại này, nên thiếu loại nào cứ đánh lại ải có loại đó. Muốn thử một khẩu chưa mở, bấm Thử trên biển để chạy 60 giây với nó."),
     "Bảng súng, giá phẩm và tinh chỉnh. Số liệu ở phẩm Thường, chưa có vạch cường hóa", "Súng, phẩm, bản vẽ, tên và tinh chỉnh")

UNI = [
    "Cứ 8 giây, đốt cháy địch quanh mục tiêu", "Cứ 8 giây, đóng băng mục tiêu và tàu sát bên gần 2 giây", "Cứ 8 giây, khi có địch sát tàu, mỏ neo quét một vòng và hất văng chúng",
    "Cứ 9 giây thả một quả lớn, nổ xong tách thành năm quả nhỏ", "Đạn địch sượt qua tàu thì bật ngược lại", "Tàu nhỏ còn dưới một phần ba máu ở gần sẽ đầu hàng và nộp kiện đồ",
    "Cứ 8 giây, phóng tia sét nối qua 3 tàu", "Cứ 8 giây, đầu độc cả cụm trong 5 giây", "Hạ địch ở sát bên khi đang chạy nhanh thì kiện đồ bay thẳng về tàu",
    "Cứ 8 giây, trói địch hơn 2 giây và gây độc 5 giây trong vùng rộng", "Cứ 8 giây, đóng băng cả vùng rộng hơn 3 giây", "Cứ 8 giây, quạt lửa rộng phía mũi, cháy lâu",
    "Mỗi tàu chìm có bóng ma quay lại bắn giúp bạn 10 giây", "Cứ 8 giây, tia sét lớn nối qua 7 tàu", "Mỗi khẩu súng nhận được bốn vạch cường hóa thay vì ba"]
def uni_way(k):
    return {3: "Khép 5 vòng", 4: "Lướt sát 20 viên đạn", 5: "Hạ 3 tàu kho báu"}.get(k) or f'Qua ải {F["uniques"][k][2]}'
page("doc-nhat", "05 / ĐỘI TÀU VÀ TRANG BỊ", "Mười lăm vũ khí độc nhất",
     "Vũ khí độc nhất lắp ở ô riêng, tự hoạt động, không tốn bản vẽ và không có phẩm. Mỗi tàu lắp một món. Ba tàu lớn nhất ở bậc V lắp được hai.",
     table(["", "Tên", "Nhận khi", "Tác dụng trong trận"], [
         [icon(f"unique{k}", 20), f'{F["uniques"][k][0]}', uni_way(k), UNI[k]] for k in range(15)], [38, 142, 98, 238], "mid slim") +
     cols('''<h2>Ba món từ chiến công</h2><p>Thủy lôi Mẹ, Gương Tiên Cá và Cờ Đầu Lâu không nằm ở ải nào. Chúng mở khi bạn cộng dồn đủ số lần qua các chuyến chiến dịch, kể cả chuyến thua.</p>
<h2>Ô thứ hai</h2><p>Pháo Đài, Đô Đốc và Long Vương ở bậc V có ô Độc nhất II. Hai món cùng hoạt động, nhưng phải là hai món khác nhau.</p>''',
          '''<h2>Thức tỉnh</h2><p>Hạ trùm tuần được 3 mảnh thức tỉnh, vừa đủ cho một món. Món đã thức tỉnh khiến mỗi kiện đồ nhặt được cho thêm một lớp khiên ngắn, khoảng 0,7 giây. Hiệu lực giữ mãi. Xem ''' + ref("truy-na") + '''.</p>
<h2>Lắp ở đâu</h2><p>Chạm ô Độc nhất ở cảng, hoặc vào Trang bị. Món chưa có sẽ ghi rõ cách nhận.</p>''') +
     note("Ghép sao cho hợp", "Gương Tiên Cá và tài Liều mạng của Dạ Xoa cùng thưởng cho người lướt sát. Cột điện hợp với Lôi Điểu để quét cụm tàu. Hàm Cá Mập hợp với Cá Đao và Tê Giác vì đằng nào chúng cũng áp sát."),
     "Danh sách vũ khí độc nhất và luật kích hoạt", "Mười lăm vũ khí độc nhất")

CAP = ["Không mất tiền, hợp với mọi tàu", "Hợp lúc dành tiền nâng bậc", "Hợp lúc đuổi trần cấp", "Mạnh đều ở mọi trận, nhất là trùm", "Dễ né hơn, dễ khép vòng hơn"]
SAIL = [("Buồm gốc", "#e9dcc0", "Có sẵn"), ("Buồm Đỏ", "#e55938", "750 vàng"), ("Buồm Mặt Trời", "#ecd176", "10 kim cương"), ("Buồm Ánh Trăng", "#93caff", "Vượt 5 tầng Biển Vô Tận"), ("Buồm Tinh Vân", "#af85ff", "12 vé mùa"),
        ("Buồm Ngọc Bích", "#3fc9a0", "15 kim cương"), ("Buồm San Hô", "#ff8fa3", "15 kim cương"), ("Buồm Hắc Kỳ", "#3a4152", "20 kim cương"), ("Buồm Bạch Kim", "#f2f6ff", "20 kim cương"), ("Buồm Hoàng Gia", "#2f55d4", "30 kim cương")]
def sail_grid():
    cell = lambda n, c, w: f'<div style="text-align:center;font-size:7.3pt;line-height:10pt"><svg style="width:92pt;height:34pt;margin:0 auto" viewBox="0 0 92 34"><path d="M26 3 C48 -1 62 7 70 3 C66 14 66 22 70 31 C58 27 44 35 26 31 C31 22 31 12 26 3Z" fill="{c}" stroke="#7d6a45" stroke-width=".8"/><path d="M22 1V33" stroke="#7d6a45" stroke-width="2"/></svg><b>{n}</b><br><span style="color:#a9631f">{w}</span></div>'
    return '<div style="display:grid;grid-template-columns:repeat(5,1fr);gap:9pt 6pt;margin-top:6pt">' + "".join(cell(*s) for s in SAIL) + "</div>"
page("thuyen-truong", "05 / ĐỘI TÀU VÀ TRANG BỊ", "Thuyền trưởng và buồm",
     "Thuyền trưởng cho cả đội một điểm cộng nhỏ nhưng luôn có. Buồm chỉ để đẹp, không đổi sức mạnh.",
     cols(table(["", "Thuyền trưởng", "Giúp gì", "Giá"], [
         [picture(f"paint/cap{i}", 46, 46), f'<b>{c[0]}</b>', f'<b>{c[1]}</b><br>{CAP[i]}', "Có sẵn" if not F["fee"][i] else f'{F["fee"][i]} kim cương'] for i, c in enumerate(F["captains"])], [58, 76, 136, 66], "mid") +
         '''<p style="margin-top:8pt">Chỉ một người cầm lái một lúc, và người đó lái cho mọi con tàu. Đổi người đã thuê thì miễn phí. Lão Bạch có sẵn nhưng bạn phải tự vào chọn ông ấy, vì lúc đầu chưa ai cầm lái.</p>''',
         figure("tour/crew", 162, caption="Trang Thuyền trưởng, mở bằng nút chân dung ở cột trái của cảng. Ở đây Tay Móc đang cầm lái."), widths=[336, None], gap=18) +
     "<h2>Mười cánh buồm</h2><p>Buồm nhuộm màu cho cả đội. Chạm một cánh trong Kho báu để xem thử trên tàu của bạn trước khi mua.</p>" + sail_grid() +
     cols(note("Thuê ai trước?", "Người mới nên bật Lão Bạch ngay vì không mất gì. Bốn người còn lại tổng cộng 240 kim cương. Trong thử thách ngày, thuyền trưởng nghỉ vì tàu ở đó là tàu mượn."),
          note("Màu không đổi luật chơi", "Buồm Ánh Trăng và Buồm Tinh Vân không bán. Chúng là dấu hiệu rằng người chơi đã qua ải 80 và đi tiếp.", "gold")),
     "Bảng thuyền trưởng, giá buồm. Hình buồm là hình minh họa màu", "Thuyền trưởng và mười cánh buồm")

# ---- 06 các kiểu ra khơi -----------------------------------------------------------------------------------------
page("kieu-di", "06 / CÁC KIỂU RA KHƠI", "Mọi cách để ra khơi",
     "Chiến dịch là xương sống. Các kiểu còn lại nằm trong màn hình Hải trình, mở dần khi bạn tiến xa.",
     cols(figure("tour/voyages-late", 148, caption="Màn hình Hải trình khi đã qua ải 80."),
          table(["Kiểu đi", "Mở khi", "Địch", "Thắng được gì"], [
              ["Chiến dịch", "Từ đầu", "Cấp bằng số ải", "Ải sau, quà lần đầu, vàng, bản vẽ, kinh nghiệm"],
              ["Ải tinh anh", "Ải đã thắng", "Cao hơn 15 cấp", "2 kim cương mỗi ải, ải trùm 6. Một lần mỗi ải, tổng 220"],
              ["Thử thách ngày", "Qua ải 3", "Ngang cấp bạn", "Thắng lần đầu trong ngày: 120 vàng, 6 bản vẽ và danh hiệu"],
              ["Biển Vô Tận", "Qua ải 80", "Từ cấp 80, tăng dần", "50 vàng và 6 bản vẽ mỗi tầng"],
              ["Truy nã", "Qua ải 80", "Cao hơn 15 cấp", "24 bản vẽ mỗi lệnh, ba lệnh mỗi ngày"],
              ["Đại trùm tuần", "Qua ải 80", "Cao hơn 15 cấp, thân dày hơn 44%", "3 mảnh thức tỉnh, mỗi tuần một lần"],
              ["Mùa biển", "Qua ải 80", "Cao hơn 15 cấp", "1 đến 3 vé mùa mỗi chuyến"],
              ["Thử lái", "Từ xưởng", "60 giây", "Không thưởng. Lái được cả tàu chưa có"],
              ["Chơi tự do", "Qua ải 3", "Chuyến mẫu", "Hai tàu, không khóa gì. Tiến trình tách riêng"]], [66, 56, 86, 144], "slim"), widths=[148, None], gap=16) +
     cols('''<h2>Thử thách ngày</h2><p>Mỗi ngày game giao cho bạn một con tàu, hai loại súng, một vũ khí độc nhất và một ải trong tám vùng biển đầu. Ai cũng nhận cùng bộ đó, không dùng đồ của mình. Tàu mượn ngang cấp với địch, không nhận kinh nghiệm.</p>
<p>Chơi lại bao nhiêu lần cũng được để phá kỷ lục điểm của ngày.</p>''' +
          table(["Ghi điểm", "Điểm"], [["Mỗi tàu hạ", "40"], ["Mỗi kiện đồ", "20"], ["Mỗi vòng khép", "60"], ["Mỗi lần lướt sát", "5"], ["Mỗi giây sống sót", "1"], ["Thắng", "10.000"]], [150, 92], "slim") +
          '<p style="margin-top:5pt">Thắng 1, 7 và 30 ngày được danh hiệu Hoa Tiêu, Chinh Phục Bảy Biển và Chúa Tể Đại Dương.</p>',
          '''<h2>Biển Vô Tận</h2><p>Không có đích. Cứ 45 giây bạn xuống một tầng, địch thêm 2 cấp. Chuyến đi chỉ dừng khi tàu chìm, và khi chìm bạn vẫn giữ toàn bộ số vàng.</p>
<p>Cứ năm tầng thêm một <b>lời nguyền</b>, bắt đầu ở tầng 6. Mỗi lời nguyền làm địch dày thân thêm 18%, đau tay thêm 10%, và lần lượt: tàu bạn chậm đi 5%, một xoáy nước hiện ra, hoặc một tàu tinh nhuệ nhập cuộc.</p>
<p>Từ lời nguyền đầu tiên, mọi kiện đồ cho gấp đôi bản vẽ. Vượt 5 tầng mở Buồm Ánh Trăng.</p>''' +
          note("Kỷ lục là của riêng bạn", "Điểm ngày và số tầng chỉ lưu trong máy. Game không có bảng xếp hạng với người khác.")),
     "Luật từng kiểu chuyến đi", "Mọi kiểu ra khơi, thử thách ngày, Biển Vô Tận")

page("truy-na", "06 / CÁC KIỂU RA KHƠI", "Truy nã, trùm tuần và mùa biển",
     "Ba việc dành cho người đã hạ Leviathan. Chúng nằm chung một bảng, đổi mới theo ngày, theo tuần và theo mùa sáu tuần.",
     cols(figure("tour/orders", 176, caption="Bảng truy nã: ba lệnh trong ngày, trùm của tuần, mảnh thức tỉnh và dây vé mùa."),
          "<h2>Ba lệnh truy nã mỗi ngày</h2>" + table(["Mục tiêu", "Luật khó kèm theo"], [
              ["Hạ 18 tàu", "Giảm hồi máu: kiện đồ chỉ hồi 40%"], ["Lướt sát 10 lần", "Gió ngược: tàu bị đẩy trôi"], ["Nhặt 12 kiện", "Địch nạp đạn nhanh hơn khoảng 42%"]], [92, 232]) +
          '''<p style="margin-top:7pt">Phải vừa thắng chuyến vừa đạt mục tiêu. Mỗi lệnh thưởng <b>24 bản vẽ</b> của một loại súng, loại súng đổi theo ngày. Thắng mà thiếu mục tiêu thì lệnh còn đó, đi lại được.</p>
<h2>Đại trùm tuần</h2><p>Mỗi tuần một trong tám trùm đầu trở lại, cao hơn 15 cấp so với ải gốc và thân dày hơn 44%. Hạ được nhận <b>3 mảnh thức tỉnh</b>. Thua không mất lượt, thắng rồi thì đợi tuần sau.</p>
<p>Ba mảnh đánh thức món vũ khí độc nhất đang lắp: từ đó mỗi kiện đồ cho thêm khiên.</p>''', widths=[176, None], gap=16) +
     "<h2>Mùa biển</h2>" +
     cols('''<p>Một mùa kéo dài sáu tuần. Mỗi chuyến thắng cho 1 vé, thêm 1 vé nếu nhặt từ 12 kiện, thêm 1 vé nếu lướt sát từ 10 lần. Đủ 12 vé trong mùa thì nhận Buồm Tinh Vân. Vé về không khi sang mùa mới, buồm thì giữ mãi.</p>
<p>Không có vé trả tiền và không có mốc thưởng nào khác trong mùa.</p>''',
          table(["Luật của tuần", "Tác dụng"], [["Gió thuận", "Tàu bạn nhanh thêm 17%"], ["Độc triều", "Cứ 13 giây một vùng độc nổi lên dưới tàu"], ["Vàng dạt bờ", "Mỗi kiện thêm 15 vàng"], ["Mưa đạn", "Địch nạp đạn nhanh hơn khoảng 42%"]], [80, 168], "slim")) +
     table(["Việc", "Ải được chọn", "Cấp địch", "Đổi mới"], [
         ["Truy nã", "Một ải thường từ 41 đến 79", "56 đến 94", "Mỗi ngày, lúc 7 giờ sáng giờ Việt Nam"],
         ["Đại trùm tuần", "Ải 10, 20, 30 ... 80", "25 đến 95", "Mỗi tuần, sáng thứ Hai"],
         ["Mùa biển", "Một ải từ 71 đến 79", "86 đến 94", "Luật đổi mỗi tuần, mùa dài sáu tuần"]], [90, 150, 84, 192]),
     "Lịch ngày, tuần và mùa. Lịch chạy trong máy, theo giờ quốc tế", "Truy nã, trùm tuần, mùa biển")

# ---- 07 cảng ---------------------------------------------------------------------------------------------------
page("cang", "07 / CẢNG NHÀ", "Cảng nhà và các màn hình",
     "Cảng là nơi bắt đầu và kết thúc mọi chuyến. Con tàu đang chọn đậu ngay giữa màn hình, kéo để xoay ngắm.",
     cols(figure("tour/port-late", 176, caption="Cảng của người chơi ở ải 81, tàu Long Vương bậc V cấp 80."),
          table(["Ở cảng", "Mở ra"], [
              ["Hai ô góc trên", "Vàng và kim cương. Chạm vàng vào Kho báu, chạm kim cương vào Cửa hàng"],
              ["Bánh răng", "Cài đặt, tài khoản, ghi công"],
              ["Cột trái", "Thuyền trưởng, Quà và nhiệm vụ, Nhật ký, Sổ chiến tích. Chấm đỏ là có quà chờ nhận"],
              ["Thanh mục tiêu", "Việc đáng làm tiếp theo, kèm tiến độ. Chạm để tới thẳng chỗ đó"],
              ["Tên tàu", "Đội tàu: xem và chọn một trong hai mươi con"],
              ["Nâng tàu", "Xưởng tàu: nâng bậc, luyện cấp, thử lái, mua tàu"],
              ["Ba ô súng", "Đổi nhanh súng mạn trái, mạn phải và vũ khí độc nhất"],
              ["Trang bị", "Kho trang bị: mọi ô trên tàu, dụng cụ, cung tên, lưu và dùng lại một bộ mẫu"],
              ["Hải đồ", "Chín vùng biển. Chọn ải, xem biến cố, quà và nút Tinh anh"],
              ["Hải trình", "Các kiểu đi khác ngoài chiến dịch"],
              ["Kho báu", "Đổi kim cương lấy vàng hoặc bản vẽ, mua và treo buồm"]], [78, 246], "slim"), widths=[176, None], gap=16) +
     '<div style="display:flex;gap:12pt;margin-top:11pt">' + figure("tour/chart", 120, 160, "Hải đồ: Hỏa Ngục, ải 47 đang chờ.", pos=.2) + figure("tour/outfit", 120, 160, "Kho trang bị: chạm vào súng để đổi.", pos=.15) + figure("tour/feats", 120, 160, "Sổ chiến tích: ba chiến công.", pos=1) + figure("tour/journal", 120, 160, "Nhật ký: mười chuyến gần nhất.", pos=.9) + '</div>' +
     cols('''<h2>Sổ chiến tích</h2><p>Ba trang: <b>Chiến công</b> mở ba vũ khí độc nhất, <b>Tàu thưởng</b> mở bốn con tàu, <b>Trùm biển</b> ghi tàu nào đã hạ trùm nào.</p>''' +
          '<p style="margin-top:5pt">Tàu thưởng phải đạt trong một chuyến chiến dịch thắng: 5 vòng (Phi Ngư), 30 lướt sát (Dạ Xoa), hạ trùm bằng tàu 2 súng (Quy Thuyền), hạ 5 tàu trong một vòng (Nộm Rơm).</p>',
          '''<h2>Nhật ký</h2><p>Ghi mười chuyến gần nhất: thời gian, số tàu hạ, kiện đồ, lướt sát, khép vòng, số lần Bão pháo, luồng đã chọn và phần mang về. Rất tiện khi chơi thử: đọc lại Nhật ký là biết chuyến vừa rồi hỏng ở đâu.</p>'''),
     "Các màn hình ở cảng, bản 1.0.4", "Cảng nhà, sổ chiến tích và nhật ký")

# ---- 08 kinh tế ----------------------------------------------------------------------------------------------------
def economy():
    rows = [("coin", "Vàng", "#d9a53a", ["Kiện đồ, tàu kho báu, lời mời, hạ trùm", "Quà điểm danh: 1.900 vàng mỗi 7 ngày", "Quảng cáo: 3 lượt mỗi ngày", "Gói mua trong cửa hàng"],
             ["Nâng bậc: 8.420 vàng để một tàu tới bậc V", "Luyện cấp: 1 vàng bằng 1 kinh nghiệm", "Buồm Đỏ: 750 vàng"]),
            ("scroll", "Bản vẽ", "#3f78b5", ["Mỗi kiện đồ 1 bản, luồng dữ gấp đôi", "Quà của ải, biến cố, lời mời", "Hạ trùm lần đầu: 8 bản mỗi tàu", "Truy nã: 24 bản mỗi lệnh"],
             ["Phẩm súng: 188 bản mỗi loại, bốn loại", "Phẩm tên: 188 bản vẽ Liên thanh", "Không mất khi đổi tàu"]),
            ("gem", "Kim cương", "#2f9e8c", ["Hạ trùm cuối vùng lần đầu: 5 mỗi tàu", "Ải tinh anh: 2, ải trùm 6, một lần", "Quà 65 mỗi 7 ngày, nhiệm vụ 9 mỗi ngày", "Nhiệm vụ tuần 30, quảng cáo 15 mỗi ngày", "Mua bằng tiền thật"],
             ["Mua tàu sớm: 50 đến 200 mỗi chiếc", "Thuyền trưởng: 40 hoặc 80 mỗi người", "Buồm: 10 đến 30 mỗi cánh", "Đổi ra vàng hoặc bản vẽ"]),
            ("up", "Kinh nghiệm", "#8a63c4", ["Mỗi chuyến: 40 + 12 × cấp địch", "Chìm vẫn được 40%", "Bà Đồng: thêm 25%"],
             ["Lên cấp tàu, tối đa cấp 80", "Cấp 1 tới 80 cần 41.080 điểm", "Dừng khi đầy trần cấp của bậc"])]
    y = 8
    s, pics = "", ""
    for art, name, col, src, use in rows:
        h = 15*max(len(src), len(use))+18
        mid = y+h/2
        s += f'<rect x="0" y="{y}" width="196" height="{h}" rx="3" fill="#163743"/><rect x="330" y="{y}" width="186" height="{h}" rx="3" fill="#163743"/>'
        s += f'<path d="M198 {mid}H224M292 {mid}H320" stroke="{col}" stroke-width="2.4"/><path d="M219 {mid-5}l8 5-8 5zM317 {mid-5}l8 5-8 5z" fill="{col}"/>'
        s += f'<circle cx="259" cy="{mid-5}" r="25" fill="#0b2530" stroke="{col}" stroke-width="2"/><text x="259" y="{mid+32}" fill="#fff" font-size="8.6" font-weight="600" text-anchor="middle">{name}</text>'
        for side, x in ((src, 10), (use, 340)):
            top = mid-(len(side)-1)*7.5+2.6
            for k, t in enumerate(side):
                s += f'<circle cx="{x+1}" cy="{top+k*15-2.6}" r="1.7" fill="{col}"/><text x="{x+8}" y="{top+k*15}" fill="#fff" font-size="7.5">{t}</text>'
        img = mark("ic_up", 32) if art == "up" else icon(art, 32)
        pics += f'<div style="position:absolute;left:243pt;top:{mid-21+20:.1f}pt;width:32pt;height:32pt">{img}</div>'
        y += h+12
    return f'''<div style="position:relative;background:#0b2530;border-radius:3pt"><svg style="width:516pt;height:{y+20}pt" viewBox="0 -20 516 {y+20}"><text x="10" y="-5" fill="#efc46f" font-size="8" font-weight="600">ĐẾN TỪ ĐÂU</text><text x="340" y="-5" fill="#efc46f" font-size="8" font-weight="600">DÙNG VÀO VIỆC GÌ</text>{s}</svg>{pics}</div>'''
page("kinh-te", "08 / KINH TẾ", "Toàn bộ kinh tế trong một hình",
     "Game có bốn thứ tích lũy. Mỗi thứ có việc riêng, nên không thể dùng một thứ thay cho tất cả.",
     economy() +
     cols("<h2>Đổi qua lại trong Kho báu</h2>" + table(["Trả", "Nhận"], [["3 kim cương", "120 vàng"], ["2 kim cương", "5 bản vẽ của loại súng bạn chọn, đã mở"]], [96, 152]),
          '''<h2>Tiền không mua được gì</h2><p>Không mua được cấp, phẩm súng hay vũ khí độc nhất bằng tiền một cách trực tiếp. Tiền mua kim cương, vàng và tàu đến sớm hơn. Bậc và phẩm vẫn phải chờ mốc ải.</p>''') +
     note("Một phép tính để dễ hình dung", "Người chơi không trả tiền, làm đủ quà điểm danh, nhiệm vụ ngày, nhiệm vụ tuần và xem hết quảng cáo, nhận 65 + 63 + 30 + 105 = 263 kim cương mỗi tuần. Số đó đủ thuê cả bốn thuyền trưởng, hoặc mua một con tàu 150 kim cương và còn dư."),
     "Luật thưởng, giá nâng và giá mua", "Kinh tế: vàng, bản vẽ, kim cương, kinh nghiệm")

GIFT = [("300", "coin"), ("5", "gem"), ("600", "coin"), ("8", "gem"), ("1.000", "coin"), ("12", "gem"), ("40", "gem")]
def gift_row():
    return '<div style="display:grid;grid-template-columns:repeat(6,1fr) 1.3fr;gap:5pt">' + "".join(f'<div style="background:{"#f6e9cd" if k == 6 else "#e9f1ec"};text-align:center;padding:7pt 2pt;border-radius:3pt"><span style="font-size:7pt;color:#526a72">Ngày {k+1}</span><br>{icon(a, 24)}<br><b>+{n}</b></div>' for k, (n, a) in enumerate(GIFT)) + "</div>"
page("qua", "08 / KINH TẾ", "Quà điểm danh và nhiệm vụ",
     "Những lý do nhỏ để quay lại cảng mỗi ngày. Tất cả nằm sau nút rương ở cột trái, và đều miễn phí.",
     "<h2>Quà bảy ngày</h2>" + gift_row() +
     '''<p style="margin-top:7pt">Mỗi ngày nhận một món, hết ngày thứ bảy thì quay về ngày một. Bỏ lỡ một ngày không mất gì: chuỗi chỉ dừng lại chờ bạn. Một vòng đủ là 1.900 vàng và 65 kim cương.</p>''' +
     cols(figure("tour/duty-day", 152, 232, "Nhiệm vụ hằng ngày. Việc xong có nút Nhận màu xanh.", pos=1),
          "<h2>Hằng ngày: 3 việc, mỗi việc 3 kim cương</h2>" + table(["Việc có thể gặp"], [["Hạ 25 tàu địch"], ["Lướt sát 15 viên đạn"], ["Thắng 2 chuyến"], ["Nhặt 8 kiện đồ"], ["Ra khơi 3 chuyến"], ["Kiếm 500 vàng"]], [166], "slim") +
          '<p style="margin-top:5pt">Mỗi ngày ba trong sáu việc, đổi theo lịch.</p>',
          "<h2>Hằng tuần: 3 việc, mỗi việc 10 kim cương</h2>" + table(["Việc có thể gặp"], [["Hạ 200 tàu địch"], ["Thắng 12 chuyến"], ["Hạ 3 trùm biển"], ["Kiếm 5.000 vàng"]], [162], "slim") +
          '<p style="margin-top:5pt">Mỗi tuần ba trong bốn việc. Trùm nào cũng tính, kể cả trùm đã hạ từ trước.</p>', widths=[152, 166, None], gap=18) +
     "<h2>Cách tính</h2>" +
     table(["Câu hỏi", "Trả lời"], [
         ["Chuyến thua có tính không?", "Có. Tàu hạ, lướt sát, kiện đồ, vàng mang về và số chuyến đều được cộng. Chỉ việc thắng và hạ trùm mới cần thắng"],
         ["Bỏ chuyến giữa chừng?", "Không tính gì cả"],
         ["Việc nào được tính?", "Mọi kiểu ra khơi đều tính, trừ thử lái 60 giây và chơi tự do"],
         ["Khi nào đổi ngày?", "Lúc 7 giờ sáng giờ Việt Nam. Tuần mới bắt đầu sáng thứ Hai"],
         ["Chưa bấm Nhận thì sao?", "Thưởng của việc đã xong mất khi sang ngày hoặc tuần mới, nên nhớ bấm Nhận"]], [150, 366]),
     "Bảng quà, bảng nhiệm vụ và luật cộng dồn", "Quà điểm danh và nhiệm vụ")

SHOP = [("Gỡ quảng cáo", "Bỏ quảng cáo xen giữa các chuyến. Mọi phần thưởng cần xem quảng cáo nhận được ngay", "2,99", "78.000", 1), ("Gói khởi đầu", "60 kim cương và 2.000 vàng", "1,99", "52.000", 1),
        ("Gói Hỏa Long", "Tàu Hỏa Long và 100 kim cương", "4,99", "130.000", 1), ("Gói thuyền trưởng", "300 kim cương và 10.000 vàng", "9,99", "260.000", 1),
        ("Túi kim cương", "30 kim cương", "0,99", "26.000", 0), ("Hòm kim cương", "180 kim cương", "4,99", "130.000", 0), ("Kho kim cương", "400 kim cương", "9,99", "260.000", 0), ("Núi kim cương", "900 kim cương", "19,99", "520.000", 0)]
page("cua-hang", "08 / KINH TẾ", "Cửa hàng và quảng cáo",
     "Cửa hàng có ba trang: Miễn phí, Gói ưu đãi và Kim cương. Mọi món đều ghi rõ bên trong có gì, không có hộp quà ngẫu nhiên.",
     table(["Món hàng", "Nội dung", "Giá USD", "Giá ở Việt Nam", "Mua được"], [[a, b, c+" $", d+" đ", "Một lần" if once else "Nhiều lần"] for a, b, c, d, once in SHOP], [98, 222, 54, 78, 64]) +
     cols(figure("tour/market", 128, 190, "Trang Miễn phí.", pos=.75), figure("tour/market-packs", 128, 190, "Trang Gói ưu đãi.", pos=.75),
          "<h2>Quảng cáo bạn tự chọn xem</h2>" + table(["Xem để được", "Giới hạn"], [["3 kim cương", "5 lượt mỗi ngày"], ["Vàng: 300 + 20 × số ải đã qua", "3 lượt mỗi ngày"], ["Hồi sinh khi sắp chìm", "1 lần mỗi chuyến"], ["Gấp đôi vàng vừa kiếm", "1 lần mỗi chuyến"]], [132, 92], "slim") +
          '<p style="margin-top:6pt">Ví dụ người đã qua 46 ải nhận 1.220 vàng mỗi lượt. Chưa xem xong quảng cáo thì chưa có thưởng.</p>', widths=[128, 128, None], gap=16) +
     '''<h2>Quảng cáo xen kẽ</h2><p>Loại quảng cáo tự hiện chỉ có thể xuất hiện khi rời màn hình kết quả, không bao giờ ở giữa trận. Nó chỉ hiện khi đủ cả ba điều: bạn đã qua ít nhất 5 ải, đây là lần rời kết quả thứ 3, 6, 9 và cứ thế tiếp, và đã cách quảng cáo xen kẽ gần nhất ít nhất 150 giây.</p>''' +
     cols(note("Mua Gỡ quảng cáo rồi thì sao?", "Không còn quảng cáo xen kẽ. Kim cương và vàng miễn phí, hồi sinh, gấp đôi vàng nhận ngay khi bấm. Giới hạn lượt mỗi ngày và mỗi chuyến vẫn giữ nguyên."),
          note("Cần mạng và Google Play", "Cửa hàng mở khi máy có mạng và có Google Play, giá hiện theo đồng tiền của bạn. Ai đã có tàu Hỏa Long thì không mua được Gói Hỏa Long nữa.", "gold")),
     "Danh mục hàng, giá phát hành và luật hiện quảng cáo", "Cửa hàng, giá bán và quảng cáo")

# ---- 09 tài khoản, cài đặt -----------------------------------------------------------------------------------------------
page("tai-khoan", "09 / HỆ THỐNG", "Tài khoản, bản lưu và cài đặt",
     "Tiến trình luôn lưu trong máy. Đăng nhập Google là tùy chọn, chỉ để có thêm một bản lưu trên mây và chuyển sang máy khác.",
     cols(figure("tour/settings", 150, 232, "Cài đặt của bản 1.0.4.", pos=.75), figure("tour/account-choice", 150, 232, "Khi hai bản lưu khác nhau, game để bạn chọn.", pos=.55),
          '''<h2>Bản lưu trên mây</h2><p>Vào Cài đặt, Tài khoản, rồi Đăng nhập bằng Google. Trình duyệt mở ra để đăng nhập và tự quay lại game.</p>
<p>Từ đó game tự lưu lên mây mỗi khi về cảng hoặc xong một chuyến, cách nhau ít nhất 30 giây. Mất mạng thì thử lại sau.</p>
<p>Lúc mới đăng nhập, nếu bản trên mây khác bản trong máy, game hiện số ải và số chuyến của cả hai để bạn chọn. Những lần mở game sau, bản nào đi xa hơn thì được dùng.</p>''', widths=[150, 150, None], gap=16) +
     table(["Trên trang Tài khoản", "Chuyện gì xảy ra"], [
         ["Lưu ngay", "Gửi bản trong máy lên mây tức thì"],
         ["Đăng xuất", "Máy quên tài khoản. Tiến trình trong máy còn nguyên"],
         ["Xoá tài khoản", "Phải chạm hai lần. Xoá tài khoản và bản lưu trên mây, bản trong máy vẫn còn"]], [120, 396], "slim") +
     "<h2>Cài đặt</h2>" +
     table(["Mục", "Lựa chọn", "Ghi chú"], [
         ["Âm lượng, Nhạc", "0 đến 100", "Mặc định 80 và 60"],
         ["Rung", "Bật, tắt", "Mặc định bật"],
         ["Giảm chuyển động", "Bật, tắt", "Bớt rung lắc và phóng máy quay. Chưa chỉnh thì theo cài đặt của điện thoại"],
         ["Chữ lớn", "Bật, tắt", "Phóng to chữ nhỏ trong game"],
         ["Số sát thương", "Bật, tắt", "Ẩn hoặc hiện con số khi bắn trúng. Mặc định hiện"],
         ["Bão pháo", "Tay trái, tay phải", "Vị trí của nút bắn"],
         ["Ngôn ngữ", "Tiếng Việt, English", "Đổi ngay, không cần khởi động lại"],
         ["Đồ họa", "Tự động, Cao, Vừa, Thấp", "Tự động cân theo sức máy"],
         ["Xem lại chỉ dẫn", "Nút bấm", "Các mẹo lần đầu sẽ hiện lại ở chuyến sau"]], [104, 130, 282], "slim") +
     note("Không đăng nhập thì mất gì?", "Không mất nội dung nào. Chỉ có điều gỡ game hoặc đổi máy thì tiến trình trong máy cũ không đi theo."),
     "Màn hình Cài đặt, Tài khoản và luật đồng bộ", "Tài khoản, bản lưu trên mây, cài đặt")

page("thuat-ngu", "09 / HỆ THỐNG", "Những gì không có, và bảng thuật ngữ",
     "Người đọc quen game di động dễ đoán có những thứ dưới đây. Bản 1.0.4 không có chúng. Nửa sau trang giải thích mọi từ riêng của game.",
     cols(table(["Không có", "Thay vào đó"], [
              ["Đấu với người khác", "Chỉ một người chơi, mọi địch do máy lái"], ["Bang hội, trò chuyện, bảng xếp hạng", "Kỷ lục lưu trong máy của bạn"],
              ["Bắt buộc tài khoản", "Đăng nhập Google là tùy chọn"], ["Năng lượng, chờ hồi lượt", "Ra khơi bao nhiêu chuyến cũng được"]], [112, 137], "air"),
          table(["Không có", "Thay vào đó"], [
              ["Rương ngẫu nhiên trả tiền", "Mọi gói ghi rõ bên trong"], ["Chọn thẻ giữa trận", "Kiện đồ cộng vạch thẳng cho súng"],
              ["Ngắm bắn bằng tay", "Lái để mạn tàu hướng về địch"], ["Tàu trên cấp 80", "Địch lên tới 90 ở chiến dịch, 105 ở tinh anh, 150 ở Vô Tận"]], [106, 143], "air")) +
     "<h2>Thuật ngữ</h2>" +
     cols(table(["Từ", "Nghĩa"], [
         ["Ải", "Một màn của chiến dịch. Có 90 ải"], ["Bản vẽ", "Nguyên liệu nâng phẩm súng, riêng cho từng loại súng"], ["Bão pháo", "Đòn kỹ năng duy nhất, nạp bằng lướt sát và khép vòng"],
         ["Bậc", "Cỡ của tàu, từ I tới V, mua bằng vàng"], ["Biến cố", "Sự kiện định sẵn của ải"], ["Cấp", "Sức của tàu, từ 1 tới 80, lên bằng kinh nghiệm"],
         ["Chặng", "Một phần của chuyến đi, ngăn bằng hai lá cờ"], ["Chiến công", "Việc cộng dồn để mở vũ khí độc nhất"], ["Cướp tàu", "Áp sát tàu kiệt sức để lấy gấp đôi bản vẽ"],
         ["Hải đồ", "Bản đồ chọn ải"], ["Hải trình", "Màn hình chọn kiểu đi ngoài chiến dịch"], ["Khép vòng", "Lái thành vòng kín quanh địch"], ["Kiện đồ", "Thùng hàng tàu địch để lại"], ["Liên hoàn", "Chuỗi tàu hạ liền nhau"]], [60, 189], "air"),
         table(["Từ", "Nghĩa"], [
         ["Lời mời", "Hai việc hiện cùng lúc trên biển, chọn một. Tên do hồ sơ đặt"], ["Lời nguyền", "Luật khó thêm sau mỗi năm tầng Vô Tận"], ["Luồng dữ, luồng êm", "Hai lựa chọn cho chặng sau"], ["Lướt sát", "Để đạn sượt qua mà không trúng"],
         ["Mạn", "Hông tàu, nơi đặt súng"], ["Mảnh thức tỉnh", "Quà trùm tuần, đánh thức vũ khí độc nhất"], ["Nhánh", "Lựa chọn Uy lực hoặc Thần tốc của súng Cam"], ["Phẩm", "Chất lượng súng: Thường, Lam, Tím, Cam"],
         ["Sơ hở", "Lúc trùm nhận 1,8 lần sát thương"], ["Tầng", "Mỗi 45 giây ở Biển Vô Tận"], ["Thân tàu", "Lượng máu của tàu"], ["Tinh anh", "Ải cũ đi lại với địch cao hơn 15 cấp"], ["Vé mùa", "Điểm của Mùa biển, đủ 12 thì nhận buồm"], ["Vũ khí độc nhất", "Món tự kích hoạt ở ô riêng"]], [76, 173], "air")),
     "Tổng hợp từ toàn bộ hồ sơ", "Những gì không có và bảng thuật ngữ")

# ---- 10 chơi thử ------------------------------------------------------------------------------------------------------------
page("choi-thu", "10 / CHƠI THỬ", "Buổi chơi thử 25 phút và phiếu chấm",
     "Chọn người chưa biết game, đưa máy với bản mới cài và để họ tự chơi. Người ngồi cạnh chỉ quan sát và ghi, không chỉ cách chơi.",
     table(["Phút", "Việc giao", "Điều cần ghi"], [
         ["0 đến 4", "Mở game, chơi ải 1, không giải thích gì", "Lúc nào họ hiểu rằng phải xoay mạn. Lần nhặt kiện đầu tiên"],
         ["4 đến 12", "Ải 2 và 3, tự lắp Liên thanh và Vòi dầu cháy", "Có tự dùng Bão pháo không. Chọn cờ nào và vì sao"],
         ["12 đến 17", "Xem cảng: nhận quà ngày, chọn thuyền trưởng, nâng súng", "Nút nào tìm không ra. Có hiểu vàng khác bản vẽ không"],
         ["17 đến 22", "Tự do: ải 4, thử thách ngày hoặc săn trùm trong Chơi tự do", "Chuyện gì khiến họ cười, giật mình hoặc thở dài"],
         ["22 đến 25", "Điền phiếu bên dưới, kể lại một khoảnh khắc", "Ghi nguyên lời họ nói"]], [58, 230, 228], "slim") +
     '<div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:14pt;margin-top:11pt;font-size:7.4pt;color:#526a72"><div>Người chơi<div class="write"></div></div><div>Máy<div class="write"></div></div><div>Ải xa nhất đã qua<div class="write"></div></div></div>' +
     '<div class="rate">' + table(["1 là hoàn toàn không đồng ý, 5 là hoàn toàn đồng ý", "1", "2", "3", "4", "5"], [[t]+["<s></s>"]*5 for t in [
         "Tôi hiểu cách làm cho pháo bắn mà không cần ai giải thích.", "Tàu đi đúng nơi tôi muốn.", "Khi mất máu, tôi biết vì sao.", "Tôi thấy rõ lối thoát trong các đòn mạnh.",
         "Dùng Bão pháo cho cảm giác đã tay.", "Mỗi lần về cảng tôi biết nên nâng gì tiếp.", "Ba phút một chuyến là vừa.", "Quảng cáo không làm tôi khó chịu.", "Tôi muốn chơi thêm một chuyến nữa."]], [336, 36, 36, 36, 36, 36]) + '</div>' +
     '<div style="margin-top:11pt;font-weight:600;color:#0c6b62;font-size:8pt">Khoảnh khắc đáng nhớ nhất là gì?<div class="write"></div><div class="write"></div></div>' +
     '<div style="margin-top:9pt;font-weight:600;color:#0c6b62;font-size:8pt">Nếu chỉ sửa một điều, bạn sửa gì?<div class="write"></div><div class="write"></div></div>',
     "Phiếu cho một người chơi. In trang này, mỗi người một tờ", "Buổi chơi thử 25 phút và phiếu chấm")

pages[1][4] = contents()
