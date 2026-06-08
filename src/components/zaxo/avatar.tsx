'use client'

import { cn } from '@/lib/utils'
import { OnlineIndicator } from './online-indicator'
import type { ZaxoUser } from '@/lib/store'

interface AvatarProps {
  user?: ZaxoUser
  src?: string
  name?: string
  size?: 'xs' | 'sm' | 'md' | 'lg' | 'xl'
  showOnline?: boolean
  showStatusRing?: boolean
  isStatusViewed?: boolean
  className?: string
}

export function Avatar({
  user,
  src,
  name,
  size = 'md',
  showOnline = false,
  showStatusRing = false,
  isStatusViewed = false,
  className,
}: AvatarProps) {
  const sizeClasses = {
    xs: 'w-8 h-8 text-xs',
    sm: 'w-10 h-10 text-sm',
    md: 'w-12 h-12 text-base',
    lg: 'w-16 h-16 text-lg',
    xl: 'w-24 h-24 text-2xl',
  }

  const onlineSizes = {
    xs: 'sm' as const,
    sm: 'sm' as const,
    md: 'sm' as const,
    lg: 'md' as const,
    xl: 'lg' as const,
  }

  const imageSrc = src || user?.avatar || ''
  const displayName = name || user?.name || '?'
  const isOnline = user?.isOnline ?? false
  const initials = displayName
    .split(' ')
    .map((n) => n[0])
    .join('')
    .toUpperCase()
    .slice(0, 2)

  const gradientColors = [
    'from-violet-500 to-fuchsia-500',
    'from-emerald-400 to-cyan-500',
    'from-pink-500 to-rose-500',
    'from-amber-400 to-orange-500',
    'from-blue-500 to-indigo-500',
  ]
  const colorIndex = displayName.split('').reduce((acc, c) => acc + c.charCodeAt(0), 0) % gradientColors.length

  return (
    <div className={cn('relative shrink-0', className)}>
      {showStatusRing && (
        <div
          className={cn(
            'absolute -inset-1 rounded-full',
            isStatusViewed
              ? 'bg-gray-500/30'
              : 'bg-gradient-to-tr from-[#7C3AED] via-[#F72585] to-[#06D6A0]'
          )}
        />
      )}
      <div
        className={cn(
          'relative rounded-full flex items-center justify-center overflow-hidden font-semibold',
          sizeClasses[size],
          !imageSrc && `bg-gradient-to-br ${gradientColors[colorIndex]} text-white`
        )}
      >
        {imageSrc ? (
          <img
            src={imageSrc}
            alt={displayName}
            className="w-full h-full object-cover rounded-full"
          />
        ) : (
          <span>{initials}</span>
        )}
      </div>
      {showOnline && (
        <div className="absolute -bottom-0.5 -right-0.5">
          <OnlineIndicator isOnline={isOnline} size={onlineSizes[size]} />
        </div>
      )}
    </div>
  )
}
