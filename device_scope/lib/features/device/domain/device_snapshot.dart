import 'package:device_scope/core/models/device_value.dart';

final class DeviceSnapshot {
  const DeviceSnapshot({
    required this.capturedAt,
    required this.system,
    required this.display,
    required this.memory,
    required this.storage,
    required this.battery,
    required this.capabilities,
    required this.sensors,
    required this.app,
  });

  factory DeviceSnapshot.fromChannel(Object? raw) {
    final map = stringMap(raw, 'snapshot');
    if (map['schemaVersion'] != 1) {
      throw const DeviceSchemaException('Unsupported snapshot schema.');
    }
    final capturedAtMillis = map['capturedAtMillis'];
    if (capturedAtMillis is! int || capturedAtMillis <= 0) {
      throw const DeviceSchemaException('capturedAtMillis is invalid.');
    }
    final sensorList = map['sensors'];
    if (sensorList is! List) {
      throw const DeviceSchemaException('sensors must be a list.');
    }
    return DeviceSnapshot(
      capturedAt: DateTime.fromMillisecondsSinceEpoch(
        capturedAtMillis,
        isUtc: true,
      ),
      system: SystemInfo.fromMap(map['system']),
      display: DisplayInfo.fromMap(map['display']),
      memory: MemoryInfo.fromMap(map['memory']),
      storage: StorageInfo.fromMap(map['storage']),
      battery: BatteryInfo.fromMap(map['battery']),
      capabilities: CapabilityInfo.fromMap(map['capabilities']),
      sensors: List<SensorInfo>.unmodifiable(
        sensorList.indexed.map(
          (entry) => SensorInfo.fromMap(entry.$2, entry.$1),
        ),
      ),
      app: AppInfo.fromMap(map['app']),
    );
  }

  final DateTime capturedAt;
  final SystemInfo system;
  final DisplayInfo display;
  final MemoryInfo memory;
  final StorageInfo storage;
  final BatteryInfo battery;
  final CapabilityInfo capabilities;
  final List<SensorInfo> sensors;
  final AppInfo app;
}

final class SystemInfo {
  const SystemInfo({
    required this.manufacturer,
    required this.model,
    required this.device,
    required this.androidVersion,
    required this.apiLevel,
    required this.securityPatch,
    required this.buildType,
    required this.buildTags,
    required this.locale,
    required this.timeZone,
    required this.abis64,
    required this.abis32,
  });

  factory SystemInfo.fromMap(Object? raw) {
    final map = stringMap(raw, 'system');
    return SystemInfo(
      manufacturer: _stringValue(map, 'manufacturer', 'system'),
      model: _stringValue(map, 'model', 'system'),
      device: _stringValue(map, 'device', 'system'),
      androidVersion: _stringValue(map, 'androidVersion', 'system'),
      apiLevel: _intValue(map, 'apiLevel', 'system'),
      securityPatch: _stringValue(map, 'securityPatch', 'system'),
      buildType: _stringValue(map, 'buildType', 'system'),
      buildTags: _stringValue(map, 'buildTags', 'system'),
      locale: _stringValue(map, 'locale', 'system'),
      timeZone: _stringValue(map, 'timeZone', 'system'),
      abis64: _stringListValue(map, 'abis64', 'system'),
      abis32: _stringListValue(map, 'abis32', 'system'),
    );
  }

  final DeviceValue<String> manufacturer;
  final DeviceValue<String> model;
  final DeviceValue<String> device;
  final DeviceValue<String> androidVersion;
  final DeviceValue<int> apiLevel;
  final DeviceValue<String> securityPatch;
  final DeviceValue<String> buildType;
  final DeviceValue<String> buildTags;
  final DeviceValue<String> locale;
  final DeviceValue<String> timeZone;
  final DeviceValue<List<String>> abis64;
  final DeviceValue<List<String>> abis32;
}

final class DisplayInfo {
  const DisplayInfo({
    required this.physicalWidthPixels,
    required this.physicalHeightPixels,
    required this.windowWidthPixels,
    required this.windowHeightPixels,
    required this.windowWidthDp,
    required this.windowHeightDp,
    required this.density,
    required this.densityDpi,
    required this.refreshRates,
    required this.fontScale,
    required this.orientation,
  });

  factory DisplayInfo.fromMap(Object? raw) {
    final map = stringMap(raw, 'display');
    return DisplayInfo(
      physicalWidthPixels: _intValue(map, 'physicalWidthPixels', 'display'),
      physicalHeightPixels: _intValue(map, 'physicalHeightPixels', 'display'),
      windowWidthPixels: _intValue(map, 'windowWidthPixels', 'display'),
      windowHeightPixels: _intValue(map, 'windowHeightPixels', 'display'),
      windowWidthDp: _doubleValue(map, 'windowWidthDp', 'display'),
      windowHeightDp: _doubleValue(map, 'windowHeightDp', 'display'),
      density: _doubleValue(map, 'density', 'display'),
      densityDpi: _intValue(map, 'densityDpi', 'display'),
      refreshRates: _doubleListValue(map, 'refreshRates', 'display'),
      fontScale: _doubleValue(map, 'fontScale', 'display'),
      orientation: _stringValue(map, 'orientation', 'display'),
    );
  }

  final DeviceValue<int> physicalWidthPixels;
  final DeviceValue<int> physicalHeightPixels;
  final DeviceValue<int> windowWidthPixels;
  final DeviceValue<int> windowHeightPixels;
  final DeviceValue<double> windowWidthDp;
  final DeviceValue<double> windowHeightDp;
  final DeviceValue<double> density;
  final DeviceValue<int> densityDpi;
  final DeviceValue<List<double>> refreshRates;
  final DeviceValue<double> fontScale;
  final DeviceValue<String> orientation;
}

final class MemoryInfo {
  const MemoryInfo({
    required this.totalBytes,
    required this.availableBytes,
    required this.lowMemory,
  });

  factory MemoryInfo.fromMap(Object? raw) {
    final map = stringMap(raw, 'memory');
    return MemoryInfo(
      totalBytes: _intValue(map, 'totalBytes', 'memory'),
      availableBytes: _intValue(map, 'availableBytes', 'memory'),
      lowMemory: _boolValue(map, 'lowMemory', 'memory'),
    );
  }

  final DeviceValue<int> totalBytes;
  final DeviceValue<int> availableBytes;
  final DeviceValue<bool> lowMemory;
}

final class StorageInfo {
  const StorageInfo({
    required this.totalBytes,
    required this.availableBytes,
    required this.scope,
  });

  factory StorageInfo.fromMap(Object? raw) {
    final map = stringMap(raw, 'storage');
    return StorageInfo(
      totalBytes: _intValue(map, 'totalBytes', 'storage'),
      availableBytes: _intValue(map, 'availableBytes', 'storage'),
      scope: _stringValue(map, 'scope', 'storage'),
    );
  }

  final DeviceValue<int> totalBytes;
  final DeviceValue<int> availableBytes;
  final DeviceValue<String> scope;
}

final class BatteryInfo {
  const BatteryInfo({
    required this.levelPercent,
    required this.status,
    required this.thermalStatus,
  });

  factory BatteryInfo.fromMap(Object? raw) {
    final map = stringMap(raw, 'battery');
    return BatteryInfo(
      levelPercent: _doubleValue(map, 'levelPercent', 'battery'),
      status: _stringValue(map, 'status', 'battery'),
      thermalStatus: _stringValue(map, 'thermalStatus', 'battery'),
    );
  }

  final DeviceValue<double> levelPercent;
  final DeviceValue<String> status;
  final DeviceValue<String> thermalStatus;
}

final class CapabilityInfo {
  const CapabilityInfo({
    required this.camera,
    required this.bluetooth,
    required this.bluetoothLe,
    required this.nfc,
    required this.gps,
  });

  factory CapabilityInfo.fromMap(Object? raw) {
    final map = stringMap(raw, 'capabilities');
    return CapabilityInfo(
      camera: _boolValue(map, 'camera', 'capabilities'),
      bluetooth: _boolValue(map, 'bluetooth', 'capabilities'),
      bluetoothLe: _boolValue(map, 'bluetoothLe', 'capabilities'),
      nfc: _boolValue(map, 'nfc', 'capabilities'),
      gps: _boolValue(map, 'gps', 'capabilities'),
    );
  }

  final DeviceValue<bool> camera;
  final DeviceValue<bool> bluetooth;
  final DeviceValue<bool> bluetoothLe;
  final DeviceValue<bool> nfc;
  final DeviceValue<bool> gps;
}

final class SensorInfo {
  const SensorInfo({
    required this.name,
    required this.type,
    required this.vendor,
    required this.version,
    required this.maximumRange,
    required this.resolution,
    required this.powerMilliamp,
  });

  factory SensorInfo.fromMap(Object? raw, int index) {
    final map = stringMap(raw, 'sensors[$index]');
    final name = map['name'];
    final type = map['type'];
    final vendor = map['vendor'];
    final version = map['version'];
    final maximumRange = map['maximumRange'];
    final resolution = map['resolution'];
    final powerMilliamp = map['powerMilliamp'];
    if (name is! String ||
        type is! String ||
        vendor is! String ||
        version is! int ||
        maximumRange is! num ||
        resolution is! num ||
        powerMilliamp is! num) {
      throw DeviceSchemaException('sensors[$index] is malformed.');
    }
    return SensorInfo(
      name: name,
      type: type,
      vendor: vendor,
      version: version,
      maximumRange: maximumRange.toDouble(),
      resolution: resolution.toDouble(),
      powerMilliamp: powerMilliamp.toDouble(),
    );
  }

  final String name;
  final String type;
  final String vendor;
  final int version;
  final double maximumRange;
  final double resolution;
  final double powerMilliamp;
}

final class AppInfo {
  const AppInfo({
    required this.name,
    required this.packageName,
    required this.versionName,
    required this.versionCode,
    required this.targetSdk,
    required this.firstInstallMillis,
    required this.lastUpdateMillis,
    required this.debug,
  });

  factory AppInfo.fromMap(Object? raw) {
    final map = stringMap(raw, 'app');
    return AppInfo(
      name: _stringValue(map, 'name', 'app'),
      packageName: _stringValue(map, 'packageName', 'app'),
      versionName: _stringValue(map, 'versionName', 'app'),
      versionCode: _intValue(map, 'versionCode', 'app'),
      targetSdk: _intValue(map, 'targetSdk', 'app'),
      firstInstallMillis: _intValue(map, 'firstInstallMillis', 'app'),
      lastUpdateMillis: _intValue(map, 'lastUpdateMillis', 'app'),
      debug: _boolValue(map, 'debug', 'app'),
    );
  }

  final DeviceValue<String> name;
  final DeviceValue<String> packageName;
  final DeviceValue<String> versionName;
  final DeviceValue<int> versionCode;
  final DeviceValue<int> targetSdk;
  final DeviceValue<int> firstInstallMillis;
  final DeviceValue<int> lastUpdateMillis;
  final DeviceValue<bool> debug;
}

DeviceValue<String> _stringValue(
  Map<String, Object?> map,
  String key,
  String parent,
) => DeviceValue.decode(map[key], decodeString, '$parent.$key');

DeviceValue<int> _intValue(
  Map<String, Object?> map,
  String key,
  String parent,
) => DeviceValue.decode(map[key], decodeInt, '$parent.$key');

DeviceValue<double> _doubleValue(
  Map<String, Object?> map,
  String key,
  String parent,
) => DeviceValue.decode(map[key], decodeDouble, '$parent.$key');

DeviceValue<bool> _boolValue(
  Map<String, Object?> map,
  String key,
  String parent,
) => DeviceValue.decode(map[key], decodeBool, '$parent.$key');

DeviceValue<List<String>> _stringListValue(
  Map<String, Object?> map,
  String key,
  String parent,
) => DeviceValue.decode(map[key], decodeStringList, '$parent.$key');

DeviceValue<List<double>> _doubleListValue(
  Map<String, Object?> map,
  String key,
  String parent,
) => DeviceValue.decode(map[key], decodeDoubleList, '$parent.$key');
