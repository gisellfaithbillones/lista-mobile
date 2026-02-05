# Lista - Event Services Directory

## Overview

Lista is a mobile-first directory platform for event services businesses (catering, photographers, venues, event planners, etc.) built with React Native/Expo. The app replaces the need to browse Facebook for local service providers by offering organized, location-based directory listings with a modern travel/booking app aesthetic.

The platform serves two user types:
- **Consumers**: Browse, search, and discover event service providers with location-based filtering (Region > City > Barangay hierarchy)
- **Providers**: Create and manage business listings, portfolios, and service offerings

Currently in Phase 1 (discovery + listings), with booking functionality planned for future phases.

## User Preferences

Preferred communication style: Simple, everyday language.

## System Architecture

### Client Architecture (React Native/Expo)
- **Framework**: Expo SDK 54 with React Native 0.81, targeting Android-first with iOS and web support
- **Navigation**: React Navigation v7 with native stack navigators and bottom tabs
- **State Management**: TanStack React Query for server state, local state with React hooks
- **Styling**: Custom theme system with light/dark mode support via `useTheme` hook
- **Animations**: React Native Reanimated for smooth micro-interactions
- **Data Layer**: AsyncStorage-based repository pattern with mock data for offline-first development

### Server Architecture (Express)
- **Runtime**: Node.js with TypeScript via tsx
- **Framework**: Express 5 with CORS handling for Replit domains
- **Database**: PostgreSQL with Drizzle ORM (schema defined, not yet fully integrated)
- **API Pattern**: RESTful routes prefixed with `/api`

### Key Design Patterns

1. **Repository Pattern**: `client/data/repository.ts` abstracts data access, currently using AsyncStorage with mock data, designed for easy backend migration

2. **Component Composition**: Reusable themed components (`ThemedText`, `ThemedView`, `Button`, `Card`) with consistent styling

3. **Navigation Structure**:
   - Root Stack: Main tabs + modal screens (SearchResults, BusinessProfile, Reviews, ProviderDashboard, CreateBusiness)
   - Tab Navigator: Home, Favorites, Profile
   - Each tab has its own stack navigator

4. **Theme System**: Centralized in `client/constants/theme.ts` with Colors, Spacing, Typography, BorderRadius, and Shadows

### Data Models
Located in `client/data/models.ts`:
- **Business**: Core entity with location hierarchy, category, ratings, and provider details
- **ServiceItem**: Services offered by a business with pricing
- **PortfolioItem**: Gallery items for business portfolios
- **Post**: Business feed updates
- **Review**: Customer reviews with ratings

### Location Hierarchy
Philippines-focused with three-level filtering:
- Region (e.g., Metro Manila, Central Luzon)
- City/Municipality
- Barangay

## External Dependencies

### Core Framework
- **Expo SDK 54**: Mobile development platform with managed workflow
- **React Native 0.81**: Cross-platform mobile framework

### Database & ORM
- **PostgreSQL**: Primary database (provisioned via Replit)
- **Drizzle ORM**: Type-safe SQL query builder with Zod schema validation

### UI & Animation
- **React Native Reanimated**: Animation library for smooth interactions
- **Expo Image**: Optimized image loading
- **Expo Blur/Glass Effect**: Visual effects for headers and overlays
- **@expo/vector-icons (Feather)**: Icon set

### Navigation
- **React Navigation v7**: Native stack and bottom tab navigation
- **react-native-screens**: Native screen primitives
- **react-native-gesture-handler**: Touch gesture handling

### State & Data
- **TanStack React Query**: Server state management and caching
- **@react-native-async-storage/async-storage**: Local data persistence

### Fonts
- **@expo-google-fonts/inter**: Primary UI font family

### Development
- **tsx**: TypeScript execution for server
- **drizzle-kit**: Database migration tooling
- **ESLint + Prettier**: Code quality and formatting