# Caffeinated-State-Machine

**State transitions triggered by barista mood swings.**

## Overview

The Caffeinated-State-Machine is a smart contract system built on the Stacks blockchain using Clarity. This project monitors production environments through the lens of coffee culture, tracking over-caffeination levels, managing fallback mechanisms when critical systems fail, and emitting high-pressure event streams that mirror the intensity of a busy coffee shop.

## Concept

In modern distributed systems, state management is critical. This project takes inspiration from the unpredictable nature of barista mood swings and caffeine-induced state changes to create a robust state machine that can:

- **Detect jitter**: Monitor system instability and over-caffeination levels in production environments
- **Provide decaf fallback**: Implement graceful degradation strategies when primary systems (like an espresso machine) break down
- **Emit steam-wand events**: Generate high-pressure event streams that signal critical system state changes

## Architecture

The system consists of three core smart contracts:

### 1. Jitter Detector (`jitter-detector.clar`)
Monitors over-caffeination levels in production by tracking system metrics, state transitions, and anomaly detection. This contract provides real-time monitoring capabilities to prevent system overload.

### 2. Decaf Fallback (`decaf-fallback.clar`)
Implements graceful degradation patterns when primary systems fail. Like switching to decaf when the espresso machine breaks, this contract ensures system continuity by managing fallback states and recovery procedures.

### 3. Steam Wand Events (`steam-wand-events.clar`)
Emits high-pressure event streams that capture critical system state changes. These events provide a real-time feed of system transitions, allowing downstream consumers to react to state changes efficiently.

## Smart Contract Features

- **State Management**: Robust state transition logic with validation
- **Event Emission**: Comprehensive event logging for all critical operations
- **Access Control**: Owner-based permissions for administrative functions
- **Error Handling**: Detailed error codes and recovery mechanisms
- **Data Structures**: Efficient use of maps, lists, and tuples for state storage

## Technology Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Tool**: Clarinet
- **Testing Framework**: Vitest
- **Language**: TypeScript for tests

## Getting Started

### Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet) installed on your system
- Node.js (v16 or higher)
- Git

### Installation

1. Clone the repository:
```bash
git clone https://github.com/fatimayusuf7352-ctrl/Caffeinated-State-Machine.git
cd Caffeinated-State-Machine
```

2. Install dependencies:
```bash
npm install
```

3. Run contract syntax check:
```bash
clarinet check
```

4. Run tests:
```bash
npm test
```

## Project Structure

```
Caffeinated-State-Machine/
├── contracts/
│   ├── jitter-detector.clar
│   ├── decaf-fallback.clar
│   └── steam-wand-events.clar
├── tests/
│   ├── jitter-detector.test.ts
│   ├── decaf-fallback.test.ts
│   └── steam-wand-events.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
├── tsconfig.json
├── vitest.config.js
└── README.md
```

## Development Workflow

### Creating New Contracts

```bash
clarinet contract new <contract-name>
```

### Checking Contract Syntax

```bash
clarinet check
```

### Running the Console

```bash
clarinet console
```

### Testing

```bash
npm test
```

## Contract Interactions

### Jitter Detector
- Monitor system jitter levels
- Set threshold alerts
- Query historical jitter data

### Decaf Fallback
- Activate fallback mode
- Check system health status
- Restore primary operations

### Steam Wand Events
- Subscribe to event streams
- Query event history
- Filter events by type

## Use Cases

1. **Production Monitoring**: Track system health and performance metrics
2. **Incident Response**: Automated fallback mechanisms during outages
3. **Event-Driven Architecture**: Real-time event streaming for reactive systems
4. **State Management**: Reliable state transitions with audit trails

## Security Considerations

- All administrative functions are protected by owner checks
- State transitions are validated before execution
- Read-only functions for safe data queries
- Comprehensive error handling prevents undefined states

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Testing

The project includes comprehensive test coverage for all smart contracts. Tests are written in TypeScript using Vitest and Clarinet's testing framework.

## Deployment

Deployment configurations for different networks are available in the `settings/` directory:
- **Devnet**: Local development environment
- **Testnet**: Stacks testnet for testing before mainnet
- **Mainnet**: Production deployment on Stacks mainnet

## License

This project is open source and available under the MIT License.

## Acknowledgments

- Built with [Clarinet](https://github.com/hirosystems/clarinet)
- Powered by [Stacks Blockchain](https://www.stacks.co/)
- Inspired by the chaotic energy of coffee culture

## Contact

For questions, issues, or contributions, please open an issue on GitHub.

---

**Co-Authored-By**: Oz <oz-agent@warp.dev>
