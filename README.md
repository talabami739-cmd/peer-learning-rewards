
## Overview

The Peer Learning Reward System is a smart contract that incentivizes knowledge sharing by rewarding mentors with tokens when they help others learn. The system tracks mentorship sessions, validates learning outcomes, and distributes rewards automatically.

## Core Features

- **Mentor Registration**: Users can register as mentors with their areas of expertise
- **Session Management**: Create and track mentorship sessions between mentors and learners
- **Reward Distribution**: Automatic token rewards for completed sessions
- **Reputation System**: Track mentor ratings and completed sessions
- **Session Validation**: Learners must confirm session completion before rewards are distributed
- **Token Economy**: Built-in reward token system for platform economy

## How It Works

1. **Mentor Registration**: Mentors register on the platform with their expertise areas
2. **Session Creation**: Learners request sessions with mentors
3. **Session Completion**: After the session, learners validate the learning outcome
4. **Reward Distribution**: Upon validation, mentors receive reward tokens
5. **Reputation Building**: Mentors build reputation through ratings and completed sessions

## Contract Functions

### Public Functions

- `register-mentor`: Register as a mentor
- `create-session`: Create a new learning session
- `complete-session`: Mark a session as completed by learner
- `rate-mentor`: Rate a mentor after session completion
- `claim-rewards`: Claim accumulated reward tokens
- `update-mentor-status`: Enable/disable mentor availability

### Read-Only Functions

- `get-mentor-info`: Retrieve mentor details
- `get-session-info`: Get session details
- `get-mentor-stats`: Get mentor statistics
- `get-user-balance`: Check reward token balance

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js and npm

### Installation

```bash
clarinet check
npm install
```

### Testing

```bash
clarinet test
```

## Project Structure

```
peer-learning-rewards/
├── contracts/
│   └── learning-rewards.clar
├── docs/
│   ├── pr-description.md
│   ├── pr-title.txt
│   └── commit-message.txt
├── tests/
├── settings/
├── Clarinet.toml
├── package.json
└── README.md
```

## Token Economics

- Mentors earn tokens for completed sessions
- Session rewards are based on duration and complexity
- Additional bonus for high ratings (4-5 stars)
- Reputation multiplier increases rewards for experienced mentors

## Security Features

- Session validation required before reward distribution
- Only learners can complete their own sessions
- Mentors cannot self-validate sessions
- Protected against double-reward claims

## License

MIT

## Contributing

Contributions are welcome! Please ensure all tests pass before submitting.
