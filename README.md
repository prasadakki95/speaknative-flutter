# SpeakNative Flutter

Mobile app for [SpeakNative.in](https://www.speaknative.in) — daily lessons, curriculum, AI tutor, and practice games.

Uses the **same Supabase backend** and Vercel TTS/STT APIs as the web app.

## Features

- Google sign-in (Supabase OAuth) + language onboarding
- Guest landing / signed-in dashboard
- Daily timeline with locked/unlocked days + daily challenge card
- Curriculum lessons with phrase player, bookmarks, XP/streak
- Play arena: puzzle match, word scramble, live challenge + leaderboard
- AI Tutor (local coach scripts) with mic STT + TTS

## Setup

### 1. Install Flutter

```bash
flutter --version   # 3.16+ recommended
```

### 2. Configure environment

```bash
cp .env.example .env
```

Edit `.env`:

```
SUPABASE_URL=https://YOUR_PROJECT.supabase.co
SUPABASE_ANON_KEY=your-anon-key
API_BASE_URL=https://www.speaknative.in
```

### 3. Supabase Auth redirects

In Supabase Dashboard → Authentication → URL Configuration, add:

- `io.supabase.speaknative://login-callback/`

Enable the Google provider with your OAuth client IDs.

### 4. Run

```bash
flutter pub get
flutter run
```

## Project structure

```
lib/
  app/                 # theme, router, root MaterialApp
  core/                # env, supabase, languages
  data/                # models, repositories, local stores, static content
  features/            # auth, home, daily, lessons, tutor, play, bookmarks
  services/            # TTS / STT clients
```

## Backend notes

| Concern | Source |
|---|---|
| Auth, lessons, daily modules, challenges, live scores | Supabase |
| TTS / STT | `API_BASE_URL/api/sarvam-tts` and `/api/sarvam-stt` (JWT required) |
| XP, streak, bookmarks | Device-local (`shared_preferences`) — same as web |
| Tutor dialogue | Local coach scripts (parity with current web) |

Never put `SARVAM_API_KEY` or the service-role key in this app.

If TTS/STT fails from mobile, update the Vercel API CORS/`ALLOWED_ORIGINS` (or allow Authorization-header requests without Origin).

## Tests

```bash
flutter test
```

## License

Private / SpeakNative.in — all rights reserved unless otherwise noted.
