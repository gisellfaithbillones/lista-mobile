# Lista - Event Services Directory Design Guidelines

## Brand Identity

**Purpose**: A discovery platform for event services businesses (catering, photographers, venues, etc.) - replacing Facebook browsing with organized, location-based directory listings.

**Visual Direction**: Modern travel/booking app aesthetic (Travelo-style) - soft, approachable, trustworthy. Clean and spacious with soft gradients, emphasizing content discovery and easy browsing.

**Memorable Element**: Location-first hierarchy (Region > City > Barangay) that makes local discovery effortless.

---

## Navigation Architecture

**Root Navigation**: Tab Bar (Consumer) + Separate Provider Dashboard

**Consumer Tabs** (4 tabs):
- Home (discovery feed)
- Search (with filters)
- Favorites (saved businesses)
- Profile (user settings)

**Provider Flow**: Separate entry point to Provider Dashboard (accessed via Profile tab).

**Screen List**:

**Consumer Screens:**
1. Splash/Intro - Simple onboarding
2. Home - Discovery feed with categories and location-based results
3. Search Results - Filtered business listings
4. Business Profile - Full business page with tabs
5. Reviews - Detailed reviews list
6. Favorites - Saved businesses

**Provider Screens:**
7. Provider Dashboard - Business management hub
8. Create/Edit Business (5-step form flow)
9. Manage Services - Add/edit service items
10. Manage Portfolio - Add/edit gallery items
11. Create Post - Business feed updates

---

## Screen-by-Screen Specifications

### 1. Home Screen
**Layout:**
- Transparent header with location selector (region > city > barangay dropdowns)
- Scrollable content, top inset: headerHeight + Spacing.xl
- Search bar (sticky below header)
- Horizontal category chips (scrollable)
- Sections: Featured Businesses, Recommended, Nearby (each as horizontal card carousels)

**Components:**
- Location dropdown with chevron
- Search bar with icon
- Category chip buttons (rounded, 8px radius)
- Business cards (vertical, 16px radius, with cover image, logo overlay, name, rating, location)

**Empty State**: "No businesses found in your area" with illustration (empty-location.png)

### 2. Search Results Screen
**Layout:**
- Header with back button + search query text
- Filter button in header (right)
- Scrollable list of business cards
- Bottom inset: tabBarHeight + Spacing.xl

**Components:**
- Filter bottom sheet (category, location, rating, "cater outside area" toggle)
- Business result cards (horizontal layout: thumbnail, name, category, location, rating)

**Empty State**: "No results found" with search illustration (empty-search.png)

### 3. Business Profile Screen
**Layout:**
- Collapsing header with cover image
- Floating back button (top-left, with shadow)
- Business summary card (overlaps cover): logo, name, rating, location badge, "Cater outside area" badge
- CTA buttons row: Call, Message, Save/Favorite (icons + labels)
- TabBar: Feed, Services, Portfolio, About
- Reviews preview section with "See all reviews" button
- Scrollable tabs content

**Components:**
- Collapsing toolbar with parallax effect
- Rounded summary card (24px radius, white surface)
- Icon buttons with labels
- TabBar (indicator: primary color, 3px height)
- Post cards (for Feed tab)
- Service list items (title, price, description)
- Portfolio grid (2 columns, square images, 4px gap)

**Empty States:**
- Feed: "No posts yet" (empty-feed.png)
- Services: "No services listed" (empty-services.png)
- Portfolio: "No portfolio items" (empty-portfolio.png)

### 4. Reviews Screen
**Layout:**
- Header: "Reviews" title, back button
- Rating summary card (average, star breakdown, total count)
- Scrollable list of review cards

**Components:**
- Rating bar chart (horizontal bars with percentage)
- Review cards (user name, star rating, date, comment text)

**Empty State**: "No reviews yet" with stars illustration (empty-reviews.png)

### 5. Provider Dashboard
**Layout:**
- Header: "My Business" title
- Business preview card (mini version of profile)
- Quick action buttons grid (2x2): Edit Business, Add Service, Add Portfolio, Create Post
- Stats section (placeholders: views, favorites - read-only)
- Bottom inset: tabBarHeight + Spacing.xl

**Components:**
- Business card (horizontal, tappable)
- Action buttons (rounded, 16px radius, icon + label, primary color)

### 6. Create/Edit Business Flow (5 Steps)
**Layout:**
- Header: Step indicator (1/5, 2/5...), back button
- Form content (scrollable)
- Next/Submit button (bottom, fixed)

**Step 1: Basic Info**
- Text inputs: Business name, Category dropdown, Description (multiline)

**Step 2: Contact**
- Text inputs: Phone, Email, Facebook link, Website

**Step 3: Location**
- Dependent dropdowns: Region > City > Barangay
- Toggle: "Cater outside this area"
- Chip input: Additional service areas (optional)

**Step 4: Media**
- Image pickers: Cover image, Logo (placeholder: camera icon)

**Step 5: Review & Submit**
- Summary view of all entered data
- Edit buttons for each section

**Components:**
- Form fields with floating labels
- Dropdown with modal picker
- Image upload placeholder with dashed border
- Primary button (full width, 48px height)

---

## Color Palette

**Primary**: Soft Blue `#4A90E2` (main brand color for buttons, active states)
**Primary Variant**: Navy `#2C3E50` (for text-heavy buttons, headers)
**Background**: Light gradient `#F0F4F8` to `#E8EFF5` (subtle top-to-bottom)
**Surface**: White `#FFFFFF` (cards, modals)
**Surface Variant**: Light Gray `#F7F9FB` (secondary backgrounds)

**Text Primary**: Dark Gray `#1A202C`
**Text Secondary**: Medium Gray `#718096`
**Text Disabled**: Light Gray `#CBD5E0`

**Accent**: Golden Yellow `#F6C343` (for ratings, featured badges)
**Error**: Red `#E53E3E`
**Success**: Green `#48BB78`

**Shadows**: Use soft shadows (0px 2px 8px rgba(0,0,0,0.08)) on all cards

---

## Typography

**Font Family**: Google Fonts - **Inter** (modern, legible sans-serif)

**Type Scale**:
- Hero: 32sp, Bold (for splash/intro screens)
- Title Large: 24sp, Bold (screen titles)
- Title Medium: 20sp, SemiBold (section headers)
- Body Large: 16sp, Regular (primary content)
- Body Medium: 14sp, Regular (secondary text)
- Caption: 12sp, Regular (metadata, timestamps)
- Button: 16sp, SemiBold (all caps optional)

**Line Height**: 1.5 for body text, 1.2 for titles

---

## Visual Design

**Card Style**:
- Border radius: 16px (standard), 24px (large cards like business summary)
- Elevation: soft shadow (0px 2px 8px rgba(0,0,0,0.08))
- Padding: 16px internal spacing

**Buttons**:
- Primary: Solid fill (primary color), white text, 48px height, 12px radius
- Secondary: Outline (1px primary color), primary text, 48px height, 12px radius
- Icon buttons: 40x40px, circular, subtle background on press

**Spacing System**:
- xs: 4px
- sm: 8px
- md: 12px
- lg: 16px
- xl: 24px
- xxl: 32px

**Icons**: Use Material Icons or Feather icons (consistent throughout app)

**Images**:
- Business cover: 16:9 aspect ratio
- Business logo: 1:1 aspect ratio (circular crop)
- Portfolio: 1:1 aspect ratio (square grid)

**Touch Feedback**: All interactive elements show ripple effect (Material) with 12% primary color opacity

---

## Assets to Generate

**App Identity**:
- `icon.png` - App icon (rounded square with event/location theme) - **Used**: Device home screen
- `splash-icon.png` - Simplified logo for splash screen - **Used**: App launch

**Empty States**:
- `empty-location.png` - Illustration of map marker with question mark - **Used**: Home screen when no businesses in area
- `empty-search.png` - Illustration of magnifying glass with sparkles - **Used**: Search results empty state
- `empty-feed.png` - Illustration of open notebook - **Used**: Business profile Feed tab empty state
- `empty-services.png` - Illustration of checklist - **Used**: Business profile Services tab empty state
- `empty-portfolio.png` - Illustration of image frame - **Used**: Business profile Portfolio tab empty state
- `empty-reviews.png` - Illustration of star rating outline - **Used**: Reviews screen empty state

**Placeholder Images**:
- `placeholder-cover.png` - Generic gradient cover (soft blue) - **Used**: Business card/profile default cover
- `placeholder-logo.png` - Generic circular logo (event icon) - **Used**: Business card/profile default logo
- `avatar-default.png` - User avatar placeholder - **Used**: Reviews, profile

**Style Note**: All illustrations should be minimal line art with soft blue accent color, matching the travel/booking app aesthetic. Avoid busy or cartoonish styles.