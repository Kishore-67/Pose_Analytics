Pose Analytics
📌 GitHub Repository: https://github.com/Kishore-67/Pose_Analytics

📖 Project Overview
Pose Analytics is a Flutter mobile application that captures, analyzes, and visualizes human pose keypoints from images.
It integrates camera functionalities, image picking, backend pose detection, and real-time Firebase Firestore updates to provide an interactive and informative UI.


✨ Features
📷 Capture images using the device camera or select from gallery

☁ Upload images to backend server for pose detection

🔄 Store & retrieve pose keypoints and timestamps from Firebase Firestore

🖼 Display pose visualizations alongside captured images


⚡ Efficient image display using Flutter assets & caching

🛠 Tech Stack
Frontend: Flutter, Dart
Backend: Node.js/Express (or your backend stack — specify here)
Database: Firebase Firestore (+ optional SQLite for local storage)
Pose Detection: (e.g., MediaPipe, OpenPose, TensorFlow )

📚 Important Libraries
flutter — Core SDK for Flutter app development

camera — Capture images directly from the device

image_picker — Select images from gallery or camera

http — Make API calls to backend

cloud_firestore — Real-time Firestore database access

intl — Format timestamps

sqflite — (Optional) Store data locally

path_provider — Access device directories for storage

📂 Project Structure
bash
Copy
Edit
lib/
 ├── screens/
 │    ├── CameraScreen.dart       # Capture & upload images
 │    ├── RecordsScreen.dart      # Display pose data from Firestore
 ├── utils/
 │    ├── Db.dart                  # SQLite helper (optional)
assets/
 └── images/                       # Hardcoded demo images
⚙️ Setup Instructions


Backend server for pose detection (running and accessible)

1 Clone & Install
bash
Copy
Edit
git clone https://github.com/Kishore-67/Pose_Analytics.git
cd Pose_Analytics
flutter pub get

2 Configure Firebase
Add your google-services.json (Android) or GoogleService-Info.plist (iOS)

Update Firestore rules if needed

3 Run the App


flutter run