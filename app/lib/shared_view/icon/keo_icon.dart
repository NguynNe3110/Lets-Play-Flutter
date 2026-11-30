import 'package:flutter/material.dart';

import '../../app.dart';

enum KeoIconType {
  home,
  camera,
  rooms,
  gallery,
  chat,
  bell,
  plus,
  arrow,
  back,
  close,
  check,
  users,
  lock,
  heart,
  clock,
  pin,
  wallet,
  settings,
  more,
  leaf,
  up,
  down,
  trash,
  send,
  logout,
  refresh,
  sun,
  flag,
  link,
  car,
  info,
  eye,
  download,
  star,
  bolt,
  grid,
  edit,
  cloud;

  SvgGenImage get asset {
    switch (this) {
      case KeoIconType.home:
        return Assets.icons.home;
      case KeoIconType.camera:
        return Assets.icons.camera;
      case KeoIconType.rooms:
        return Assets.icons.rooms;
      case KeoIconType.gallery:
        return Assets.icons.gallery;
      case KeoIconType.chat:
        return Assets.icons.chat;
      case KeoIconType.bell:
        return Assets.icons.bell;
      case KeoIconType.plus:
        return Assets.icons.plus;
      case KeoIconType.arrow:
        return Assets.icons.arrow;
      case KeoIconType.back:
        return Assets.icons.back;
      case KeoIconType.close:
        return Assets.icons.close;
      case KeoIconType.check:
        return Assets.icons.check;
      case KeoIconType.users:
        return Assets.icons.users;
      case KeoIconType.lock:
        return Assets.icons.lock;
      case KeoIconType.heart:
        return Assets.icons.heart;
      case KeoIconType.clock:
        return Assets.icons.clock;
      case KeoIconType.pin:
        return Assets.icons.pin;
      case KeoIconType.wallet:
        return Assets.icons.wallet;
      case KeoIconType.settings:
        return Assets.icons.settings;
      case KeoIconType.more:
        return Assets.icons.more;
      case KeoIconType.leaf:
        return Assets.icons.leaf;
      case KeoIconType.up:
        return Assets.icons.up;
      case KeoIconType.down:
        return Assets.icons.down;
      case KeoIconType.trash:
        return Assets.icons.trash;
      case KeoIconType.send:
        return Assets.icons.send;
      case KeoIconType.logout:
        return Assets.icons.logout;
      case KeoIconType.refresh:
        return Assets.icons.refresh;
      case KeoIconType.sun:
        return Assets.icons.sun;
      case KeoIconType.flag:
        return Assets.icons.flag;
      case KeoIconType.link:
        return Assets.icons.link;
      case KeoIconType.car:
        return Assets.icons.car;
      case KeoIconType.info:
        return Assets.icons.info;
      case KeoIconType.eye:
        return Assets.icons.eye;
      case KeoIconType.download:
        return Assets.icons.download;
      case KeoIconType.star:
        return Assets.icons.star;
      case KeoIconType.bolt:
        return Assets.icons.bolt;
      case KeoIconType.grid:
        return Assets.icons.grid;
      case KeoIconType.edit:
        return Assets.icons.edit;
      case KeoIconType.cloud:
        return Assets.icons.cloud;
    }
  }

  String get assetPath => asset.path;
}

class KeoIconSpec {
  const KeoIconSpec({
    required this.type,
    required this.prototypeKey,
    required this.category,
    required this.description,
  });

  final KeoIconType type;
  final String prototypeKey;
  final String category;
  final String description;
}

const Map<KeoIconType, KeoIconSpec> keoIconMap = {
  KeoIconType.home: KeoIconSpec(
    type: KeoIconType.home,
    prototypeKey: 'home',
    category: 'Điều hướng',
    description: 'Tab Home trên thanh điều hướng nổi',
  ),
  KeoIconType.rooms: KeoIconSpec(
    type: KeoIconType.rooms,
    prototypeKey: 'rooms',
    category: 'Điều hướng',
    description: 'Tab Kèo & tab Kế hoạch trong chi tiết kèo',
  ),
  KeoIconType.clock: KeoIconSpec(
    type: KeoIconType.clock,
    prototypeKey: 'clock',
    category: 'Điều hướng',
    description: 'Tab Thời gian, lịch rảnh, thời lượng ý tưởng',
  ),
  KeoIconType.arrow: KeoIconSpec(
    type: KeoIconType.arrow,
    prototypeKey: 'arrow',
    category: 'Điều hướng',
    description: 'Đi tiếp, xem chi tiết, mũi tên người trả -> người nhận',
  ),
  KeoIconType.back: KeoIconSpec(
    type: KeoIconType.back,
    prototypeKey: 'back',
    category: 'Điều hướng',
    description: 'Quay lại màn trước, quay về camera, ảnh trước',
  ),
  KeoIconType.up: KeoIconSpec(
    type: KeoIconType.up,
    prototypeKey: 'up',
    category: 'Điều hướng',
    description: 'Đưa hoạt động lên trong sắp lịch, ảnh trước',
  ),
  KeoIconType.down: KeoIconSpec(
    type: KeoIconType.down,
    prototypeKey: 'down',
    category: 'Điều hướng',
    description: 'Mở dropdown lọc bạn bè / nơi gửi, đưa hoạt động xuống',
  ),
  KeoIconType.camera: KeoIconSpec(
    type: KeoIconType.camera,
    prototypeKey: 'camera',
    category: 'Máy ảnh & Ảnh',
    description: 'Mở camera, chụp cho album kèo, bật camera live',
  ),
  KeoIconType.gallery: KeoIconSpec(
    type: KeoIconType.gallery,
    prototypeKey: 'gallery',
    category: 'Máy ảnh & Ảnh',
    description: 'Tab Album kỷ niệm, mở khoảnh khắc, thông báo ảnh',
  ),
  KeoIconType.grid: KeoIconSpec(
    type: KeoIconType.grid,
    prototypeKey: 'grid',
    category: 'Máy ảnh & Ảnh',
    description: 'Chuyển chế độ xem lưới ảnh trong Lịch sử / Thời gian',
  ),
  KeoIconType.bolt: KeoIconSpec(
    type: KeoIconType.bolt,
    prototypeKey: 'bolt',
    category: 'Máy ảnh & Ảnh',
    description: 'Nút Flash trên giao diện máy ảnh',
  ),
  KeoIconType.refresh: KeoIconSpec(
    type: KeoIconType.refresh,
    prototypeKey: 'refresh',
    category: 'Máy ảnh & Ảnh',
    description: 'Đổi camera trước / sau',
  ),
  KeoIconType.eye: KeoIconSpec(
    type: KeoIconType.eye,
    prototypeKey: 'eye',
    category: 'Máy ảnh & Ảnh',
    description: 'Trạng thái chia sẻ cá nhân (ai được xem ảnh)',
  ),
  KeoIconType.download: KeoIconSpec(
    type: KeoIconType.download,
    prototypeKey: 'download',
    category: 'Máy ảnh & Ảnh',
    description: 'Tải tệp lịch .ics về máy',
  ),
  KeoIconType.edit: KeoIconSpec(
    type: KeoIconType.edit,
    prototypeKey: 'edit',
    category: 'Máy ảnh & Ảnh',
    description: 'Nút soạn tin nhắn mới (FAB trên màn Tin nhắn)',
  ),
  KeoIconType.plus: KeoIconSpec(
    type: KeoIconType.plus,
    prototypeKey: 'plus',
    category: 'Kèo & Lịch trình',
    description: 'Tạo kèo mới, thêm ý tưởng, góp giờ, thêm chi tiêu, thêm lưu ý',
  ),
  KeoIconType.users: KeoIconSpec(
    type: KeoIconType.users,
    prototypeKey: 'users',
    category: 'Kèo & Lịch trình',
    description: 'Pill bạn bè, số thành viên kèo, tab Thành viên',
  ),
  KeoIconType.pin: KeoIconSpec(
    type: KeoIconType.pin,
    prototypeKey: 'pin',
    category: 'Kèo & Lịch trình',
    description: 'Địa điểm kèo trên RoomCard và RoomHero',
  ),
  KeoIconType.wallet: KeoIconSpec(
    type: KeoIconType.wallet,
    prototypeKey: 'wallet',
    category: 'Kèo & Lịch trình',
    description: 'Tab Chia tiền, chi phí dự kiến, dòng khoản chi',
  ),
  KeoIconType.link: KeoIconSpec(
    type: KeoIconType.link,
    prototypeKey: 'link',
    category: 'Kèo & Lịch trình',
    description: 'Mời bạn vào kèo, tham gia bằng mã mời',
  ),
  KeoIconType.car: KeoIconSpec(
    type: KeoIconType.car,
    prototypeKey: 'car',
    category: 'Kèo & Lịch trình',
    description: 'Đăng ký phương tiện & số chỗ đi cùng',
  ),
  KeoIconType.check: KeoIconSpec(
    type: KeoIconType.check,
    prototypeKey: 'check',
    category: 'Kèo & Lịch trình',
    description: 'Hoàn thành chặng lịch, đã chọn vào lịch, đã gửi ảnh',
  ),
  KeoIconType.heart: KeoIconSpec(
    type: KeoIconType.heart,
    prototypeKey: 'heart',
    category: 'Kèo & Lịch trình',
    description: 'Nút "Mình cũng muốn" trên thẻ ý tưởng',
  ),
  KeoIconType.star: KeoIconSpec(
    type: KeoIconType.star,
    prototypeKey: 'star',
    category: 'Kèo & Lịch trình',
    description: 'Huy hiệu chủ phòng trong danh sách thành viên',
  ),
  KeoIconType.leaf: KeoIconSpec(
    type: KeoIconType.leaf,
    prototypeKey: 'leaf',
    category: 'Kèo & Lịch trình',
    description: 'Trang trí EmptyState, RoomHero và icon fallback',
  ),
  KeoIconType.chat: KeoIconSpec(
    type: KeoIconType.chat,
    prototypeKey: 'chat',
    category: 'Tương tác & Chat',
    description: 'Tab Tin nhắn, trả lời riêng theo ảnh, thông báo tin nhắn',
  ),
  KeoIconType.send: KeoIconSpec(
    type: KeoIconType.send,
    prototypeKey: 'send',
    category: 'Tương tác & Chat',
    description: 'Gửi ảnh, gửi bình luận, gửi tin nhắn',
  ),
  KeoIconType.more: KeoIconSpec(
    type: KeoIconType.more,
    prototypeKey: 'more',
    category: 'Tương tác & Chat',
    description: 'Menu tùy chọn ảnh, thành viên, quản lý người dùng',
  ),
  KeoIconType.trash: KeoIconSpec(
    type: KeoIconType.trash,
    prototypeKey: 'trash',
    category: 'Tương tác & Chat',
    description: 'Xóa ý tưởng hoặc xóa bình luận',
  ),
  KeoIconType.flag: KeoIconSpec(
    type: KeoIconType.flag,
    prototypeKey: 'flag',
    category: 'Tương tác & Chat',
    description: 'Báo cáo ảnh trong chi tiết ảnh',
  ),
  KeoIconType.bell: KeoIconSpec(
    type: KeoIconType.bell,
    prototypeKey: 'bell',
    category: 'Tương tác & Chat',
    description: 'Nút thông báo trên thanh tiêu đề chính',
  ),
  KeoIconType.close: KeoIconSpec(
    type: KeoIconType.close,
    prototypeKey: 'close',
    category: 'Hệ thống & Trạng thái',
    description: 'Đóng modal/sheet, chụp lại, bỏ ảnh tham chiếu',
  ),
  KeoIconType.settings: KeoIconSpec(
    type: KeoIconType.settings,
    prototypeKey: 'settings',
    category: 'Hệ thống & Trạng thái',
    description: 'Thiết lập album sau kết thúc, chọn nơi đăng ảnh',
  ),
  KeoIconType.lock: KeoIconSpec(
    type: KeoIconType.lock,
    prototypeKey: 'lock',
    category: 'Hệ thống & Trạng thái',
    description: 'Kèo chỉ đọc, album đã đóng, riêng tư "Chỉ mình tôi"',
  ),
  KeoIconType.sun: KeoIconSpec(
    type: KeoIconType.sun,
    prototypeKey: 'sun',
    category: 'Hệ thống & Trạng thái',
    description: 'Trạng thái kèo đang mở hoạt động, thanh trạng thái preview',
  ),
  KeoIconType.logout: KeoIconSpec(
    type: KeoIconType.logout,
    prototypeKey: 'logout',
    category: 'Hệ thống & Trạng thái',
    description: 'Dự phòng trong svgPaths — Đăng xuất tài khoản',
  ),
  KeoIconType.info: KeoIconSpec(
    type: KeoIconType.info,
    prototypeKey: 'info',
    category: 'Hệ thống & Trạng thái',
    description: 'Dự phòng trong svgPaths — Thông báo thông tin / lỗi',
  ),
  KeoIconType.cloud: KeoIconSpec(
    type: KeoIconType.cloud,
    prototypeKey: 'cloud',
    category: 'Hệ thống & Trạng thái',
    description: 'Dự phòng trong svgPaths — Trạng thái offline / mất mạng',
  ),
};

class KeoIcon extends StatelessWidget {
  const KeoIcon(
    this.type, {
    this.size,
    this.color,
    this.semanticLabel,
    super.key,
  });

  final KeoIconType type;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final resolvedSize = size ?? Dimens.d20.responsive();
    final resolvedColor =
        color ?? IconTheme.of(context).color ?? AppColors.of(context).primaryTextColor;

    return type.asset.svg(
      width: resolvedSize,
      height: resolvedSize,
      colorFilter: ColorFilter.mode(resolvedColor, BlendMode.srcIn),
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }
}
