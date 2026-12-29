#!/bin/zsh
set -euo pipefail

project_dir="${0:A:h}"
derived_dir="$project_dir/.build"
output_dir="$project_dir/dist"

xcodebuild \
  -project "$project_dir/FinderUtil.xcodeproj" \
  -scheme FinderUtil \
  -configuration Release \
  -derivedDataPath "$derived_dir" \
  CODE_SIGN_STYLE=Manual \
  CODE_SIGN_IDENTITY=- \
  DEVELOPMENT_TEAM= \
  ARCHS="arm64 x86_64" \
  ONLY_ACTIVE_ARCH=NO \
  build

app="$derived_dir/Build/Products/Release/FinderUtil.app"
extension="$app/Contents/PlugIns/FinderUtilExtension.appex"
version="$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")"
build_number="$(plutil -extract CFBundleVersion raw "$app/Contents/Info.plist")"
archive="FinderUtil-$version-build$build_number.zip"

[[ "$(plutil -extract CFBundleShortVersionString raw "$extension/Contents/Info.plist")" == "$version" ]]
[[ "$(plutil -extract CFBundleVersion raw "$extension/Contents/Info.plist")" == "$build_number" ]]
lipo "$app/Contents/MacOS/FinderUtil" -verify_arch arm64 x86_64
lipo "$extension/Contents/MacOS/FinderUtilExtension" -verify_arch arm64 x86_64

# 在空目录中准备并验证完整产物，避免 ditto 将旧资源合并到新应用。
stage="$(mktemp -d "$derived_dir/export.XXXXXXXX")"
ditto "$app" "$stage/FinderUtil.app"
# ditto 会保留构建目录的旧时间，让 Finder 显示本次打包时间。
touch "$stage/FinderUtil.app"
codesign --verify --deep --strict "$stage/FinderUtil.app"
ditto -c -k --sequesterRsrc --keepParent "$stage/FinderUtil.app" "$stage/$archive"
unzip -tq "$stage/$archive"

mkdir -p "$output_dir"
# 同名旧产物移入构建缓存，其他版本的 ZIP 仍保留在 dist。
if [[ -e "$output_dir/FinderUtil.app" ]]; then
  mv "$output_dir/FinderUtil.app" "$stage/previous-app"
fi
if [[ -e "$output_dir/$archive" ]]; then
  mv "$output_dir/$archive" "$stage/previous.zip"
fi
mv "$stage/FinderUtil.app" "$stage/$archive" "$output_dir/"

print "Built: $output_dir/FinderUtil.app"
print "Archive: $output_dir/$archive"
