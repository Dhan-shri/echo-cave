# Publishing Echo Cave on Google Play: your checklist

The app side is ready in this repo. These steps are yours, because they use
your Play Console account, accept Google's terms, or create your signing key.
Work through them in order.

App ID (package name): `com.dhanshri.echocave`. This can't change after the
first upload, so change it in `android/app/build.gradle.kts` now if you want
a different one.

## 1. Merge the pull request

Merge PR 1 into `main` so GitHub Pages, the CI checks and the release
workflow run from it.

## 2. Make your upload key (once, on your own computer)

```sh
keytool -genkeypair -v -keystore ~/echo-cave-upload.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Keep the `.jks` file and both passwords somewhere safe, such as a password
manager. Never commit them. Then create `android/key.properties` (it's
already in `.gitignore`):

```properties
storeFile=/full/path/to/echo-cave-upload.jks
storePassword=your-store-password
keyAlias=upload
keyPassword=your-key-password
```

## 3. Build the first bundle

```sh
flutter pub get
flutter test
flutter build appbundle --release
```

The file to upload is `build/app/outputs/bundle/release/app-release.aab`.
Before uploading, install it on a phone once (`flutter run --release`) and
play a chamber with the sound on.

## 4. Turn on the privacy policy page

In GitHub: repo **Settings > Pages**, Source **Deploy from a branch**, branch
**main**, folder **/docs**, then Save. After a minute or two the policy is at:

```
https://dhan-shri.github.io/echo-cave/privacy-policy
```

Open it once to check that it loads. Note that this also makes the other
files in `docs/` readable as pages (the repo is already public).

## 5. Create the app in Play Console

Play Console > **Create app**:

- App name: `Echo Cave: Learn & Play`
- Default language: English (India) or English (United States)
- App or game: **Game**
- Free or paid: **Free**
- Tick the declarations (these are yours to accept).

## 6. Fill in App content

Use `docs/play-store/app-content-answers.md`: privacy policy, ads, app
access, content rating, target audience (ages 5 and under, and 6-8), data
safety and the other declarations.

## 7. Fill in the store listing

Use `docs/play-store/listing.md` for the text, and upload
`docs/play-store/graphics/icon-512.png` and
`feature-graphic-1024x500.png`.

You also need **at least 2 phone screenshots** (Play recommends 4 or more).
Take them on a phone with the app running: the cave home screen, a game
mid-play (Bat Count or Colour Splash look best), the rewards screen and the
sticker book.

## 8. Internal test

Testing > **Internal testing** > Create release. Let Google manage the app
signing key (Play App Signing) when asked. Upload the `.aab` from step 3,
add yourself (and family) as testers, and install it from the opt-in link.

## 9. Closed test (needed before production)

Personal developer accounts created after 13 November 2023 must run a
**closed test with at least 12 testers who stay opted in for 14 days in a
row** before they can apply for production. If your account is older, you
can skip to step 10.

Testing > **Closed testing** > create a track, add testers (an email list or a
Google Group), and roll out the same bundle. Ask testers to install it and
keep it installed. After 14 days, apply for production access from the
Dashboard.

## 10. Production

Production > Create release > roll out. Google reviews apps for children
more closely, so the first review can take several days.

## 11. Optional: one-click releases from GitHub

After the first bundle is uploaded by hand, later releases can come straight
from GitHub Actions (`.github/workflows/release.yml`):

1. In Google Cloud Console, create a project, enable the **Google Play
   Android Developer API**, create a **service account**, and download a JSON
   key for it.
2. In Play Console > **Users and permissions**, invite the service account's
   email and give it permission to release to testing tracks (and to
   production, if you want).
3. In GitHub > repo **Settings > Secrets and variables > Actions**, add:
   - `ANDROID_KEYSTORE_BASE64`: the output of `base64 -w0 echo-cave-upload.jks`
   - `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` (`upload`),
     `ANDROID_KEY_PASSWORD`
   - `PLAY_SERVICE_ACCOUNT_JSON`: the whole JSON key file
4. Actions > **Release to Google Play** > Run workflow, pick a track. It
   uploads as a draft by default, so you press Roll out in Play Console.

Raise `version:` in `pubspec.yaml` (for example to `1.0.1+2`) for each
release you build by hand. The workflow numbers its own builds from 101 up.
