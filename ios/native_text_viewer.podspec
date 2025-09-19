#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint native_text_viewer.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'native_text_viewer'
  s.version          = '1.0.0'
  s.summary          = 'Flutter plugin for iOS native text selection using Live Text'
  s.description      = <<-DESC
A Flutter plugin for iOS that displays images with native text selection using Live Text API (iOS 15+).
Supports iOS 12+ with graceful fallback for older versions.
                       DESC
  s.homepage         = 'http://example.com'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Your Company' => 'email@example.com' }
  s.source           = { :path => '.' }
  s.source_files = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '12.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'

  # If your plugin requires a privacy manifest, for example if it uses any
  # required reason APIs, update the PrivacyInfo.xcprivacy file to describe your
  # plugin's privacy impact, and then uncomment this line. For more information,
  # see https://developer.apple.com/documentation/bundleresources/privacy_manifest_files
  # s.resource_bundles = {'native_text_viewer_privacy' => ['Resources/PrivacyInfo.xcprivacy']}
end
