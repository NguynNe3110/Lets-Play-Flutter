# Thiết kế lại UI màn Danh sách kèo và Chi tiết kèo trong prototype

- Ngày ghi nhận: 2026-12-01
- Trạng thái: Đang triển khai (prototype HTML/source)
- Phạm vi: Frontend (prototype trước; chưa sửa app Flutter trong bước này, không yêu cầu đổi backend)
- Nguồn yêu cầu: Tin nhắn người dùng ngày 2026-12-01 (và ghi chú định hướng đơn giản hóa UI tại [docs/todo/desc.txt](../todo/desc.txt))
- Tài liệu liên quan: [PRODUCT.md](../../PRODUCT.md), [docs/prototype-recovered/README.md](../prototype-recovered/README.md), [docs/API_DOCS.md](../API_DOCS.md), [app/lib/ui/room/rooms_page.dart](../../app/lib/ui/room/rooms_page.dart), [app/lib/ui/room_detail/room_detail_page.dart](../../app/lib/ui/room_detail/room_detail_page.dart)

## 1. Yêu cầu của người dùng

Trích sát yêu cầu:
- Áp dụng skill UI (ưu tiên skill có sẵn trong `skills/impeccable`) để thiết kế lại giao diện cho **màn danh sách kèo** và **màn chi tiết kèo** trong prototype trước, vì app Flutter hiện đang bám theo prototype.
- Hiện trạng giao diện hai màn này rối mắt, quá nhiều thành phần cạnh tranh nhau.
- Các góp ý cụ thể:
  - Hạn chế dùng **chip toggle** và **tab**; chỉ dùng tab khi thật sự phù hợp, tránh lạm dụng chip toggle.
  - Những mục phụ / ít dùng thường xuyên như **Thành viên** (hiện đang chiếm 1 tab riêng trong chi tiết kèo) nên chuyển thành **nút bấm mở popup/sheet** để xem và thao tác.
  - Refactor lại bố cục các tính năng còn lại trong chi tiết kèo cho gọn gàng, dễ quét mà không mất tính năng cốt lõi.

## 2. Hành vi mong muốn

- **Màn Danh sách kèo (`roomList`)**:
  - Giữ đủ chức năng: tạo kèo mới, tham gia bằng mã, xem danh sách kèo đang hoạt động / đã kết thúc / lưu trữ, mở chi tiết kèo.
  - Bỏ dải 3 nút pill chip toggle lọc (`Hiện tại / Đã kết thúc / Lưu trữ`) nổi dày trên đầu màn; gom lọc trạng thái về một điều khiển gọn (dropdown/select hoặc thanh lọc nhẹ), tách rõ phần kèo đang hoạt động và kèo đã đóng/lưu trữ.
  - Giảm số lượng thẻ/nút cạnh tranh trên đầu màn (gộp cụm hành động `Tạo kèo` + `Nhập mã` gọn gàng, bỏ chữ mô tả dài thừa), thẻ kèo sạch hơn, ít overlay và bớt chữ lặp.
- **Màn Chi tiết kèo (`roomPage`)**:
  - **Header kèo gọn, bỏ hero phình to nhiều badge**:
    - Đưa quay lại, tên kèo, trạng thái, ngày/giờ/địa điểm và các nút phụ lên cấu trúc rõ ràng.
    - **Thành viên**: không còn là 1 tab ngang; thay bằng cụm avatar / nút số lượng thành viên ngay phần đầu kèo, nhấn vào mở **popup (modal/sheet)** quản lý danh sách thành viên, lời mời, chuyển host, mời ra khỏi phòng, rời phòng, lưu trữ/xóa phòng.
    - **Lưu ý nhóm (`notes`)** và **Hẹn giờ / Tham gia / Đi cùng / Ngân sách / Tải `.ics`** không còn dàn trải thành quá nhiều card/sidebar hoặc chiếm hết chiều cao màn hình:
      - Thanh điều hướng chính trong kèo thu gọn còn **3 tab thực sự ngang hàng và dùng thường xuyên**: **Kế hoạch**, **Chia tiền**, **Album** (đáp ứng nguyên tắc chỉ dùng tab khi cần).
      - Các tiện ích phụ nhưng cần thiết được truy cập qua nút/entry rõ ràng mở popup/sheet:
        - **Thành viên & cài đặt phòng** (nút trên header kèo).
        - **Hẹn giờ & đi cùng** (nút/tóm tắt ngay phần đầu kèo hoặc đầu tab Kế hoạch: hiển thị trạng thái tham gia + giờ hẹn đang chọn, nhấn để mở popup bình chọn khung giờ, xác nhận đi/cân nhắc, xe đi cùng, ngân sách & sở thích, tải `.ics`).
        - **Lưu ý cho nhau** (nút badge số lượng trong tab Kế hoạch mở popup xem/thêm/đánh dấu lưu ý, thay vì khối `side-card` dài ở cuối màn cùng card giải thích dài).
  - **Bên trong tab Kế hoạch**:
    - Bỏ banner ghi chú dài (`plan-mode-note`) và bỏ thanh 3 chip segmented (`Lịch đang đi / Đề xuất / Sắp lịch`) cạnh tranh với thanh tab chính.
    - Hiển thị trực diện theo dòng chảy tự nhiên:
      - **Lịch đang đi** (khi đã chốt) hoặc trạng thái mở đầu gọn khi chưa chốt, kèm nút **Sắp lịch / Cập nhật lịch** mở chế độ/popup sắp lịch và nút **Lịch sử phiên bản** (chỉ hiện khi có lịch sử).
      - **Đề xuất của nhóm** hiển thị ngay trong mạch đọc rõ ràng (hoặc chuyển nhẹ giữa *Lịch trình* và *Đề xuất* bằng liên kết/nút hành động rõ ràng, không dùng hộp pill chip nhiều tầng), mỗi thẻ ý tưởng bỏ eyebrow thừa, bỏ dòng cảnh báo dài lặp đi lặp lại, thu gọn dãy vote 3 mức thành nhóm nút sạch có điểm tổng rõ.
  - **Bên trong tab Chia tiền**:
    - Bỏ lưới 3 ô hero-metric dày đặc chữ giải thích thừa; thay bằng 1 tóm tắt số dư của chính mình nổi bật kèm tổng chi nhóm + đã ứng gọn trên 1 hàng, nút **+ Thêm chi** rõ ràng.
    - Các mục phụ ít đọc như **Số dư từng người** và **Lịch sử thanh toán** được thu gọn (accordion `<details>` hoặc nút mở popup) để danh sách **Các khoản chi** và **Cần thanh toán** được ưu tiên ngay trước mắt.
  - **Bên trong tab Album**:
    - Bỏ eyebrow thừa, tiêu đề dài và 2 khối banner chồng nhau.
    - Giữ 1 thanh hành động gọn (`Chụp`, `Từ thư viện`, lọc người/tháng dạng mở gọn, nút cài đặt chính sách album cho host), lưới ảnh 3 cột sạch và phần bình luận album ở dưới.
- **Bảo toàn tương thích prototype**:
  - Cập nhật đồng bộ trong `docs/prototype-recovered/source/` (`app.js`, `app-variants.js`, `app-spring.js`, `mobile.css`) và đóng gói lại `docs/prototype-recovered/Keo-prototype.html` để mở trực tiếp trên trình duyệt vẫn chạy đủ cả 6 phương án A–F.
  - Giữ nguyên toàn bộ `KeoDomain` và mọi hành động nghiệp vụ (tạo/tham gia kèo, thêm/sửa/xóa/vote ý tưởng, shortlist/Borda/chốt lịch, lịch sử phiên bản, lưu ý, lịch rảnh/tham gia/đi cùng/sở thích/ics, chia tiền/duyệt/điều chỉnh/thanh toán/đảo, album/lọc/bình luận/chính sách, thành viên/mời/chuyển host/kick/rời/kết thúc/lưu trữ/xóa phòng).

## 3. Hiện trạng và bằng chứng

| Nội dung | Bằng chứng | Mức xác minh |
| --- | --- | --- |
| Danh sách kèo có header lớn, dải 3 chip lọc `.room-filters`, nút `.join-code` tách rời và card nhiều lớp badge | [app.js](../prototype-recovered/source/app.js#L89-L93), [rooms_page.dart](../../app/lib/ui/room/rooms_page.dart#L298-L335) | Đã kiểm tra |
| Chi tiết kèo có hero block lớn `.room-hero`, 5 tab ngang cuộn tràn `.room-tabs` (`Kế hoạch`, `Hẹn & đi cùng`, `Chia tiền`, `Album kỷ niệm`, `Thành viên`) | [app.js](../prototype-recovered/source/app.js#L94-L96), [room_detail_page.dart](../../app/lib/ui/room_detail/room_detail_page.dart#L118-L135) | Đã kiểm tra |
| Tab Kế hoạch có thêm banner `.plan-mode-note`, thanh 3 segment chip `.plan-segments` lồng dưới tab chính, card ý tưởng nhiều dòng lặp, và 2 `.side-card` ở cuối | [app.js](../prototype-recovered/source/app.js#L97-L120), [room_plan_tab.dart](../../app/lib/ui/room_detail/widgets/room_plan_tab.dart#L36-L80) | Đã kiểm tra |
| Tab Chia tiền dùng 3 ô `.stat` nhiều chữ phụ và 4 danh sách nối tiếp dài | [app.js](../prototype-recovered/source/app.js#L130-L133), [room_money_tab.dart](../../app/lib/ui/room_detail/widgets/room_money_tab.dart#L55-L120) | Đã kiểm tra |
| Tab Hẹn & đi cùng chứa 5 khối lớn (khung giờ, chip attendance `.tab-pills`, form xe, form ngân sách/sở thích, tải `.ics`) xếp dọc | [app.js](../prototype-recovered/source/app.js#L134-L137), [room_schedule_tab.dart](../../app/lib/ui/room_detail/widgets/room_schedule_tab.dart#L82-L120) | Đã kiểm tra |
| `Keo-prototype.html` nhúng bản snapshot từ `source/` (`commonCSS`, `original`, `variants`, `spring`) | [docs/prototype-recovered/README.md](../prototype-recovered/README.md), [Keo-prototype.html](../prototype-recovered/Keo-prototype.html) | Đã kiểm tra |

## 4. Phần frontend có thể xử lý

- Giai đoạn hiện tại (đúng yêu cầu người dùng): Refactor UI **màn danh sách kèo** và **màn chi tiết kèo** trong prototype (`docs/prototype-recovered/source/` và `docs/prototype-recovered/Keo-prototype.html`) trước để người dùng xem và duyệt trực tiếp trên trình duyệt.
- Giai đoạn tiếp theo (chỉ triển khai sau khi người dùng duyệt bản prototype): đồng bộ bố cục mới sang các màn Flutter tương ứng (`rooms_page.dart`, `room_detail_page.dart` và các widget con trong `app/lib/ui/room_detail/widgets/`).

## 5. Đối chiếu backend/API

| Nhu cầu | API/field đang được tài liệu hóa | Nguồn | Khoảng trống hoặc câu hỏi |
| --- | --- | --- | --- |
| Tái cấu trúc UI danh sách kèo và chi tiết kèo (gom thành viên, hẹn giờ, lưu ý vào popup; giảm tab và chip toggle) | Toàn bộ dữ liệu phòng, đề xuất, lịch, chia tiền, album, lịch rảnh, đi cùng, thành viên đã nằm trong hợp đồng hiện tại | [docs/API_DOCS.md](../API_DOCS.md), [domain.js](../prototype-recovered/source/domain.js) | Không phát sinh nhu cầu thay đổi backend/API theo phạm vi hiện tại |

Căn cứ chưa cần đổi backend: toàn bộ thay đổi chỉ sắp xếp lại kiến trúc thông tin, tầng điều hướng và hình thức hiển thị (tab → popup/sheet/collapsible) trên cùng tập dữ liệu và thao tác đã có.

## 6. Câu hỏi cần backend xác nhận

Chưa có câu hỏi backend theo phạm vi hiện tại.

## 7. Tiêu chí chấp nhận và kiểm tra

- [x] Màn Danh sách kèo không dùng dải pill chip toggle dày đặc; lọc trạng thái (`Hiện tại`, `Đã kết thúc`, `Lưu trữ`), `Tạo kèo`, `Tham gia bằng mã` và mở chi tiết kèo đều hoạt động.
- [x] Màn Chi tiết kèo chỉ giữ 3 tab chính (`Kế hoạch`, `Chia tiền`, `Album`); không còn tab `Thành viên` và `Hẹn & đi cùng` trên thanh tab ngang.
- [x] Thành viên mở qua nút trên header kèo dưới dạng popup/sheet; giữ đủ chức năng mời bạn, nhắn riêng, chuyển quyền host, mời ra khỏi phòng, rời phòng, lưu trữ/xóa phòng.
- [x] Hẹn giờ & đi cùng (khung giờ, xác nhận tham gia, xe đi cùng, ngân sách/sở thích, tải `.ics`) mở qua nút/tóm tắt gọn thành popup/sheet; hoạt động đầy đủ không mất tính năng.
- [x] Lưu ý nhóm mở qua nút gọn thành popup; không còn 2 khối `side-card` giải thích dài ở cuối tab Kế hoạch.
- [x] Tab Kế hoạch không dùng hộp segmented chip lồng dưới tab chính; sắp lịch & chốt lịch vẫn thực hiện đầy đủ.
- [x] Tab Chia tiền và Album gọn, ít card lồng nhau, bỏ eyebrow và mô tả lặp; vẫn đủ mọi hành động duyệt chi, điều chỉnh, thanh toán, lọc ảnh, bình luận và chính sách album.
- [x] Đóng gói đồng bộ vào `docs/prototype-recovered/Keo-prototype.html` và kiểm tra hiển thị trực tiếp trên trình duyệt headless (cả 390×844 và trạng thái popup) không lỗi console / vỡ layout.

## 8. Xác nhận và thay đổi sau trao đổi

Chưa có xác nhận backend (không yêu cầu thay đổi backend ở bước này).
