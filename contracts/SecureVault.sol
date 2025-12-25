// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "./AuthorizationManager.sol";

contract SecureVault is ReentrancyGuard {
    AuthorizationManager public immutable authorizationManager;

    event Deposit(address indexed sender, uint256 amount);
    event Withdrawal(address indexed recipient, uint256 amount, bytes32 indexed nonce);

    error WithdrawalFailed();
    error Unauthorized();

    constructor(address _authorizationManager) {
        require(_authorizationManager != address(0), "Invalid Auth Manager");
        authorizationManager = AuthorizationManager(_authorizationManager);
    }

    // Accept deposits
    receive() external payable {
        emit Deposit(msg.sender, msg.value);
    }

    /**
     * @notice Withdraw funds with a valid authorization.
     * @dev Relies on AuthorizationManager for signature verification and replay protection.
     *      Updates state (decrements balance) implicitly via transfer, but effectively
     *      the AuthorizationManager handles the 'permission' state.
     *      This contract handles the 'funds' state.
     */
    function withdraw(
        address recipient,
        uint256 amount,
        bytes32 nonce,
        uint256 validUntil,
        bytes calldata signature
    ) external nonReentrant {
        // 1. Validate Authorization via Logic Contract
        // This call MUST succeed and return true.
        // It will revert if invalid or replay.
        bool authorized = authorizationManager.verifyAuthorization(
            address(this), // Context: this vault
            recipient,
            amount,
            nonce,
            validUntil,
            signature
        );

        if (!authorized) {
            revert Unauthorized();
        }

        // 2. Transfer Funds
        // Balance check is implicit in address(this).balance logic or usually explicit.
        // Solidity < 0.8 throws on underflow, but transfer might fail?
        // Address.sendValue / transfer.
        // We should check balance first to be nice?
        // "Vault balance must never become negative" -> Solidity 0.8 handles underflow.
        // But verifyAuthorization is already called. If transfer fails, we must revert entire tx
        // so that authorization is not marked consumed without funds sent.
        // Solidity atomic transactions ensure this.

        (bool success, ) = recipient.call{value: amount}("");
        if (!success) {
            revert WithdrawalFailed();
        }

        emit Withdrawal(recipient, amount, nonce);
    }
}
