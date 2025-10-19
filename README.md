# Subscription Service Amnesia Engine

A comprehensive blockchain-based solution for tracking the growing ecosystem of forgotten monthly charges for services you swore you'd remember to cancel after the free trial.

## 🎯 Project Overview

The Subscription Service Amnesia Engine is a smart contract system built on the Stacks blockchain that helps users manage and track their subscription services. It addresses the common problem of forgotten subscriptions that continue charging monthly fees long after users have stopped using the services.

## 🏗️ Architecture

This project consists of two main smart contracts:

### 1. Streaming Service Archaeology Tool
- **Purpose**: Excavates long-buried subscriptions to platforms you watched exactly one show on eighteen months ago
- **Features**: 
  - Service registration and tracking
  - Subscription discovery mechanisms
  - Historical usage analysis
  - Automated alerts for dormant subscriptions

### 2. Free Trial to Autopay Amnesia Coefficient
- **Purpose**: Measures the inverse relationship between signup enthusiasm and cancellation memory retention
- **Features**:
  - Behavioral pattern analysis
  - Memory retention metrics
  - Subscription lifecycle tracking
  - Predictive cancellation modeling

## 🚀 Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm
- Git

### Installation

1. Clone the repository:
```bash
git clone https://github.com/manakala237-pixel/Subscription-Service-Amnesia-Engine.git
cd Subscription-Service-Amnesia-Engine
```

2. Install dependencies:
```bash
npm install
```

3. Check contract syntax:
```bash
clarinet check
```

## 📋 Contract Functions

### Streaming Service Archaeology Tool
- `register-service`: Register a new streaming service
- `track-subscription`: Track user subscription to a service
- `discover-forgotten`: Discover potentially forgotten subscriptions
- `analyze-usage`: Analyze historical usage patterns
- `generate-alerts`: Generate alerts for dormant subscriptions

### Free Trial to Autopay Amnesia Coefficient
- `record-signup`: Record a new service signup
- `track-engagement`: Track user engagement metrics
- `calculate-coefficient`: Calculate amnesia coefficient
- `predict-cancellation`: Predict likelihood of subscription cancellation
- `update-metrics`: Update user behavioral metrics

## 🧪 Testing

Run the test suite:
```bash
npm test
```

Run specific contract tests:
```bash
clarinet test tests/streaming-service-archaeology-tool_test.ts
clarinet test tests/free-trial-to-autopay-amnesia-coefficient_test.ts
```

## 📊 Data Types

### Subscription Data Structure
```clarity
{
  service-id: uint,
  user: principal,
  start-date: uint,
  last-activity: uint,
  monthly-cost: uint,
  status: (string-ascii 20)
}
```

### Amnesia Coefficient Structure
```clarity
{
  user: principal,
  signup-enthusiasm: uint,
  cancellation-memory: uint,
  coefficient: uint,
  last-updated: uint
}
```

## 🔧 Development

### Project Structure
```
Subscription-Service-Amnesia-Engine/
├── contracts/
│   ├── streaming-service-archaeology-tool.clar
│   └── free-trial-to-autopay-amnesia-coefficient.clar
├── tests/
├── settings/
├── Clarinet.toml
├── package.json
└── README.md
```

### Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 🔐 Security Considerations

- All functions include proper access controls
- Input validation is implemented throughout
- State changes are atomic and consistent
- Error handling covers edge cases

## 📈 Metrics and Analytics

The system tracks various metrics to help users understand their subscription behavior:

- **Discovery Rate**: How often forgotten subscriptions are found
- **Amnesia Coefficient**: Inverse relationship between signup and cancellation memory
- **Usage Patterns**: Historical engagement with services
- **Financial Impact**: Total monthly charges from forgotten subscriptions

## 🌟 Features

- **Automated Discovery**: Automatically identify potentially forgotten subscriptions
- **Behavioral Analysis**: Understand your subscription patterns
- **Cost Tracking**: Monitor total subscription expenses
- **Smart Alerts**: Get notified about dormant subscriptions
- **Historical Data**: Track subscription lifecycle over time

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🤝 Support

For support, please open an issue in the GitHub repository or contact the development team.

## 🔄 Updates

Stay tuned for regular updates and new features. Check the [CHANGELOG](CHANGELOG.md) for version history.

---

*Built with ❤️ for helping people manage their subscription chaos*