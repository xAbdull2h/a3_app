# Assignment 2 – Styling, Input and Forms

In this assignment I added themes and a registration form to my A1 app.

## How to run

```
flutter create .
flutter pub get
flutter run
```

(`flutter create .` is only needed the first time, to make the android / ios folders.)

## Part 1 – Theme

- I made a light theme and a dark theme in `lib/app_theme.dart` using `ColorScheme.fromSeed` with indigo as the seed color.
- `themeMode` starts as `ThemeMode.system`, so the app follows the phone setting.
- There is a switch in the AppBar of every screen to change between light and dark by hand.
- I added the **Poppins** font in `pubspec.yaml` (files are in `assets/fonts`) and applied it one time in the theme text theme (`textTheme.apply(fontFamily: 'Poppins')`).
- The screens only use `Theme.of(context).colorScheme` and `Theme.of(context).textTheme`. There is no `Colors.xxx` inside the screens, only inside the theme file.
- The buttons are styled in the theme using `styleFrom`.

## Part 2 – Registration form

The registration screen is in `lib/screens/registration_screen.dart`. It uses a `Form` with a `GlobalKey<FormState>`.

| Field | Widget | Validation |
|---|---|---|
| Full name | TextFormField | required, at least 3 characters |
| Email | TextFormField (email keyboard) | checked with a RegExp pattern |
| Password | TextFormField (obscureText) | at least 8 characters, eye button to show / hide |
| Phone | TextFormField | digits only with `inputFormatters`, must be 10 digits |
| Major | DropdownButtonFormField | required |
| Experience | Slider (inside FormField) | has 4 divisions and a label |
| Terms | Checkbox (inside FormField) | must be ticked |

What happens:
- When I press **Submit**, `_formKey.currentState!.validate()` runs and the errors show under the fields.
- After the first failed submit, `autovalidateMode` changes to `onUserInteraction`, so the fields check again while typing.
- If everything is correct, it calls `save()`, shows a SnackBar and an AlertDialog with a summary of the data.
- **Reset** button clears the whole form.
- Gesture: every successful registration is added to a list under the form. You can **swipe** an item (Dismissible) to delete it.

## Screenshots

### Light theme
![Light theme](screenshots/light.png)

### Dark theme
![Dark theme](screenshots/dark.png)

### Form with validation errors
![Validation errors](screenshots/errors.png)
