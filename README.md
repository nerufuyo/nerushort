<img src=".github/banner.jpg" alt="NeruShort: nine tall video frames, one letter in each, between frames for YouTube, TikTok, Instagram and Reddit" width="100%">

# NeruShort

A prototype of a downloader and editor for short videos, in Flutter. The account side is working on Supabase, and the video side is laid out piece by piece behind it, ready to be connected.

| Part | State |
|---|---|
| Register, login, password reset | Works, on Supabase |
| Login and registration in English and Indonesian | Works |
| Link field on the home page | In place. Downloading is planned for Phase 3, and the button says so |
| YouTube and TikTok links | Recognised, but the video info that comes back is sample data |
| Instagram and Reddit links | Recognised, extraction not written yet |
| Trimming, watermark removal, HD | Simulated with timers |
| Payments | Simulated |

The last four are not connected to the home page yet.

If you build the download part, only use it on videos you own or have permission to save, and check each platform's terms.

## Starting it

You need Dart 3.8.1 or newer and a Supabase project with a `users` table. Copy `.env.example` to `.env` and fill in `SUPABASE_URL` and `SUPABASE_ANON_KEY`. The other names in there are for later parts.

```bash
flutter pub get
flutter run
flutter test
```

Known build issues:

- `lib/data/services/ad_service.dart` imports `google_mobile_ads`, which is not in `pubspec.yaml`
- `pubspec.yaml` lists `assets/images/` and `assets/icons/`, which are not in the repo
- The GitHub Actions workflow pins Flutter 3.24.0, older than the Dart version the app asks for, and runs an `integration_test/` folder that doesn't exist

The plan and the notes for each phase are in `project/`.

This project is licensed under the MIT License.
