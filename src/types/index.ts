export type JerseyImageType =
  | "front"
  | "front_back"
  | "back"
  | "collar"
  | "sleeve"
  | "swing"
  | "other";

export interface JerseyImage {
  id: string;
  url: string;
  type: JerseyImageType;
  alt: string;
  order: number;
  isThumbnail?: boolean;
  isDefault?: boolean;
}

export interface Category {
  id: string;
  name: string;
  slug: string;
  description: string;
  image: string;
  sortOrder?: number;
  createdAt: string;
}

export interface Jersey {
  id: string;
  name: string;
  slug: string;
  categoryId: string;
  description: string;
  images: JerseyImage[];
  thumbnailImageId?: string | null;
  defaultImageId?: string | null;
  sortOrder?: number;
  createdAt: string;
  updatedAt: string;
}

export const IMAGE_TYPE_LABELS: Record<JerseyImageType, string> = {
  front: "Front View",
  front_back: "Front & Back View",
  back: "Back View",
  collar: "Collar View",
  sleeve: "Sleeve View",
  swing: "Swing Quality",
  other: "Additional View",
};

export const IMAGE_TYPE_ORDER: JerseyImageType[] = [
  "front",
  "front_back",
  "back",
  "collar",
  "sleeve",
  "swing",
  "other",
];
