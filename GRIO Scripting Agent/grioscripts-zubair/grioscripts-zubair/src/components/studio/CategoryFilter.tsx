'use client';

import React from 'react';
import { CATEGORIES, PlatformCategory } from './types';
import { cn } from '@/lib/utils';

interface CategoryFilterProps {
  activeCategory: PlatformCategory;
  onSelectCategory: (category: PlatformCategory) => void;
  counts?: Partial<Record<PlatformCategory, number>>;
  className?: string;
  size?: 'sm' | 'md';
}

export function CategoryFilter({
  activeCategory,
  onSelectCategory,
  counts,
  className,
  size = 'md',
}: CategoryFilterProps) {
  return (
    <div
      role="group"
      aria-label="Filter platforms by category"
      className={cn('flex flex-wrap items-center gap-1.5', className)}
    >
      {CATEGORIES.map((cat) => {
        const isActive = activeCategory === cat.id;
        const count = counts?.[cat.id];

        return (
          <button
            key={cat.id}
            type="button"
            aria-pressed={isActive}
            onClick={() => onSelectCategory(cat.id)}
            className={cn(
              'rounded-pill font-medium transition-all duration-150 flex items-center gap-1.5 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-accentBlue active:scale-[0.97]',
              size === 'sm'
                ? 'px-2.5 py-1 text-[11px]'
                : 'px-3 py-1.5 text-xs',
              isActive
                ? 'bg-accentBlue/15 text-accentBlue border border-accentBlue/40 shadow-sm'
                : 'bg-elevated/60 text-textSecondary hover:text-textPrimary hover:bg-elevated border border-borderSubtle'
            )}
          >
            <span>{cat.label}</span>
            {count !== undefined && (
              <span
                className={cn(
                  'text-[10px] px-1.5 py-0.2 rounded-pill font-mono',
                  isActive
                    ? 'bg-accentBlue text-white font-semibold'
                    : 'bg-surface text-textTertiary'
                )}
              >
                {count}
              </span>
            )}
          </button>
        );
      })}
    </div>
  );
}
