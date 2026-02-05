export interface Location {
  region: string;
  city: string;
  barangay: string;
}

export interface Business {
  id: string;
  name: string;
  categoryId: string;
  description: string;
  phone: string;
  email: string;
  facebookLink?: string;
  websiteLink?: string;
  coverImageUrl?: string;
  logoUrl?: string;
  location: Location;
  catersOutsideArea: boolean;
  serviceAreas?: string[];
  priceRange?: string;
  ratingAvg: number;
  ratingCount: number;
  tags: string[];
  createdAt: string;
  isFeatured?: boolean;
}

export interface ServiceItem {
  id: string;
  businessId: string;
  title: string;
  description: string;
  startingPrice: number;
  unitLabel: string;
}

export interface PortfolioItem {
  id: string;
  businessId: string;
  imageUrl: string;
  caption: string;
}

export interface Post {
  id: string;
  businessId: string;
  content: string;
  images: string[];
  createdAt: string;
}

export interface Review {
  id: string;
  businessId: string;
  userName: string;
  userAvatar?: string;
  rating: number;
  comment: string;
  createdAt: string;
}

export interface Category {
  id: string;
  name: string;
  icon: string;
}

export interface RegionData {
  name: string;
  cities: CityData[];
}

export interface CityData {
  name: string;
  barangays: string[];
}
