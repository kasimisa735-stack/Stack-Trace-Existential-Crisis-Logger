# Stack Trace Existential Crisis Logger

A blockchain-based emotional support system for developers navigating the treacherous waters of production errors, cryptic stack traces, and Friday afternoon deployments.

## Overview

The Stack Trace Existential Crisis Logger is a decentralized application built on the Stacks blockchain using Clarity smart contracts. This system provides two core contracts that help developers document, track, and find solace in their debugging journeys.

## Contracts

### 1. error-at-line-1-in-minified-code

Provides grief counseling and tracking when production errors point to obscure locations in minified code bundles. This contract allows developers to:

- Log errors with cryptic locations (e.g., `bundle.min.js:1:847362`)
- Track emotional states during debugging sessions
- Record time spent deciphering minified code
- Document resolution strategies and coping mechanisms
- Build a community knowledge base of similar debugging nightmares

**Key Features:**
- Error registration with timestamp and emotional impact score
- Support session tracking for collaborative debugging
- Resolution documentation for future reference
- Emotional recovery metrics

### 2. null-pointer-inception-tracker

Counts and catalogs nested exceptions where the real error is buried multiple levels deep in the stack trace. This contract helps developers:

- Track exception hierarchies and nesting depth
- Map the journey from surface error to root cause
- Record the number of stack frames traversed
- Document the psychological toll of each nested level
- Share war stories with fellow developers

**Key Features:**
- Multi-level exception tracking (up to 12 levels deep)
- Root cause identification assistance
- Stack depth analytics
- Developer sanity preservation metrics

## Architecture

Both contracts operate independently without cross-contract calls or trait usage, ensuring simplicity and reliability. The system uses Clarity's native data structures for efficient storage and retrieval of debugging session data.

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Git](https://git-scm.com/)

### Installation

```bash
# Clone the repository
git clone https://github.com/kasimisa735-stack/Stack-Trace-Existential-Crisis-Logger.git

# Navigate to the project directory
cd Stack-Trace-Existential-Crisis-Logger

# Install dependencies
npm install

# Check contracts
clarinet check
```

## Development

### Project Structure

```
Stack-Trace-Existential-Crisis-Logger/
├── contracts/
│   ├── error-at-line-1-in-minified-code.clar
│   └── null-pointer-inception-tracker.clar
├── tests/
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

### Testing

```bash
# Run all tests
npm test

# Run specific contract tests
clarinet test
```

### Deployment

```bash
# Deploy to devnet
clarinet integrate

# Deploy to testnet (requires configuration)
clarinet deploy --testnet

# Deploy to mainnet (requires configuration)
clarinet deploy --mainnet
```

## Usage Examples

### Logging a Minified Code Error

```clarity
;; Register a new error occurrence
(contract-call? .error-at-line-1-in-minified-code log-error
  "bundle.min.js:1:847362"
  "Cannot read property 'map' of undefined"
  u9) ;; emotional impact score out of 10
```

### Tracking Nested Exceptions

```clarity
;; Record a deeply nested exception
(contract-call? .null-pointer-inception-tracker track-exception
  u12 ;; nesting depth
  "NullPointerException at the bottom"
  u180) ;; minutes spent debugging
```

## Contributing

We welcome contributions from developers who have survived their own debugging nightmares. Please feel free to submit pull requests or open issues.

### Development Workflow

1. Create a feature branch from `development`
2. Make your changes
3. Run `clarinet check` to validate syntax
4. Submit a pull request to `development`

## License

MIT License - Feel free to use this system to document your own existential crises.

## Support

If you're experiencing a debugging emergency:
- Check the contract documentation
- Review similar logged errors
- Remember: you're not alone in this
- Take a break, grab coffee, come back refreshed

## Acknowledgments

Built with sympathy for all developers who have ever faced:
- Production errors at 5 PM on Friday
- Minified code with no source maps
- Exceptions wrapped in 12 layers of abstraction
- Stack traces that scroll for days

---

*"In the depths of the stack trace, we find ourselves."* - Anonymous Developer, 2 AM
