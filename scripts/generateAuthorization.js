const hre = require("hardhat");
const fs = require("fs");

async function main() {
    const VAULT = "0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512";
    const AUTH_MANAGER = "0x5FbDB2315678afecb367f032d93F642f64180aa3";
    const RECIPIENT = "0x70997970C51812dc3A010C7d01b50e0d17dc79C8";
    const AMOUNT = hre.ethers.parseEther("1");

    // ✅ ALWAYS read chainId from provider
    const { chainId } = await hre.ethers.provider.getNetwork();

    const validUntil = Math.floor(Date.now() / 1000) + 3600;
    const nonce = hre.ethers.keccak256(hre.ethers.randomBytes(32));

    const [signer] = await hre.ethers.getSigners();

    const domain = {
        name: "AuthorizationManager",
        version: "1",
        chainId,
        verifyingContract: AUTH_MANAGER
    };

    const types = {
        Withdrawal: [
            { name: "vault", type: "address" },
            { name: "recipient", type: "address" },
            { name: "amount", type: "uint256" },
            { name: "nonce", type: "bytes32" },
            { name: "validUntil", type: "uint256" }
        ]
    };

    const value = {
        vault: VAULT,
        recipient: RECIPIENT,
        amount: AMOUNT,
        nonce,
        validUntil
    };

    const signature = await signer.signTypedData(domain, types, value);

    fs.writeFileSync(
        "auth.json",
        JSON.stringify(
            {
                recipient: RECIPIENT,
                amount: AMOUNT.toString(),
                nonce,
                validUntil,
                signature
            },
            null,
            2
        )
    );

    console.log("✅ Authorization generated (EIP-712)");
    console.log("ChainId used:", chainId);
    console.log("Nonce:", nonce);
}

main().catch(console.error);
