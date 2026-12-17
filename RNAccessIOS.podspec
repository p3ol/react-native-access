require "json"
require "digest"
require "fileutils"

package = JSON.parse(File.read(File.join(__dir__, "package.json")))
folly_compiler_flags = '-DFOLLY_NO_CONFIG -DFOLLY_MOBILE=1 -DFOLLY_USE_LIBCPP=1 -Wno-comma -Wno-shorten-64-to-32'

# CocoaPods trunk is read-only since 2026-12-02, so AccessIOS is no longer
# published as a pod. The XCFramework is downloaded from the Swift Package
# release (p3ol/access-package-ios) and vendored, so CocoaPods links and embeds
# it in the app whatever the linkage (static or dynamic frameworks).
# Keep url version and checksum in sync with access-package-ios Package.swift.
access_ios_version = "2.12.4"
access_ios_checksum = "60bf36d44e45de65b79859a2c5bade37c8b99a1c41dda502e39b460b4105d496"
access_ios_dir = File.join(__dir__, "ios", "Frameworks")

download_access_ios = lambda do |version, checksum, frameworks_dir|
  xcframework = File.join(frameworks_dir, "AccessIOS.xcframework")
  version_file = File.join(frameworks_dir, ".access-ios-version")

  next if File.directory?(xcframework) &&
    File.exist?(version_file) &&
    File.read(version_file).strip == version

  url = "https://github.com/p3ol/access-package-ios/releases/download/v#{version}/AccessIOS.xcframework.zip"
  zip = File.join(frameworks_dir, "AccessIOS.xcframework.zip")

  Pod::UI.puts "[RNAccessIOS] Downloading AccessIOS #{version} from #{url}"
  FileUtils.mkdir_p(frameworks_dir)
  FileUtils.rm_rf([xcframework, zip, version_file])

  unless system("curl", "-fsSL", "--retry", "3", "-o", zip, url)
    raise "[RNAccessIOS] Unable to download AccessIOS #{version} from #{url}"
  end

  actual_checksum = Digest::SHA256.file(zip).hexdigest
  if actual_checksum != checksum
    FileUtils.rm_f(zip)
    raise "[RNAccessIOS] Checksum mismatch for AccessIOS #{version}: " \
      "expected #{checksum}, got #{actual_checksum}"
  end

  unless system("unzip", "-q", "-o", zip, "-d", frameworks_dir)
    raise "[RNAccessIOS] Unable to unzip #{zip}"
  end

  FileUtils.rm_f(zip)
  File.write(version_file, version)
end

download_access_ios.call(access_ios_version, access_ios_checksum, access_ios_dir)

Pod::Spec.new do |s|
  s.name         = "RNAccessIOS"
  s.version      = package["version"]
  s.summary      = package["description"]
  s.homepage     = package["homepage"]
  s.license      = package["license"]
  s.authors      = package["author"]

  s.platforms    = { :ios => min_ios_version_supported }
  s.source       = { :git => "https://github.com/p3ol/react-native-access.git", :tag => "#{s.version}" }

  # ios/Frameworks (vendored AccessIOS) must stay out of the sources globs
  s.source_files = ["ios/*.{h,m,mm,swift,cpp}", "ios/generated/**/*.{h,m,mm,swift,cpp}"]
  s.private_header_files = ["ios/*.h", "ios/generated/**/*.h"]

  install_modules_dependencies(s)

  s.vendored_frameworks = "ios/Frameworks/AccessIOS.xcframework"
end
