import 'dart:io';

import 'package:path/path.dart' as p;

/// Cross-platform desktop autostart registration:
/// - Windows: `HKCU\Software\Microsoft\Windows\CurrentVersion\Run`
/// - macOS: `~/Library/LaunchAgents/com.zerotier.one.flutter.plist`
/// - Linux: `~/.config/autostart/zerotier-one-flutter.desktop`
class DesktopAutostart {
  static const _winRunKey =
      r'HKCU\Software\Microsoft\Windows\CurrentVersion\Run';
  static const _winValueName = 'ZeroTierOneFlutter';

  static Future<bool> isEnabled() async {
    if (Platform.isWindows) {
      try {
        final res = await Process.run('reg', [
          'query',
          _winRunKey,
          '/v',
          _winValueName,
        ]);
        return res.exitCode == 0;
      } catch (_) {
        return false;
      }
    }
    if (Platform.isMacOS) {
      return File(_macPlistPath()).exists();
    }
    if (Platform.isLinux) {
      return File(_linuxDesktopPath()).exists();
    }
    return false;
  }

  static Future<bool> setEnabled(bool enabled) async {
    if (Platform.isWindows) {
      try {
        if (enabled) {
          final exe = Platform.resolvedExecutable;
          final cmd = '"$exe" --autostart';
          final res = await Process.run('reg', [
            'add',
            _winRunKey,
            '/v',
            _winValueName,
            '/t',
            'REG_SZ',
            '/d',
            cmd,
            '/f',
          ]);
          return res.exitCode == 0;
        } else {
          final res = await Process.run('reg', [
            'delete',
            _winRunKey,
            '/v',
            _winValueName,
            '/f',
          ]);
          // Exit code 1 when key does not exist is still effectively disabled.
          return res.exitCode == 0 || !(await isEnabled());
        }
      } catch (_) {
        return false;
      }
    }

    if (Platform.isMacOS) {
      if ((Platform.environment['HOME'] ?? '').isEmpty) return false;
      try {
        final file = File(_macPlistPath());
        if (!enabled) {
          if (await file.exists()) await file.delete();
          return true;
        }
        final exe = Platform.resolvedExecutable
            .replaceAll('&', '&amp;')
            .replaceAll('<', '&lt;')
            .replaceAll('>', '&gt;');
        await file.parent.create(recursive: true);
        await file.writeAsString('''<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>com.zerotier.one.flutter</string>
  <key>ProgramArguments</key>
  <array>
    <string>$exe</string>
    <string>--autostart</string>
  </array>
  <key>RunAtLoad</key>
  <true/>
</dict>
</plist>
''');
        return true;
      } on FileSystemException {
        return false;
      }
    }

    if (Platform.isLinux) {
      final file = File(_linuxDesktopPath());
      if (!enabled) {
        if (await file.exists()) await file.delete();
        return true;
      }
      final exe = Platform.resolvedExecutable;
      await file.parent.create(recursive: true);
      await file.writeAsString('''[Desktop Entry]
Type=Application
Name=ZeroTier One
Comment=ZeroTier One Flutter Client
Exec="$exe" --autostart
Terminal=false
X-GNOME-Autostart-enabled=true
''');
      return true;
    }

    return false;
  }

  static String _macPlistPath() {
    final home = Platform.environment['HOME'] ?? '';
    return p.join(
      home,
      'Library',
      'LaunchAgents',
      'com.zerotier.one.flutter.plist',
    );
  }

  static String _linuxDesktopPath() {
    final configHome =
        Platform.environment['XDG_CONFIG_HOME'] ??
        p.join(Platform.environment['HOME'] ?? '', '.config');
    return p.join(configHome, 'autostart', 'zerotier-one-flutter.desktop');
  }
}
