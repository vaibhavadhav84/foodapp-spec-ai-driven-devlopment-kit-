export type BusinessType =
  | 'canteen'
  | 'mess'
  | 'cafe'
  | 'restaurant'
  | 'hotel'
  | 'waffle_shop'
  | 'cake_shop';

export type BusinessStatus = 'pending' | 'active' | 'suspended' | 'rejected' | 'closed';

export type OrderStatus =
  | 'pending'
  | 'accepted'
  | 'preparing'
  | 'ready'
  | 'completed'
  | 'rejected'
  | 'cancelled';

export type UserRole =
  | 'customer'
  | 'business_owner'
  | 'business_staff'
  | 'admin';

export interface BusinessAddress {
  street: string;
  city: string;
  state: string;
  pincode: string;
}

export interface Business {
  id: string;
  name: string;
  description: string;
  businessType: BusinessType;
  logo?: string;
  coverImage?: string;
  address: BusinessAddress;
  phone: string;
  status: BusinessStatus;
  isOpen: boolean;
  openingTime: string;
  closingTime: string;
  supportedOrderTypes: ('pickup' | 'delivery')[];
  ownerId: string;
  ownerName?: string;
  ownerEmail?: string;
  rating: number;
  reviewCount: number;
  commissionRate: number; // e.g. 5%
  totalRevenue: number;
  totalOrders: number;
  createdAt: string;
  updatedAt: string;
}

export interface SelectedOption {
  optionId: string;
  choiceId: string;
  choiceName: string;
  priceModifier: number;
}

export interface OrderItem {
  productId: string;
  name: string;
  image?: string;
  basePrice: number;
  selectedOptions: SelectedOption[];
  quantity: number;
  specialInstructions: string;
  itemTotal: number;
}

export interface Order {
  id: string;
  userId: string;
  customerName: string;
  customerPhone?: string;
  businessId: string;
  businessName: string;
  orderNumber: string;
  items: OrderItem[];
  subtotal: number;
  discount: number;
  tax: number;
  total: number;
  commissionEarned: number;
  orderType: 'pickup' | 'delivery';
  paymentMethod: 'cash' | 'online';
  paymentStatus: 'pending' | 'paid' | 'refunded';
  orderStatus: OrderStatus;
  rejectionReason?: string;
  createdAt: string;
  updatedAt: string;
}

export interface User {
  id: string;
  name: string;
  email: string;
  phone: string;
  role: UserRole;
  businessId?: string;
  businessName?: string;
  status: 'active' | 'banned';
  createdAt: string;
  ordersCount: number;
  totalSpent: number;
}

export interface Product {
  id: string;
  businessId: string;
  businessName: string;
  categoryId: string;
  categoryName: string;
  name: string;
  description: string;
  image?: string;
  price: number;
  isAvailable: boolean;
  isFeatured: boolean;
  createdAt: string;
}

export interface PlatformMetrics {
  totalGmv: number;
  platformEarnings: number;
  activeBusinesses: number;
  pendingApprovals: number;
  totalOrdersToday: number;
  activeOrdersNow: number;
  totalRegisteredUsers: number;
  growthRate: number;
}
