# Photo Gallery App

A UIKit-based iOS application that fetches and displays photos from JSONPlaceholder API with Core Data persistence.

## Features

- 📸 Fetch photos from REST API using URLSession
- 💾 Core Data persistence with offline support
- 🖼️ Image caching for optimal performance
- 📱 Pagination (loads 30 photos at a time)
- ✏️ Edit photo titles
- 🗑️ Swipe-to-delete with confirmation
- 🚦 Loading states and error handling
- 📱 iOS 15+ support

## Architecture

The app follows the MVVM (Model-View-ViewModel) architecture pattern:

- **Models**: Data structures and Core Data entities
- **Views**: UIKit views and view controllers
- **ViewModels**: Business logic and data transformation
- **Services**: Networking, persistence, and caching

## Requirements

- iOS 15.0+
- Xcode 14.0+
- Swift 5.0+

## Installation

1. Clone the repository:
```bash
git clone https://github.com/anmolbandooni/photoGalleryApp.git
