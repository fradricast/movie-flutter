# Movies Test — TMDB Cinema Archive

A Flutter movie discovery application powered by **The Movie Database (TMDB) v3 API**, built with modular Cubit state management (`AppBloc`), dynamic TMDB image configuration (`/3/configuration`), responsive layout scaling (`Dimensions`), and an editorial dark-cinema interface.

---

## Screenshots

<table>
  <tr>
    <td align="center" width="25%">
      <img src="assets/screenshoot/Screenshot%202026-12-09%20at%2011.28.18.png" width="220" alt="Explore by Genre" /><br />
      <sub><strong>Explore by Genre</strong><br />Curated shelves &amp; filter pills</sub>
    </td>
    <td align="center" width="25%">
      <img src="assets/screenshoot/Screenshot%202026-12-09%20at%2011.28.35.png" width="220" alt="Discover Movies" /><br />
      <sub><strong>Discover Movies</strong><br />Genre grid, sorting &amp; endless scroll</sub>
    </td>
    <td align="center" width="25%">
      <img src="assets/screenshoot/Screenshot%202026-12-09%20at%2011.28.45.png" width="220" alt="Movie Detail" /><br />
      <sub><strong>Movie Detail</strong><br />Hero backdrop, primary info &amp; synopsis</sub>
    </td>
    <td align="center" width="25%">
      <img src="assets/screenshoot/Screenshot%202026-12-09%20at%2011.29.02.png" width="220" alt="Trailers and User Reviews" /><br />
      <sub><strong>Trailers &amp; User Reviews</strong><br />Video carousel &amp; paginated reviews</sub>
    </td>
  </tr>
</table>

<table>
  <tr>
    <td align="center" width="33%">
      <img src="assets/screenshoot/Screenshot%202026-12-09%20at%2011.30.16.png" width="220" alt="Trailer Player and Playlist" /><br />
      <sub><strong>Trailer Player &amp; Playlist</strong><br />Controls &amp; more videos list</sub>
    </td>
    <td align="center" width="33%">
      <img src="assets/screenshoot/Screenshot%202026-12-09%20at%2011.30.55.png" width="220" alt="Inline Trailer Playback" /><br />
      <sub><strong>Inline Trailer Playback</strong><br />Smooth inline iOS/Android playback</sub>
    </td>
    <td align="center" width="33%">
      <img src="assets/screenshoot/Screenshot%202026-12-09%20at%2011.31.09.png" width="220" alt="Fullscreen Trailer" /><br />
      <sub><strong>Fullscreen Trailer</strong><br />Fullscreen playback mode</sub>
    </td>
  </tr>
</table>

---

## Key Features

- **Official Movie Genres (`GenresScreen`)**: Displays official TMDB movie genres grouped into curated horizontal shelves (`Adrenaline`, `Story & Mind`, `Worlds`, `Archive`) with interactive category filter pills and quick search navigation.
- **Discover Movies by Genre (`DiscoverMoviesScreen`)**: Lists movies filtered by selected genre with sort options (`Popular`, `Top Rated`, `Newest`, `Most Voted`), pull-to-refresh, and endless scrolling pagination.
- **Movie Detail (`MovieDetailScreen`)**: Shows hero backdrop, poster, vote average and vote count, runtime, release year, status, tagline, genre chips, budget/revenue, expandable synopsis, trailers/clips rail, and paginated user reviews.
- **User Reviews with Endless Scrolling**: Paginated TMDB movie reviews with expandable review cards and smooth load-more footer states.
- **Embedded YouTube Trailer Player (`TrailerScreen`)**: Direct `webview_flutter` embed tuned for iOS `WKWebView` inline playback and strict referrer policy (`strict-origin-when-cross-origin`), complete with video thumbnail loading overlay, video playlist switching, retry handling, and **Open in YouTube** fallback via `url_launcher`.
- **Movie Search (`SearchScreen`)**: Debounced movie search with paginated results and clear feedback states.
- **Positive & Negative Case Handling**: Shimmer loading placeholders, empty states, missing/invalid YouTube video key handling, offline/timeout/HTTP error handling (`ApiErrorHandler`), and contextual retry actions.

---

## Architecture & Tech Stack

- **State Management (`flutter_bloc`)**: Plain Dart Cubits and States (`*_cubit.dart`, `*_state.dart`, `cubit.dart`) registered in `AppBloc` and provided at the root via `MultiBlocProvider(providers: AppBloc.providers)`.
- **Networking (`dio`)**: Centralized `DioClient` supporting automatic TMDB v4 Bearer JWT or v3 `api_key` authentication, masked header/query logging (`LoggingInterceptor`), and static `MovieRepositories` methods with `CancelToken` cancellation support.
- **Dynamic Image Configuration**: Fetches TMDB `/configuration` on startup (`TmdbConfigCubit`) and resolves responsive backdrop and poster URLs dynamically through `TmdbImageHelper`.
- **Responsive Layout & Typography**:
  - `Dimensions` (`flutter_screenutil_plus`) adapts spacing, typography, grid columns, and landscape split layouts across compact phones, standard phones (e.g. iPhone 13), and wide tablets.
  - Three-role editorial cinema typography using `google_fonts`: `CinemaDisplayFont` (**Fraunces**), `CinemaBodyFont` (**DM Sans**), and `CinemaMetaFont` (**JetBrains Mono**).
- **Environment Security**: Uses `envied` (`@Envied(path: '.env', obfuscate: true)`) so secrets are kept out of plain-text source files, while `.env` and generated `env.g.dart` files are excluded from Git via `.gitignore`.

---

## Project Structure

```text
lib/
├── api/
│   ├── dio/                  # DioClient, ApiResponse, LoggingInterceptor
│   ├── env/                  # Envied definitions (env.dart; env.g.dart gitignored)
│   ├── repositories/         # Static MovieRepositories with CancelToken support
│   ├── api.dart
│   └── tmdb_image_helper.dart
├── bloc/
│   ├── app_bloc.dart         # Singleton Cubit registry & AppBloc.providers
│   ├── bloc.dart
│   ├── config/               # TmdbConfigCubit & state
│   ├── discover_movies/      # DiscoverMoviesCubit & state
│   ├── genres/               # GenresCubit & state
│   ├── movie_detail/         # MovieDetailCubit & state
│   ├── movie_reviews/        # MovieReviewsCubit & state
│   └── search_movies/        # SearchMoviesCubit & state
├── config/
│   ├── app_config.dart
│   ├── app_theme.dart
│   ├── config.dart
│   ├── endpoint.dart
│   └── routes.dart
├── model/                    # Genre, Movie, MovieDetail, MovieReview, MovieVideo, PaginatedResponse, TmdbConfiguration
├── screen/                   # Splash, Genres, DiscoverMovies, MovieDetail, Search, Trailer
├── utilities/                # AppColors, Dimensions, ApiErrorHandler, Logger, extensions
├── widget/                   # GenreCard, MoviePosterCard, ReviewCard, VideoThumbnailCard, ShimmerBox, etc.
└── main.dart
```

---

### Prerequisites

- Flutter SDK (Dart SDK `^3.11.0`)
- A TMDB **v4 Read Access Token (JWT)** or **v3 API Key** from [TMDB API Settings](https://www.themoviedb.org/settings/api)
