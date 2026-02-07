# ExpireSensor - Food Dashboard Update

## New Features Added

### 1. Updated Authentication Screen
- ✅ Changed "Welcome Back" to "Welcome"
- ✅ Clear messaging for both new and existing users
- ✅ Google Sign-In only authentication (no other methods)
- ✅ Automatic account creation for new users

### 2. Food Dashboard
A comprehensive food donation system has been added with the following features:

#### Food Dashboard Screen (`food_dashboard_screen.dart`)
- **Statistics Cards**: Shows available donations, completed donations, and NGO count
- **My Donations**: List of user's food donations with status tracking
- **Floating Action Button**: Quick access to donate food
- **Status Indicators**: Visual indicators for 'available', 'donated', and 'requested' statuses

#### Add Food Donation (`add_food_donation_screen.dart`)
- **Food Details**: Name, description, quantity, and unit selection
- **Photo Capture**: Optional food image
- **Location**: Pickup address for food collection
- **Date Selection**: When the food will be available
- **Form Validation**: Ensures all required fields are filled

#### NGO Integration (`ngo_list_screen.dart`)
- **Partner Organizations**: List of verified NGOs
- **NGO Details**: Contact information, address, verification status
- **Direct Contact**: Quick access to NGO contact details

### 3. Database Schema Updates
New tables added to SQLite database:

#### `food_donations` table:
- id, userId, foodName, description
- quantity, unit, imagePath
- availableDate, status, ngoId, ngoName
- createdAt, address, latitude, longitude

#### `ngos` table:
- id, name, description, address
- latitude, longitude, contactPhone, contactEmail
- logoUrl, isVerified, registeredAt

### 4. Sample NGOs
Three verified NGOs pre-loaded:
1. **Food Bank India** (Delhi) - Distributing surplus food to underprivileged communities
2. **Feeding India** (Mumbai) - Fighting hunger and food wastage across India
3. **Annakshetra** (Bangalore) - Zero hunger initiative for street children and elderly

### 5. New Data Models
- `FoodDonation` model with full CRUD operations
- `NGO` model with location-based distance calculation
- `FoodDonationRepository` for state management

### 6. Home Screen Updates
- Added "Food Dashboard" card on home screen
- Beautiful gradient design matching app theme
- Icon: Heart (❤️) to represent food donation
- Color: Green (#10B981) for sustainability theme

## How It Works

### For Users Donating Food:
1. Open app and sign in with Google
2. Navigate to "Food Dashboard" from home screen
3. Tap "Donate Food" floating button
4. Fill in food details (name, quantity, description, address)
5. Optionally add a photo
6. Select availability date
7. Submit donation
8. Track donation status in dashboard

### Connecting with NGOs:
1. From Food Dashboard, users can tap the location icon
2. View list of verified partner NGOs
3. See NGO details, contact information
4. NGOs receive notification of available food (future feature)
5. NGOs can contact user to arrange pickup

## Technical Implementation

### State Management
- Uses Provider package for reactive state updates
- Separate repositories for Products, Auth, and Food Donations
- Real-time UI updates when donations are added/removed

### Data Persistence
- SQLite database with version 4 schema
- Automatic migration from previous versions
- Efficient queries with proper indexing

### UI/UX
- Material Design 3 principles
- Gradient backgrounds
- Card-based layouts
- Smooth animations and transitions
- Responsive design

## Files Modified/Created

### New Files:
1. `lib/data/models/food_donation.dart` - Food donation model
2. `lib/data/models/ngo.dart` - NGO model with location features
3. `lib/data/repositories/food_donation_repository.dart` - State management
4. `lib/ui/screens/food_dashboard_screen.dart` - Main dashboard
5. `lib/ui/screens/add_food_donation_screen.dart` - Donation form
6. `lib/ui/screens/ngo_list_screen.dart` - NGO directory

### Modified Files:
1. `lib/main.dart` - Added FoodDonationRepository provider
2. `lib/services/database_helper.dart` - Database schema v4, new tables
3. `lib/ui/screens/auth_screen.dart` - Updated welcome message
4. `lib/ui/screens/home_screen.dart` - Added Food Dashboard navigation

## Color Scheme
- **Food Dashboard**: Green (#10B981) - Sustainability & Growth
- **NGOs**: Pink (#EC4899) - Care & Support  
- **Primary**: Indigo (#6366F1) - Trust & Technology

## Future Enhancements (Not Implemented)
- Real-time notifications to NGOs
- GPS-based NGO sorting by distance
- In-app messaging between donors and NGOs
- Photo upload to cloud storage
- Rating system for NGOs
- Donation history with statistics
- CO2 footprint saved calculation
- Social sharing of donation impact

## Building the APK

Run the following commands:
```bash
flutter clean
flutter pub get
flutter build apk --release
```

APK will be located at:
`build/app/outputs/flutter-apk/app-release.apk`
