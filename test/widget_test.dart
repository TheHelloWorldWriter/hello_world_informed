// This file is part of Hello World Informed
// https://www.thehelloworldwriter.com/helloworldinformed/
//
// Copyright 2020-2026 The Hello World Writer
// Licensed under the MIT license. See LICENSE file in the project root for details.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:hello_world_informed/common/strings.dart' as strings;
import 'package:hello_world_informed/data/info_bits.dart';
import 'package:hello_world_informed/main.dart';
import 'package:hello_world_informed/screens/info_bit_list_screen.dart';
import 'package:hello_world_informed/widgets/info_bit_view.dart';

/// The method channel the device_info_plus plugin reads the device data from.
const MethodChannel _deviceInfoChannel = MethodChannel('dev.fluttercommunity.plus/device_info');

/// Fake Android device data, standing in for the real device in widget tests.
///
/// Every field the plugin reads must be present, because a missing non-nullable value throws.
const Map<String, Object?> _fakeAndroidDeviceInfo = <String, Object?>{
  'version': <String, Object?>{
    'baseOS': '',
    'codename': 'REL',
    'incremental': '12345',
    'previewSdkInt': null,
    'release': '16',
    'sdkInt': 36,
    'securityPatch': '2026-12-01',
  },
  'board': 'goldfish_x86_64',
  'bootloader': 'unknown',
  'brand': 'google',
  'device': 'emu64x',
  'display': 'TEST.123',
  'fingerprint': 'google/sdk/emu64x:16/TEST.123/12345:user/release-keys',
  'hardware': 'ranchu',
  'host': 'test-host',
  'id': 'TEST.123',
  'manufacturer': 'Google',
  'model': 'sdk_gphone64_x86_64',
  'product': 'sdk_gphone64_x86_64',
  'name': 'sdk_gphone64_x86_64',
  'supported32BitAbis': <String>[],
  'supported64BitAbis': <String>['x86_64'],
  'supportedAbis': <String>['x86_64'],
  'tags': 'release-keys',
  'time': 0,
  'type': 'user',
  'isPhysicalDevice': false,
  'freeDiskSize': 0,
  'totalDiskSize': 0,
  'systemFeatures': <String>['android.hardware.touchscreen'],
  'isLowRamDevice': false,
  'physicalRamSize': 0,
  'availableRamSize': 0,
};

/// Builds the app and waits until the device data has loaded into the home screen.
Future<void> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(const HelloWorldInformedApp());
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    // The info bits live in a global list that each app start appends to.
    infoBits.clear();

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      _deviceInfoChannel,
      (MethodCall call) async => _fakeAndroidDeviceInfo,
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      _deviceInfoChannel,
      null,
    );
  });

  testWidgets('Home screen shows an info bit once the device data loads', (tester) async {
    await _pumpApp(tester);

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(InfoBitView), findsOneWidget);
  });

  testWidgets('Shuffle button keeps showing an info bit', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.byTooltip(strings.homeFabTooltip));
    await tester.pump();

    expect(find.byType(InfoBitView), findsOneWidget);
  });

  testWidgets('Choosing an info bit in the list shows it on the home screen', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.byTooltip(strings.homeListTooltip));
    await tester.pumpAndSettle();
    expect(find.byType(InfoBitListScreen), findsOneWidget);

    // The list starts with the board info bit, the first one the app builds.
    await tester.tap(find.text('board'));
    await tester.pumpAndSettle();

    expect(find.byType(InfoBitListScreen), findsNothing);
    expect(find.text('board'), findsOneWidget);
  });
}
