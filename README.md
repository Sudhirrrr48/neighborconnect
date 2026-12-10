# NeighborConnect

An community assistance mobile application built with **Flutter** and **SQLite** (`sqflite`), designed to connect neighbors for local help requests and offers.

## Features

- **User Authentication & Sessions:** Local account registration, login, and persistent user session handling.
- **Help Requests & Offers:** Create, browse, and respond to neighborhood help posts.
- **Category Management:** Filter and organize requests by support category.
- **Notifications & Activity Tracking:** Track request statuses, help offers, and user activity history.
- **Offline-First Storage:** Fully functional local data persistence powered by SQLite (`sqflite`).

## Tech Stack

- **Framework:** Flutter (Dart)
- **Local Database:** SQLite (`sqflite`)

**Note:** Because NeighborConnect uses sqflite for local device storage, the SQLite database (neighborconnect.db) is created automatically on first launch with no cloud keys or server setup needed.

## Getting Started
1. **Clone the repository**
   ```bash
   git clone [https://github.com/your-username/neighborconnect.git](https://github.com/your-username/neighborconnect.git)
   cd neighborconnect

2. **Install dependencies**
   ```bash
   flutter pub get

3. **Run the app**
   ```bash
   flutter run

## Future Improvements

- **Cloud Sync & Backend Integration:** Sync local SQLite records with a cloud database (e.g., Firebase or Node.js/MongoDB) for multi-device access and real-time updates.
- **Push Notifications:** Real-time alerts for new neighborhood requests and accepted help offers.
- **Location-Based Filtering:** Interactive map view and radius-based filtering to find nearby requests.
- **In-App Messaging:** Direct chat between requesters and volunteers to coordinate assistance.
- **User Verification & Ratings:** Neighbor trust badges, community reviews, and completion ratings.
