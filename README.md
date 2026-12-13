# What's Cooking?

**What's Cooking?** is a recipe discovery and grocery planning mobile app that helps you find meal ideas, explore dishes by food category or world cuisine, view ingredients and cooking steps, save favorite recipes, and build an offline-ready shopping list.

---

## Screenshots

> Add your emulator or device screenshots under `docs/screenshots/` using the filenames below (or adjust the paths to match your images).

| Home Screen | Explore & Filters | Recipe Details |
| :---: | :---: | :---: |
| ![Home Screen](screenshots/home.png) | ![Explore Screen](screenshots/explore.png) | ![Recipe Details](screenshots/recipe_details.png) |

| Saved Favorites | Shopping List |
|:----------------------------------------------:|:-----------------------------------------------:|
| ![Saved Favorites](screenshots/favourites.png) | ![Shopping List](screenshots/shopping_list.png) |

---

## What You Can Do

- **Discover Daily Meals**: View a featured meal banner, browse horizontal food categories, explore recommended recipes, and refresh the home feed[cite: 71].
- **Search & Filter**: Search recipes by name or filter by category and cuisine/area with loading, empty, and error states[cite: 71].
- **View Complete Recipes**: Read full meal details, ingredient measurements, step-by-step instructions, and launch external video tutorials when available, with one-tap ingredient export to your shopping list[cite: 71].
- **Save Favorites**: Bookmark favorite meals and keep them accessible across app restarts[cite: 71].
- **Manage a Shopping List**: Add grocery items manually or from a recipe, toggle purchased status, delete items, and keep your list persisted locally[cite: 71].
- **Use Cached Data Offline**: View cached recipes, categories, favorites, and shopping list items when offline, with clear feedback when uncached data cannot be loaded[cite: 71].

---

## Project Structure

Organized around a feature-based **MVVM** layout with dependency injection, result/error handling, Cubit state management, Dio networking, and Hive local persistence[cite: 71]:

```text
lib/
├── main.dart
├── app/
│   ├── app.dart
│   └── app_shell.dart
├── core/
│   ├── constants/
│   ├── di/
│   ├── errors/
│   ├── network/
│   ├── presentation/
│   ├── result/
│   ├── storage/
│   ├── theme/
│   ├── utils/
│   └── widgets/
└── features/
    ├── favorites/
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    ├── home/
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    ├── recipes/
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    └── shopping/
        ├── data/
        ├── domain/
        └── presentation/