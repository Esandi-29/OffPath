import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Google Maps link to an exact point. Android opens it in the Maps app
/// when installed, otherwise in the browser, so no API key is needed.
Uri mapsUri({required double lat, required double lng}) => Uri.https(
  'www.google.com',
  '/maps/search/',
  {'api': '1', 'query': '$lat,$lng'},
);

/// Missing coordinates are read as 0,0 (a point in the ocean),
/// so those destinations get no Maps button.
bool hasLocation(double lat, double lng) => lat != 0 || lng != 0;

/// Outlined "Open in Maps" button under Travel info.
class OpenInMapsButton extends StatelessWidget {
  const OpenInMapsButton({super.key, required this.lat, required this.lng});

  final double lat;
  final double lng;

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context); // read before the await
    var opened = false;
    try {
      opened = await launchUrl(
        mapsUri(lat: lat, lng: lng),
        mode: LaunchMode.externalApplication, // leave OffPath for Maps
      );
    } on Exception {
      opened = false;
    }
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text("Couldn't open Maps on this device.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => _open(context),
      icon: const Icon(Icons.map_outlined),
      label: const Text('Open in Maps'),
    );
  }
}