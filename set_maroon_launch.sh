#!/bin/bash
# Run from the Flutter project root: bash set_maroon_launch.sh
# Makes the native launch screen (Android + iOS) a plain maroon screen with no
# icon or image, so it blends straight into the Flutter splash screen.
set -e

COLOR="#5E1933"
RES="android/app/src/main/res"
STORYBOARD="ios/Runner/Base.lproj/LaunchScreen.storyboard"

if [ ! -d "$RES" ]; then
  echo "Error: $RES not found. Run this from your Flutter project root."
  exit 1
fi

# ---------------- Android 12+ (light and dark) ----------------
for d in values-v31 values-night-v31; do
  mkdir -p "$RES/$d"
  cat > "$RES/$d/styles.xml" <<EOF
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="LaunchTheme" parent="@android:style/Theme.Light.NoTitleBar">
        <item name="android:windowSplashScreenBackground">$COLOR</item>
        <item name="android:windowSplashScreenAnimatedIcon">@android:color/transparent</item>
        <item name="android:forceDarkAllowed">false</item>
        <item name="android:windowFullscreen">false</item>
        <item name="android:windowDrawsSystemBarBackgrounds">false</item>
        <item name="android:windowLayoutInDisplayCutoutMode">shortEdges</item>
    </style>
    <style name="NormalTheme" parent="@android:style/Theme.Light.NoTitleBar">
        <item name="android:windowBackground">?android:colorBackground</item>
    </style>
</resources>
EOF
done

# ---------------- Android 11 and below (light and dark) ----------------
for d in values values-night; do
  mkdir -p "$RES/$d"
  cat > "$RES/$d/styles.xml" <<EOF
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="LaunchTheme" parent="@android:style/Theme.Light.NoTitleBar">
        <item name="android:windowBackground">@drawable/launch_background</item>
        <item name="android:forceDarkAllowed">false</item>
        <item name="android:windowFullscreen">false</item>
        <item name="android:windowDrawsSystemBarBackgrounds">false</item>
        <item name="android:windowLayoutInDisplayCutoutMode">shortEdges</item>
    </style>
    <style name="NormalTheme" parent="@android:style/Theme.Light.NoTitleBar">
        <item name="android:windowBackground">?android:colorBackground</item>
    </style>
</resources>
EOF
done

for d in drawable drawable-v21 drawable-night drawable-night-v21; do
  mkdir -p "$RES/$d"
  cat > "$RES/$d/launch_background.xml" <<EOF
<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item>
        <shape android:shape="rectangle">
            <solid android:color="$COLOR" />
        </shape>
    </item>
</layer-list>
EOF
done

# Delete leftover splash images (by file name only)
find "$RES" -type f \( -name "splash.png" -o -name "background.png" -o -name "branding.png" \
  -o -name "darksplash.png" -o -name "darkbackground.png" -o -name "darkbranding.png" \
  -o -name "android12splash.png" -o -name "darkandroid12splash.png" \) -print -delete
find "$RES" -type d -empty -delete

# ---------------- iOS ----------------
if [ -f "$STORYBOARD" ]; then
  [ -f "LaunchScreen.storyboard.backup" ] || cp "$STORYBOARD" "LaunchScreen.storyboard.backup"
  # 5E1933 = rgb(94, 25, 51)
  cat > "$STORYBOARD" <<'EOF'
<?xml version="1.0" encoding="UTF-8" standalone="no"?>
<document type="com.apple.InterfaceBuilder3.CocoaTouch.Storyboard.XIB" version="3.0" toolsVersion="12121" systemVersion="16G29" targetRuntime="iOS.CocoaTouch" propertyAccessControl="none" useAutolayout="YES" launchScreen="YES" colorMatched="NO" initialViewController="01J-lp-oVM">
    <dependencies>
        <deployment identifier="iOS"/>
        <plugIn identifier="com.apple.InterfaceBuilder.IBCocoaTouchPlugin" version="12089"/>
    </dependencies>
    <scenes>
        <scene sceneID="EHf-IW-A2E">
            <objects>
                <viewController id="01J-lp-oVM" sceneMemberID="viewController">
                    <layoutGuides>
                        <viewControllerLayoutGuide type="top" id="Llm-lL-Icb"/>
                        <viewControllerLayoutGuide type="bottom" id="xb3-aO-Qok"/>
                    </layoutGuides>
                    <view key="view" contentMode="scaleToFill" id="Ze5-6b-2t3">
                        <rect key="frame" x="0.0" y="0.0" width="375" height="667"/>
                        <autoresizingMask key="autoresizingMask" widthSizable="YES" heightSizable="YES"/>
                        <color key="backgroundColor" red="0.36862745098039218" green="0.098039215686274508" blue="0.20000000000000001" alpha="1" colorSpace="custom" customColorSpace="sRGB"/>
                    </view>
                </viewController>
                <placeholder placeholderIdentifier="IBFirstResponder" id="iYj-Kq-Ea1" userLabel="First Responder" sceneMemberID="firstResponder"/>
            </objects>
            <point key="canvasLocation" x="53" y="375"/>
        </scene>
    </scenes>
</document>
EOF
  echo "iOS: LaunchScreen.storyboard set to maroon (original saved as LaunchScreen.storyboard.backup)"
else
  echo "iOS: $STORYBOARD not found, skipped."
fi

echo "Done. Uninstall the app from the device/simulator, then run: flutter clean && flutter run"