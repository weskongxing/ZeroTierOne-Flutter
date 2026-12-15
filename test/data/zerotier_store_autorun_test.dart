import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zerotier_one_flutter/data/models.dart';
import 'package:zerotier_one_flutter/data/zerotier_store.dart';

void main() {
  late Directory tempDir;
  late ZeroTierStore store;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('zt_flutter_store_test_');
    store = ZeroTierStore(dataDir: tempDir);
    await store.load();
  });

  tearDown(() async {
    await store.dispose();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('auto-run priority: default > lastConnected > first', () async {
    const netA = '8056c2e21c000001';
    const netB = '8056c2e21c000002';
    const netC = '8056c2e21c000003';

    expect(ZeroTierStore.resolveAutoRunTargetNetwork(store.currentState), isNull);

    await store.upsertNetwork(const NetworkRecord(networkIdHex: netA, name: 'A'));
    await store.upsertNetwork(const NetworkRecord(networkIdHex: netB, name: 'B'));
    await store.upsertNetwork(const NetworkRecord(networkIdHex: netC, name: 'C'));

    // 1. No default and none connected -> first network
    expect(ZeroTierStore.resolveAutoRunTargetNetwork(store.currentState)?.networkIdHex, netA);

    // 2. Mark B connected -> falls back to last connected (B)
    await store.markNetworkConnected(netB, timestampMs: 1000);
    expect(ZeroTierStore.resolveAutoRunTargetNetwork(store.currentState)?.networkIdHex, netB);

    // 3. Pin C as explicit default -> overrides last connected (B)
    await store.updateDesktopSettings(
      (d) => d.copyWith(defaultAutoRunNetworkIdHex: netC),
    );
    expect(ZeroTierStore.resolveAutoRunTargetNetwork(store.currentState)?.networkIdHex, netC);

    // 4. Deleting pinned default C clears default and falls back to last connected (B)
    await store.deleteNetwork(netC);
    expect(
      store.currentState.settings.desktop.defaultAutoRunNetworkIdHex,
      isNull,
    );
    expect(ZeroTierStore.resolveAutoRunTargetNetwork(store.currentState)?.networkIdHex, netB);
  });

  test('deleting a network removes only its own cached configuration', () async {
    const id = '0123456789abcdef';
    await store.upsertNetwork(const NetworkRecord(networkIdHex: id, name: 'Lab'));
    final dir = await Directory('${tempDir.path}/networks.d').create();
    final cached = await File('${dir.path}/$id.conf').writeAsString('test');
    final other = await File('${dir.path}/other.conf').writeAsString('keep');
    await store.deleteNetwork(id.toUpperCase());
    expect(await cached.exists(), isFalse);
    expect(await other.exists(), isTrue);
  });

  test('persists and reloads state cleanly from zt_flutter_state.json', () async {
    await store.upsertNetwork(
      const NetworkRecord(
        networkIdHex: '8056c2e21c000001',
        name: 'Office LAN',
        routeViaZeroTier: true,
        dnsMode: DnsMode.networkDns,
      ),
    );
    await store.updateAppearance(
      (a) => a.copyWith(
        liquidGlassMode: LiquidGlassMode.ultra,
        floatingNavigationBar: false,
      ),
    );

    final reloaded = ZeroTierStore(dataDir: tempDir);
    await reloaded.load();
    expect(reloaded.currentState.networks.length, 1);
    expect(reloaded.currentState.networks.first.name, 'Office LAN');
    expect(reloaded.currentState.networks.first.routeViaZeroTier, isTrue);
    expect(
      reloaded.currentState.settings.appearance.liquidGlassMode,
      LiquidGlassMode.ultra,
    );
    expect(
      reloaded.currentState.settings.appearance.floatingNavigationBar,
      isFalse,
    );
    await reloaded.dispose();
  });
}
