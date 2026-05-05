# Setup Guide

This guide walks you through everything that **must be done manually** after running `make bootstrap`. Most of it is one-time native configuration that can't be scripted reliably.

## 1. Configure your backend

### Firebase (if you chose firebase)

```bash
# Install FlutterFire CLI once
dart pub global activate flutterfire_cli

# Configure each flavor against its own Firebase project
flutterfire configure \
  --project=myapp-dev \
  --out=lib/firebase_options_dev.dart \
  --ios-bundle-id=com.example.myapp.dev \
  --android-package-name=com.example.myapp.dev

flutterfire configure \
  --project=myapp-staging \
  --out=lib/firebase_options_staging.dart \
  --ios-bundle-id=com.example.myapp.staging \
  --android-package-name=com.example.myapp.staging

flutterfire configure \
  --project=myapp-prod \
  --out=lib/firebase_options_prod.dart \
  --ios-bundle-id=com.example.myapp \
  --android-package-name=com.example.myapp
```

Then in each `lib/main_<flavor>.dart`, before `runApp`:

```dart
await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
```

### Supabase (if you chose supabase)

In each `lib/main_<flavor>.dart`, before `runApp`:

```dart
await Supabase.initialize(
  url: const String.fromEnvironment('SUPABASE_URL'),
  anonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
);
```

Add `SUPABASE_URL` and `SUPABASE_ANON_KEY` to each `config/<flavor>/app_config.json`.

## 2. Android flavors

Edit `android/app/build.gradle.kts`:

```kotlin
android {
    flavorDimensions += "env"
    productFlavors {
        create("dev") {
            dimension = "env"
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            resValue("string", "app_name", "MyApp Dev")
        }
        create("staging") {
            dimension = "env"
            applicationIdSuffix = ".staging"
            versionNameSuffix = "-staging"
            resValue("string", "app_name", "MyApp Staging")
        }
        create("prod") {
            dimension = "env"
            resValue("string", "app_name", "MyApp")
        }
    }
}
```

In `android/app/src/main/AndroidManifest.xml`, set:

```xml
<application android:label="@string/app_name" ...>
```

## 3. iOS flavors

Open `ios/Runner.xcodeproj` in Xcode and:

1. Duplicate the `Runner` scheme three times → name them `dev`, `staging`, `prod`.
2. Duplicate the build configurations → `Debug-dev`, `Release-dev`, `Profile-dev`, etc.
3. In each scheme's build settings:
   - `PRODUCT_BUNDLE_IDENTIFIER`: `com.example.myapp.dev` / `.staging` / unsuffixed for prod.
   - `PRODUCT_NAME` (display): `MyApp Dev` / `MyApp Staging` / `MyApp`.
4. Update `ios/Runner/Info.plist` to reference `$(PRODUCT_NAME)` for `CFBundleDisplayName`.

Detailed walkthrough: <https://docs.flutter.dev/deployment/flavors#ios>.

## 4. Verify

```bash
make doctor
make run-dev
```

Each flavor must install side-by-side on a device with its own icon and name.

## 5. Set up Codemagic

1. Connect the repo at <https://codemagic.io/>.
2. Add Codemagic environment variables (Settings → Environment variables):
   - `DEV_APP_CONFIG_JSON` — full JSON contents of `config/dev/app_config.json`
   - `STAGING_APP_CONFIG_JSON` — same for staging
   - `PROD_APP_CONFIG_JSON` — same for prod
   - `GCLOUD_SERVICE_ACCOUNT_CREDENTIALS` — JSON for Google Play upload
3. Connect App Store Connect (Apple) and Google Play in the Integrations tab.
4. The workflows in `codemagic.yaml` will pick up automatically.

## 6. Set up lefthook

```bash
brew install lefthook   # or: go install github.com/evilmartians/lefthook@latest
lefthook install
```

Now `pre-commit`, `pre-push`, and `commit-msg` hooks run automatically.

## 7. Set up Claude Code

The project is already configured. Open the folder in Claude Code and:
- `CLAUDE.md` loads automatically as project context
- Hooks in `.claude/hooks/` register from `.claude/settings.json`
- Skills in `.claude/skills/` are discovered automatically

Try:

```
/new-feature
/design-system
/check-security
/run-tests
```

## 8. (Optional) Connect MCP servers

See `docs/MCP_SETUP.md`.
