# Analytics

Firebase Analytics (GA4 property for project `mobile-4ee8a`). Only release builds collect: debug and profile builds are deactivated natively (`firebase_analytics_collection_deactivated`, `FIREBASE_ANALYTICS_COLLECTION_DEACTIVATED`).

## Rules

1. **Every event goes through `AnalyticsService`** (`mobile-app/lib/services/analytics_service.dart`). Nothing else imports `firebase_analytics`. Each event is a typed method, so names and parameters live in one place.
2. **Log from the layer that knows the outcome**: a controller, view-model or app-level notifier, after the action succeeded. Views only log where no notifier owns the action (the help dialog).
3. **Names** (events, parameters, user properties) are lowercase `snake_case`, start with a letter, and never start with `firebase_`, `google_` or `ga_`. Events and parameters are at most 40 characters, user properties at most 24. Use Google's recommended names where one fits (`login`).
4. **Parameters**: at most 25 per event. Values are `String`, `int`/`double` or `bool`. Booleans are sent as `'true'`/`'false'`, `null` is dropped, and strings are cut to 100 characters. User property values are at most 36 characters.
5. **No personal data**: no emails, names, free text or user IDs in events or user properties.
6. **Screen context comes for free**: every event carries the current screen, so don't add the route as a parameter.
7. **Adding an event**: add the method and its name to `AnalyticsService.eventNames`, add a row below, add a test in `mobile-app/test/services/analytics_service_test.dart`, and register any parameter you want in GA reports as a custom dimension. The tests fail if a name breaks the rules or is missing from this file.
8. **Never rename** an event, parameter or value that has shipped; GA treats the new name as a different event.

## Screen views

Logged by the router listener in `main.dart` on every navigation. Automatic screen reporting is off on both platforms. Paths follow freecodecamp.org's URLs, so app screens and web pages line up in GA's page reports.

| Field | Value |
|---|---|
| `screen_name`, `screen_class` | The page path, e.g. `/learn/responsive-web-design-v9`. Both hold the same value because GA's page reports read one or the other. |
| `route` (parameter) | The route template, e.g. `/learn/:superBlock/:block/:challengeId`, for grouping; `not_found` for an unmatched location |
| `challenge_id` (parameter) | Challenge screens only: the challenge's id, which stays the same when its slug changes and tells apart paths cut at 100 characters |

- **Challenges** use the web path `/learn/<superblock>/<block>/<challenge slug>`. The route only carries the challenge id, so the screen view waits until the challenge has loaded; if it fails to load, the id is used instead of the slug.
- **App-only screens** keep their app path: `/camp` (the home screen), `/learn/:superBlock/:module` and the settings, podcast and Code Radio screens.
- **Daily challenges** keep the app path (`/learn/daily-challenges/MM-DD`); the route has no year to build the web URL from.
- Firebase caps `screen_name` and `screen_class` at 100 characters, so longer paths are cut there.

## Events

| Event | When | Parameters | Logged in |
|---|---|---|---|
| `challenge_tests_run` | Tests finish running in the editor | `challenge_id`, `superblock`, `block`, `challenge_type`, `passed`, `failed_tests` | `editor_challenge_viewmodel.dart` |
| `challenge_completed` | A curriculum challenge is submitted as complete, including again (signed in: after it is saved) | `challenge_id`, `superblock`, `block`, `challenge_type`, `repeat` (signed in only: it was already completed) | `challenge_viewmodel.dart` |
| `daily_challenge_completed` | A daily coding challenge is submitted as complete, including again | `challenge_id`, `language` (`javascript`, `python`), `repeat` (signed in only: already completed in this language) | `challenge_viewmodel.dart` |
| `code_reset` | The camper resets their code | `challenge_id`, `superblock`, `block`, `challenge_type` | `editor_challenge_viewmodel.dart` |
| `help_requested` | The forum post for "Ask for Help" is opened | `challenge_id`, `superblock`, `block`, `challenge_type` | `help_dialog.dart` |
| `quiz_submitted` | A complete quiz is graded (each attempt) | `challenge_id`, `superblock`, `block`, `challenge_type`, `passed`, `correct`, `total` | `quiz_viewmodel.dart` |
| `camp_resume_tapped` | The Camp card's start or continue button is tapped | `returning`, `target` (`challenge`, `superblock`), `superblock`, `block`, `challenge_id` (the last two only for `challenge`) | `camp/ui/camp/resume_viewmodel.dart` |
| `learning_reminder_set` | The learning reminder is turned on or off in Settings and the change is saved | `enabled` | `settings_viewmodel.dart` |
| `login` | Sign-in succeeds | `method` (`google`, `github`, `apple`, `email`) | `auth_service.dart` |
| `logout` | The user signs out | – | `auth_service.dart` |
| `account_deleted` | The account is deleted | – | `auth_service.dart` |
| `notification_permission` | The notification permission differs from the last one reported (first launch, grant, revoke) | `granted` | `main.dart` |
| `notification_opened` | The user taps a notification, whether it launches the app or not | `type` (`learning_reminder`, `podcast_download`, `unknown`) | `main.dart` |
| `<experiment key>_exposure` | The user first sees an experiment in a session | `variant` | `experiment_service.dart` |

## User properties

| Property | Values | Set |
|---|---|---|
| `signed_in` | `true`, `false` | Whenever auth state settles (session restore, sign-in, sign-out, a 401) |
| `notifications_enabled` | `true`, `false` | Every launch, after the permission request |

Firebase also sets `firebase_exp_<n>` for users in an A/B test.

## Verifying on a device

Use a release build (`flutter run --release`), then:

```sh
adb shell setprop debug.firebase.analytics.app org.freecodecamp   # DebugView in the Firebase console
adb shell setprop log.tag.FA VERBOSE && adb shell setprop log.tag.FA-SVC VERBOSE
adb logcat | grep "Logging event"
```
