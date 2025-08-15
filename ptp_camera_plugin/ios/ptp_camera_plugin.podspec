#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint ptp_camera_plugin.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'ptp_camera_plugin'
  s.version          = '0.0.1'
  s.summary          = 'A Flutter plugin for remote control and image transfer of DSLR cameras via PTP protocol.'
  s.description      = <<-DESC
A Flutter plugin for remote control and image transfer of DSLR cameras via PTP protocol.
This plugin supports both USB and WiFi connections to Sony cameras using the PTP 2 protocol.
It provides live view streaming, remote capture, and camera property control.
                       DESC
  s.homepage         = 'https://github.com/example/ptp_camera_plugin'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Your Company' => 'email@example.com' }
  s.source           = { :path => '.' }
  s.source_files = 'Classes/**/*.swift'
  s.dependency 'Flutter'
  s.platform = :ios, '18.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'

  # Add required frameworks for real PTP implementation
  s.frameworks = 'ExternalAccessory', 'Network', 'CoreMedia'

  # If your plugin requires a privacy manifest, for example if it uses any
  # required reason APIs, update the PrivacyInfo.xcprivacy file to describe your
  # plugin's privacy impact, and then uncomment this line. For more information,
  # see https://developer.apple.com/documentation/bundleresources/privacy_manifest_files
  # s.resource_bundles = {'ptp_camera_plugin_privacy' => ['Resources/PrivacyInfo.xcprivacy']}
end
