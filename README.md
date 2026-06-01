# Weehena Farms — Mobile Inventory App

Flutter mobile client for the Weehena Farms inventory management system.

## Features

- User authentication with secure token storage
- Role-based access (Admin, Sales Rep, Order Manager, Security Guard, Finance Admin)
- Dashboard with KPIs, revenue chart, and recent orders
- Order management (list, detail, create, status updates, payments, security checks)
- Inventory management (products, stock levels, price tiers)
- Customer management
- Reports with CSV export
- Profile, settings, dark mode, offline cache

## Getting Started

```bash
cd weehena_farms
flutter pub get
flutter run
```

### Demo login (mock mode)

Mock data is enabled by default. Use any username and a password with at least 4 characters. Usernames containing `admin` receive the Admin role.

### Connect to live API

1. Open `lib/config/app_config.dart`
2. Set `useMockData = false`
3. Set `apiBaseUrl` to your Supabase Edge Functions or REST gateway URL

Or run with:

```bash
flutter run --dart-define=API_BASE_URL=https://your-api.example.com
```

## Project Structure

```
lib/
├── config/       # Theme, routes, app config
├── models/       # Data models
├── services/     # API, auth, storage, mock data
├── providers/    # Provider state management
├── screens/      # UI screens
├── widgets/      # Reusable widgets
└── utils/        # Helpers, validators, permissions
```

## Tech Stack

- Flutter 3.x
- Provider
- Hive + SharedPreferences + flutter_secure_storage
- HTTP client with retry and offline cache
