import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

/// Modeled after `Frpc-WinUI/src/App/CoreJob.cs`.
///
/// Creates a non-inheritable Windows Job Object configured with
/// `JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE (0x2000)`. Assigning subordinate
/// `zerotier-core.exe` processes to this Job guarantees the Windows kernel
/// terminates them immediately whenever the GUI exits normally OR is
/// force-killed via Task Manager / `Stop-Process -Force`.
class WindowsCoreJob {
  WindowsCoreJob._(this._jobHandle);

  static const int _jobObjectExtendedLimitInformation = 9;
  static const int _jobObjectLimitKillOnJobClose = 0x00002000;
  static const int _processSetQuota = 0x0100;
  static const int _processTerminate = 0x0001;

  int _jobHandle;

  static DynamicLibrary? _kernel32;

  static DynamicLibrary get _lib =>
      _kernel32 ??= DynamicLibrary.open('kernel32.dll');

  static WindowsCoreJob? create() {
    if (!Platform.isWindows) return null;
    try {
      final createJobObject = _lib.lookupFunction<
          IntPtr Function(Pointer<Void>, Pointer<Utf16>),
          int Function(Pointer<Void>, Pointer<Utf16>)>('CreateJobObjectW');
      final setInfo = _lib.lookupFunction<
          Int32 Function(IntPtr, Int32, Pointer<Void>, Uint32),
          int Function(int, int, Pointer<Void>, int)>(
        'SetInformationJobObject',
      );
      final closeHandle = _lib.lookupFunction<Int32 Function(IntPtr),
          int Function(int)>('CloseHandle');

      final handle = createJobObject(nullptr, nullptr);
      if (handle == 0) return null;

      // JOBOBJECT_EXTENDED_LIMIT_INFORMATION is 144 bytes on 64-bit Windows,
      // 112 bytes on 32-bit Windows.
      // BasicLimitInformation.LimitFlags sits at byte offset 16 (DWORD).
      final is64Bit = sizeOf<IntPtr>() == 8;
      final structSize = is64Bit ? 144 : 112;
      final buf = calloc<Uint8>(structSize);
      try {
        (buf.cast<Uint32>() + 4).value = _jobObjectLimitKillOnJobClose;
        final ok = setInfo(
          handle,
          _jobObjectExtendedLimitInformation,
          buf.cast<Void>(),
          structSize,
        );
        if (ok == 0) {
          closeHandle(handle);
          return null;
        }
      } finally {
        calloc.free(buf);
      }

      return WindowsCoreJob._(handle);
    } catch (_) {
      return null;
    }
  }

  bool assignProcessId(int pid) {
    if (!Platform.isWindows || _jobHandle == 0 || pid <= 0) return false;
    try {
      final openProcess = _lib.lookupFunction<
          IntPtr Function(Uint32, Int32, Uint32),
          int Function(int, int, int)>('OpenProcess');
      final assign = _lib.lookupFunction<Int32 Function(IntPtr, IntPtr),
          int Function(int, int)>('AssignProcessToJobObject');
      final closeHandle = _lib.lookupFunction<Int32 Function(IntPtr),
          int Function(int)>('CloseHandle');

      final proc = openProcess(_processSetQuota | _processTerminate, 0, pid);
      if (proc == 0) return false;
      try {
        return assign(_jobHandle, proc) != 0;
      } finally {
        closeHandle(proc);
      }
    } catch (_) {
      return false;
    }
  }

  void close() {
    if (!Platform.isWindows || _jobHandle == 0) return;
    try {
      final closeHandle = _lib.lookupFunction<Int32 Function(IntPtr),
          int Function(int)>('CloseHandle');
      closeHandle(_jobHandle);
    } catch (_) {
      // Ignore cleanup errors on exit.
    }
    _jobHandle = 0;
  }
}
