import 'package:device_scope/core/models/device_value.dart';
import 'package:device_scope/features/device/domain/device_snapshot.dart';

final class ReportSections {
  const ReportSections({
    this.system = true,
    this.display = true,
    this.resources = true,
    this.battery = true,
    this.capabilities = true,
  });

  final bool system;
  final bool display;
  final bool resources;
  final bool battery;
  final bool capabilities;

  ReportSections copyWith({
    bool? system,
    bool? display,
    bool? resources,
    bool? battery,
    bool? capabilities,
  }) => ReportSections(
    system: system ?? this.system,
    display: display ?? this.display,
    resources: resources ?? this.resources,
    battery: battery ?? this.battery,
    capabilities: capabilities ?? this.capabilities,
  );
}

final class DiagnosticReportFormatter {
  const DiagnosticReportFormatter();

  String format(
    DeviceSnapshot snapshot, {
    ReportSections sections = const ReportSections(),
  }) {
    final lines = <String>['# DeviceScope Diagnostic Report', ''];

    if (sections.system) {
      final model = _joinAvailable([
        snapshot.system.manufacturer,
        snapshot.system.model,
        snapshot.system.device,
      ]);
      lines
        ..add('## System')
        ..add('Device: $model')
        ..add(
          'Android: ${_value(snapshot.system.androidVersion)} '
          '(API ${_value(snapshot.system.apiLevel)})',
        )
        ..add('Security patch: ${_value(snapshot.system.securityPatch)}')
        ..add('64-bit ABIs: ${_list(snapshot.system.abis64)}')
        ..add('32-bit ABIs: ${_list(snapshot.system.abis32)}')
        ..add('Locale: ${_value(snapshot.system.locale)}')
        ..add('Time zone: ${_value(snapshot.system.timeZone)}')
        ..add('');
    }

    lines
      ..add('## App')
      ..add(
        'Version: ${_value(snapshot.app.versionName)} '
        '(${_value(snapshot.app.versionCode)})',
      )
      ..add('Target SDK: ${_value(snapshot.app.targetSdk)}')
      ..add('Build: ${_bool(snapshot.app.debug, yes: 'Debug', no: 'Release')}')
      ..add('');

    if (sections.display) {
      lines
        ..add('## Display')
        ..add(
          'Physical pixels: ${_value(snapshot.display.physicalWidthPixels)} × '
          '${_value(snapshot.display.physicalHeightPixels)}',
        )
        ..add(
          'App window: ${_value(snapshot.display.windowWidthPixels)} × '
          '${_value(snapshot.display.windowHeightPixels)} px',
        )
        ..add('Density: ${_number(snapshot.display.density, 2)}')
        ..add('Refresh rates: ${_rates(snapshot.display.refreshRates)}')
        ..add('Font scale: ${_number(snapshot.display.fontScale, 2)}')
        ..add('');
    }

    if (sections.resources) {
      lines
        ..add('## Memory & Storage')
        ..add('RAM total: ${_bytes(snapshot.memory.totalBytes)}')
        ..add(
          'RAM available (snapshot): ${_bytes(snapshot.memory.availableBytes)}',
        )
        ..add('Low-memory state: ${_bool(snapshot.memory.lowMemory)}')
        ..add('Storage scope: ${_value(snapshot.storage.scope)}')
        ..add('Storage total: ${_bytes(snapshot.storage.totalBytes)}')
        ..add('Storage available: ${_bytes(snapshot.storage.availableBytes)}')
        ..add('');
    }

    if (sections.battery) {
      lines
        ..add('## Battery & Thermal')
        ..add('Battery: ${_percent(snapshot.battery.levelPercent)}')
        ..add('State: ${_value(snapshot.battery.status)}')
        ..add('Thermal status: ${_value(snapshot.battery.thermalStatus)}')
        ..add('');
    }

    if (sections.capabilities) {
      lines
        ..add('## Capabilities')
        ..add('Camera: ${_presence(snapshot.capabilities.camera)}')
        ..add('Bluetooth: ${_presence(snapshot.capabilities.bluetooth)}')
        ..add('Bluetooth LE: ${_presence(snapshot.capabilities.bluetoothLe)}')
        ..add('NFC: ${_presence(snapshot.capabilities.nfc)}')
        ..add('GPS hardware: ${_presence(snapshot.capabilities.gps)}')
        ..add('Sensors exposed by Android: ${snapshot.sensors.length}')
        ..add('');
    }

    lines
      ..add('## Privacy exclusions')
      ..add(
        'Persistent identifiers, account data, network identifiers, location '
        'data, and installed-app inventory are excluded.',
      )
      ..add('Generated locally. Sharing is user initiated.');

    return lines.join('\n');
  }

  String _joinAvailable(List<DeviceValue<String>> values) {
    final available = values
        .where((value) => value.isAvailable)
        .map((value) => value.value!)
        .where((value) => value.isNotEmpty)
        .toList();
    return available.isEmpty ? 'Unavailable' : available.join(' · ');
  }

  String _value<T>(DeviceValue<T> value) => switch (value.availability) {
    ValueAvailability.available => value.value.toString(),
    ValueAvailability.unavailable => 'Unavailable',
    ValueAvailability.unsupported => 'Unsupported',
  };

  String _list(DeviceValue<List<String>> value) => value.isAvailable
      ? (value.value!.isEmpty ? 'None reported' : value.value!.join(', '))
      : _value(value);

  String _number(DeviceValue<double> value, int decimals) => value.isAvailable
      ? value.value!.toStringAsFixed(decimals)
      : _value(value);

  String _rates(DeviceValue<List<double>> value) => value.isAvailable
      ? (value.value!.isEmpty
            ? 'None reported'
            : value.value!
                  .map((rate) => '${rate.toStringAsFixed(1)} Hz')
                  .join(', '))
      : _value(value);

  String _percent(DeviceValue<double> value) =>
      value.isAvailable ? '${value.value!.round()}%' : _value(value);

  String _bool(
    DeviceValue<bool> value, {
    String yes = 'Yes',
    String no = 'No',
  }) => value.isAvailable ? (value.value! ? yes : no) : _value(value);

  String _presence(DeviceValue<bool> value) =>
      _bool(value, yes: 'Present', no: 'Not reported');

  String _bytes(DeviceValue<int> value) {
    if (!value.isAvailable) return _value(value);
    final bytes = value.value!;
    const units = ['B', 'KiB', 'MiB', 'GiB', 'TiB'];
    var size = bytes.toDouble();
    var unit = 0;
    while (size >= 1024 && unit < units.length - 1) {
      size /= 1024;
      unit++;
    }
    return '${size.toStringAsFixed(unit == 0 ? 0 : 1)} ${units[unit]}';
  }
}
