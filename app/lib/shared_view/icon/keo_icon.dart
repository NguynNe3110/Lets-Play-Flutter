import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
  cloud,
}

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
    final path = _svgPaths[type] ?? _svgPaths[KeoIconType.leaf]!;
    final svg =
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000000" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">$path</svg>';

    return SvgPicture.string(
      svg,
      width: resolvedSize,
      height: resolvedSize,
      colorFilter: ColorFilter.mode(resolvedColor, BlendMode.srcIn),
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }

  static const Map<KeoIconType, String> _svgPaths = {
    KeoIconType.home: '<path d="m3 11 9-8 9 8M5 10v11h5v-7h4v7h5V10"/>',
    KeoIconType.camera:
        '<path d="M4 7h4l2-3h4l2 3h4a1 1 0 0 1 1 1v12H3V8a1 1 0 0 1 1-1Z"/><circle cx="12" cy="13" r="4"/>',
    KeoIconType.rooms:
        '<rect x="3" y="5" width="18" height="16" rx="4"/><path d="M7 3v4m10-4v4M3 11h18m-13 5h2m4 0h2"/>',
    KeoIconType.gallery:
        '<rect x="3" y="3" width="18" height="18" rx="4"/><path d="m3 16 6-6 5 5 3-3 4 4"/><circle cx="16" cy="8" r="1"/>',
    KeoIconType.chat:
        '<path d="M21 11a8 8 0 0 1-8 8H8l-5 3 1-6a8 8 0 1 1 17-5Z"/><path d="M8 10h8m-8 4h5"/>',
    KeoIconType.bell: '<path d="M5 16h14l-2-4V8a5 5 0 0 0-10 0v4Zm5 4h4"/>',
    KeoIconType.plus: '<path d="M12 5v14M5 12h14"/>',
    KeoIconType.arrow: '<path d="M5 12h14m-5-5 5 5-5 5"/>',
    KeoIconType.back: '<path d="M19 12H5m5-5-5 5 5 5"/>',
    KeoIconType.close: '<path d="m6 6 12 12M6 18 18 6"/>',
    KeoIconType.check: '<path d="m5 12 4 4L19 6"/>',
    KeoIconType.users:
        '<circle cx="9" cy="7" r="3"/><path d="M2 21v-4a7 7 0 0 1 14 0v4m1-17a3 3 0 0 1 0 6m2 4a6 6 0 0 1 3 5"/>',
    KeoIconType.lock:
        '<rect x="5" y="10" width="14" height="11" rx="3"/><path d="M8 10V7a4 4 0 0 1 8 0v3m-4 5v2"/>',
    KeoIconType.heart: '<path d="m12 21-8-8C-3 5 7-1 12 7c5-8 15-2 8 6Z"/>',
    KeoIconType.clock: '<circle cx="12" cy="12" r="9"/><path d="M12 6v6l4 2"/>',
    KeoIconType.pin:
        '<path d="M19 9c0 6-7 12-7 12S5 15 5 9a7 7 0 0 1 14 0Z"/><circle cx="12" cy="9" r="2"/>',
    KeoIconType.wallet:
        '<path d="M4 6h15v15H4a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h13v2m-2 6h7v5h-7Z"/>',
    KeoIconType.settings:
        '<path d="M4 6h16M4 12h16M4 18h16"/><circle cx="9" cy="6" r="2" fill="#000000"/><circle cx="15" cy="12" r="2" fill="#000000"/><circle cx="8" cy="18" r="2" fill="#000000"/>',
    KeoIconType.more:
        '<circle cx="5" cy="12" r="1"/><circle cx="12" cy="12" r="1"/><circle cx="19" cy="12" r="1"/>',
    KeoIconType.leaf: '<path d="M20 3c1 12-5 20-13 15C0 13 7 2 20 3ZM4 21 16 7"/>',
    KeoIconType.up: '<path d="m6 15 6-6 6 6"/>',
    KeoIconType.down: '<path d="m6 9 6 6 6-6"/>',
    KeoIconType.trash:
        '<path d="M3 6h18M9 6V3h6v3M5 6l1 15h12l1-15M9 10v7m6-7v7"/>',
    KeoIconType.send: '<path d="m3 3 19 8-9 3-3 8L3 3Zm0 0 10 11"/>',
    KeoIconType.logout: '<path d="M10 4H4v16h6m4-13 5 5-5 5M8 12h12"/>',
    KeoIconType.refresh: '<path d="M20 8a9 9 0 1 0 1 8m-1-8V3m0 5h-5"/>',
    KeoIconType.sun:
        '<circle cx="12" cy="12" r="4"/><path d="M12 1v2m0 18v2M1 12h2m18 0h2M4 4l2 2m12 12 2 2M4 20l2-2M18 6l2-2"/>',
    KeoIconType.flag: '<path d="M5 22V3m0 0c5-5 9 5 15 0v11c-6 5-10-5-15 0"/>',
    KeoIconType.link:
        '<path d="m10 14 4-4M8 16l-2 2a4 4 0 0 1-6-6l6-6a4 4 0 0 1 6 0m4 2 2-2a4 4 0 0 1 6 6l-6 6a4 4 0 0 1-6 0" transform="translate(2 0) scale(.83 1)"/>',
    KeoIconType.car:
        '<path d="m4 10 2-6h12l2 6M3 10h18v9H3Zm2 9v2m14-2v2M6 14h2m8 0h2"/>',
    KeoIconType.info: '<circle cx="12" cy="12" r="9"/><path d="M12 11v6m0-10v1"/>',
    KeoIconType.eye:
        '<path d="M2 12s4-8 10-8 10 8 10 8-4 8-10 8S2 12 2 12Z"/><circle cx="12" cy="12" r="3"/>',
    KeoIconType.download: '<path d="M12 3v12m-5-5 5 5 5-5M4 17v4h16v-4"/>',
    KeoIconType.star:
        '<path d="m12 2 3 7 7 1-5 5 1 7-6-4-6 4 1-7-5-5 7-1Z"/>',
    KeoIconType.bolt: '<path d="m13 2-9 12h7l-1 8 10-13h-8Z"/>',
    KeoIconType.grid:
        '<rect x="3" y="3" width="7" height="7" rx="2"/><rect x="14" y="3" width="7" height="7" rx="2"/><rect x="3" y="14" width="7" height="7" rx="2"/><rect x="14" y="14" width="7" height="7" rx="2"/>',
    KeoIconType.edit: '<path d="m15 4 5 5M4 20l5-1L21 7l-5-5L4 14Z"/>',
    KeoIconType.cloud:
        '<path d="M6 18a5 5 0 1 1 1-10 6 6 0 0 1 12 3 4 4 0 0 1-1 7ZM3 3l18 18"/>',
  };
}
