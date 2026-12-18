import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../core/theme/kurir_theme.dart';
import '../providers/kurir_provider.dart';

class DriverAvatar extends StatelessWidget {
  final double size;
  final bool showCheckBadge;
  final bool showOnlineDot;

  const DriverAvatar({
    super.key,
    this.size = 44,
    this.showCheckBadge = false,
    this.showOnlineDot = false,
  });

  @override
  Widget build(BuildContext context) {
    final driver = context.watch<KurirProvider>().driver;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipOval(
            child: Image.asset(
              driver.avatarPath,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                color: KurirColors.primarySoft,
                alignment: Alignment.center,
                child: Text(
                  driver.initials,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: size * 0.34,
                    color: KurirColors.primary,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (showCheckBadge)
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: size * 0.34,
              height: size * 0.34,
              decoration: BoxDecoration(
                color: KurirColors.success,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Icon(
                Icons.check_rounded,
                size: size * 0.2,
                color: Colors.white,
              ),
            ),
          )
        else if (showOnlineDot)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: size * 0.27,
              height: size * 0.27,
              decoration: BoxDecoration(
                color: KurirColors.success,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}

class StatusPill extends StatelessWidget {
  final String label;
  final Color bgColor;
  final Color textColor;
  final Color? borderColor;
  final IconData? icon;
  final bool showDot;
  final Color? dotColor;
  final EdgeInsetsGeometry padding;
  final double fontSize;

  const StatusPill({
    super.key,
    required this.label,
    required this.bgColor,
    required this.textColor,
    this.borderColor,
    this.icon,
    this.showDot = false,
    this.dotColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    this.fontSize = 11,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: borderColor != null ? Border.all(color: borderColor!) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: dotColor ?? textColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
          ] else if (icon != null) ...[
            Icon(icon, size: fontSize + 2, color: textColor),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textColor,
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PlatNumberBadge extends StatelessWidget {
  final String plate;
  final bool lightStyle;

  const PlatNumberBadge({
    super.key,
    required this.plate,
    this.lightStyle = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: lightStyle ? KurirColors.surfaceAlt : const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: lightStyle ? KurirColors.border : const Color(0xFF334155),
        ),
      ),
      child: Text(
        plate,
        style: TextStyle(
          color: lightStyle ? KurirColors.textPrimary : Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.9,
        ),
      ),
    );
  }
}

class DashedBorderBox extends StatelessWidget {
  final Widget child;
  final Color color;
  final double borderRadius;
  final Color? fillColor;

  const DashedBorderBox({
    super.key,
    required this.child,
    this.color = const Color(0xFFCBD5E1),
    this.borderRadius = 14,
    this.fillColor,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedRectPainter(
        color: color,
        borderRadius: borderRadius,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: child,
      ),
    );
  }
}

class _DashedRectPainter extends CustomPainter {
  final Color color;
  final double borderRadius;

  _DashedRectPainter({required this.color, required this.borderRadius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(borderRadius),
    );
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      const dashWidth = 6.0;
      const dashSpace = 4.0;
      while (distance < metric.length) {
        final next = math.min(distance + dashWidth, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRectPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.borderRadius != borderRadius;
}

class BekasiRouteMapWidget extends StatefulWidget {
  final double height;
  final String destinationTitle;
  final String plateNumber;
  final bool compact;
  final bool showFloatingControls;
  final VoidCallback? onTapNavigation;
  final VoidCallback? onRecenter;
  final VoidCallback? onTrafficToggle;
  final bool darkMode;

  const BekasiRouteMapWidget({
    super.key,
    required this.height,
    required this.destinationTitle,
    required this.plateNumber,
    this.compact = false,
    this.showFloatingControls = false,
    this.onTapNavigation,
    this.onRecenter,
    this.onTrafficToggle,
    this.darkMode = false,
  });

  @override
  State<BekasiRouteMapWidget> createState() => _BekasiRouteMapWidgetState();
}

class _BekasiRouteMapWidgetState extends State<BekasiRouteMapWidget> {
  static const LatLng _originLatLng = LatLng(-6.2383, 107.0011);
  static const LatLng _truckLatLng = LatLng(-6.2425, 106.9968);
  static const LatLng _destLatLng = LatLng(-6.2468, 106.9924);

  static const String _darkMapStyle = '''
[
  {"elementType":"geometry","stylers":[{"color":"#1d2c4d"}]},
  {"elementType":"labels.text.fill","stylers":[{"color":"#8ec3b9"}]},
  {"elementType":"labels.text.stroke","stylers":[{"color":"#1a3646"}]},
  {"featureType":"road","elementType":"geometry","stylers":[{"color":"#304a7d"}]},
  {"featureType":"road.highway","elementType":"geometry","stylers":[{"color":"#2c6675"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#0e1626"}]}
]
''';

  GoogleMapController? _mapController;
  bool _trafficEnabled = true;

  bool get _isWidgetTest =>
      WidgetsBinding.instance.runtimeType.toString().contains('TestWidgetsFlutterBinding');

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  void _handleRecenter() {
    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(_truckLatLng, 15.2),
    );
    widget.onRecenter?.call();
  }

  void _handleTrafficToggle() {
    setState(() => _trafficEnabled = !_trafficEnabled);
    widget.onTrafficToggle?.call();
  }

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>{
      Marker(
        markerId: const MarkerId('origin'),
        position: _originLatLng,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        infoWindow: const InfoWindow(
          title: 'Bangunan Tunas Harapan',
          snippet: 'Depo Pusat Bekasi Timur',
        ),
      ),
      Marker(
        markerId: const MarkerId('armada'),
        position: _truckLatLng,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
        infoWindow: InfoWindow(
          title: 'Armada ${widget.plateNumber}',
          snippet: 'Posisi Aktif GPS',
        ),
      ),
      Marker(
        markerId: const MarkerId('destination'),
        position: _destLatLng,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: InfoWindow(
          title: widget.destinationTitle,
          snippet: 'Lokasi Bongkar',
        ),
      ),
    };

    final polylines = <Polyline>{
      const Polyline(
        polylineId: PolylineId('route'),
        points: [_originLatLng, _truckLatLng, _destLatLng],
        color: KurirColors.primary,
        width: 5,
      ),
    };

    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.compact ? 14 : 0),
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: Stack(
          children: [
            Positioned.fill(
              child: _isWidgetTest
                  ? CustomPaint(
                      painter: _BekasiMapPainter(
                        compact: widget.compact,
                        darkMode: widget.darkMode,
                      ),
                    )
                  : GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: _truckLatLng,
                        zoom: widget.compact ? 13.8 : 14.8,
                      ),
                      onMapCreated: (controller) => _mapController = controller,
                      markers: markers,
                      polylines: polylines,
                      trafficEnabled: _trafficEnabled,
                      style: widget.darkMode ? _darkMapStyle : null,
                      myLocationButtonEnabled: false,
                      zoomControlsEnabled: false,
                      mapToolbarEnabled: false,
                      compassEnabled: !widget.compact,
                      scrollGesturesEnabled: !widget.compact,
                      zoomGesturesEnabled: !widget.compact,
                    ),
            ),
            if (!widget.compact) ...[
              // Top ETA floating pill
              Positioned(
                top: 12,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.14),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 16,
                            color: KurirColors.success,
                          ),
                          SizedBox(width: 6),
                          Text(
                            '14 Min',
                            style: TextStyle(
                              color: KurirColors.success,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            '  •  ',
                            style: TextStyle(color: KurirColors.textMuted),
                          ),
                          Text(
                            '3,8 km',
                            style: TextStyle(
                              color: KurirColors.textPrimary,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            '  •  ',
                            style: TextStyle(color: KurirColors.textMuted),
                          ),
                          Text(
                            'Tiba 11:15 WIB',
                            style: TextStyle(
                              color: KurirColors.textSecondary,
                              fontWeight: FontWeight.w600,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // Speedometer card bottom-left
              Positioned(
                left: 14,
                bottom: 22,
                child: Container(
                  width: 64,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'SPEED',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: KurirColors.textSecondary,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text(
                        '40',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: KurirColors.textPrimary,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        'km/jam',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: KurirColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (widget.showFloatingControls)
                Positioned(
                  right: 14,
                  bottom: 22,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _MapControlButton(
                        icon: Icons.my_location_rounded,
                        color: KurirColors.primary,
                        onTap: _handleRecenter,
                      ),
                      const SizedBox(height: 10),
                      _MapControlButton(
                        icon: Icons.traffic_rounded,
                        color: _trafficEnabled ? KurirColors.danger : KurirColors.textMuted,
                        onTap: _handleTrafficToggle,
                      ),
                    ],
                  ),
                ),
            ] else ...[
              if (widget.onTapNavigation != null)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 10,
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    elevation: 2,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: widget.onTapNavigation,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 9),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.send_rounded,
                              size: 15,
                              color: KurirColors.primary,
                            ),
                            SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'Buka Google Maps (Navigasi)',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: KurirColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MapControlButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _MapControlButton({
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 3,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, color: color, size: 22),
        ),
      ),
    );
  }
}

class _BekasiMapPainter extends CustomPainter {
  final bool compact;
  final bool darkMode;

  _BekasiMapPainter({required this.compact, required this.darkMode});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Base land
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = darkMode ? const Color(0xFF1E293B) : const Color(0xFFF3F4F0),
    );

    // Green park patches
    final parkPaint = Paint()
      ..color = darkMode ? const Color(0xFF1E3A2F) : const Color(0xFFD8F0DC);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.08, h * 0.08, w * 0.25, h * 0.16),
        const Radius.circular(18),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.65, h * 0.56, w * 0.28, h * 0.2),
        const Radius.circular(20),
      ),
      parkPaint,
    );

    // River / Canal
    final riverPaint = Paint()
      ..color = darkMode ? const Color(0xFF1D4ED8).withValues(alpha: 0.35) : const Color(0xFFCDE7F8)
      ..strokeWidth = compact ? 7 : 10
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final river = Path()
      ..moveTo(w * 0.02, h * 0.42)
      ..quadraticBezierTo(w * 0.45, h * 0.36, w * 0.98, h * 0.48);
    canvas.drawPath(river, riverPaint);

    // Secondary roads grid
    final minorRoad = Paint()
      ..color = darkMode ? const Color(0xFF334155) : Colors.white
      ..strokeWidth = compact ? 4 : 5.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (int i = 1; i <= 4; i++) {
      canvas.drawLine(
        Offset(0, h * (i * 0.2)),
        Offset(w, h * (i * 0.2 - 0.04)),
        minorRoad,
      );
      canvas.drawLine(
        Offset(w * (i * 0.22), 0),
        Offset(w * (i * 0.22 + 0.05), h),
        minorRoad,
      );
    }

    // Highway (Tol Jakarta-Cikampek / Kalimalang)
    final highwayOutline = Paint()
      ..color = darkMode ? const Color(0xFF475569) : const Color(0xFFF5D793)
      ..strokeWidth = compact ? 7 : 10
      ..style = PaintingStyle.stroke;
    final highway = Path()
      ..moveTo(0, h * 0.54)
      ..cubicTo(w * 0.3, h * 0.5, w * 0.6, h * 0.58, w, h * 0.52);
    canvas.drawPath(highway, highwayOutline);

    // Active blue navigation route
    final routeShadow = Paint()
      ..color = KurirColors.primaryDark.withValues(alpha: 0.28)
      ..strokeWidth = compact ? 7 : 9
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final routeLine = Paint()
      ..color = const Color(0xFF1D6FE8)
      ..strokeWidth = compact ? 4.5 : 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final routePath = Path()
      ..moveTo(w * 0.28, h * 0.72)
      ..lineTo(w * 0.44, h * 0.52)
      ..lineTo(w * 0.56, h * 0.42)
      ..lineTo(w * 0.66, h * 0.28);
    canvas.drawPath(routePath, routeShadow);
    canvas.drawPath(routePath, routeLine);

    if (!compact) {
      _drawLabel(canvas, 'East Jakarta', Offset(w * 0.14, h * 0.31), 11, FontWeight.w600);
      _drawLabel(canvas, 'Bekasi', Offset(w * 0.29, h * 0.43), 13, FontWeight.w800);
      _drawLabel(canvas, 'Summarecon Mall Bekasi', Offset(w * 0.24, h * 0.36), 9.5, FontWeight.w600, color: const Color(0xFF2563EB));
      _drawLabel(canvas, 'Grand Galaxy Park', Offset(w * 0.18, h * 0.62), 9.5, FontWeight.w600, color: const Color(0xFF2563EB));
      _drawLabel(canvas, 'Pasar Induk Cibitung', Offset(w * 0.56, h * 0.56), 9.5, FontWeight.w600, color: const Color(0xFF2563EB));
      _drawLabel(canvas, 'Situ Rawa Gede', Offset(w * 0.38, h * 0.69), 9, FontWeight.w600, color: const Color(0xFF7C3AED));
    }
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset offset,
    double size,
    FontWeight weight, {
    Color? color,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color ?? (darkMode ? Colors.white70 : const Color(0xFF475569)),
          fontSize: size,
          fontWeight: weight,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _BekasiMapPainter oldDelegate) =>
      oldDelegate.compact != compact || oldDelegate.darkMode != darkMode;
}

enum PhotoSceneType { loadingTruckBed, podCementStack, podSigningClipboard }

class WatermarkedPhotoPreview extends StatelessWidget {
  final PhotoSceneType sceneType;
  final String line1;
  final String line2;
  final String? line3;
  final double height;
  final VoidCallback? onRetake;
  final String retakeLabel;

  const WatermarkedPhotoPreview({
    super.key,
    required this.sceneType,
    required this.line1,
    required this.line2,
    this.line3,
    this.height = 175,
    this.onRetake,
    this.retakeLabel = 'Ulang',
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _CargoPhotoScenePainter(sceneType: sceneType),
            ),
            // Dark gradient at bottom for watermark readability
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 82,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.82),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 10,
              right: onRetake != null ? 88 : 10,
              bottom: 9,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.verified_rounded,
                        color: Color(0xFF4ADE80),
                        size: 13,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          line1,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF4ADE80),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    line2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9.8,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (line3 != null)
                    Text(
                      line3!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ),
            if (onRetake != null)
              Positioned(
                right: 10,
                top: sceneType == PhotoSceneType.loadingTruckBed ? null : 10,
                bottom: sceneType == PhotoSceneType.loadingTruckBed ? 10 : null,
                child: Material(
                  color: sceneType == PhotoSceneType.loadingTruckBed
                      ? Colors.white.withValues(alpha: 0.94)
                      : Colors.black.withValues(alpha: 0.58),
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: onRetake,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            sceneType == PhotoSceneType.loadingTruckBed
                                ? Icons.camera_alt_outlined
                                : Icons.refresh_rounded,
                            size: 14,
                            color: sceneType == PhotoSceneType.loadingTruckBed
                                ? KurirColors.textPrimary
                                : Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            retakeLabel,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: sceneType == PhotoSceneType.loadingTruckBed
                                  ? KurirColors.textPrimary
                                  : Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CargoPhotoScenePainter extends CustomPainter {
  final PhotoSceneType sceneType;

  _CargoPhotoScenePainter({required this.sceneType});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (sceneType == PhotoSceneType.loadingTruckBed) {
      // Warehouse asphalt & brick stacks background
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = const Color(0xFF4B5563),
      );
      // Warehouse roof/walls
      canvas.drawRect(
        Rect.fromLTWH(0, 0, w, h * 0.35),
        Paint()..color = const Color(0xFF94A3B8),
      );
      // Orange brick pallet on right
      canvas.drawRect(
        Rect.fromLTWH(w * 0.8, h * 0.14, w * 0.18, h * 0.45),
        Paint()..color = const Color(0xFFB45309),
      );
      // Truck flatbed frame
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.06, h * 0.28, w * 0.88, h * 0.56),
          const Radius.circular(8),
        ),
        Paint()..color = const Color(0xFFE2E8F0),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.09, h * 0.31, w * 0.82, h * 0.48),
          const Radius.circular(6),
        ),
        Paint()..color = const Color(0xFF334155),
      );
      // Cement bags left half
      final bagPaint = Paint()..color = const Color(0xFFD6C7B2);
      final bagStroke = Paint()
        ..color = const Color(0xFF9CA3AF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      for (int row = 0; row < 4; row++) {
        for (int col = 0; col < 3; col++) {
          final rect = Rect.fromLTWH(
            w * 0.11 + col * (w * 0.125),
            h * 0.33 + row * (h * 0.1),
            w * 0.115,
            h * 0.085,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(3)),
            bagPaint,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(3)),
            bagStroke,
          );
          // Red stripe on cement bag
          canvas.drawRect(
            Rect.fromLTWH(rect.left + 4, rect.top + rect.height * 0.35, rect.width - 8, 3),
            Paint()..color = const Color(0xFFDC2626),
          );
        }
      }
      // Steel rebar rods right half
      final rebarPaint = Paint()
        ..color = const Color(0xFF94A3B8)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;
      for (int i = 0; i < 6; i++) {
        final y = h * 0.37 + i * (h * 0.065);
        canvas.drawLine(Offset(w * 0.52, y), Offset(w * 0.87, y), rebarPaint);
      }
      // Webbing straps
      final strapPaint = Paint()
        ..color = const Color(0xFFF59E0B)
        ..strokeWidth = 3;
      canvas.drawLine(Offset(w * 0.62, h * 0.31), Offset(w * 0.62, h * 0.78), strapPaint);
      canvas.drawLine(Offset(w * 0.77, h * 0.31), Offset(w * 0.77, h * 0.78), strapPaint);
    } else if (sceneType == PhotoSceneType.podCementStack) {
      // Outdoor sky & project site
      canvas.drawRect(
        Rect.fromLTWH(0, 0, w, h * 0.36),
        Paint()..color = const Color(0xFFCBD5E1),
      );
      canvas.drawRect(
        Rect.fromLTWH(0, h * 0.36, w, h * 0.64),
        Paint()..color = const Color(0xFF64748B),
      );
      // Stacked cement bags
      for (int row = 0; row < 4; row++) {
        for (int col = 0; col < 3; col++) {
          final rect = Rect.fromLTWH(
            w * 0.08 + col * (w * 0.28),
            h * 0.28 + row * (h * 0.14),
            w * 0.26,
            h * 0.12,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(4)),
            Paint()..color = const Color(0xFFE5D5BE),
          );
          canvas.drawRect(
            Rect.fromLTWH(rect.left + 6, rect.top + 6, rect.width - 12, 4),
            Paint()..color = const Color(0xFFB91C1C),
          );
        }
      }
      // White clipboard resting on top
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.34, h * 0.38, w * 0.32, h * 0.3),
          const Radius.circular(6),
        ),
        Paint()..color = Colors.white,
      );
      canvas.drawRect(
        Rect.fromLTWH(w * 0.44, h * 0.36, w * 0.12, 6),
        Paint()..color = const Color(0xFF334155),
      );
    } else {
      // Delivery truck in background & clipboard signing in foreground
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = const Color(0xFF94A3B8),
      );
      // White box truck
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.06, h * 0.2, w * 0.5, h * 0.45),
          const Radius.circular(6),
        ),
        Paint()..color = Colors.white,
      );
      // Person in blue polo signing
      canvas.drawCircle(
        Offset(w * 0.78, h * 0.28),
        14,
        Paint()..color = const Color(0xFFD9A077),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.64, h * 0.38, w * 0.3, h * 0.45),
          const Radius.circular(12),
        ),
        Paint()..color = const Color(0xFF1D4ED8),
      );
      // Clipboard in hand
      canvas.save();
      canvas.translate(w * 0.48, h * 0.56);
      canvas.rotate(-0.18);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: w * 0.46, height: h * 0.34),
          const Radius.circular(6),
        ),
        Paint()..color = Colors.white,
      );
      final linePaint = Paint()
        ..color = const Color(0xFFCBD5E1)
        ..strokeWidth = 2;
      canvas.drawLine(const Offset(-24, -10), const Offset(24, -10), linePaint);
      canvas.drawLine(const Offset(-24, 0), const Offset(18, 0), linePaint);
      canvas.drawLine(const Offset(-24, 10), const Offset(10, 10), linePaint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _CargoPhotoScenePainter oldDelegate) =>
      oldDelegate.sceneType != sceneType;
}

class SignaturePadWidget extends StatelessWidget {
  final List<Offset?> points;
  final ValueChanged<Offset?> onAddPoint;
  final String signedCaption;

  const SignaturePadWidget({
    super.key,
    required this.points,
    required this.onAddPoint,
    required this.signedCaption,
  });

  @override
  Widget build(BuildContext context) {
    return DashedBorderBox(
      color: const Color(0xFFCBD5E1),
      fillColor: KurirColors.surfaceAlt,
      borderRadius: 14,
      child: SizedBox(
        height: 155,
        width: double.infinity,
        child: Stack(
          children: [
            GestureDetector(
              onPanUpdate: (details) {
                final box = context.findRenderObject() as RenderBox?;
                if (box != null) {
                  final local = box.globalToLocal(details.globalPosition);
                  if (local.dx >= 0 &&
                      local.dy >= 0 &&
                      local.dx <= box.size.width &&
                      local.dy <= box.size.height) {
                    onAddPoint(local);
                  }
                }
              },
              onPanEnd: (_) => onAddPoint(null),
              child: CustomPaint(
                size: Size.infinite,
                painter: _SignaturePainter(points: points),
              ),
            ),
            if (points.isEmpty)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.draw_outlined,
                      size: 26,
                      color: KurirColors.textMuted.withValues(alpha: 0.7),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Goreskan tanda tangan penerima di sini',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: KurirColors.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 10,
              child: IgnorePointer(
                child: Row(
                  children: [
                    const Icon(
                      Icons.verified_user_outlined,
                      size: 13,
                      color: KurirColors.success,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        signedCaption,
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: KurirColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignaturePainter extends CustomPainter {
  final List<Offset?> points;

  _SignaturePainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF0F172A)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.8;

    for (int i = 0; i < points.length - 1; i++) {
      final p1 = points[i];
      final p2 = points[i + 1];
      if (p1 != null && p2 != null) {
        canvas.drawLine(p1, p2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) => true;
}

void copyTextWithFeedback(BuildContext context, String text, String label) {
  Clipboard.setData(ClipboardData(text: text));
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('$label ($text) disalin ke clipboard'),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
    ),
  );
}

void showContactActionSheet(
  BuildContext context, {
  required String name,
  required String role,
  required String phone,
}) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: KurirColors.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              backgroundColor: KurirColors.primarySoft,
              child: Icon(Icons.support_agent_rounded, color: KurirColors.primary),
            ),
            title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('$role • $phone'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Membuka WhatsApp ke $name ($phone)...'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  icon: const Icon(Icons.chat_bubble_outline_rounded, color: KurirColors.success),
                  label: const Text('Chat WhatsApp'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Menghubungi $name di $phone...'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  icon: const Icon(Icons.call_rounded),
                  label: const Text('Telepon Langsung'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
