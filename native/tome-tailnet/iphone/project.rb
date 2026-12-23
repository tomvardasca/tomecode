require 'xcodeproj'
require 'fileutils'
require 'json'
Dir.chdir(__dir__)
out='Build'
FileUtils.mkdir_p(out)
FileUtils.cp('App/Tomecode.swift',out)
Dir.chdir(out)
project = Xcodeproj::Project.new('Tomecode.xcodeproj')
target = project.new_target(:application, 'Tomecode', :ios, '18.0')
target.add_file_references([project.main_group.new_file("Tomecode.swift")])
%w[AppIcon.appiconset Brand.imageset].each do |asset|
 dir="Assets.xcassets/#{asset}"
 FileUtils.mkdir_p(dir)
 FileUtils.cp('../../../../assets/nightly/nightly-ios-1024.png',"#{dir}/Brand.png")
 item={filename:'Brand.png',idiom:'universal'}
 item.merge!(asset.start_with?("AppIcon") ? {size:"1024x1024",platform:"ios"} : {scale:"1x"})
 File.write("#{dir}/Contents.json",JSON.generate({images:[item],info:{author:"xcode",version:1}}))
end
target.resources_build_phase.add_file_reference(project.main_group.new_file('Assets.xcassets'))
target.build_configurations.each do |config|
 config.build_settings.merge!({'PRODUCT_BUNDLE_IDENTIFIER'=>'com.tomvardasca.tomecode','PRODUCT_NAME'=>'Tomecode','SWIFT_VERSION'=>'5.0','GENERATE_INFOPLIST_FILE'=>'YES','CURRENT_PROJECT_VERSION'=>'6683','MARKETING_VERSION'=>'0.1.18','INFOPLIST_KEY_NSCameraUsageDescription'=>'Scan a Tomecode pairing QR code from your Mac.', 'INFOPLIST_KEY_UILaunchScreen_Generation'=>'YES','INFOPLIST_KEY_UIApplicationSceneManifest_Generation'=>'YES','ASSETCATALOG_COMPILER_APPICON_NAME'=>'AppIcon','CODE_SIGN_STYLE'=>'Automatic','SWIFT_OBJC_BRIDGING_HEADER'=>'$(SRCROOT)/$(PLATFORM_NAME)/libTailnet.h','LIBRARY_SEARCH_PATHS'=>['$(inherited)','$(SRCROOT)/$(PLATFORM_NAME)'],'OTHER_LDFLAGS'=>'-lTailnet -framework Security -framework CoreFoundation -framework SystemConfiguration -lresolv','TARGETED_DEVICE_FAMILY'=>'1'})
end
project.save
scheme=Xcodeproj::XCScheme.new
scheme.configure_with_targets(target,target)
scheme.save_as(project.path,'Tomecode',true)
