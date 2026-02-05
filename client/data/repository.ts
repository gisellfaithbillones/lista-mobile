import AsyncStorage from "@react-native-async-storage/async-storage";
import { Business, ServiceItem, PortfolioItem, Post, Review } from "./models";
import { mockBusinesses, mockServices, mockPortfolio, mockPosts, mockReviews } from "./mockData";

const STORAGE_KEYS = {
  BUSINESSES: "@eventdir_businesses",
  SERVICES: "@eventdir_services",
  PORTFOLIO: "@eventdir_portfolio",
  POSTS: "@eventdir_posts",
  REVIEWS: "@eventdir_reviews",
  FAVORITES: "@eventdir_favorites",
  MY_BUSINESS: "@eventdir_my_business",
  INITIALIZED: "@eventdir_initialized",
};

export async function initializeData(): Promise<void> {
  try {
    const initialized = await AsyncStorage.getItem(STORAGE_KEYS.INITIALIZED);
    if (!initialized) {
      await AsyncStorage.setItem(STORAGE_KEYS.BUSINESSES, JSON.stringify(mockBusinesses));
      await AsyncStorage.setItem(STORAGE_KEYS.SERVICES, JSON.stringify(mockServices));
      await AsyncStorage.setItem(STORAGE_KEYS.PORTFOLIO, JSON.stringify(mockPortfolio));
      await AsyncStorage.setItem(STORAGE_KEYS.POSTS, JSON.stringify(mockPosts));
      await AsyncStorage.setItem(STORAGE_KEYS.REVIEWS, JSON.stringify(mockReviews));
      await AsyncStorage.setItem(STORAGE_KEYS.FAVORITES, JSON.stringify([]));
      await AsyncStorage.setItem(STORAGE_KEYS.INITIALIZED, "true");
    }
  } catch (error) {
    console.error("Error initializing data:", error);
  }
}

export async function getAllBusinesses(): Promise<Business[]> {
  try {
    const data = await AsyncStorage.getItem(STORAGE_KEYS.BUSINESSES);
    return data ? JSON.parse(data) : mockBusinesses;
  } catch {
    return mockBusinesses;
  }
}

export async function getBusinessById(id: string): Promise<Business | undefined> {
  const businesses = await getAllBusinesses();
  return businesses.find((b) => b.id === id);
}

export async function getFeaturedBusinesses(): Promise<Business[]> {
  const businesses = await getAllBusinesses();
  return businesses.filter((b) => b.isFeatured);
}

export async function getBusinessesByCategory(categoryId: string): Promise<Business[]> {
  const businesses = await getAllBusinesses();
  return businesses.filter((b) => b.categoryId === categoryId);
}

export async function getBusinessesByLocation(region?: string, city?: string): Promise<Business[]> {
  const businesses = await getAllBusinesses();
  return businesses.filter((b) => {
    if (region && b.location.region !== region) return false;
    if (city && b.location.city !== city) return false;
    return true;
  });
}

export async function searchBusinesses(query: string): Promise<Business[]> {
  const businesses = await getAllBusinesses();
  const lowerQuery = query.toLowerCase();
  return businesses.filter((b) =>
    b.name.toLowerCase().includes(lowerQuery) ||
    b.description.toLowerCase().includes(lowerQuery) ||
    b.tags.some((t) => t.toLowerCase().includes(lowerQuery))
  );
}

export async function addBusiness(business: Omit<Business, "id" | "createdAt" | "ratingAvg" | "ratingCount">): Promise<Business> {
  const businesses = await getAllBusinesses();
  const newBusiness: Business = {
    ...business,
    id: Date.now().toString(),
    createdAt: new Date().toISOString().split("T")[0],
    ratingAvg: 0,
    ratingCount: 0,
  };
  businesses.push(newBusiness);
  await AsyncStorage.setItem(STORAGE_KEYS.BUSINESSES, JSON.stringify(businesses));
  return newBusiness;
}

export async function updateBusiness(id: string, updates: Partial<Business>): Promise<Business | undefined> {
  const businesses = await getAllBusinesses();
  const index = businesses.findIndex((b) => b.id === id);
  if (index === -1) return undefined;
  businesses[index] = { ...businesses[index], ...updates };
  await AsyncStorage.setItem(STORAGE_KEYS.BUSINESSES, JSON.stringify(businesses));
  return businesses[index];
}

export async function getServicesByBusinessId(businessId: string): Promise<ServiceItem[]> {
  try {
    const data = await AsyncStorage.getItem(STORAGE_KEYS.SERVICES);
    const services: ServiceItem[] = data ? JSON.parse(data) : mockServices;
    return services.filter((s) => s.businessId === businessId);
  } catch {
    return mockServices.filter((s) => s.businessId === businessId);
  }
}

export async function addService(service: Omit<ServiceItem, "id">): Promise<ServiceItem> {
  const data = await AsyncStorage.getItem(STORAGE_KEYS.SERVICES);
  const services: ServiceItem[] = data ? JSON.parse(data) : mockServices;
  const newService: ServiceItem = { ...service, id: Date.now().toString() };
  services.push(newService);
  await AsyncStorage.setItem(STORAGE_KEYS.SERVICES, JSON.stringify(services));
  return newService;
}

export async function getPortfolioByBusinessId(businessId: string): Promise<PortfolioItem[]> {
  try {
    const data = await AsyncStorage.getItem(STORAGE_KEYS.PORTFOLIO);
    const portfolio: PortfolioItem[] = data ? JSON.parse(data) : mockPortfolio;
    return portfolio.filter((p) => p.businessId === businessId);
  } catch {
    return mockPortfolio.filter((p) => p.businessId === businessId);
  }
}

export async function addPortfolioItem(item: Omit<PortfolioItem, "id">): Promise<PortfolioItem> {
  const data = await AsyncStorage.getItem(STORAGE_KEYS.PORTFOLIO);
  const portfolio: PortfolioItem[] = data ? JSON.parse(data) : mockPortfolio;
  const newItem: PortfolioItem = { ...item, id: Date.now().toString() };
  portfolio.push(newItem);
  await AsyncStorage.setItem(STORAGE_KEYS.PORTFOLIO, JSON.stringify(portfolio));
  return newItem;
}

export async function getPostsByBusinessId(businessId: string): Promise<Post[]> {
  try {
    const data = await AsyncStorage.getItem(STORAGE_KEYS.POSTS);
    const posts: Post[] = data ? JSON.parse(data) : mockPosts;
    return posts.filter((p) => p.businessId === businessId).sort((a, b) => 
      new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime()
    );
  } catch {
    return mockPosts.filter((p) => p.businessId === businessId);
  }
}

export async function addPost(post: Omit<Post, "id" | "createdAt">): Promise<Post> {
  const data = await AsyncStorage.getItem(STORAGE_KEYS.POSTS);
  const posts: Post[] = data ? JSON.parse(data) : mockPosts;
  const newPost: Post = { 
    ...post, 
    id: Date.now().toString(),
    createdAt: new Date().toISOString().split("T")[0],
  };
  posts.push(newPost);
  await AsyncStorage.setItem(STORAGE_KEYS.POSTS, JSON.stringify(posts));
  return newPost;
}

export async function getReviewsByBusinessId(businessId: string): Promise<Review[]> {
  try {
    const data = await AsyncStorage.getItem(STORAGE_KEYS.REVIEWS);
    const reviews: Review[] = data ? JSON.parse(data) : mockReviews;
    return reviews.filter((r) => r.businessId === businessId).sort((a, b) =>
      new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime()
    );
  } catch {
    return mockReviews.filter((r) => r.businessId === businessId);
  }
}

export async function getFavorites(): Promise<string[]> {
  try {
    const data = await AsyncStorage.getItem(STORAGE_KEYS.FAVORITES);
    return data ? JSON.parse(data) : [];
  } catch {
    return [];
  }
}

export async function toggleFavorite(businessId: string): Promise<boolean> {
  const favorites = await getFavorites();
  const index = favorites.indexOf(businessId);
  if (index === -1) {
    favorites.push(businessId);
  } else {
    favorites.splice(index, 1);
  }
  await AsyncStorage.setItem(STORAGE_KEYS.FAVORITES, JSON.stringify(favorites));
  return index === -1;
}

export async function getFavoriteBusinesses(): Promise<Business[]> {
  const favorites = await getFavorites();
  const businesses = await getAllBusinesses();
  return businesses.filter((b) => favorites.includes(b.id));
}

export async function getMyBusiness(): Promise<Business | null> {
  try {
    const data = await AsyncStorage.getItem(STORAGE_KEYS.MY_BUSINESS);
    return data ? JSON.parse(data) : null;
  } catch {
    return null;
  }
}

export async function setMyBusiness(businessId: string): Promise<void> {
  await AsyncStorage.setItem(STORAGE_KEYS.MY_BUSINESS, JSON.stringify(businessId));
}
