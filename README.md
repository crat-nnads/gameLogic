# gameLogic

A Stacks blockchain smart contract for recording cryptographic signatures of innovative game mechanics on-chain, establishing prior art and protecting against unauthorized synthetic derivatives.

## Overview

gameLogic provides a decentralized registry for game developers to timestamp and prove ownership of their unique game mechanics. By recording cryptographic signatures on the Stacks blockchain, creators can establish verifiable prior art, preventing unauthorized copying or synthetic derivative creation.

## Features

- **On-Chain Registration**: Record cryptographic signatures of game mechanics immutably on the Stacks blockchain
- **Duplicate Prevention**: Automatic verification ensures each signature can only be registered once
- **Ownership Tracking**: Track creators and their registered mechanics
- **Metadata Support**: Optional URI field for linking to detailed documentation or implementations
- **Transfer Capability**: Transfer ownership of registered mechanics for IP licensing or sales
- **Timestamping**: Automatic block height recording for verifiable prior art establishment
- **Creator Portfolio**: Query all mechanics registered by a specific creator

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Epoch**: Latest
- **Contract Name**: gameLogic
- **Version**: 1.0.0

### Data Structures

**Game Mechanic Record**:
- `signature`: 32-byte cryptographic hash of the game mechanic
- `creator`: Principal address of the creator
- `name`: ASCII string (max 50 characters)
- `description`: UTF-8 string (max 256 characters)
- `registered-at`: Block height at registration time
- `metadata-uri`: Optional ASCII string (max 256 characters) for external metadata

**Storage Limits**:
- Maximum mechanics per creator: 100
- Signature length: 32 bytes (256 bits)
- Name length: 50 ASCII characters
- Description length: 256 UTF-8 characters
- Metadata URI length: 256 ASCII characters

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- Node.js v14 or higher (for testing)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd gameLogic
```

2. Navigate to the contract directory:
```bash
cd gameLogic_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Registering a Game Mechanic

```clarity
;; Generate a cryptographic signature of your game mechanic
;; (Use SHA-256 or similar hashing of your mechanic description)

(contract-call? .gameLogic register-game-mechanic
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef  ;; signature
    "Gravity Inversion Puzzle"                                              ;; name
    u"A puzzle mechanic where players invert gravity in specific zones"     ;; description
    (some "ipfs://QmX...metadata.json")                                     ;; optional metadata URI
)
;; Returns: (ok u0) - mechanic ID 0
```

### Querying a Mechanic by ID

```clarity
(contract-call? .gameLogic get-mechanic u0)
;; Returns: (ok (some {signature: 0x..., creator: ST1..., name: "...", ...}))
```

### Checking if a Signature is Already Registered

```clarity
(contract-call? .gameLogic is-signature-registered
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
)
;; Returns: true or false
```

### Getting All Mechanics by a Creator

```clarity
(contract-call? .gameLogic get-creator-mechanics 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
;; Returns: (list u0 u1 u2) - list of mechanic IDs
```

### Updating Metadata URI

```clarity
;; Only the creator can update
(contract-call? .gameLogic update-metadata-uri
    u0                                          ;; mechanic ID
    "ipfs://QmY...updated-metadata.json"        ;; new URI
)
;; Returns: (ok true)
```

### Transferring Ownership

```clarity
;; Only the current creator can transfer
(contract-call? .gameLogic transfer-mechanic
    u0                                          ;; mechanic ID
    'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC  ;; new owner
)
;; Returns: (ok true)
```

## Contract Functions Documentation

### Public Functions

#### register-game-mechanic
```clarity
(define-public (register-game-mechanic
    (signature (buff 32))
    (name (string-ascii 50))
    (description (string-utf8 256))
    (metadata-uri (optional (string-ascii 256))))
)
```
Registers a new game mechanic with its cryptographic signature.

**Parameters**:
- `signature`: 32-byte cryptographic hash (cannot be all zeros)
- `name`: Mechanic name (max 50 ASCII chars)
- `description`: Mechanic description (max 256 UTF-8 chars)
- `metadata-uri`: Optional external metadata link

**Returns**: `(ok uint)` - The mechanic ID

**Errors**:
- `err-invalid-signature (u104)`: Signature is all zeros
- `err-already-registered (u101)`: Signature already exists

#### update-metadata-uri
```clarity
(define-public (update-metadata-uri
    (mechanic-id uint)
    (new-uri (string-ascii 256)))
)
```
Updates the metadata URI for a registered mechanic. Only callable by the creator.

**Parameters**:
- `mechanic-id`: ID of the mechanic to update
- `new-uri`: New metadata URI

**Returns**: `(ok true)`

**Errors**:
- `err-not-found (u102)`: Mechanic ID doesn't exist
- `err-unauthorized (u103)`: Caller is not the creator

#### transfer-mechanic
```clarity
(define-public (transfer-mechanic
    (mechanic-id uint)
    (new-owner principal))
)
```
Transfers ownership of a game mechanic. Only callable by the current creator.

**Parameters**:
- `mechanic-id`: ID of the mechanic to transfer
- `new-owner`: Principal address of the new owner

**Returns**: `(ok true)`

**Errors**:
- `err-not-found (u102)`: Mechanic ID doesn't exist
- `err-unauthorized (u103)`: Caller is not the creator

#### set-registration-fee
```clarity
(define-public (set-registration-fee (new-fee uint)))
```
Updates the registration fee. Only callable by the contract owner.

**Parameters**:
- `new-fee`: New fee in microSTX

**Returns**: `(ok true)`

**Errors**:
- `err-owner-only (u100)`: Caller is not the contract owner

### Read-Only Functions

#### get-mechanic
```clarity
(define-read-only (get-mechanic (mechanic-id uint)))
```
Retrieves mechanic details by ID.

**Returns**: `(ok (optional {...}))` - Mechanic data or none

#### get-mechanic-by-signature
```clarity
(define-read-only (get-mechanic-by-signature (signature (buff 32))))
```
Retrieves mechanic details by signature hash.

**Returns**: `(ok (optional {...}))` - Mechanic data or none

#### is-signature-registered
```clarity
(define-read-only (is-signature-registered (signature (buff 32))))
```
Checks if a signature is already registered.

**Returns**: `bool` - true if registered, false otherwise

#### get-creator-mechanics
```clarity
(define-read-only (get-creator-mechanics (creator principal)))
```
Gets all mechanic IDs registered by a creator.

**Returns**: `(list uint)` - List of mechanic IDs (max 100)

#### get-total-mechanics
```clarity
(define-read-only (get-total-mechanics))
```
Gets the total number of registered mechanics.

**Returns**: `(ok uint)` - Total count

#### get-registration-fee
```clarity
(define-read-only (get-registration-fee))
```
Gets the current registration fee.

**Returns**: `(ok uint)` - Fee in microSTX

#### is-mechanic-creator
```clarity
(define-read-only (is-mechanic-creator
    (mechanic-id uint)
    (address principal))
)
```
Verifies if an address is the creator of a mechanic.

**Returns**: `(ok bool)` - true if creator, false otherwise

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `gameLogic_contract/settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Verify deployment:
```bash
clarinet console --testnet
```

### Mainnet Deployment

1. Configure your mainnet settings in `gameLogic_contract/settings/Mainnet.toml`

2. Review the contract thoroughly and ensure all tests pass:
```bash
clarinet test
clarinet check
```

3. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

4. Review the generated deployment plan carefully

5. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

6. Verify the contract on the Stacks Explorer

### Using Hiro Platform

Alternatively, deploy through the [Hiro Platform](https://platform.hiro.so/):

1. Create a new project
2. Upload the `gameLogic.clar` contract
3. Configure deployment settings
4. Deploy to testnet for testing
5. Deploy to mainnet when ready

## Security Notes

### Best Practices

1. **Signature Generation**: Use cryptographically secure hash functions (SHA-256, SHA-3, etc.) to generate mechanic signatures
2. **Private Keys**: Never expose your private keys or seed phrases
3. **Signature Uniqueness**: Ensure your game mechanic description is unique and detailed enough to generate a distinct signature
4. **Metadata Storage**: Store detailed mechanic documentation on decentralized storage (IPFS, Arweave) before registering

### Contract Security Features

- **Duplicate Prevention**: Contract validates that signatures are unique
- **Ownership Verification**: All state-changing operations verify caller authorization
- **Non-Empty Validation**: Signatures cannot be all zeros
- **Immutable Timestamps**: Block heights are automatically recorded and cannot be modified
- **Creator Tracking**: Original creators are permanently recorded even after transfers

### Known Limitations

- Maximum 100 mechanics per creator (can be extended in future versions)
- Signature cannot be updated after registration (by design for immutability)
- No built-in payment collection for registration fees (currently for future use)
- Transfer function updates creator field but original registration timestamp remains

### Audit Status

This contract has not undergone a formal security audit. Use at your own risk. Community audits and reviews are welcome.

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-already-registered | Signature already exists in registry |
| u102 | err-not-found | Mechanic ID does not exist |
| u103 | err-unauthorized | Caller not authorized for this operation |
| u104 | err-invalid-signature | Signature is invalid (all zeros) |

## Development

### Running Tests

```bash
cd gameLogic_contract
clarinet test
```

### Console Testing

```bash
clarinet console
```

Example console commands:
```clarity
;; Register a mechanic
(contract-call? .gameLogic register-game-mechanic
    0xabcd...
    "Test Mechanic"
    u"Description"
    none)

;; Check registration
(contract-call? .gameLogic get-mechanic u0)
```

### Code Quality

The contract uses Clarinet's analysis tools:
- `check_checker`: Validates contract correctness
- Clarity version 3 features
- Latest epoch compatibility

## Use Cases

1. **Prior Art Establishment**: Record game mechanics before publication to establish verifiable creation dates
2. **IP Protection**: Create immutable proof of game mechanic innovation
3. **Licensing**: Transfer mechanic ownership for licensing agreements
4. **Portfolio Building**: Build a verifiable portfolio of game design innovations
5. **Dispute Resolution**: Provide blockchain-verified evidence in IP disputes
6. **Collaboration**: Share mechanics with verified attribution

## Contributing

Contributions are welcome. Please ensure:
- All tests pass with `clarinet test`
- Code follows Clarity best practices
- New features include appropriate tests
- Documentation is updated

## License

Specify your license here (MIT, Apache 2.0, etc.)

## Support

For issues, questions, or contributions, please open an issue in the repository.

## Links

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity/)
- [Clarinet Documentation](https://github.com/hirosystems/clarinet)
- [Hiro Platform](https://platform.hiro.so/)
