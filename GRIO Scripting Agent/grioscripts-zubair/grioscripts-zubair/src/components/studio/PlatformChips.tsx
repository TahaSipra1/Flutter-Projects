'use client';

import React from 'react';
import {
  ALL_PLATFORM_IDS,
  PLATFORMS_CONFIG,
  PlatformCategory,
  PlatformId,
} from './types';
import { cn } from '@/lib/utils';
import { Check, CheckSquare, Square } from 'lucide-react';

interface PlatformChipsProps {
  selectedPlatforms: PlatformId[];
  onTogglePlatform: (id: PlatformId) => void;
  onSelectAllVisible: (ids: PlatformId[]) => void;
  onDeselectAllVisible: (ids: PlatformId[]) => void;
  activeCategory: PlatformCategory;
  className?: string;
}

export function PlatformChips({
  selectedPlatforms,
  onTogglePlatform,
  onSelectAllVisible,
  onDeselectAllVisible,
  activeCategory,
  className,
}: PlatformChipsProps) {
  // Filter platforms matching activeCategory
  const visiblePlatforms = React.useMemo(() => {
    if (activeCategory === 'all') return ALL_PLATFORM_IDS;
    return ALL_PLATFORM_IDS.filter(
      (id) => PLATFORMS_CONFIG[id].category === activeCategory
    );
  }, [activeCategory]);

  const allVisibleSelected = React.useMemo(() => {
    return visiblePlatforms.every((id) => selectedPlatforms.includes(id));
  }, [visiblePlatforms, selectedPlatforms]);

  const visibleSelectedCount = React.useMemo(() => {
    return visiblePlatforms.filter((id) => selectedPlatforms.includes(id)).length;
  }, [visiblePlatforms, selectedPlatforms]);

  return (
    <div className={cn('flex flex-col gap-2.5', className)}>
      {/* Action header bar */}
      <div className="flex items-center justify-between text-xs text-textSecondary px-0.5">
        <div className="flex items-center gap-1.5 font-medium">
          <span className="text-textPrimary font-semibold">
            {selectedPlatforms.length}
          </span>
          <span>of {ALL_PLATFORM_IDS.length} Platforms Active</span>
        </div>

        <div className="flex items-center gap-2">
          {allVisibleSelected ? (
            <button
              type="button"
              onClick={() => onDeselectAllVisible(visiblePlatforms)}
              className="text-[11px] text-textSecondary hover:text-textPrimary hover:underline transition-colors flex items-center gap-1"
            >
              <Square className="w-3 h-3 text-textTertiary" />
              <span>Deselect</span>
            </button>
          ) : (
            <button
              type="button"
              onClick={() => onSelectAllVisible(visiblePlatforms)}
              className="text-[11px] text-accentBlue hover:text-accentBlueHover hover:underline transition-colors flex items-center gap-1 font-medium"
            >
              <CheckSquare className="w-3 h-3" />
              <span>Select All</span>
            </button>
          )}
        </div>
      </div>

      {/* Grid of multi-select chips */}
      <div
        role="group"
        aria-label="Target platforms selection"
        className="grid grid-cols-2 gap-2"
      >
        {visiblePlatforms.map((id) => {
          const cfg = PLATFORMS_CONFIG[id];
          const isSelected = selectedPlatforms.includes(id);

          return (
            <button
              key={id}
              type="button"
              role="checkbox"
              aria-checked={isSelected}
              onClick={() => onTogglePlatform(id)}
              className={cn(
                'group relative rounded-chip px-2.5 py-2 text-left border transition-all duration-150 flex items-center justify-between gap-2 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-accentBlue active:scale-[0.98]',
                isSelected
                  ? 'bg-elevated/90 border-[#454546] shadow-sm'
                  : 'bg-surface/60 border-borderSubtle text-textSecondary hover:border-borderHover hover:text-textPrimary hover:bg-elevated/40'
              )}
            >
              <div className="flex items-center gap-2 min-w-0">
                {/* Brand color indicator pill */}
                <span
                  className="w-2 h-2 rounded-full shrink-0 shadow-sm"
                  style={{ backgroundColor: cfg.brandColor }}
                  aria-hidden="true"
                />

                <span
                  className={cn(
                    'text-xs truncate transition-colors',
                    isSelected
                      ? 'text-textPrimary font-medium'
                      : 'text-textSecondary group-hover:text-textPrimary'
                  )}
                >
                  {cfg.name}
                </span>
              </div>

              {/* Selection Checkmark */}
              <div
                className={cn(
                  'w-4 h-4 rounded-sm flex items-center justify-center shrink-0 border transition-all',
                  isSelected
                    ? 'bg-accentBlue border-accentBlue text-white'
                    : 'border-borderSubtle/80 bg-surface/80 text-transparent group-hover:border-borderHover'
                )}
                aria-hidden="true"
              >
                <Check className="w-3 h-3 stroke-[2.5]" />
              </div>
            </button>
          );
        })}
      </div>
    </div>
  );
}
