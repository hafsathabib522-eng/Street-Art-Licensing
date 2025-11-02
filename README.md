# Street Art Licensing

## Overview

Street Art Licensing is a revolutionary blockchain-based platform that bridges the gap between street artists and commercial entities seeking to license urban art. Built on the Stacks blockchain using Clarity smart contracts, this system provides artists with a secure way to register their work, prove authorship, and monetize their creations while maintaining control over commercial usage rights.

## Purpose

Street art has evolved from counterculture expression to mainstream cultural asset, yet artists often struggle to monetize their work or prevent unauthorized commercial exploitation. This platform addresses critical challenges:

- **Ownership Verification**: Immutable proof of authorship and creation timeline
- **Commercial Licensing**: Streamlined process for businesses to license street art legally
- **Artist Compensation**: Automatic royalty payments and fair fee distribution
- **Location Documentation**: Geographic verification linking art to specific locations
- **Rights Management**: Clear terms and expiration tracking for licenses

## System Architecture

The platform consists of two interconnected smart contracts:

### 1. Art Registry Contract (`art-registry`)

This contract serves as the immutable ledger for street art registration:

- **Artwork Registration**: Artists register murals, graffiti, and street installations
- **Authorship Proof**: Cryptographic verification of artist identity
- **Location Tracking**: GPS coordinates and address information
- **Metadata Storage**: Description, style, creation date, and tags
- **Verification System**: Optional third-party verification for authenticity

### 2. Licensing Platform Contract (`licensing-platform`)

This contract manages the commercial licensing ecosystem:

- **License Issuance**: Creation of commercial usage rights with specific terms
- **Fee Collection**: Payment processing for licensing fees
- **Artist Royalties**: Automatic distribution of payments to artists
- **License Management**: Duration tracking and expiration handling
- **Usage Terms**: Defined scope for commercial exploitation

## How It Works

### For Street Artists

1. **Register Artwork**: Document your creation with photos, location, and description
2. **Prove Ownership**: Cryptographic signature links wallet to artwork
3. **Set Licensing Terms**: Define pricing, duration, and usage restrictions
4. **Receive Payments**: Automatic royalty distribution when licenses are purchased
5. **Build Portfolio**: On-chain record of verified works

### For Businesses/Licensees

1. **Browse Registry**: Search registered street art by location, style, or artist
2. **Request License**: Select artwork and desired usage rights
3. **Pay License Fee**: Secure payment via smart contract escrow
4. **Receive License**: NFT or on-chain proof of commercial rights
5. **Legal Usage**: Documented permission for advertising, products, or media

### For Verifiers

1. **Review Submissions**: Examine artwork registration claims
2. **Verify Authenticity**: Confirm artist created the work at specified location
3. **Issue Verification**: Add verification badge to registry entry
4. **Build Trust**: Increase value and credibility of verified artworks

## Technical Details

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Data Storage**: On-chain metadata with off-chain image references
- **Payment Currency**: STX (Stacks tokens)
- **Geographic Data**: Latitude/longitude coordinates
- **Time Tracking**: Block height-based timestamps

## Key Features

### Art Registry Features
- Multi-field artwork registration (title, description, location, style)
- Artist profile management
- Verification badge system
- Location-based artwork discovery
- Creation timestamp recording
- Artwork status tracking (active, licensed, disputed)

### Licensing Platform Features
- Flexible licensing terms (duration, usage scope, exclusivity)
- Automated fee collection and escrow
- Royalty splitting for collaborative works
- License expiration tracking
- Usage rights documentation
- Payment history and transparency

## Benefits

### For Street Artists
- **Income Generation**: Monetize work without selling physical rights
- **Ownership Protection**: Immutable proof against unauthorized use
- **Professional Recognition**: Verified portfolio for career advancement
- **Fair Compensation**: Direct payment without intermediaries
- **Global Reach**: Access to international licensing opportunities

### For Businesses
- **Legal Compliance**: Documented permission eliminates infringement risk
- **Artist Connection**: Direct relationship with creators
- **Authentic Content**: Access to genuine street culture
- **Transparent Costs**: Clear pricing and terms
- **Rights Verification**: Blockchain proof of licensing

### For Urban Communities
- **Cultural Preservation**: Digital archive of street art
- **Economic Development**: New revenue streams for local artists
- **Legal Framework**: Reduces graffiti-related legal issues
- **Tourism**: Documented art trails and cultural attractions
- **Artist Support**: Economic sustainability for creative communities

## Use Cases

### Advertising Campaigns
Brands license street art for billboards, social media, and print ads

### Product Design
Fashion, home decor, and consumer goods featuring licensed street art

### Film & Television
Production companies license murals for scene backgrounds

### Digital Media
Website backgrounds, app interfaces, and digital publications

### Tourism & Events
Licensed imagery for guides, maps, and promotional materials

### Art Collections
Documented provenance for collectors and galleries

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for transactions
- Node.js and npm

### Installation

```bash
# Clone the repository
git clone https://github.com/hafsathabib522-eng/Street-Art-Licensing.git

# Navigate to project
cd Street-Art-Licensing

# Install dependencies
npm install

# Check contracts
clarinet check

# Run tests
npm test
```

### Development

```bash
# Create new contract
clarinet contract new <contract-name>

# Check syntax
clarinet check

# Start local blockchain
clarinet integrate
```

## Contract Interactions

### Registering Artwork
```clarity
(contract-call? .art-registry register-artwork 
  "Sunset Mural"
  "Vibrant sunset over city skyline"
  "123 Main St, Brooklyn, NY"
  40.678 
  -73.944
)
```

### Purchasing License
```clarity
(contract-call? .licensing-platform purchase-license 
  u1 
  u5000000 
  u30
)
```

### Verifying Artwork
```clarity
(contract-call? .art-registry verify-artwork u1)
```

## Security Considerations

- **Ownership Verification**: Only registered artists can manage their works
- **Payment Security**: Escrow system protects both parties
- **Dispute Resolution**: Mechanisms for handling contested ownership
- **License Enforcement**: Blockchain record of authorized usage
- **Verifier Authorization**: Controlled access to verification functions

## Licensing Models

### Standard License
- Single-use commercial rights
- Time-limited (30-365 days)
- Geographic restrictions optional
- Non-exclusive by default

### Premium License
- Multiple use cases
- Extended duration
- Exclusive rights available
- Priority support

### Collaborative License
- Revenue sharing for multiple artists
- Group ownership recognition
- Split payment automation

## Future Enhancements

- NFT minting for licensed artworks
- Augmented reality integration for location verification
- Mobile app for on-site registration
- Multi-signature for collaborative works
- Decentralized dispute resolution (DAO governance)
- Integration with mapping services
- Automated copyright enforcement monitoring
- Secondary market for license transfers
- Artist reputation scoring system
- Virtual gallery exhibitions

## Legal Considerations

This platform provides technological infrastructure for licensing but does not constitute legal advice. Users should:
- Consult local laws regarding public art and photography
- Understand property owner rights for building murals
- Verify permissions for artwork location
- Consider liability insurance for commercial usage
- Review contract terms with legal counsel

## Community Guidelines

### For Artists
- Register only work you created
- Provide accurate location information
- Set fair and reasonable licensing fees
- Respond to license requests promptly
- Honor license terms once granted

### For Licensees
- Use artwork only within license terms
- Provide artist attribution as specified
- Respect license duration and expiration
- Report unauthorized use by others
- Leave feedback for artist profiles

## Contributing

Contributions welcome! Areas for development:
- Enhanced verification workflows
- Improved search and discovery features
- Mobile-responsive interfaces
- Integration with external platforms
- Smart contract optimizations

## License

This project is open source under the MIT License.

## Contact

For questions, issues, or partnerships:
- GitHub Issues: [Report an issue](https://github.com/hafsathabib522-eng/Street-Art-Licensing/issues)
- GitHub Discussions: [Join the conversation](https://github.com/hafsathabib522-eng/Street-Art-Licensing/discussions)

## Acknowledgments

Built with Clarity and the Stacks blockchain to empower street artists worldwide and create sustainable economic models for urban art culture.
