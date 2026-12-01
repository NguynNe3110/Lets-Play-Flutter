# Hoàn thiện ứng dụng giai đoạn 2: vòng đời camera, người nhận mặc định, dock nổi & thông báo, luồng kết bạn và logo thống nhất

- Ngày ghi nhận: 2026-12-01
- Trạng thái: Đang triển khai (đã hoàn thiện phần frontend theo kế hoạch; các phần mở rộng kết bạn cần backend xác nhận nếu bổ sung về sau)
- Phạm vi: Frontend (sử dụng API hiện có trong `docs/API_DOCS.md`; chưa có thay đổi bắt buộc ở backend)
- Nguồn yêu cầu: Người dùng yêu cầu `"dựa vào file PLANS.md để hoàn thiện app"`, đối chiếu [docs/plans/PLANS.md](../plans/PLANS.md) và [docs/todo/log-issue.txt](../todo/log-issue.txt) (mục `-stage2`)
- Tài liệu liên quan: [PRODUCT.md](../../PRODUCT.md), [docs/API_DOCS.md](../API_DOCS.md), [docs/plans/PLANS.md](../plans/PLANS.md), [docs/todo/log-issue.txt](../todo/log-issue.txt)

## 1. Yêu cầu của người dùng

Triển khai 6 hạng mục trong [docs/plans/PLANS.md](../plans/PLANS.md) (từ nguồn `-stage2` của [docs/todo/log-issue.txt](../todo/log-issue.txt)):
1. Quản lý camera theo tab và trạng thái chụp (tắt camera khi chuyển tab, sang preview, sang feed, mở màn hình khác hoặc đưa app ra nền; giữ nháp khi quay lại; chặn race condition khi khởi tạo dở).
2. Mặc định gửi `"Tất cả"` khi tạo ảnh nháp mới và phân biệt màu đất nung/cam cho album phòng trong dải người nhận.
3. Khắc phục nháy màn hình khi chụp (đồng bộ `FlashMode.off`, giải mã trước ảnh preview, ổn định kích thước khung ảnh, chỉ giải phóng camera sau khi ảnh preview đã hiển thị).
4. Làm thanh điều hướng dưới (`FloatingBottomNav`) nổi thật sự trên nội dung cuộn và chuyển thông báo (`KeoToast` / `ViewUtils.showAppSnackBar`) lên phía trên dưới vùng an toàn status bar.
5. Hoàn thiện luồng kết bạn và hiển thị mã tài khoản (`Account.id` kèm nút sao chép, lối vào từ Home/Cài đặt, phản hồi gửi lời mời, danh sách lời mời đã gửi/đang chờ, kiểm tra đầu vào & lỗi từ server, đường dẫn đăng nhập khi chưa có tài khoản).
6. Dùng [docs/todo/icon.svg](../todo/icon.svg) làm logo thống nhất cho app Flutter, launcher Android/iOS, adaptive icon, splash screen và notification icon.

## 2. Hành vi mong muốn

- Camera chỉ hoạt động khi app đang mở (`resumed`), tab Home đang hiển thị, ở chế độ chụp (`cameraIdle`) và không bị màn hình khác che phủ.
- Ảnh mới chụp mặc định chọn `"Tất cả"` bạn bè (`PersonalAudienceMode.allFriendsSnapshot`), không tự chọn phòng nào; album phòng dùng tông cam/đất nung kèm biểu tượng album để phân biệt với bạn bè ở cả giao diện sáng và tối.
- Quá trình chụp không nháy trắng/đen do flash hoặc giải mã chậm và không nhảy chiều cao khung ảnh trên màn hình nhỏ.
- Dock điều hướng dưới nổi trên nội dung cuộn, vùng trống xung quanh không chặn thao tác; thông báo hiện ở đầu màn hình trên tất cả các tab và phía trên bottom sheet.
- Hai tài khoản có thể sao chép mã tài khoản của mình -> nhập mã để gửi lời mời -> xem trạng thái đang gửi/đã gửi/lỗi -> chấp nhận -> thấy nhau ngay trong danh sách bạn bè và thanh người nhận ảnh.
- Logo từ `icon.svg` thống nhất giữa app, splash và icon hệ điều hành, không bị cắt chữ `'k'` hoặc ngôi sao.

## 3. Hiện trạng và bằng chứng

| Nội dung | Bằng chứng | Mức xác minh |
| --- | --- | --- |
| Lỗi `Flutter Run` trong `app/flutter_01.log` | Chạy `flutter` ở root monorepo thay vì `app/` gây `StateError` ở `native_assets.dart` | Đã xác minh |
| Camera chưa kiểm tra tab hiện tại và không tắt khi vào preview | [camera_home_page.dart](../../app/lib/ui/camera_home/camera_home_page.dart) trước khi sửa | Đã kiểm tra |
| Nháp mới mặc định `PersonalAudienceMode.owner` | [camera_home_state.dart](../../app/lib/ui/camera_home/bloc/camera_home_state.dart) trước khi sửa | Đã kiểm tra |
| `SafeArea` ở `RoomsPage`/`TimelinePage` cắt vùng cuộn; `SnackBar` chìm dưới dock | [main_page.dart](../../app/lib/ui/main/main_page.dart), [keo_toast.dart](../../app/lib/shared_view/shell/keo_toast.dart) | Đã kiểm tra |
| API gửi kết bạn nhận `targetAccountId`, chưa có UI sao chép `Account.id` | [docs/API_DOCS.md](../API_DOCS.md) mục 74–78, [camera_home_sheets.dart](../../app/lib/ui/camera_home/widgets/camera_home_sheets.dart) | Đã kiểm tra |

## 4. Phần frontend đã xử lý

- **Camera & chống nháy**: Bọc `CameraControllerHandle`, điều phối tập trung theo `_shouldCameraBeActive` + hàng đợi tuần tự có `_cameraOpGeneration`, gọi `setFlashMode(FlashMode.off)` khi khởi tạo, `precacheImage` trước khi chuyển preview, giữ cố định `secondaryReserve` và giải phóng camera sau frame preview.
- **Người nhận**: Đặt mặc định `PersonalAudienceMode.allFriendsSnapshot` trong `CaptureDraftState` và `_onDraftCaptured`; phân biệt màu đất nung/cam (`colors.peachColor`, `colors.orangeColor`, `colors.dangerBorderColor`, `colors.onPeachColor`) và huy hiệu chọn cho album phòng trong `CaptureRecipientStrip`.
- **Dock nổi & Top Banner**: Chuyển `MainPage` sang `AutoTabsRouter` + `Stack`, chuẩn hóa khoảng đệm từ `FloatingBottomNav`, tạo `TopBannerMessenger` / `AppTopBanner` ở `shared` dùng chung cho `KeoToast.show` và `ViewUtils.showAppSnackBar`.
- **Kết bạn**: Tạo `FriendCodeCard` hiển thị `Account.id` + sao chép clipboard trong cả sheet bạn bè và `SettingsPage`; chuyển `showFriendsAndRequestsSheet` sang `BlocConsumer<CameraHomeBloc, CameraHomeState>`; bổ sung validation rỗng/chính mình/đã là bạn/trùng lời mời và hiển thị `Lời mời đã gửi`.
- **Logo**: Triển khai `KeoLogoPainter` theo `docs/todo/icon.svg` với 4 biến thể (`tile`, `fullBleedLauncher`, `adaptiveForeground`, `splash`), cập nhật script sinh asset và thay icon notification Android `ic_app_logo.xml`.

## 5. Đối chiếu backend/API

| Nhu cầu | API/field đang được tài liệu hóa | Nguồn | Khoảng trống hoặc câu hỏi |
| --- | --- | --- | --- |
| Lấy mã tài khoản để người dùng sao chép | `GET /api/auth/me` trả về `Account.id` (UUID) | [docs/API_DOCS.md](../API_DOCS.md) mục 8 | Đáp ứng được bằng `Account.id`; nếu muốn mã ngắn dễ đọc hơn thì cần backend hỗ trợ |
| Gửi lời mời kết bạn | `POST /api/friends/requests` nhận `{ "targetAccountId": "..." }` | [docs/API_DOCS.md](../API_DOCS.md) mục 74 | Cần backend xác nhận các mã lỗi HTTP và `message` cụ thể khi tự gửi cho chính mình, sai định dạng UUID, hoặc gửi trùng |
| Xem lời mời đến / đã gửi & chấp nhận | `GET /api/friends/requests`, `PUT .../accept`, `PUT .../reject`, `GET /api/friends` | [docs/API_DOCS.md](../API_DOCS.md) mục 75–78 | Đang khớp với frontend hiện tại |

**Đề xuất — chờ backend xác nhận (không nằm trong phạm vi thay đổi bắt buộc hiện tại):**
- Nếu sản phẩm muốn người dùng tìm bạn bằng **email** hoặc **mã kết bạn ngắn** (thay vì chuỗi UUID `Account.id`), cần backend bổ sung cơ chế tra cứu hoặc trường mã ngắn trên `Account` và cập nhật `POST /api/friends/requests` (hoặc endpoint tìm kiếm riêng).

## 6. Câu hỏi cần backend xác nhận

1. `POST /api/friends/requests` khi `targetAccountId` không đúng định dạng UUID, không tồn tại, trùng với chính tài khoản gửi, hoặc đã có lời mời chờ duyệt thì backend hiện trả về chính xác HTTP status (`400`/`404`/`409`/`422`) và `message` nào?
2. Đội backend có dự kiến bổ sung mã kết bạn ngắn hoặc tìm bạn theo email ngoài `Account.id` (UUID) hay tiếp tục giữ `targetAccountId` là UUID như hiện tại?

## 7. Tiêu chí chấp nhận và kiểm tra

- [x] Unit / Bloc / Widget test cho vòng đời camera, giữ nháp khi đổi tab, mặc định `"Tất cả"` & màu cam album, dock nổi & top banner, luồng kết bạn 2 tài khoản và vùng an toàn adaptive icon.
- [ ] Kiểm tra thực tế bằng tay luồng kết bạn 2 tài khoản thật với server `develop` (chưa kiểm chứng với server sống trong môi trường tự động).

## 8. Xác nhận và thay đổi sau trao đổi

Chưa có xác nhận backend.
