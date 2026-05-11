# NearNow — Emergency Finder

NearNow is a Flutter-based emergency assistance application designed to help users instantly find nearby essential services such as hospitals, pharmacies, petrol pumps, ATMs, blood banks, and police stations using real-time location tracking.

The app focuses on speed, simplicity, and accessibility during emergency situations by providing one-tap access to nearby services with direct calling, map navigation, and offline cached results.

---

## Features

* Real-time nearby emergency service discovery
* One-tap category-based search
* Live distance calculation
* Direct phone call support
* Open location in maps
* Offline caching for low-network situations
* Clean and modern UI
* Custom animated bottom navigation bar
* Smooth animations and responsive design

---

## Tech Stack

* Flutter
* BLoC State Management
* Clean Architecture
* Geolocator
* OpenStreetMap + Overpass API
* Hive (Offline Cache)
* url_launcher

---

## Emergency Categories

* Hospital
* Pharmacy
* Petrol Pump
* ATM
* Blood Bank
* Police Station

---

## Project Structure

```bash
lib/
 ├── core/
 ├── data/
 │    ├── models/
 │    ├── services/
 ├── domain/
 ├── presentation/
 │    ├── screens/
 │    ├── widgets/
 │    ├── bloc/
 ├── main.dart
```

---

## Screenshots

Add your screenshots here.

```md
![Home Screen](assets/screenshots/home.png)
![Results Screen](assets/screenshots/results.png)
```

---

## Getting Started

### Clone Repository

```bash
git clone https://github.com/sinanmhd007/NearNow.git
```

### Navigate to Project

```bash
cd NearNow
```

### Install Dependencies

```bash
flutter pub get
```

### Run Application

```bash
flutter run
```

---

## Permissions Required

### Android

* Location Permission
* Internet Permission
* Phone Call Permission

### iOS

Configure permissions in `Info.plist`.

---

## API Used

This project uses free location data from:

* OpenStreetMap
* Overpass API

No paid APIs or Firebase services are used.

---

## Architecture

The application follows Clean Architecture with BLoC for scalable and maintainable development.

---

## Future Improvements

* SOS emergency mode
* Voice-based search
* Favorite places
* Dark mode support
* Real-time emergency alerts

---

## Author

Sinan Mhd

GitHub: [sinanmhd007](https://github.com/sinanmhd007?utm_source=chatgpt.com)
