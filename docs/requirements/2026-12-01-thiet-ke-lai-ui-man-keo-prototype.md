# Thiết kế lại UI màn Danh sách kèo và Chi tiết kèo trong prototype

- Ngày ghi nhận: 2026-12-01
- Trạng thái: Đã triển khai bố cục Flutter; các khác biệt hợp đồng dữ liệu ghi ở mục 8 và câu hỏi backend ở mục 6.
- Phạm vi: Frontend — danh sách kèo và chi tiết kèo Flutter theo prototype HTML/source; giữ hợp đồng API hiện có.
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
- Giai đoạn Flutter được người dùng yêu cầu ngày 2026-12-01: “dựa vào prototype sửa lại cho tôi màn hình kèo, y hệt như prototype cho tôi”. Đồng bộ `rooms_page.dart`, `room_detail_page.dart` và các widget con theo bản prototype mới nhất (4 tab).

## 5. Đối chiếu backend/API

| Nhu cầu | API/field đang được tài liệu hóa | Nguồn | Khoảng trống hoặc câu hỏi |
| --- | --- | --- | --- |
| Tái cấu trúc UI danh sách kèo và chi tiết kèo (gom thành viên, hẹn giờ, lưu ý vào popup; giảm tab và chip toggle) | Toàn bộ dữ liệu phòng, đề xuất, lịch, chia tiền, album, lịch rảnh, đi cùng, thành viên đã nằm trong hợp đồng hiện tại | [docs/API_DOCS.md](../API_DOCS.md), [domain.js](../prototype-recovered/source/domain.js) | Bước prototype không cần đổi API; các khác biệt phát hiện khi đối chiếu Flutter được ghi ở mục 6 và mục 8 |

Căn cứ chưa cần đổi backend: toàn bộ thay đổi chỉ sắp xếp lại kiến trúc thông tin, tầng điều hướng và hình thức hiển thị (tab → popup/sheet/collapsible) trên cùng tập dữ liệu và thao tác đã có.

## 6. Câu hỏi cần backend xác nhận

Bước prototype không có câu hỏi backend. Khi đồng bộ Flutter đã thấy các khác biệt sau, cần xác nhận để khớp đầy đủ nghiệp vụ của mẫu:
- Backend có hợp đồng lưu trữ/khôi phục phòng nào? Client hiện chỉ có `OPEN / ENDED / CANCELLED`, không được coi `CANCELLED` là lưu trữ.
- Danh sách lưu ý riêng với ẩn tên/đánh dấu đã xử lý được hỗ trợ qua hợp đồng nào? Client hiện sử dụng chuỗi `planNotes`.
- Có unread riêng cho bình luận album không? Hiện badge dùng danh sách bình luận đã xem trong phiên, chưa đồng bộ trạng thái đọc giữa thiết bị.
Không đề xuất endpoint mới và không thay đổi `API_DOCS.md` trong lần sửa UI này.

## 7. Tiêu chí chấp nhận và kiểm tra

- [x] Màn Danh sách kèo không dùng dải pill chip toggle dày đặc; lọc trạng thái (`Hiện tại`, `Đã kết thúc`, `Lưu trữ`), `Tạo kèo`, `Tham gia bằng mã` và mở chi tiết kèo đều hoạt động.
- [x] Header chi tiết kèo hiển thị nút thành viên dạng `Thành viên - N` mở popup quản lý thành viên & cài đặt phòng.
- [x] Màn Chi tiết kèo tách thành 4 tab ngang gọn: `Lịch trình`, `Đề xuất`, `Chia tiền`, `Album`; không còn tab `Thành viên` và `Hẹn & đi cùng` trên thanh tab ngang.
- [x] Tab `Lịch trình` bỏ nút `Chụp cho album`; người dùng không phải cuộn dài để sang `Đề xuất`.
- [x] Hẹn giờ & đi cùng và Lưu ý nhóm mở qua 2 nút tiện ích nhanh thành popup/sheet; hoạt động đầy đủ không mất tính năng.
- [x] Tab `Chia tiền` giữ bố cục gọn đã được người dùng đồng ý.
- [x] Tab `Album` mặc định hiển thị dạng xếp chồng vuốt ngang mượt, có nút chuyển sang dạng lưới; ngay dưới ảnh đang xem có vùng bình luận ảnh nhỏ gọn cuộn dọc và gửi bình luận trực tiếp.
- [x] Tab `Album` có 2 nút FAB nổi: 1 nút FAB thảo luận chung kèm badge số bình luận mới (nhấn mở popup thảo luận chung album), 1 nút FAB thêm ảnh từ thư viện vào album.
- [x] Đóng gói đồng bộ vào `docs/prototype-recovered/Keo-prototype.html` và kiểm tra hiển thị trực tiếp trên trình duyệt headless (390×844, vuốt ngang album, chuyển lưới, 2 FAB và các popup) không lỗi console / vỡ layout.

## 8. Xác nhận và thay đổi sau trao đổi

- **2026-12-01 (phản hồi vòng 2 của người dùng sau khi xem bản refactor đầu tiên)**:
  - Đồng ý bố cục header và tab `Chia tiền`.
  - Yêu cầu đổi nút thành viên trên header thành `Thành viên - 4` (theo số lượng thực tế).
  - Yêu cầu tách `Kế hoạch` thành 2 tab riêng: `Lịch trình` và `Đề xuất`, đồng thời bỏ nút `Chụp cho album` khỏi tab `Lịch trình`.
  - Yêu cầu thiết kế lại tab `Album`:
    - Hiển thị mặc định dạng thẻ xếp chồng vuốt ngang mượt và liền mạch (tham chiếu [docs/todo/img.png](../todo/img.png)), có nút chuyển sang dạng lưới.
    - Cho phép xem & gửi bình luận trực tiếp theo ảnh đang xem trong vùng nhỏ gọn cuộn dọc ngay bên dưới ảnh (tham chiếu [docs/todo/img_1.png](../todo/img_1.png)).
    - Bổ sung 2 nút FAB: 1 nút FAB mở popup **thảo luận chung album** có badge số bình luận mới, 1 nút FAB **thêm ảnh từ thư viện vào album**.
  - Backend: vẫn không phát sinh thay đổi API/backend ở bước prototype này.

- **2026-12-01 (đồng bộ Flutter theo yêu cầu hiện tại)**:
  - Nguồn giao diện: `source/app-spring.js`, `source/app.js` và `source/mobile.css`; không sửa prototype.
  - Giữ các luồng Bloc/use case đã có. Chuyển thành viên, hẹn giờ, lưu ý và sắp lịch vào sheet; tách Lịch trình/Đề xuất; thu gọn Chia tiền; Album thẻ xếp chồng, chuyển lưới và bình luận trực tiếp.
  - Khoảng trống đã xác minh: `RoomsFilter` và `RoomStatus` hiện dùng `cancelled`, chưa có trạng thái lưu trữ tương ứng prototype. Giữ nhãn Đã hủy cho dữ liệu thật; cần backend xác nhận hợp đồng lưu trữ/khôi phục nếu muốn đồng bộ cả nghiệp vụ.
  - `room.planNotes` là một chuỗi, chưa thấy danh sách lưu ý độc lập có tác giả/ẩn tên/đã xử lý trong model hiện tại. UI sheet sử dụng lưu ý chung hiện có; danh sách như prototype cần hợp đồng backend xác nhận.
  - API album có danh sách bình luận; chưa tìm thấy unread riêng cho bình luận album. Badge mới tính trong phiên màn hình từ các ID chưa đọc, không giả thành unread đa thiết bị.
  - Không thêm dữ liệu minh họa vào production để thay phòng/ảnh thật.

## 9. Tái sử dụng khi đồng bộ Flutter

Quét source bằng IDE find_files/grep/read_file ngày 2026-12-01: `shared_view/`, `common_view/`, `ui/room_detail/`, manifest và entity domain.

| Nhóm | Thành phần |
| --- | --- |
| Dùng lại | AppButton, AppIconButton, AppCard, AppAvatar, PhotoTile, CommentItem, ReactionBar, showKeoBottomSheet, RoomScheduleTab, RoomMembersTab, các form và Bloc/use case hiện có |
| Mở rộng | RoomCard (bố cục gọn tùy chọn), RoomHeroHeader (summary), RoomPlanTab (section/sheet), RoomAlbumTab (deck và bình luận), state lựa chọn ảnh để chặn phản hồi lỗi thời |
| Viết mới | Widget nội bộ thẻ xếp chồng album vì chưa tìm thấy bộ xem xếp chồng trong room_detail; dùng PageController/AnimatedBuilder của Flutter, không thêm dependency |

## 10. Kiểm tra Flutter trong lần triển khai này

- [x] Danh sách dùng dropdown, Nhập mã và nút tạo kèo cùng một hàng.
- [x] Chi tiết có đúng 4 tab chính; thành viên/hẹn giờ/lưu ý/sắp lịch mở qua sheet dùng Bloc hiện có.
- [x] Album xếp chồng theo `albumCardStyle` của prototype, chuyển lưới, chọn đúng ảnh khi quay về deck và gửi bình luận theo ảnh. Các phản hồi bình luận đến muộn được kiểm tra ID ảnh + thứ tự request.
- [x] Codegen: `dart run melos run build_app` thành công.
- [x] 28 test trong `room_prototype_test.dart`, `new_features_pages_test.dart`, `base_widgets_test.dart`, `new_features_bloc_test.dart` pass, gồm kiểm tra rời kèo đóng sheet trước khi điều hướng.
- [x] Đã xem danh sách, chi tiết và Album trên vivo V2352A Android 14, kiểm tra vuốt ảnh. Thiết bị ngắt kết nối trước lượt rà cuối nên không xác minh lại các chỉnh sửa nhỏ cuối trên thiết bị.
- Analyze toàn app không pass do warning unused import tại `test/bloc/login_bloc_test.dart:4` có từ ngoài phạm vi task; không có lỗi biên dịch ở lần chạy đó. Analyze hẹp cho màn Kèo và test liên quan pass; các info import trong test mới đã được dọn sau đó.
- Native: `flutter build apk --debug --no-pub --flavor develop --dart-define-from-file=../env/develop.env` pass, build và cài được APK Develop Debug; `flutter run` sau đó kết thúc lỗi chờ kết nối debug khi thiết bị ngắt. Không báo toàn bộ lệnh run thành công.
- Camera toolbar sử dụng camera Home hiện có; người dùng chọn nơi gửi trong composer. Chưa có cơ chế mở camera với kèo được chọn sẵn như prototype; không sửa luồng Camera đang được người dùng chỉnh trong phiên.
- Ảnh bìa và avatar dùng dữ liệu thật khi client có; giữ fallback khi chưa có dữ liệu, không dùng ảnh/danh tính demo của prototype trong production.
- Các khác biệt lưu trữ/lưu ý/unread chưa được coi là tích hợp hoàn tất; xem mục 6.

## 11. Điều chỉnh sau khi xem danh sách Kèo

- Ngày: 2026-12-01.
- Yêu cầu người dùng: “trả lại phiên bản trước của item list trong màn hình kèo, hiện tại không đẹp như cũ”, kèm ảnh thẻ hiện tại.
- Phạm vi: Chỉ khôi phục thẻ từng kèo về giao diện trước lần đồng bộ prototype; giữ bộ lọc, Nhập mã, tạo kèo và màn chi tiết hiện tại.
- Hiện trạng đã đối chiếu: `RoomsPage` đang truyền `compact: true` và số thành viên ở footer vào `RoomCard.fromAccountRoom`. `RoomCard` vẫn giữ sẵn giao diện trước đó khi dùng tham số mặc định.
- Thực hiện: Dùng lại giao diện mặc định: bo góc 26, bìa cao 156 theo Dimens, số thành viên trên bìa và mã mời ở footer; bỏ số thành viên mới ở footer.
- Tiêu chí chấp nhận: Thẻ hiển thị bằng cấu hình mặc định trước lần sửa; nhấn thẻ vẫn mở đúng kèo.
- Backend: Không thay đổi API hay dữ liệu; không phát sinh câu hỏi backend cho điều chỉnh này.
- Kiểm tra cho lượt khôi phục: `flutter test --no-pub test/ui/new_features_pages_test.dart test/shared_view/base_widgets_test.dart` pass 20 test; IDE inspection `rooms_page.dart` không có lỗi/cảnh báo; `git diff --check` trong phạm vi sửa pass. Chưa xác minh lại render của bản khôi phục trên thiết bị. Không cần codegen hoặc đổi backend.
