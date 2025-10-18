# Cybersecurity Method

An IP registry smart contract for cybersecurity techniques and threat detection algorithms on the Stacks blockchain. This contract enables security researchers and organizations to register, manage, and transfer ownership of intellectual property related to cybersecurity methodologies.

## Overview

The Cybersecurity Method contract provides a decentralized registry for documenting and protecting intellectual property rights of cybersecurity techniques, threat detection algorithms, and security methodologies. Built on the Stacks blockchain using Clarity, it ensures transparent, immutable records of cybersecurity innovations.

## Features

- **IP Registration**: Register cybersecurity techniques and threat detection algorithms with detailed metadata
- **Ownership Management**: Transfer ownership of registered IP to other principals
- **Visibility Control**: Toggle between public and private visibility for registered methods
- **Metadata Support**: Attach external metadata URIs for additional documentation
- **Owner Tracking**: Efficient lookup of all IPs owned by a specific principal
- **Immutable Timestamps**: Block height-based timestamping for provable registration dates
- **Input Validation**: Built-in validation to ensure data integrity

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Contract Version**: 1.0.0

### Data Structures

#### IP Registry Entry
```clarity
{
  owner: principal,
  name: (string-ascii 100),
  description: (string-utf8 500),
  technique-type: (string-ascii 50),
  timestamp: uint,
  is-public: bool,
  metadata-uri: (optional (string-ascii 256))
}
```

#### Error Codes
- `u100` - Owner only operation
- `u101` - IP not found
- `u102` - IP already exists
- `u103` - Unauthorized action
- `u104` - Invalid input
- `u105` - Transfer failed

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Node.js](https://nodejs.org/) v14 or higher (for testing)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd cybersecurity-method
```

2. Navigate to the contract directory:
```bash
cd cybersecurity-method_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify installation:
```bash
clarinet check
```

## Usage Examples

### Registering a New IP

```clarity
;; Register a new threat detection algorithm
(contract-call? .cybersecurity-method register-ip
  "Advanced DDoS Detection"
  "Machine learning-based algorithm for detecting distributed denial-of-service attacks using traffic pattern analysis"
  "threat-detection"
  true
  (some "ipfs://QmXyz123..."))
```

### Transferring IP Ownership

```clarity
;; Transfer IP #1 to another principal
(contract-call? .cybersecurity-method transfer-ip
  u1
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Updating IP Visibility

```clarity
;; Make IP #1 private
(contract-call? .cybersecurity-method update-visibility
  u1
  false)
```

### Updating Metadata URI

```clarity
;; Update the metadata URI for IP #1
(contract-call? .cybersecurity-method update-metadata-uri
  u1
  (some "ipfs://QmNewHash..."))
```

### Querying IP Details

```clarity
;; Get details for IP #1
(contract-call? .cybersecurity-method get-ip-details u1)

;; Check if a principal owns IP #1
(contract-call? .cybersecurity-method is-ip-owner
  u1
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)

;; Get total IPs owned by a principal
(contract-call? .cybersecurity-method get-owner-ip-count
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Contract Functions Documentation

### Public Functions

#### `register-ip`
Registers a new cybersecurity method or threat detection algorithm.

**Parameters:**
- `name` (string-ascii 100): Name of the technique
- `description` (string-utf8 500): Detailed description
- `technique-type` (string-ascii 50): Category or type of technique
- `is-public` (bool): Visibility flag
- `metadata-uri` (optional string-ascii 256): External metadata location

**Returns:** `(ok uint)` - The assigned IP ID

**Errors:**
- `err-invalid-input` (u104): Invalid or empty input parameters

#### `transfer-ip`
Transfers ownership of an IP to another principal.

**Parameters:**
- `ip-id` (uint): The IP identifier
- `new-owner` (principal): The recipient principal

**Returns:** `(ok true)` on success

**Errors:**
- `err-not-found` (u101): IP does not exist
- `err-unauthorized` (u103): Caller is not the current owner

#### `update-visibility`
Updates the public/private visibility of an IP.

**Parameters:**
- `ip-id` (uint): The IP identifier
- `is-public` (bool): New visibility setting

**Returns:** `(ok true)` on success

**Errors:**
- `err-not-found` (u101): IP does not exist
- `err-unauthorized` (u103): Caller is not the owner

#### `update-metadata-uri`
Updates the metadata URI for an IP.

**Parameters:**
- `ip-id` (uint): The IP identifier
- `metadata-uri` (optional string-ascii 256): New metadata URI

**Returns:** `(ok true)` on success

**Errors:**
- `err-not-found` (u101): IP does not exist
- `err-unauthorized` (u103): Caller is not the owner

### Read-Only Functions

#### `get-ip-details`
Retrieves complete details for a registered IP.

**Parameters:**
- `ip-id` (uint): The IP identifier

**Returns:** `(ok (optional {...}))` - IP data or none if not found

#### `is-ip-owner`
Checks if a principal owns a specific IP.

**Parameters:**
- `ip-id` (uint): The IP identifier
- `owner` (principal): The principal to check

**Returns:** `(ok bool)` - true if owner matches

#### `get-owner-ip-count`
Returns the total number of IPs owned by a principal.

**Parameters:**
- `owner` (principal): The principal to query

**Returns:** `(ok uint)` - Count of owned IPs

#### `get-next-ip-id`
Returns the next IP ID that will be assigned.

**Returns:** `(ok uint)` - Next available IP ID

#### `is-ip-registered`
Checks if an IP ID is registered.

**Parameters:**
- `ip-id` (uint): The IP identifier

**Returns:** `(ok bool)` - true if registered

#### `get-ip-owner`
Retrieves the owner principal for an IP.

**Parameters:**
- `ip-id` (uint): The IP identifier

**Returns:** `(ok (optional principal))` - Owner or none if not found

## Deployment Guide

### Local Development (Devnet)

1. Start the local Clarinet console:
```bash
clarinet console
```

2. Deploy and interact with the contract in the REPL.

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Review and configure mainnet settings in `settings/Mainnet.toml`

2. Thoroughly test on testnet before mainnet deployment

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

**Warning:** Mainnet deployments are irreversible. Ensure comprehensive testing is completed.

## Testing

Run the test suite:

```bash
clarinet test
```

Run contract checks:

```bash
clarinet check
```

## Security Considerations

### Best Practices

1. **Input Validation**: All user inputs are validated before processing
2. **Authorization Checks**: Only IP owners can modify or transfer their registered IPs
3. **Immutability**: Registration timestamps are based on block height and cannot be altered
4. **Data Limits**: String lengths are constrained to prevent abuse

### Known Limitations

1. **No IP Deletion**: Once registered, IPs cannot be deleted (only transferred or made private)
2. **No Metadata Validation**: Metadata URIs are not validated for accessibility or content
3. **No Duplicate Prevention**: The contract does not prevent registration of similar/duplicate techniques
4. **No Licensing Framework**: IP licensing terms must be managed off-chain

### Recommendations

- Store sensitive technique details off-chain and reference via metadata URI
- Use IPFS or similar decentralized storage for metadata persistence
- Implement additional access controls at the application layer for private IPs
- Consider multi-signature requirements for high-value IP transfers
- Regularly backup off-chain metadata referenced by URIs

## Use Cases

- **Security Research Organizations**: Document proprietary threat detection algorithms
- **Independent Researchers**: Establish provable timestamps for cybersecurity discoveries
- **Corporate Security Teams**: Manage internal security methodology IP
- **Academic Institutions**: Register research outputs in cybersecurity
- **Bug Bounty Programs**: Track and attribute novel vulnerability detection techniques

## Contributing

Contributions are welcome. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with a clear description

## License

This project is provided as-is for educational and development purposes. Review and comply with applicable intellectual property laws in your jurisdiction.

## Support

For questions, issues, or contributions:
- Open an issue in the repository
- Review existing documentation and tests
- Check Clarity language documentation: https://docs.stacks.co/clarity

## Acknowledgments

Built with Clarity on the Stacks blockchain, leveraging Bitcoin's security for cybersecurity IP protection.
