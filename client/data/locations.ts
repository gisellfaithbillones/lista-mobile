import { RegionData } from "./models";

export const locationData: RegionData[] = [
  {
    name: "Metro Manila",
    cities: [
      {
        name: "Manila",
        barangays: ["Ermita", "Malate", "Intramuros", "Sampaloc", "Tondo", "Binondo"],
      },
      {
        name: "Makati",
        barangays: ["Poblacion", "Bel-Air", "San Lorenzo", "Legaspi Village", "Salcedo Village"],
      },
      {
        name: "Quezon City",
        barangays: ["Diliman", "Cubao", "Fairview", "Novaliches", "Commonwealth"],
      },
      {
        name: "Pasig",
        barangays: ["Ortigas", "Kapitolyo", "Ugong", "Manggahan", "Pinagbuhatan"],
      },
      {
        name: "Taguig",
        barangays: ["BGC", "Fort Bonifacio", "Ususan", "Signal Village", "Western Bicutan"],
      },
    ],
  },
  {
    name: "Central Luzon",
    cities: [
      {
        name: "Angeles City",
        barangays: ["Balibago", "Anunas", "Malabanias", "Pulung Maragul", "Cutcut"],
      },
      {
        name: "San Fernando",
        barangays: ["Dolores", "San Agustin", "Santo Rosario", "Calulut", "Del Pilar"],
      },
      {
        name: "Clark",
        barangays: ["Clark Freeport", "Margot", "Sapang Bato"],
      },
    ],
  },
  {
    name: "Calabarzon",
    cities: [
      {
        name: "Tagaytay",
        barangays: ["Maharlika", "Silang Junction", "Mendez Crossing", "Kaybagal"],
      },
      {
        name: "Antipolo",
        barangays: ["Dela Paz", "Mayamot", "San Jose", "Cupang", "Mambugan"],
      },
      {
        name: "Calamba",
        barangays: ["Parian", "Real", "Canlubang", "Crossing", "Palo Alto"],
      },
    ],
  },
  {
    name: "Central Visayas",
    cities: [
      {
        name: "Cebu City",
        barangays: ["Lahug", "Mabolo", "Banilad", "IT Park", "Fuente"],
      },
      {
        name: "Mandaue",
        barangays: ["Centro", "Subangdaku", "Tipolo", "Banilad", "Casili"],
      },
      {
        name: "Lapu-Lapu",
        barangays: ["Mactan", "Punta Engano", "Maribago", "Basak", "Pusok"],
      },
    ],
  },
  {
    name: "Davao Region",
    cities: [
      {
        name: "Davao City",
        barangays: ["Poblacion", "Lanang", "Buhangin", "Ecoland", "Matina"],
      },
      {
        name: "Tagum",
        barangays: ["Magugpo", "Visayan Village", "New Balamban", "Apokon"],
      },
    ],
  },
];

export function getRegions(): string[] {
  return locationData.map((r) => r.name);
}

export function getCitiesByRegion(region: string): string[] {
  const regionData = locationData.find((r) => r.name === region);
  return regionData ? regionData.cities.map((c) => c.name) : [];
}

export function getBarangaysByCity(region: string, city: string): string[] {
  const regionData = locationData.find((r) => r.name === region);
  if (!regionData) return [];
  const cityData = regionData.cities.find((c) => c.name === city);
  return cityData ? cityData.barangays : [];
}
