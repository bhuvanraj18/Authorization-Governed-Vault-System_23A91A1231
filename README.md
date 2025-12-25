# Authorization-Governed Vault System

## Overview
A secure, decentralized vault system designed to separate custody from authorization.
- **SecureVault**: Holds funds. Does not perform verification itself.
- **AuthorizationManager**: Validates EIP-712 signatures and enforces replay protection.

## Architecture
1. **AuthorizationManager**:
   - Stores the `signer` address (off-chain authority).
   - Verifies `Withdrawal` structs signed by the `signer`.
   - Tracks consumed nonces/hashes to prevent replay.
2. **SecureVault**:
   - Holds ETH.
   - `withdraw(...)` calls `AuthorizationManager.verifyAuthorization`.
   - Transfers execution only if verification succeeds.

## Usage

### Prerequisites
- Docker & Docker Compose
- Node.js (optional, for local dev)

### Deployment
Run the full system locally:
```bash
docker-compose up
```
This will:
1. Start a local Hardhat node.
2. Deploy both contracts.
3. Log the deployed addresses.

### Testing
To run the automated test suite:
```bash
npm install
npx hardhat test
```

## Security
- **Replay Protection**: The `AuthorizationManager` tracks the hash of every consumed authorization.
- **Context Binding**: Signatures include the `vault` address and `chainId` (EIP-712 Domain), ensuring they cannot be used on other chains or vaults.
- **Atomic Operations**: State is updated before value transfer (Guard Check).
