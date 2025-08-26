Param(
  [string]$ProjectRoot = "."
)

Set-Location $ProjectRoot

Write-Host "==[ style autofix ]==" -ForegroundColor Cyan

# 1) Ensure pub get
flutter pub get

# 2) Built-in Dart fixes (const constructors, interpolation, etc.)
dart fix --apply

# 3) Format codebase
dart format .

# 4) Run our import/export sorter
dart run tool/style_autofix.dart

# 5) Format again after changes
dart format .

Write-Host "Done. Run 'flutter analyze' to verify." -ForegroundColor Green
