# Backend: what Echo Cave needs, and why it has no server yet

## Decision

For the first Google Play release, Echo Cave has **no backend server and no
accounts**. Everything runs on the phone:

| Need | How it's met |
| --- | --- |
| Game content (words, colours, shapes, patterns) | Built into the app (`lib/logic/`) |
| Progress, levels, stickers, streak | Saved on the device with `shared_preferences` (`lib/state/progress.dart`) |
| Goonj's voice | The phone's own text-to-speech engine (`lib/state/voice.dart`) |
| Releases and updates | GitHub Actions builds and uploads to Google Play (`.github/workflows/release.yml`) |
| Privacy policy | A page in this repo, served by GitHub Pages (`docs/privacy-policy.md`) |

## Why no server

- **Children's privacy.** The app is for ages 4 to 7, so Google Play's
  Families policy applies. With no server, accounts, ads or analytics, the app
  collects no personal data at all. The Data safety form is a simple "no data
  collected", and there is no parental-consent flow to build and maintain.
- **It works anywhere.** No internet is needed, which suits travel, patchy
  mobile data and families who limit data use. The release build doesn't even
  ask for internet permission.
- **Nothing to run or pay for.** No hosting bills, outages or security
  patches, and no backend to keep in step with app versions.
- **The app doesn't need one yet.** Nothing in the current design is shared
  between devices or people.

## When a backend would be worth it

These are good reasons to add one later, each with what it would take:

| Feature | What it needs | Kids'-app care |
| --- | --- | --- |
| Progress backup and sync across devices | A parent account (not a child account), cloud storage of the progress JSON that `Progress.toJson()` already produces | Parent signs in behind the Grown-ups gate; verifiable parental consent where the law asks for it; update Data safety and the privacy policy |
| New words and games without an app update | A read-only content file (JSON) on a CDN, fetched when online, with the built-in content as fallback | No personal data involved; would need the internet permission back |
| A parent dashboard (time played, skills over time) | Parent account + small API, or keep it on-device in the Grown-ups screen | On-device is simpler and private; cloud only with consent |
| Crash reports | An SDK such as Firebase Crashlytics | Must be configured not to collect identifiers from children; check the SDK's Families policy status and declare it in Data safety |

If you want cloud backup, a Firebase project (Authentication for the parent,
Cloud Firestore for one progress document per child profile) is the
lightest fit for a Flutter app. Check that each SDK used meets Google Play's
Families policy before adding it.
