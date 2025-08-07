# ConsensusHub

A decentralized community governance platform built on Bitcoin via Stacks, enabling transparent and democratic decision-making for communities of all sizes.

## Overview

ConsensusHub empowers communities to make collective decisions through a reputation-based voting system. Members earn reputation through participation, content creation, and community engagement, which translates into voting power for governance proposals.

## Key Features

### 🗳️ Democratic Governance
- **Proposal Creation**: Community members with sufficient reputation can create governance proposals
- **Weighted Voting**: Voting power is determined by participant reputation, ensuring engaged members have greater influence
- **Transparent Process**: All proposals, votes, and outcomes are permanently recorded on the blockchain

### 👥 Community Engagement
- **Profile System**: Members can create profiles with usernames and bios
- **Content Sharing**: Publish posts and link them to specific proposals for context
- **Social Features**: Like posts and interact with community content

### 🏆 Reputation System
- **Earn Through Participation**: Gain reputation by voting on proposals, publishing content, and receiving likes
- **Merit-Based Influence**: Higher reputation grants more voting power and ability to create proposals
- **Transparent Tracking**: All reputation changes are publicly verifiable

## Technical Specifications

### Smart Contract Architecture
- **Language**: Clarity (Stacks blockchain)
- **Security**: Bitcoin-secured through Stacks consensus
- **Storage**: Efficient on-chain data structures for governance data

### Core Functions

#### Governance
- `create-proposal()` - Submit new governance proposals
- `submit-vote()` - Cast votes on active proposals
- `get-proposal()` - Retrieve proposal details and vote counts

#### Community
- `create-profile()` - Register as a community participant
- `publish-post()` - Share content and ideas
- `like-post()` - Endorse community contributions

#### Reputation
- `get-participant-reputation()` - Check reputation scores
- `award-reputation()` - Automatic reputation distribution for participation

### Configuration Parameters
- **Minimum Reputation Threshold**: 100 (adjustable by contract owner)
- **Voting Period**: 1008 blocks (~1 week, adjustable)
- **Initial Reputation**: 10 points for new members

## Getting Started

### For Community Members
1. **Create Profile**: Call `create-profile()` with your username and bio
2. **Engage**: Publish posts and participate in discussions
3. **Vote**: Participate in governance proposals to earn reputation
4. **Propose**: Once you reach 100 reputation, create your own proposals

### For Developers
1. Deploy the contract to Stacks testnet or mainnet
2. Initialize the contract owner's reputation using `bootstrap-reputation()`
3. Set appropriate governance parameters using admin functions
4. Build a frontend interface to interact with the contract functions

## Proposal Categories

- **Governance**: Changes to platform rules and parameters
- **Community**: Social guidelines and community standards  
- **Treasury**: Resource allocation and financial decisions

## Reputation Economics

| Action | Reputation Reward |
|--------|------------------|
| Creating Profile | +10 (initial) |
| Voting on Proposal | +1 |
| Publishing Post | +2 |
| Receiving Post Like | +1 |

## Security Features

- **Access Control**: Admin functions restricted to contract owner
- **Vote Integrity**: One vote per proposal per participant
- **Time Bounds**: Voting periods prevent manipulation
- **Reputation Gates**: Minimum reputation required for proposal creation

## Future Enhancements

- Delegation system for proxy voting
- Multi-signature proposal execution
- Integration with external governance tools
- Mobile-friendly web interface
- Advanced analytics and reporting

## Contributing

This is an open-source project. Contributions are welcome through:
- Code improvements and bug fixes
- Documentation enhancements
- Feature suggestions and discussions
