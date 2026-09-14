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
  build

mkdir -p "$output_dir"
ditto "$derived_dir/Build/Products/Release/FinderUtil.app" "$output_dir/FinderUtil.app"

print "Built: $output_dir/FinderUtil.app"
