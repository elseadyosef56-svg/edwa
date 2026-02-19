#!/usr/bin/env powershell
# build_android.ps1
# Script to build signed Android APK and AAB for Muslim Libya app
# Run from the project root directory

param(
    [string]$BuildType = "release",
    [switch]$APK = $false,
    [switch]$AAB = $false,
    [switch]$Both = $false
)

Write-Host "🚀 Muslim Libya - Android Build Script" -ForegroundColor Cyan
Write-Host "=======================================" -ForegroundColor Cyan

# Check Flutter
try {
    $flutterVersion = flutter --version 2>&1
    Write-Host "✅ Flutter found" -ForegroundColor Green
} catch {
    Write-Host "❌ Flutter not found. Please install Flutter first." -ForegroundColor Red
    exit 1
}

# Get dependencies
Write-Host "`n📦 Getting dependencies..." -ForegroundColor Yellow
flutter pub get
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Failed to get dependencies" -ForegroundColor Red
    exit 1
}

# Run code generation if needed
Write-Host "`n🔧 Running build runner..." -ForegroundColor Yellow
flutter pub run build_runner build --delete-conflicting-outputs 2>&1 | Out-Null
Write-Host "✅ Build runner done" -ForegroundColor Green

# Clean build
Write-Host "`n🧹 Cleaning previous build..." -ForegroundColor Yellow
flutter clean
flutter pub get

# Build
if ($Both -or $APK -or (!$APK -and !$AAB -and !$Both)) {
    Write-Host "`n🔨 Building APK ($BuildType)..." -ForegroundColor Yellow
    flutter build apk --$BuildType --split-per-abi
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ APK built successfully!" -ForegroundColor Green
        Write-Host "📁 Location: build\app\outputs\flutter-apk\" -ForegroundColor Cyan
    } else {
        Write-Host "❌ APK build failed" -ForegroundColor Red
    }
}

if ($Both -or $AAB) {
    Write-Host "`n🔨 Building AAB ($BuildType)..." -ForegroundColor Yellow
    flutter build appbundle --$BuildType
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ AAB built successfully!" -ForegroundColor Green
        Write-Host "📁 Location: build\app\outputs\bundle\${BuildType}\" -ForegroundColor Cyan
    } else {
        Write-Host "❌ AAB build failed" -ForegroundColor Red
    }
}

Write-Host "`n✨ Build complete!" -ForegroundColor Green
