A blockchain-based platform that incentivizes community participation by distributing tokens to citizens who actively engage in verified civic activities. This system tracks participation, manages reward distribution, and maintains transparent records of community involvement.

## Overview

The Civic Engagement Rewards Program enables municipalities and community organizations to recognize and reward citizens for their contributions to local governance and community development. Participants earn tokens for attending town halls, volunteering, voting in local elections, participating in surveys, and other verified civic activities.

## Core Features

### Participant Management
- Register citizens with unique identifiers
- Track participation history and total rewards earned
- Maintain activity counts and engagement levels
- Support for participant suspension and reactivation

### Activity Verification
- Register different types of civic activities with point values
- Verify citizen participation through authorized validators
- Record activity completions with timestamps
- Prevent duplicate reward claims for the same activity

### Token Distribution
- Award tokens based on activity completion
- Configurable reward multipliers for different activity types
- Automated token minting upon verified participation
- Track total tokens distributed across the program

### Validator System
- Authorize trusted validators to verify civic activities
- Support multiple validators for decentralized verification
- Enable and disable validator permissions
- Audit trail for all verification actions

### Governance Controls
- Administrative functions for program management
- Update reward rates and activity definitions
- Manage validator permissions
- Configure program parameters

## Technical Specifications

### Data Structures

**Participants**
- Principal address (unique identifier)
- Registration timestamp
- Total rewards earned
- Activity completion count
- Active status

**Activities**
- Activity ID (unique identifier)
- Activity name and description
- Base reward points
- Active status
- Total completions recorded

**Activity Completions**
- Participant-Activity mapping
- Completion timestamp
- Reward amount awarded
- Validator who verified

### Constants

- Maximum reward per activity: 1,000 tokens
- Minimum reward per activity: 10 tokens
- Contract owner has administrative privileges

### Error Codes

- `err-not-authorized`: Caller lacks required permissions
- `err-already-registered`: Participant already exists
- `err-not-registered`: Participant not found
- `err-activity-not-found`: Activity does not exist
- `err-already-completed`: Activity already completed by participant
- `err-invalid-amount`: Reward amount out of valid range
- `err-not-active`: Participant or activity is inactive

## Usage

### For Administrators

1. Deploy the contract
2. Register civic activities with appropriate reward values
3. Authorize validators to verify participation
4. Monitor program metrics and adjust parameters

### For Validators

1. Receive authorization from contract administrator
2. Verify citizen participation in civic activities
3. Submit verification to award tokens
4. Maintain verification records

### For Participants

1. Register as a program participant
2. Participate in civic activities
3. Get activities verified by authorized validators
4. Earn tokens automatically upon verification
5. Track total rewards and participation history

## Security

- Only contract owner can manage validators and activities
- Only authorized validators can verify participation
- Participants cannot claim rewards multiple times for the same activity
- All actions are recorded on-chain for transparency
- Immutable audit trail of all civic engagement

## Development

Built with Clarity smart contract language for Stacks blockchain.

### Project Structure
```
civic-engagement-rewards/
├── contracts/          # Smart contract files
├── tests/             # Contract test suites
├── settings/          # Network configuration
├── docs/              # Project documentation
├── Clarinet.toml      # Clarinet configuration
└── package.json       # Node dependencies
```

## Getting Started

```bash
# Check contract syntax
clarinet check

# Run tests
clarinet test

# Deploy to devnet
clarinet integrate
```

## License

MIT License
