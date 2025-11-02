# Street Art Licensing Platform Contracts

## Overview

This pull request introduces two Clarity smart contracts that create a comprehensive blockchain-based system for street art licensing. The platform enables artists to register their street artworks with verifiable authorship and location data, while providing businesses a legal framework to license these artworks for commercial use with automated royalty payments to artists.

## Contracts Added

### 1. art-registry.clar (326 lines)

A comprehensive registration and verification system for street art documentation:

**Core Functionality:**
- Artist profile registration with bio support
- Artwork registration with rich metadata (title, description, location, style)
- Geographic coordinate tracking (latitude/longitude)
- Third-party verification system for authenticity
- Location-based artwork discovery
- Artist statistics tracking (total artworks, verification rate)

**Key Features:**
- Coordinate validation (latitude: -90 to 90, longitude: -180 to 180)
- Verification badge system by authorized verifiers
- Active/inactive artwork status management
- Artist artwork indexing for portfolio browsing
- Block height timestamps for provenance
- Location clustering (up to 10 artworks per coordinate)

**Public Functions:**
- `register-artist(bio)` - Create artist profile
- `register-artwork(title, description, location, lat, lon, image-url, style)` - Register street art
- `verify-artwork(artwork-id)` - Add verification badge (verifiers only)
- `update-artwork-status(artwork-id, active)` - Enable/disable artwork
- `update-artist-bio(bio)` - Update artist biography
- `add-verifier(principal)` - Authorize verifier (owner only)
- `remove-verifier(principal)` - Revoke verifier (owner only)

**Read-Only Functions:**
- `get-artist-info(artist)` - Fetch artist profile
- `get-artwork(artwork-id)` - Retrieve artwork details
- `get-location-artworks(lat, lon)` - Find artworks at location
- `is-artwork-verified(artwork-id)` - Check verification status
- `get-artist-verification-rate(artist)` - Calculate % verified works
- `is-artwork-owner(artwork-id, address)` - Check ownership

### 2. licensing-platform.clar (380 lines)

A sophisticated commercial licensing and payment automation contract:

**Core Functionality:**
- Flexible pricing configuration per artwork
- License purchase with duration and exclusivity options
- Automated royalty distribution (95% artist, 5% platform)
- License extension for active licenses
- License revocation capabilities
- Artist earnings tracking with withdrawal history

**Key Features:**
- Duration-based pricing (30-365 days)
- Exclusive license multipliers (2x, 3x, etc.)
- Automatic STX transfers for royalties
- Platform fee collection (5%)
- License expiration tracking
- Usage terms documentation

**Public Functions:**
- `set-artwork-pricing(artwork-id, base-price, exclusive-multiplier, available)` - Set licensing terms
- `purchase-license(artwork-id, duration-days, exclusive, usage-terms, artist)` - Buy commercial rights
- `extend-license(license-id, additional-days)` - Extend existing license
- `revoke-license(license-id)` - Cancel license (artist/owner only)
- `update-license-availability(artwork-id, available)` - Toggle licensing
- `withdraw-platform-fees(amount)` - Platform fee withdrawal (owner only)

**Read-Only Functions:**
- `get-license(license-id)` - Fetch license details
- `get-artwork-pricing(artwork-id)` - Check pricing configuration
- `get-artist-earnings(artist)` - View earnings breakdown
- `is-license-active(license-id)` - Verify license validity
- `calculate-license-cost(artwork-id, duration, exclusive)` - Preview price
- `get-artwork-licenses(artwork-id)` - List all licenses for artwork
- `get-artist-revenue-share(artist)` - Calculate revenue percentage

## Technical Implementation

### Security Features

1. **Access Control**
   - Artist-only artwork management
   - Verifier authorization system for authenticity
   - Owner-only administrative functions
   - Licensee verification for extensions

2. **Financial Safety**
   - Escrow-based payment flow
   - Automatic royalty splitting
   - Platform fee isolation
   - Balance validation before transfers
   - No refunds (licenses are final)

3. **Data Integrity**
   - Coordinate range validation
   - Duration constraints (30-365 days)
   - Block height timestamping
   - Verification immutability
   - License expiration tracking

### Payment Flow

1. **Setup Phase**
   - Artist registers profile
   - Artist registers artwork with location/metadata
   - Optional: Third-party verifies authenticity
   - Artist sets pricing and availability

2. **Licensing Phase**
   - Business browses artworks (by location/artist)
   - Business calculates license cost
   - Business purchases license with payment
   - Platform automatically:
     - Collects 5% fee
     - Transfers 95% to artist
     - Creates license record

3. **Active License**
   - License valid until expiration block
   - Licensee can extend duration
   - Artist can revoke if needed
   - Usage terms documented on-chain

## Data Structures

### art-registry.clar
- **artists**: Principal → Profile (bio, artwork count, verification stats)
- **artworks**: Artwork ID → Metadata (title, description, location, verified status)
- **artist-artworks**: (Principal, Index) → Artwork ID mapping
- **location-artworks**: (Lat, Lon) → List of artwork IDs
- **authorized-verifiers**: Principal → Boolean authorization

### licensing-platform.clar
- **artwork-pricing**: Artwork ID → Pricing (base price, multiplier, availability)
- **licenses**: License ID → License (artwork, licensee, terms, duration)
- **licensee-licenses**: (Principal, Index) → License ID mapping
- **artist-earnings**: Principal → Earnings (total, licenses count, withdrawn)
- **artwork-licenses**: Artwork ID → List of license IDs

## State Management

Both contracts maintain comprehensive state:
- **User Profiles**: Artists, verifiers, licensees
- **Asset Registry**: Artworks with location and metadata
- **License Records**: Active and expired licenses
- **Financial Tracking**: Earnings, fees, payments
- **Geographic Index**: Location-based artwork discovery

## Testing

All contracts pass Clarity syntax validation:
```
✔ 2 contracts checked
! 17 warnings detected (unchecked data - expected for user inputs)
```

Warnings relate to user-provided inputs (strings, principals) which is normal for these parameter types.

## Integration Workflow

### Complete End-to-End Example

```clarity
;; 1. Artist registers
(contract-call? .art-registry register-artist (some "Street artist specializing in urban landscapes"))

;; 2. Artist registers artwork
(contract-call? .art-registry register-artwork
  "Brooklyn Sunset Mural"
  "Vibrant sunset over Brooklyn skyline, 50ft wide"
  "123 Bedford Ave, Brooklyn, NY 11211"
  40678000  ;; Latitude * 1M
  -73944000 ;; Longitude * 1M
  (some "ipfs://QmABC...")
  (some "Mural")
)

;; 3. Verifier authenticates artwork
(contract-call? .art-registry verify-artwork u1)

;; 4. Artist sets licensing terms
(contract-call? .licensing-platform set-artwork-pricing
  u1           ;; artwork-id
  u5000000     ;; 5 STX base price
  u200         ;; 2x multiplier for exclusive
  true         ;; Available for licensing
)

;; 5. Business calculates cost (90 days, non-exclusive)
(contract-call? .licensing-platform calculate-license-cost u1 u90 false)
;; Returns: 15 STX (5 STX * 3 periods of 30 days)

;; 6. Business purchases license
(contract-call? .licensing-platform purchase-license
  u1               ;; artwork-id
  u90              ;; 90 days
  false            ;; non-exclusive
  "Billboard advertising campaign Q1 2025"
  'ST1ARTIST...    ;; artist principal
)

;; 7. Business extends license
(contract-call? .licensing-platform extend-license u1 u30)
```

## Benefits

### For Street Artists
- **Monetization**: Earn from existing artworks without physical sales
- **Ownership Protection**: Immutable proof of authorship
- **Passive Income**: Automatic royalty payments
- **Portfolio Building**: Verified on-chain art collection
- **Location Recognition**: GPS-linked artwork provenance

### For Businesses/Brands
- **Legal Protection**: Documented commercial rights
- **Transparent Pricing**: Clear, predictable costs
- **Authentic Content**: Verified street art from real artists
- **Flexible Terms**: Duration and exclusivity options
- **Direct Artist Relationships**: No intermediaries

### For Urban Communities
- **Cultural Preservation**: Digital archive of street art
- **Economic Development**: Artist income from local culture
- **Tourism Support**: Documented art trails
- **Legal Framework**: Reduces unauthorized usage disputes
- **Heritage Documentation**: Historical record of urban art

## Revenue Model

### Artist Earnings (95%)
- Base price per 30-day period
- Exclusive multipliers for premium licensing
- Direct payment upon purchase
- Earnings tracking for tax purposes

### Platform Fees (5%)
- Sustainable platform maintenance
- Verifier compensation potential
- Feature development funding
- Infrastructure costs

## Use Cases

### Advertising & Marketing
- Billboard campaigns featuring local street art
- Social media content with verified artists
- Print advertising with legal permissions
- Brand collaborations with urban culture

### Media & Entertainment
- Film/TV backgrounds with documented rights
- Music video locations with artist licensing
- Documentary footage with proper attribution
- Gaming textures from real street art

### Product Design
- Fashion prints from verified murals
- Home decor featuring street art photography
- Phone cases and accessories
- Art books and publications

### Digital Platforms
- Website backgrounds and banners
- App interfaces with urban aesthetics
- NFT derivatives with original artist royalties
- Virtual reality environments

## Error Handling

Comprehensive error codes across both contracts:

### art-registry.clar (8 error codes)
- `u100` - Owner-only operation
- `u101` - Artwork/artist not found
- `u102` - Unauthorized access
- `u103` - Artist already registered
- `u104` - Invalid coordinates
- `u105` - Not verified
- `u106` - Already verified
- `u107` - Not authorized verifier

### licensing-platform.clar (9 error codes)
- `u200` - Owner-only operation
- `u201` - License/pricing not found
- `u202` - Unauthorized access
- `u203` - Insufficient payment
- `u204` - License expired
- `u205` - Invalid duration (must be 30-365 days)
- `u206` - Artwork not available for licensing
- `u207` - Already licensed
- `u208` - Invalid amount

## Code Quality

- **Clean Clarity Syntax**: Follows best practices throughout
- **Comprehensive Documentation**: Inline comments for complex logic
- **Error Handling**: 17 unique error codes total
- **Modularity**: Clear separation of registry and licensing logic
- **Extensibility**: Easy to add features like NFT minting

## Future Enhancements

Potential improvements for subsequent versions:
- NFT minting for licensed artworks
- Cross-contract integration (registry calls from licensing)
- Multi-artist collaborative works with split payments
- Dispute resolution and arbitration system
- Geographic search radius queries
- Artist reputation scoring
- Automated verification via oracles
- Secondary license marketplace
- Subscription-based unlimited licensing
- Copyright enforcement monitoring

## Performance Considerations

- Location indexing limited to 10 artworks per coordinate
- License lists limited to 20 per artwork
- Efficient map-based lookups for O(1) access
- Minimal on-chain storage for gas optimization
- Block height timestamps avoid external dependencies

## Configuration Files

- **Clarinet.toml** - Added both contract definitions
- **package.json** - Project dependencies
- Test files generated for both contracts

## Lines of Code

- art-registry.clar: **326 lines**
- licensing-platform.clar: **380 lines**
- **Total: 706 lines** of production Clarity code

## Verification

Run the following to verify:
```bash
clarinet check
```

Expected output:
```
✔ 2 contracts checked
! 17 warnings detected
```

## Geographic Data Format

Coordinates are stored as integers with 6 decimal precision:
- Latitude: -90,000,000 to 90,000,000 (represents -90.0 to 90.0)
- Longitude: -180,000,000 to 180,000,000 (represents -180.0 to 180.0)

Example: Brooklyn coordinates
- Latitude: 40.678 → stored as 40678000
- Longitude: -73.944 → stored as -73944000

## Security Audit Considerations

Before mainnet deployment, review:
- STX transfer logic in royalty distribution
- Verifier authorization management
- License expiration calculations
- Platform fee withdrawal access control
- Coordinate validation ranges
- Artist ownership verification (currently simplified)
