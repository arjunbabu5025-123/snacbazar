import 'package:flutter/material.dart';
import 'package:gif/gif.dart';
import 'package:cached_network_image/cached_network_image.dart';

class CachedNetworkGif extends StatefulWidget {
  final String gifPath; // network URL or asset path
  final double? width;
  final double? height;
  final bool loop; // default loop animation

  const CachedNetworkGif({
    super.key,
    required this.gifPath,
    this.width,
    this.height,
    this.loop = true,
  });

  @override
  State<CachedNetworkGif> createState() => _CachedNetworkGifState();
}

class _CachedNetworkGifState extends State<CachedNetworkGif>
    with TickerProviderStateMixin {
  late GifController _controller;

  @override
  void initState() {
    super.initState();
    _controller = GifController(vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ImageProvider imageProvider;

    if (widget.gifPath.startsWith('http')) {
      imageProvider = CachedNetworkImageProvider(widget.gifPath);
    } else {
      imageProvider = AssetImage(widget.gifPath);
    }

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Gif(
        image: imageProvider,
        controller: _controller,
        autostart: widget.loop ? Autostart.loop : Autostart.no,
        onFetchCompleted: () {
          if (widget.loop) {
            _controller.repeat(
                min: 0, max: 29, period: const Duration(seconds: 2));
          }
        },
      ),
    );
  }
}
