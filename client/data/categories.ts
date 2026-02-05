import { Category } from "./models";

export const categories: Category[] = [
  { id: "host", name: "Host Services", icon: "mic" },
  { id: "planner", name: "Event Planner", icon: "calendar" },
  { id: "stylist", name: "Event Stylist", icon: "feather" },
  { id: "catering", name: "Catering", icon: "coffee" },
  { id: "photo", name: "Photo & Video", icon: "camera" },
  { id: "sound", name: "Sound & Lights", icon: "speaker" },
  { id: "venue", name: "Venue", icon: "home" },
  { id: "flowers", name: "Flowers & Decor", icon: "gift" },
  { id: "cake", name: "Cake & Desserts", icon: "heart" },
  { id: "entertainment", name: "Entertainment", icon: "music" },
];

export function getCategoryById(id: string): Category | undefined {
  return categories.find((c) => c.id === id);
}

export function getCategoryName(id: string): string {
  const category = getCategoryById(id);
  return category ? category.name : "Unknown";
}
