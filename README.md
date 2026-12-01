# 🎌 MyAnime – Flutter Anime App

A Flutter anime application built with the **Kitsu API**, featuring real-time anime browsing, search, pagination, user authentication, and personalized favourites.

This project was developed as the practical implementation of **Flutter Course – Section 6 & 7: Make MyAnime Real**.

The goal was to transform the original practice project into a more complete application by handling real API responses, network errors, pagination, local authentication, and user-specific favourites.

---

## 🚀 Features

### 🔐 Authentication
- Sign up and log in using a username and password.
- Form validation for empty usernames and passwords shorter than 6 characters.
- Support for multiple accounts on the same device.
- Remember the logged-in user using local storage.
- Log out and return to the Login screen.
- Route redirection using GoRouter.

### 🏠 Home & Anime Browsing
- Fetch real anime data from the Kitsu API.
- Display anime using a grid layout.
- Show the actual anime title using `canonicalTitle`.
- Display anime posters, descriptions, ratings, and episode counts.
- Handle missing ratings, images, and descriptions safely.

### 🔎 Search
- Search anime using Kitsu's `filter[text]` parameter.
- Load matching search results with pagination.
- Display a message when no results are found.
- Clear the search to return to the full anime list.

### ❤️ Favourites
- Add and remove anime using the heart button.
- Store anime IDs instead of names.
- Keep favourites separate for each logged-in account.
- Retrieve all saved favourites using one API request.
- Remove favourites immediately from the Favourites screen.
- Display an empty state when the user has no saved favourites.

### 🌐 Networking & Error Handling
- Use a centralized Dio API client.
- Handle network errors and HTTP status codes.
- Extract useful error details from Kitsu API responses.
- Prevent malformed anime data from breaking the entire page.
- Support pagination with 20 anime per page.
- Display loading indicators and retry options.
- Support pull-to-refresh.

---

## 🛠️ Technologies & Packages

![Flutter](https://img.shields.io/badge/Flutter-3.47.5-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13.4-0175C2?logo=dart&logoColor=white)
![Dio](https://img.shields.io/badge/Dio-5.11.1-blue)
![GoRouter](https://img.shields.io/badge/GoRouter-18.1.4-blue)
![SharedPreferences](https://img.shields.io/badge/SharedPreferences-2.5.6-orange)

- **Flutter & Dart:** Application development.
- **Kitsu API:** Real anime data.
- **Dio:** HTTP requests and networking.
- **GoRouter:** Navigation and authentication redirects.
- **SharedPreferences:** Local account and favourites storage.

---

## 📸 Screenshots

The following screenshots demonstrate the main application screens and important states.

### 🔐 Authentication

| Login | Sign Up |
|---|---|
| ![Login](Image%20%26%20Demo/login.png) | ![Sign Up](Image%20%26%20Demo/signup.png) |

### 🏠 Home & Search

| Home | Search Results |
|---|---|
| ![Home](Image%20%26%20Demo/home.png) | ![Search Results](Image%20%26%20Demo/search_results.png) |

| Search – No Results | Error Handling |
|---|---|
| ![No Results](Image%20%26%20Demo/search_no_results.png) | ![Error Handling](Image%20%26%20Demo/error_handling.png) |

### ❤️ Favourites

| Favourites | Empty Favourites |
|---|---|
| ![Favourites](Image%20%26%20Demo/favorites.png) | ![Empty Favourites](Image%20%26%20Demo/empty_favorites.png) |

---

## 🎬 Demo Video

A screen recording demonstrating the application:

[▶️ Watch MyAnime Demo](Image%20%26%20Demo/Demo%20MyAnime.mp4)

---

## 🌐 API Integration

This project uses the **Kitsu API**:

- API Base URL: `https://kitsu.app/api/edge`
- Documentation: [Kitsu API Documentation](https://kitsu.docs.apiary.io/)

The application uses the JSON:API response format and requests only the required anime fields through `fields[anime]`.

Important API features used in the project:

- `filter[status]=upcoming` – Retrieve upcoming anime.
- `filter[text]` – Search anime.
- `filter[id]` – Retrieve multiple anime by their IDs.
- `page[limit]` – Control the number of items per page.
- `page[offset]` – Navigate through pages.
- `links.next` – Determine whether another page exists.
- `meta.count` – Read the total number of matching results.

---

# 📋 Implementation Details

## Part A – Professional Networking

### A1. Null-Safe Anime Model

The Anime model was updated to safely handle nullable and unexpected API values.

- `averageRating` is handled as a nullable String and displays `N/A` when missing.
- `episodeCount` is handled as a nullable number.
- Missing or empty descriptions display `No description`.
- Missing or broken poster images use a fallback placeholder.
- Malformed anime entries are skipped so one invalid item cannot crash the entire page.
- The model uses `canonicalTitle` instead of the anime slug.

### A2. Error Handling

A custom `ApiException` class was implemented to provide meaningful error messages.

- Extracts `errors[0].detail` from Kitsu API error responses when available.
- Handles HTTP 400 and 406 responses.
- Handles connection errors, timeouts, and unexpected response data.
- Converts technical errors into readable messages for the UI.

**Test performed:** Setting `page[limit]` to `25` returned the API message:

`Limit exceeds maximum page size of 20.`

### A3. Centralized Dio Client

A separate `ApiClient` class was created to manage the shared Dio instance.

It contains:

- Base URL.
- Connection, send, and receive timeouts.
- JSON:API request headers.

All API services use the same client instead of creating separate Dio instances or repeating configuration in individual requests.

### A4. Request Only Required Fields

The application uses `fields[anime]` to request only the information required by the screens.

This reduces unnecessary response data and avoids parsing attributes that the application does not use.

The displayed anime title comes from `canonicalTitle`.

### A5. Pagination

Pagination was implemented using Kitsu's maximum allowed page size of 20 anime.

- Prevents duplicate requests while a page is loading.
- Uses `links.next` to determine whether more pages are available.
- Stops requesting data when there is no next page.
- Displays a loading indicator at the bottom of the grid.
- Shows a SnackBar with a retry option when loading a later page fails.
- Uses `RefreshIndicator` to reload the list from the first page.

### A6. Release Build & Internet Permission

A release APK was successfully generated and tested using:

```bash
flutter build apk --release
```

The application initially worked in debug mode, but the release build needed an explicit Internet permission in the main Android manifest.

The missing permission was added to:

`android/app/src/main/AndroidManifest.xml`

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

**Why did debug work without it?**

Flutter's Android debug configuration can provide the Internet permission through its debug manifest. The permission was missing from the main manifest used when preparing the release build.

Adding it to the main manifest ensures that the release application can access the Internet and load anime data from Kitsu.

The generated APK was installed and tested successfully, and the anime data loaded correctly.

---

## Part B – New Features

### B1. Sign Up, Login & Logout

Local authentication was implemented using `SharedPreferences`.

The application supports:

- Creating new accounts.
- Logging in with saved credentials.
- Username validation.
- Password validation with a minimum length of 6 characters.
- Preventing duplicate usernames.
- Supporting multiple accounts on the same device.
- Remembering the current logged-in user.
- Redirecting authenticated users to Home through GoRouter.
- Logging out and returning to Login.

**Important:** Passwords are stored locally using SharedPreferences only for this educational assignment. This is not secure authentication and should not be used in a production application.

### B2. Search

The Home screen includes an anime search field connected to Kitsu's `filter[text]` parameter.

- Displays matching anime from the API.
- Supports pagination through search results.
- Uses `meta.count` to identify when no results are available.
- Displays a no-results message when the search has no matches.
- Clearing the search restores the full anime list.

### B3. Favourites

A complete local favourites feature was implemented.

- Every anime card has a heart button.
- Tapping the heart adds or removes the anime from favourites.
- Anime IDs are stored instead of anime names.
- Each account has its own favourites list.
- Logging into another account displays that account's favourites.
- The Favourites screen retrieves all saved anime IDs in a single API request:

```http
GET /anime?filter[id]=1,5,11
```

- Removing an anime from the Favourites screen updates the displayed list immediately.
- An empty state is displayed when no favourites are saved.
- Navigation between Home and Favourites is available through a Drawer.

**Why store IDs instead of names?**

An ID uniquely identifies an anime and does not depend on its displayed title. Titles can change or have different spellings, while the ID can be used to retrieve the correct anime directly from the API.

---

# 🧪 Part C – Spot the Problem

Before running the tests, the following debug statement was added to the Home page:

```dart
debugPrint("Home: initState");
```

Both Home and Favourites use normal GoRouter `GoRoute` pages, without a `ShellRoute`.

### Test 1 – `context.go()`

**1. In Test 1, the heart on Home was updated. Why? What did the console show about the Home page?**

`context.go()` navigates to the new route and replaces the current route configuration.

When returning to `/home`, the Home page is created again and reloads its data.

The console shows `Home: initState` again, confirming that the Home page was recreated.

### Test 2 – `context.push()` and `context.pop()`

**2. In Test 2, the heart on Home is still filled, even though the anime is no longer in favourites. Why? What did the console show this time?**

`context.push()` places the Favourites page above the existing Home page instead of replacing it.

When `context.pop()` is called, the previous Home page is revealed with its old widget state.

The console does not show `Home: initState` again because the Home page was not recreated.

### 3. Which screen has the correct favourites?

The Favourites screen has the correct updated data because the removal operation updates its list.

The Home screen is displaying an older copy of the favourite state.

This happens because the two screens maintain separate widget states and do not automatically notify each other about changes.

### 4. How can you fix Test 2 using what we know so far? What was hard or ugly about it?

One possible solution is to wait for the Favourites route to close using `await context.push('/fav')`.

After returning, Home can reload the favourites state using `setState` and the existing favourite service.

Another solution is to use callbacks to notify the Home screen when a favourite changes.

The difficult part is manually keeping different widgets synchronized, especially when the same data is used in multiple places.

### 5. Would this fix work well if 10 screens showed favourites?

Not very well.

With more screens, manually refreshing each screen or passing callbacks between many widgets becomes difficult to maintain.

It creates duplicated logic and makes the application harder to scale.

A shared state-management solution would be more suitable for a larger application, which is one of the reasons state management is introduced in later sections.

---

# 📁 Project Structure

The project separates responsibilities into models, API configuration, services, pages, and reusable widgets.

```text
lib/
├── main.dart
├── router.dart
├── anime.dart
├── api_client.dart
├── anime_service.dart
├── api_exception.dart
├── auth_service.dart
├── favorite_service.dart
├── home_page.dart
├── fav_page.dart
├── login_page.dart
├── signup_page.dart
└── anime_card.dart
```

### Main Responsibilities

| File | Responsibility |
|---|---|
| `main.dart` | Application entry point |
| `router.dart` | Navigation and authentication redirects |
| `anime.dart` | Anime data model and JSON parsing |
| `api_client.dart` | Centralized Dio configuration |
| `anime_service.dart` | Kitsu API requests and pagination |
| `api_exception.dart` | Network and API error handling |
| `auth_service.dart` | Local account management |
| `favorite_service.dart` | User-specific favourites storage |
| `home_page.dart` | Anime browsing, search, and pagination |
| `fav_page.dart` | Favourites screen |
| `login_page.dart` | Login form |
| `signup_page.dart` | Account registration |
| `anime_card.dart` | Reusable anime card and favourite button |

---

# ⚙️ Getting Started

### Prerequisites

- Flutter SDK.
- Dart SDK.
- Android Studio or VS Code.
- An Android emulator or physical device.
- Internet connection.

### Installation

Clone your repository:

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
```

Open the project directory and install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

### Build Release APK

To generate a release APK:

```bash
flutter build apk --release
```

The generated APK is located at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

---

# ✅ Code Quality & Testing

The implementation follows the assignment's code-quality requirements:

- Separate files for models, API clients, services, pages, and widgets.
- Reusable components such as the Anime card.
- Controllers are disposed of in their corresponding `dispose()` methods.
- `mounted` checks are used after asynchronous operations before accessing widget state or context.
- API errors are handled instead of allowing unexpected failures to crash the application.
- The application was built and tested on an Android emulator.
- `flutter analyze` was run during development and reported no issues at that stage.

---

## 📚 References

- [Kitsu API Documentation](https://kitsu.docs.apiary.io/)
- [Flutter Documentation](https://docs.flutter.dev/)
- [Dart Documentation](https://dart.dev/guides)
- [Dio Package](https://pub.dev/packages/dio)
- [GoRouter Package](https://pub.dev/packages/go_router)
- [SharedPreferences Package](https://pub.dev/packages/shared_preferences)
- [JSON:API Specification](https://jsonapi.org/)

---

# 👨‍💻 Author

**John Gerges**

📧 Email: johngwanes@gmail.com

🔗 LinkedIn: https://www.linkedin.com/in/john-gerges-a59592336/

---
## Course
Mobile Development — Faculty of Artificial Intelligence, KSU


---


