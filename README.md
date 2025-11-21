# Jetlagcrew's mobile application flutter project

## Development commands

### Uprgade packages

```bash
flutter pub upgrade --major-versions --tighten
```

### Build the app

(for Android) (release mode)

```bash
flutter build apk --release  
```

### Generate retrofit artifacts

```bash
dart run build_runner build
```

### Update splash screen

```bash
dart run flutter_native_splash:create
```
