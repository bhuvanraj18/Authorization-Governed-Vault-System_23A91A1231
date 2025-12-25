// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import "@openzeppelin/contracts/utils/cryptography/EIP712.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract AuthorizationManager is EIP712, Ownable {
    using ECDSA for bytes32;

    error AuthorizationAlreadyUsed();
    error InvalidSignature();
    error AuthorizationExpired();
    error WrongVault();
    error WrongChainId();

    bytes32 private constant WITHDRAWAL_TYPEHASH = keccak256(
        "Withdrawal(address vault,address recipient,uint256 amount,bytes32 nonce,uint256 validUntil)"
    );

    // Tracks consumed authorization hashes to prevent replay
    mapping(bytes32 => bool) public consumedAuthorizations;

    // Address that is allowed to sign authorizations (the "off-chain coordinator")
    address public signer;

    event AuthorizationConsumed(bytes32 indexed authHash, address indexed vault, address indexed recipient, uint256 amount);
    event SignerUpdated(address indexed newSigner);

    constructor(address _signer) EIP712("AuthorizationManager", "1") Ownable(msg.sender) {
        signer = _signer;
    }

    function setSigner(address _signer) external onlyOwner {
        signer = _signer;
        emit SignerUpdated(_signer);
    }

    /**
     * @notice Verifies a withdrawal authorization and marks it as consumed.
     * @param vault The vault contract instance requesting verification.
     * @param recipient The intended recipient of the funds.
     * @param amount The amount to withdraw.
     * @param nonce Unique nonce to prevent replay.
     * @param validUntil Timestamp until which the signature is valid.
     * @param signature The EIP-712 signature from the signer.
     * @return true if valid. Reverts otherwise.
     */
    function verifyAuthorization(
        address vault,
        address recipient,
        uint256 amount,
        bytes32 nonce,
        uint256 validUntil,
        bytes calldata signature
    ) external returns (bool) {
        if (block.timestamp > validUntil) {
            revert AuthorizationExpired();
        }

        // 1. Verify context
        // Ensure the caller is indeed the vault specified in the authorization
        // This binds the authorization to a specific vault instance.
        // If msg.sender is not the vault, it could be a griefing attack or misuse
        // although if it's not the vault, the vault won't pay out.
        // But the prompt implies strict binding.
        if (msg.sender != vault) {
            revert WrongVault();
        }

        // 2. Compute Struct Hash
        bytes32 structHash = keccak256(abi.encode(
            WITHDRAWAL_TYPEHASH,
            vault,
            recipient,
            amount,
            nonce,
            validUntil
        ));

        // 3. Compute Digest
        bytes32 digest = _hashTypedDataV4(structHash);

        // 4. Check Replay
        if (consumedAuthorizations[digest]) {
            revert AuthorizationAlreadyUsed();
        }

        // 5. Verify Signature
        address recoveredSigner = ECDSA.recover(digest, signature);
        if (recoveredSigner != signer || recoveredSigner == address(0)) {
            revert InvalidSignature();
        }

        // 6. Mark as consumed
        consumedAuthorizations[digest] = true;
        
        emit AuthorizationConsumed(digest, vault, recipient, amount);
        
        return true;
    }
}
