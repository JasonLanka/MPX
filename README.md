# shelf_app

I get book recomnedations from friends and family all the time. But i've never had a clean place to put them or track them. So I made this app that lets me track book recomendation and if i've read them or not. 



# Screenshots

Screenshots are in screenshot folder in lib

# Features

- Search books by title, author, or topic
- Swipe a search result right to add it to want to read
- On the shelf, swipe right to mark a book finished and swipe left to remove it
- Shelf is saved on the device and stays through app restarts
- Loading, empty, and error states on search, and an empty state on each shelf tab
- Responsive layout: a list on phones and a two-column grid on wide screens
- Light and dark themes, with text that follows the system text size

## Advanced features

1. **Animation:** Hero transition from a book cover to the detail screen, a fade and slide-up entrance on result cards, cross-fades between search states, and an animated badge count on the My shelf tab.
2. **Gesture:** swipe-to-dismiss with `Dismissible` for adding, finishing, and removing books.

## API

[Open Library Search API](https://openlibrary.org/dev/docs/api/search). No API key is needed, so no secrets are stored in this repo. Covers come from the Open Library Covers API.

## Architecture (MVVM)

flowchart TD
  subgraph Views
    S[SearchScreen]
    H[ShelfScreen]
    D[DetailScreen]
  end
  subgraph ViewModels
    SVM[SearchViewModel<br/>SearchState]
    HVM[ShelfViewModel<br/>ShelfState]
  end
  subgraph Services
    API[OpenLibraryService]
    ST[ShelfStorage]
  end
  subgraph Models
    B[Book]
  end

  S -->|watches state, calls search| SVM
  H -->|watches state, calls move/remove| HVM
  D -->|watches state, calls add/move/remove| HVM
  SVM --> API
  HVM --> ST
  API -->|parses on a background isolate with compute| B
  ST --> B
  API -.-> OL[(Open Library)]
  ST -.-> SP[(shared_preferences)]
```

- **Models** (`lib/models`): `Book` holds data and JSON conversion only.
- **ViewModels** (`lib/viewmodels`): `SearchViewModel` and `ShelfViewModel` hold the business logic and async work. They expose immutable state objects (`SearchState`, `ShelfState`) and explicit commands. `SearchViewModel` ignores stale responses when a newer search has started.
- **Views** (`lib/views`): widget trees that read state through Provider and call ViewModel commands. They contain no business logic.
- **Services** (`lib/services`): `OpenLibraryService` does the HTTP request and parses JSON in a background isolate with `compute()`. `ShelfStorage` saves the shelf with `shared_preferences`.

## Build and run

Requires Flutter and Xcode (for the iOS Simulator).

```bash
git clone https://github.com/JasonLanka/MPX.git
cd MPX
flutter pub get
open -a Simulator
flutter run
```


To regenerate the launch screen after changing the image:q

```bash
dart run flutter_native_splash:create
```

## Dependencies

- `provider` for state management
- `http` for network requests
- `shared_preferences` for saving the shelf
- `flutter_native_splash` (dev) for the launch screen

## Tests

```bash
flutter test
```

- 3 widget tests: `BookCard`, the search error state with Retry, and the empty shelf
- 3 ViewModel unit tests for `SearchViewModel`: loading to success, loading to empty, and loading to error, using a fake service
