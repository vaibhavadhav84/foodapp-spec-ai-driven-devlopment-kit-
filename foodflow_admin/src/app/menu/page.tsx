'use client';

import React, { useState } from 'react';
import { UtensilsCrossed, Search, Store, Tag } from 'lucide-react';
import { StatusBadge } from '@/components/Badge';

interface MenuItem {
  id: string;
  name: string;
  category: string;
  businessName: string;
  businessType: string;
  price: number;
  isAvailable: boolean;
  isFeatured: boolean;
}

const mockDishes: MenuItem[] = [
  { id: '1', name: 'Special Executive Veg Thali', category: 'Thalis', businessName: 'TechPark Central Canteen', businessType: 'Canteen', price: 160, isAvailable: true, isFeatured: true },
  { id: '2', name: 'Masala Dosa with Sambar & Chutney', category: 'Breakfast', businessName: 'TechPark Central Canteen', businessType: 'Canteen', price: 80, isAvailable: true, isFeatured: false },
  { id: '3', name: 'Deluxe Student Mess Lunch', category: 'Meals', businessName: 'Annapurna Student Mess', businessType: 'Mess', price: 120, isAvailable: true, isFeatured: true },
  { id: '4', name: 'Iced Caramel Macchiato', category: 'Coffee & Drinks', businessName: 'Artisan Roast Café', businessType: 'Café', price: 220, isAvailable: true, isFeatured: true },
  { id: '5', name: 'Flaky Butter Croissant', category: 'Bakery', businessName: 'Artisan Roast Café', businessType: 'Café', price: 120, isAvailable: true, isFeatured: false },
  { id: '6', name: 'Belgian Chocolate Overload Waffle', category: 'Waffles', businessName: 'The Waffle Foundry', businessType: 'Waffle Shop', price: 210, isAvailable: true, isFeatured: true },
  { id: '7', name: 'Nutella Banana Crisp Waffle', category: 'Waffles', businessName: 'The Waffle Foundry', businessType: 'Waffle Shop', price: 190, isAvailable: false, isFeatured: false },
  { id: '8', name: 'Red Velvet Truffle Cake (0.5kg)', category: 'Cakes & Pastries', businessName: 'Velvet Crumbs Patisserie', businessType: 'Cake Shop', price: 450, isAvailable: true, isFeatured: true },
];

export default function MenuExplorerPage() {
  const [searchQuery, setSearchQuery] = useState('');
  const [selectedCategory, setSelectedCategory] = useState('all');

  const categories = ['all', 'Thalis', 'Breakfast', 'Meals', 'Coffee & Drinks', 'Bakery', 'Waffles', 'Cakes & Pastries'];

  const filteredDishes = mockDishes.filter((d) => {
    const matchesSearch =
      d.name.toLowerCase().includes(searchQuery.toLowerCase()) ||
      d.businessName.toLowerCase().includes(searchQuery.toLowerCase());
    const matchesCategory = selectedCategory === 'all' || d.category === selectedCategory;
    return matchesSearch && matchesCategory;
  });

  return (
    <div>
      {/* Page Header */}
      <div className="page-header">
        <div>
          <h1 className="page-title">Platform Menu & Dish Catalog</h1>
          <p className="page-subtitle">
            Search and inspect food items listed across all partner restaurants, canteens, and cafes.
          </p>
        </div>
      </div>

      {/* Filter bar */}
      <div className="filter-bar">
        <div className="search-box" style={{ width: '360px' }}>
          <Search size={18} color="#94A3B8" />
          <input
            type="text"
            placeholder="Search dishes or outlet names..."
            className="search-input"
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
          />
        </div>

        <div className="filter-group">
          <select
            className="select-dropdown"
            value={selectedCategory}
            onChange={(e) => setSelectedCategory(e.target.value)}
          >
            {categories.map((c) => (
              <option key={c} value={c}>
                {c === 'all' ? 'All Global Categories' : c}
              </option>
            ))}
          </select>
        </div>
      </div>

      {/* Dishes Table */}
      <div className="table-container">
        <table className="data-table">
          <thead>
            <tr>
              <th>Dish / Menu Item</th>
              <th>Category</th>
              <th>Offered By (Outlet)</th>
              <th>Base Price</th>
              <th>Featured</th>
              <th>Availability</th>
            </tr>
          </thead>
          <tbody>
            {filteredDishes.map((dish) => (
              <tr key={dish.id}>
                <td>
                  <div style={{ fontWeight: 700, color: '#0F172A' }}>{dish.name}</div>
                </td>
                <td>
                  <span
                    style={{
                      display: 'inline-flex',
                      alignItems: 'center',
                      gap: '4px',
                      padding: '4px 8px',
                      borderRadius: '6px',
                      background: '#F1F5F9',
                      fontSize: '0.75rem',
                      fontWeight: 600,
                    }}
                  >
                    <Tag size={12} /> {dish.category}
                  </span>
                </td>
                <td>
                  <div style={{ fontWeight: 600, color: '#4F46E5', fontSize: '0.88rem' }}>
                    {dish.businessName}
                  </div>
                  <div style={{ fontSize: '0.72rem', color: '#64748B' }}>{dish.businessType}</div>
                </td>
                <td>
                  <span style={{ fontWeight: 800 }}>₹{dish.price}</span>
                </td>
                <td>
                  {dish.isFeatured ? (
                    <span style={{ color: '#D97706', fontWeight: 700, fontSize: '0.8rem' }}>
                      ★ Featured
                    </span>
                  ) : (
                    <span style={{ color: '#94A3B8', fontSize: '0.8rem' }}>Standard</span>
                  )}
                </td>
                <td>
                  <StatusBadge
                    status={dish.isAvailable ? 'active' : 'suspended'}
                    label={dish.isAvailable ? 'In Stock' : 'Out of Stock'}
                  />
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
