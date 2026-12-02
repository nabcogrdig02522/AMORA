import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/discovery_service.dart';
import '../services/match_service.dart';

const _wine = Color(0xFF8B2855);
const _rose = Color(0xFFF8E8EF);
const _ink = Color(0xFF241923);

class DiscoveryScreen extends StatefulWidget {
  const DiscoveryScreen({super.key});
  @override
  State<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends State<DiscoveryScreen> {
  final discovery = DiscoveryService();
  late final MatchService actions;
  late Future<List<Map<String, dynamic>>> future;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    actions = MatchService(Supabase.instance.client);
    future = discovery.discover();
  }

  void refresh() => setState(() => future = discovery.discover());

  Future<void> act(Map<String, dynamic> profile, {required bool like}) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      if (like) {
        await actions.like(profile['id'].toString());
      } else {
        await actions.pass(profile['id'].toString());
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(like ? 'Like sent. If they like you too, you will match!' : 'Profile passed.'),
          behavior: SnackBarBehavior.floating,
        ));
        refresh();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Action could not be completed. Please try again.'),
          behavior: SnackBarBehavior.floating,
        ));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  String _text(dynamic value, [String fallback = '']) =>
      value == null || value.toString().trim().isEmpty ? fallback : value.toString().trim();

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Map<String, dynamic>>>(
    future: future,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator(color: _wine));
      }
      if (snapshot.hasError) {
        return _notice('We could not load profiles just now.', 'Please check your connection and try again.');
      }
      final profiles = snapshot.data ?? [];
      if (profiles.isEmpty) {
        return _notice('Your next connection could be around the corner.',
          'Complete your profile and come back as more members join AMORA.');
      }
      return RefreshIndicator(
        color: _wine,
        onRefresh: () async => refresh(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('DISCOVER', style: TextStyle(fontSize: 11, letterSpacing: 2.2,
                  fontWeight: FontWeight.w800, color: _wine)),
                const SizedBox(height: 3),
                const Text('Find your connection', style: TextStyle(fontSize: 23,
                  fontWeight: FontWeight.w800, color: _ink)),
              ])),
              Container(
                decoration: const BoxDecoration(color: _rose, shape: BoxShape.circle),
                child: IconButton(
                  tooltip: 'Refresh profiles',
                  onPressed: refresh,
                  icon: const Icon(Icons.refresh_rounded, color: _wine),
                ),
              ),
            ]),
            const SizedBox(height: 14),
            ...profiles.map((p) => _profileCard(p)).toList(),
          ],
        ),
      );
    },
  );

  Widget _profileCard(Map<String, dynamic> p) {
    final name = _text(p['display_name'], 'AMORA member');
    final city = _text(p['city']);
    final country = _text(p['country_name'] ?? p['country_code']);
    final location = [city, country].where((v) => v.isNotEmpty).join(', ');
    final bio = _text(p['bio'], 'Looking to make a meaningful connection.');
    final score = p['compatibility'];
    final photo = _text(p['avatar_url'] ?? p['photo_url'] ?? p['profile_photo_url']);
    final age = p['age'];
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: _wine.withValues(alpha: .09),
          blurRadius: 22, offset: const Offset(0, 8))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          height: 340,
          width: double.infinity,
          child: Stack(fit: StackFit.expand, children: [
            if (photo.isNotEmpty)
              Image.network(photo, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _photoPlaceholder())
            else
              _photoPlaceholder(),
            const DecoratedBox(decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Color(0x22000000), Colors.transparent, Color(0xCC170B13)],
                stops: [0, .45, 1]),
            )),
            Positioned(left: 16, right: 16, bottom: 18, child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (score != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: .94),
                      borderRadius: BorderRadius.circular(30)),
                    child: Text('${(score as num).round()}% compatible',
                      style: const TextStyle(color: _wine, fontSize: 12, fontWeight: FontWeight.w800)),
                  ),
                const SizedBox(height: 9),
                Text('$name${age == null ? '' : ', $age'}',
                  style: const TextStyle(color: Colors.white, fontSize: 27,
                    fontWeight: FontWeight.w800, shadows: [Shadow(color: Colors.black45, blurRadius: 8)])),
                if (location.isNotEmpty)
                  Row(children: [
                    const Icon(Icons.location_on_outlined, color: Colors.white, size: 16),
                    const SizedBox(width: 3),
                    Text(location, style: const TextStyle(color: Colors.white, fontSize: 13,
                      fontWeight: FontWeight.w600)),
                  ]),
              ],
            )),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('A LITTLE ABOUT ME', style: TextStyle(color: _wine, fontSize: 10,
              letterSpacing: 1.6, fontWeight: FontWeight.w800)),
            const SizedBox(height: 7),
            Text(bio, style: const TextStyle(color: _ink, height: 1.45, fontSize: 14)),
            const SizedBox(height: 17),
            Row(children: [
              Expanded(child: OutlinedButton(
                onPressed: busy ? null : () => act(p, like: false),
                style: OutlinedButton.styleFrom(foregroundColor: _wine,
                  side: const BorderSide(color: _wine), minimumSize: const Size(0, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.close_rounded), SizedBox(width: 7), Text('Pass'),
                ]),
              )),
              const SizedBox(width: 12),
              Expanded(child: FilledButton(
                onPressed: busy ? null : () => act(p, like: true),
                style: FilledButton.styleFrom(backgroundColor: _wine,
                  minimumSize: const Size(0, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.favorite_rounded), SizedBox(width: 7), Text('Like'),
                ]),
              )),
            ]),
          ]),
        ),
      ]),
    );
  }

  Widget _photoPlaceholder() => Container(
    color: const Color(0xFFF1DCE6),
    child: const Center(child: Icon(Icons.person_rounded, size: 112, color: _wine)),
  );

  Widget _notice(String title, String message) => Center(
    child: Padding(
      padding: const EdgeInsets.all(30),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 82, height: 82,
          decoration: const BoxDecoration(color: _rose, shape: BoxShape.circle),
          child: const Icon(Icons.favorite_rounded, color: _wine, size: 38)),
        const SizedBox(height: 18),
        Text(title, textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: _ink)),
        const SizedBox(height: 8),
        Text(message, textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.black54, height: 1.4)),
        const SizedBox(height: 18),
        FilledButton.icon(onPressed: refresh, icon: const Icon(Icons.refresh),
          label: const Text('Try again'),
          style: FilledButton.styleFrom(backgroundColor: _wine)),
      ]),
    ),
  );
}
