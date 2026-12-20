# myappflutter

Flutter app with five pages: **Calculs**, **Media**, **Weather**, **Students** and **Courses**.
Students and Courses use the REST API of the WildFly project `projetWildfly`.

## Requirements

- Flutter SDK (3.41 or newer)
- Android Studio, with the **Flutter** and **Dart** plugins
- An Android emulator (this project uses one called `Small_Phone`)
- WildFly running `projetWildfly` on port 8080 (only needed for the Students and Courses pages)

## Run on the Android emulator

### 1. Start WildFly

Deploy and start `projetWildfly`. Check that this address answers in your browser:
http://localhost:8080/projetWildfly/api/students

### 2. Start the emulator

**In Android Studio:** open **Device Manager** (phone icon on the right side), then press ▶ next to `Small_Phone`.

**Or in a terminal:**

```
flutter emulators --launch Small_Phone
```

Wait until the Android home screen appears.

### 3. Run the app

**In Android Studio:**

1. **File > Open** and choose the `myappflutter` folder.
2. In the device list at the top, choose the emulator (`sdk gphone64 x86 64`).
3. Choose `main.dart` next to it, then press the green ▶ **Run** button.

**Or in a terminal**, from the `myappflutter` folder:

```
flutter pub get
flutter devices
flutter run -d emulator-5554
```

`flutter devices` shows the emulator's id. Use it in place of `emulator-5554` if it is different.

While the app runs in the terminal: `r` = hot reload, `R` = restart, `q` = quit.

> **The first build is slow** (about 10 minutes): Gradle downloads the Android NDK and other files.
> Later builds are much faster.

## Run in Chrome

```
flutter run -d chrome
```

WildFly does not send CORS headers, so Chrome cannot call it directly.
`web_dev_config.yaml` makes `flutter run` forward `/projetWildfly/...` to `localhost:8080`.

## Address of the WildFly API

| Where the app runs | Address used |
|---|---|
| Android emulator | `http://10.0.2.2:8080` (the emulator's name for your computer's `localhost`) |
| Chrome | the page's own address, forwarded to `localhost:8080` |
| Real phone | add `--dart-define=API_HOST=http://YOUR_PC_IP:8080` |

On a real phone, the phone and the computer must be on the same Wi-Fi network,
and the Windows firewall must allow port 8080.
Find your computer's IP with `ipconfig` (IPv4 address).

The address is set in `lib/services/api_client.dart`.

## Problems

| Message | Fix |
|---|---|
| `Serveur inaccessible. Vérifiez que WildFly est démarré.` | Start WildFly, then press ↻ on the page. |
| `No devices found` / emulator not in the list | Start the emulator first (step 2) and wait until it has fully started. |
| `Android Gradle Plugin version ... is lower than Flutter's minimum` | Raise the version of `com.android.application` in `android/settings.gradle.kts`. |
| `Some Android licenses not accepted` | Run `flutter doctor --android-licenses` and accept them. |
