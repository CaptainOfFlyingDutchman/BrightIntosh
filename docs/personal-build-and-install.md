# Personal build and install (~/Applications)

Build BrightIntosh on your Mac for your own use—no admin rights, App Store, or Apple Developer team required. This matches the approach used to produce a local Release build and copy it into `~/Applications`.

## Prerequisites

- **macOS** 14.6 or newer (see the project’s deployment target).
- **Apple Silicon Mac** (`arm64`; the Xcode target is arm64-only).
- **Xcode** with the command-line tools active.

Check Xcode:

```bash
xcodebuild -version
xcode-select -p
```

Expected: a version string and a path such as `/Applications/Xcode.app/Contents/Developer`.

## 1. Clone or open the repository

```bash
cd /path/to/BrightIntosh
```

Use the **`BrightIntosh`** scheme (open-source build), not **BrightIntosh (Store Edition)**.

## 2. Compile (Release, no code signing)

For a personal fork, set bundle IDs and the App Group to your domain (for example `com.manvendrask.BrightIntosh` and `group.com.manvendrask.brightintosh`). Turn off code signing if you are not using your own Apple Developer team:

```bash
xcodebuild \
  -scheme BrightIntosh \
  -configuration Release \
  -destination 'platform=macOS' \
  -derivedDataPath .derivedData \
  CODE_SIGN_IDENTITY=- \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGNING_ALLOWED=NO \
  build
```

On success, the app bundle is at:

```text
.derivedData/Build/Products/Release/BrightIntosh.app
```

### What does *not* work for this goal

A normal signed build with the repo’s default team and bundle ID fails without the maintainer’s Apple Developer account, for example:

```bash
xcodebuild -scheme BrightIntosh -configuration Release \
  -destination 'platform=macOS' -derivedDataPath .derivedData build
```

That path expects provisioning profiles for your app and widget bundle identifiers (for example `com.manvendrask.BrightIntosh` and `com.manvendrask.BrightIntosh.Widgets`).

## 3. Copy into ~/Applications

Create your user Applications folder if needed, then copy the bundle:

```bash
mkdir -p ~/Applications
ditto .derivedData/Build/Products/Release/BrightIntosh.app ~/Applications/BrightIntosh.app
```

`ditto` preserves the app bundle structure and metadata.

## 4. Launch

```bash
open ~/Applications/BrightIntosh.app
```

If macOS blocks the first launch (app not from the App Store), **right-click BrightIntosh.app → Open**, then confirm.

## Optional checks

Inspect the ad-hoc signature on the built product:

```bash
codesign -dv --verbose=4 .derivedData/Build/Products/Release/BrightIntosh.app
```

List signing identities (only needed if you later switch to Apple ID signing):

```bash
security find-identity -v -p codesigning
```

## One-step script

The same steps are automated in:

```bash
./scripts/install-to-home-applications.sh
```

Make it executable once if needed:

```bash
chmod +x scripts/install-to-home-applications.sh
```

## Notes

- **Admin:** Not required; everything writes under your home directory and the repo’s `.derivedData`.
- **Widgets / App Groups:** This unsigned build is aimed at the main menu-bar app. Control Center widgets that use the shared app group may not work until you sign with your own Apple ID and use your own bundle ID and app group.
- **Hardware:** Increased XDR brightness only applies on [supported models](https://github.com/niklasr22/BrightIntosh#compatible-devices) (M1+ MacBook Pro XDR, etc.).