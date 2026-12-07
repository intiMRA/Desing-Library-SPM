#!/usr/bin/env ruby
# Generates SnapshotHost.xcodeproj: a minimal host app plus a hosted test target, so snapshot
# tests can use `drawHierarchyInKeyWindow` (needed to capture iOS 26 glass). Re-run after adding
# or removing files instead of editing project.pbxproj by hand. Needs the `xcodeproj` gem >= 1.27.
require 'xcodeproj'
require 'fileutils'

DIR = __dir__
PROJECT_PATH = File.join(DIR, 'SnapshotHost.xcodeproj')
DEPLOYMENT_TARGET = '16.0'
OBJECT_VERSION = 77
SNAPSHOT_TESTING_URL = 'https://github.com/pointfreeco/swift-snapshot-testing'
SNAPSHOT_TESTING_MIN = '1.19.6'

RESOLVED_PATH = File.join(PROJECT_PATH, 'project.xcworkspace/xcshareddata/swiftpm/Package.resolved')

pinned_versions = File.exist?(RESOLVED_PATH) ? File.read(RESOLVED_PATH) : nil
FileUtils.rm_rf(PROJECT_PATH)
project = Xcodeproj::Project.new(PROJECT_PATH, false, OBJECT_VERSION)

app = project.new_target(:application, 'SnapshotHost', :ios, DEPLOYMENT_TARGET)
tests = project.new_target(:unit_test_bundle, 'SnapshotTests', :ios, DEPLOYMENT_TARGET)
tests.add_dependency(app)

common = {
  'SWIFT_VERSION' => '5.0',
  'GENERATE_INFOPLIST_FILE' => 'YES',
  'CODE_SIGN_IDENTITY' => '-',
  'CODE_SIGN_STYLE' => 'Automatic',
  'TARGETED_DEVICE_FAMILY' => '1,2'
}
app.build_configurations.each do |config|
  config.build_settings.merge!(common)
  config.build_settings['PRODUCT_BUNDLE_IDENTIFIER'] = 'nz.co.intialbuquerque.DesignLibrarySnapshotHost'
  config.build_settings['INFOPLIST_KEY_UILaunchScreen_Generation'] = 'YES'
end
tests.build_configurations.each do |config|
  config.build_settings.merge!(common)
  config.build_settings['PRODUCT_BUNDLE_IDENTIFIER'] = 'nz.co.intialbuquerque.DesignLibrarySnapshotTests'
  config.build_settings['TEST_HOST'] = '$(BUILT_PRODUCTS_DIR)/SnapshotHost.app/SnapshotHost'
  config.build_settings['BUNDLE_LOADER'] = '$(TEST_HOST)'
end

def add_sources(project, target, folder)
  group = project.main_group.new_group(folder, folder)
  Dir.glob(File.join(DIR, folder, '*.swift')).sort.each do |path|
    target.add_file_references([group.new_reference(File.basename(path))])
  end
end
add_sources(project, app, 'SnapshotHostApp')
add_sources(project, tests, 'SnapshotTests')

library = project.new(Xcodeproj::Project::Object::XCLocalSwiftPackageReference)
library.relative_path = '..'
snapshot_testing = project.new(Xcodeproj::Project::Object::XCRemoteSwiftPackageReference)
snapshot_testing.repositoryURL = SNAPSHOT_TESTING_URL
snapshot_testing.requirement = { 'kind' => 'upToNextMajorVersion', 'minimumVersion' => SNAPSHOT_TESTING_MIN }
project.root_object.package_references << library << snapshot_testing

[[library, 'DesignLibrary'], [snapshot_testing, 'SnapshotTesting']].each do |package, product_name|
  product = project.new(Xcodeproj::Project::Object::XCSwiftPackageProductDependency)
  product.package = package
  product.product_name = product_name
  tests.package_product_dependencies << product
  build_file = project.new(Xcodeproj::Project::Object::PBXBuildFile)
  build_file.product_ref = product
  tests.frameworks_build_phase.files << build_file
end

project.save

scheme = Xcodeproj::XCScheme.new
scheme.configure_with_targets(app, tests)
scheme.save_as(PROJECT_PATH, 'SnapshotHost', true)

if pinned_versions
  FileUtils.mkdir_p(File.dirname(RESOLVED_PATH))
  File.write(RESOLVED_PATH, pinned_versions)
end
