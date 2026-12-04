require 'json'

package = JSON.parse(File.read(File.join(__dir__, 'package.json')))

Pod::Spec.new do |s|
  s.name           = package['name']
  s.version        = package['version']
  s.summary        = package['description']
  s.license        = package['license']
  s.author         = package['author']
  s.homepage       = package['homepage']
  s.source         = { :git => 'https://github.com/CleverTap/clevertap-react-native.git', :tag => s.version }

  s.requires_arc   = true
  s.module_name    = 'CleverTapReact' 
  s.platform       = :ios, '15.0'

  s.preserve_paths = 'LICENSE.md', 'README.md', 'package.json', 'index.js'
  s.source_files   = 'ios/CleverTapReact/*.{h,m,mm}'

  if respond_to?(:install_modules_dependencies, true)
    install_modules_dependencies(s)
  else
    s.dependency 'React-Core'
  end

  s.dependency 'CleverTap-iOS-SDK', '7.9.2'

  if ENV['RCT_NEW_ARCH_ENABLED'] == '1' then
    # Assigning pod_target_xcconfig replaces what install_modules_dependencies set
    # (folly flags, Yoga headers), so merge into the existing hash instead.
    current = s.to_hash['pod_target_xcconfig'] || {}
    s.pod_target_xcconfig = current.merge({
      'DEFINES_MODULE' => 'YES',
      'GCC_PREPROCESSOR_DEFINITIONS' => '$(inherited) COCOAPODS=1 RCT_NEW_ARCH_ENABLED=1',
      'HEADER_SEARCH_PATHS' => [current['HEADER_SEARCH_PATHS'], '"$(PODS_ROOT)/boost"'].compact.join(' '),
      'CLANG_CXX_LANGUAGE_STANDARD' => 'c++17'
    })
  end
end
