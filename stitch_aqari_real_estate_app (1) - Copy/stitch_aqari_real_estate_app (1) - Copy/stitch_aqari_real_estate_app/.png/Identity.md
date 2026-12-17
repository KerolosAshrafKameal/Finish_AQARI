---
name: Aqari Luxury Real Estate
colors:
  surface: '#fbf9f5'
  surface-dim: '#dbdad6'
  surface-bright: '#fbf9f5'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f5f3ef'
  surface-container: '#efeeea'
  surface-container-high: '#eae8e4'
  surface-container-highest: '#e4e2de'
  on-surface: '#1b1c1a'
  on-surface-variant: '#44474d'
  inverse-surface: '#30312e'
  inverse-on-surface: '#f2f0ed'
  outline: '#75777e'
  outline-variant: '#c5c6ce'
  surface-tint: '#505f7b'
  primary: '#000616'
  on-primary: '#ffffff'
  primary-container: '#0f1f38'
  on-primary-container: '#7887a5'
  inverse-primary: '#b8c7e7'
  secondary: '#725b38'
  on-secondary: '#ffffff'
  secondary-container: '#fedeb2'
  on-secondary-container: '#78603e'
  tertiary: '#000904'
  on-tertiary: '#ffffff'
  tertiary-container: '#002516'
  on-tertiary-container: '#009a6a'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#d6e3ff'
  primary-fixed-dim: '#b8c7e7'
  on-primary-fixed: '#0b1b34'
  on-primary-fixed-variant: '#384762'
  secondary-fixed: '#fedeb2'
  secondary-fixed-dim: '#e0c298'
  on-secondary-fixed: '#281800'
  on-secondary-fixed-variant: '#584323'
  tertiary-fixed: '#6ffbbe'
  tertiary-fixed-dim: '#4edea3'
  on-tertiary-fixed: '#002113'
  on-tertiary-fixed-variant: '#005236'
  background: '#fbf9f5'
  on-background: '#1b1c1a'
  surface-variant: '#e4e2de'
typography:
  headline-xl:
    fontFamily: Inter
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Inter
    fontSize: 26px
    fontWeight: '700'
    lineHeight: 34px
    letterSpacing: -0.015em
  headline-md:
    fontFamily: Inter
    fontSize: 22px
    fontWeight: '600'
    lineHeight: 28px
    letterSpacing: -0.01em
  headline-sm:
    fontFamily: Inter
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
    letterSpacing: -0.005em
  body-lg:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  body-sm:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 16px
  label-lg:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 18px
    letterSpacing: 0.01em
  label-md:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.02em
  label-sm:
    fontFamily: Inter
    fontSize: 10px
    fontWeight: '700'
    lineHeight: 14px
    letterSpacing: 0.04em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1rem
  margin: 1.25rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
---

## Brand & Style

This design system targets high-net-worth buyers, investors, and expatriates seeking premier residential and commercial properties across Egypt’s most prestigious locales—including New Cairo, Sheikh Zayed, the New Administrative Capital, El Gouna, the North Coast, Maadi, and Zamalek.

The visual mood blends architectural refinement with Mediterranean and Nile-inspired luxury. The aesthetic combines clean modernist discipline with warm, tactile Egyptian ivory undertones and subtle champagne gold touches derived from the sculpted metallic monogram emblem. The emotional objective is serenity, unquestioned trust, exclusive access, and effortless navigation on mobile devices.

### Design Movements
- **Warm Editorial Minimalism:** Airy layouts, deliberate breathing room, generous padding, and tailored typographic hierarchy.
- **Architectural Tactility:** Subtle, warm-tinted micro-shadows, layered ivory surfaces, and hairline separation that mirror high-end architectural blueprints and interior finishes.

## Colors

The color system is anchored in architectural contrast between the deep oceanic Nile navy and warm Egyptian sand ivory.

- **Primary (`#0F1F38`):** Deep Nile Navy. Used for core navigation, high-emphasis text, primary action buttons, key landmarks, and brand focal points.
- **Secondary / Accent (`#C5A880`):** Champagne Gold. Directly extracted from the architectural logo motif. Applied thoughtfully to key highlights, badges, premium tier tags, selected states, verified developer seals, and active tab indicators.
- **Tertiary / Success (`#10B981`):** Emerald Green. Represents verified statuses, payment success, available units, and investment yields.
- **Error (`#EF4444`):** Soft Carmine Red. For destructive actions, invalid fields, and unavailable listing flags.
- **Neutral Background (`#FBF9F5`):** Warm Ivory / Limestone. Serves as the global canvas background to soften screen glare and impart warmth.
- **Surface (`#FFFFFF`):** Crisp pure white used for elevated cards, modal sheets, and floating input shells.
- **Text Primary (`#1A1A1A`):** Deep Charcoal for absolute legibility on high-density displays.
- **Text Secondary (`#64748B`):** Muted Slate Gray for subheadings, listing specifications (bedrooms, square meters, floor), and metadata.

## Typography

The typographic balance is engineered for bilingual luxury real estate presentation.

- **Primary Typeface:** `Inter` handles English UI strings, technical spec sheets, and currency values with clarity.
- **Bilingual Arabic Pairing:** For Arabic localizations, the counterpart token maps to `IBM Plex Sans Arabic` or `Cairo`, ensuring matching optical x-heights and dignified curves for Egyptian property titles and location taxonomies.
- **Numbers and Pricing:** Currency figures in Egyptian Pounds (`EGP` / `ج.م`) must use tabular figures (`font-variant-numeric: tabular-nums`) with semi-bold to bold weight, ensuring clean scanning in property lists and mortgage calculators.

## Layout & Spacing

This design system is tailored for modern mobile touchpoints (nominal canvas width: 390px, stretching fluidly across compact and plus-sized mobile viewports).

- **Screen Safe Margins:** Screen margins are set to `1.25rem` (20px) on mobile edges to maintain an open luxury layout while preventing edge touch collisions.
- **Grid Structure:** A 4-column fluid mobile grid with `1rem` (16px) gutters provides structure for dual-card property feeds, photo grids, and amenity lists. Full-bleed carousels retain 20px leading offset.
- **Vertical Spacing:** Vertical component rhythm adheres to a strict 8px incremental scale (`space-xs` = 4px, `space-sm` = 8px, `space-md` = 16px, `space-lg` = 24px, `space-xl` = 32px) to guarantee breathing room around architectural photography and developmental masterplans.

## Elevation & Depth

Visual depth avoids heavy artificial drop shadows in favor of ambient, sunlit architectural warmth.

- **Ambient Sunlit Elevation:** Shadows utilize low opacity (4% to 8%) with warm undertones tinted by Deep Navy and Raw Umber rather than sterile black:
  - *Card Base (Elevation 1):* `0 2px 10px rgba(15, 31, 56, 0.04), 0 1px 3px rgba(15, 31, 56, 0.02)`
  - *Floating Bars / Bottom Navigation (Elevation 2):* `0 8px 24px rgba(15, 31, 56, 0.08)`
  - *Modals & Filter Bottom Sheets (Elevation 3):* `0 16px 36px rgba(15, 31, 56, 0.14)`
- **Architectural Borders:** Cards and elevated containers pair ambient shadows with a crisp 1px hairline border: `rgba(15, 31, 56, 0.06)` or `rgba(197, 168, 128, 0.2)` on featured compounds.
- **Logo Integration:** The brand emblem asset is placed cleanly over transparent backdrops, white floating app bars, or deep navy headers without artificial bounding containers.

## Shapes

The shape system balances structural architectural stability with contemporary mobile tactility:

- **Standard Containers & Cards (`rounded-md` / 12px):** Used for real estate listing cards, interactive map cards, floor plan containers, and form fields.
- **Surface Sheets (`rounded-lg` / 16px to 24px):** Top corners of bottom sheets, gallery viewports, and detail view modal containers.
- **Pills & Chips (`rounded-full`):** Category filters (e.g., "Penthouses", "Twin Houses", "Chalets"), city switchers ("New Cairo", "El Gouna"), and actionable status tags.

## Components

### Buttons
- **Primary Action:** Solid Deep Navy (`#0F1F38`) background, white text (`#FFFFFF`), 12px corner radius, 52px height for mobile ergonomics, font `label-lg`.
- **Secondary Action:** Transparent background with a 1.5px Champagne Gold (`#C5A880`) or Deep Navy border, matching text color, 12px corner radius.
- **Floating Contact / Inquire Action:** Deep Navy or Champagne Gold bottom dock with quick actions: WhatsApp direct link, phone call, and book a private tour.

### Real Estate Cards
- **Property Listing Card:** White (`#FFFFFF`) surface with subtle warm border and Elevation 1. Contains a 16:10 or 4:3 high-res photo with 10px inner radius, champagne badge showing location ("Zayed Dunes, Sheikh Zayed"), bold price in EGP (`12,500,000 ج.م`), and an icon row (bed, bath, m² area).
- **Featured Developer / Compound Card:** Dual-layer card with subtle champagne accent trim, verified developer badge, and handover date tag.

### Chips & Filters
- **Pill Filters:** 36px height, rounded-full. Inactive state: White surface with 1px border (`#E2E8F0`), text Slate Gray (`#64748B`). Active state: Solid Deep Navy (`#0F1F38`) with white text, or Champagne Gold outline with gold fill tint at 10%.

### Input Fields & Search Bars
- **Search Header:** 48px to 52px height, white background, subtle hairline border, magnifying icon in slate gray, placeholder text in warm gray, with a dedicated filter trigger on the trailing edge.
- **Form Controls:** 48px height with 12px radius, `#FFFFFF` fill, `#E2E8F0` border, shifting to `#0F1F38` on focus with a 2px Champagne halo (`rgba(197, 168, 128, 0.25)`).

### Badges & Status Indicators
- **Price Tag:** High-contrast crisp badge; bold typography paired with localized Egyptian currency format.
- **Delivery Status:** Soft green capsule (`#ECFDF5`) with emerald text (`#059669`) for "Ready to Move"; warm neutral capsule for "Under Construction".