const hre = require("hardhat");
const auth = require("../auth.json");

async function main() {
    const VAULT = "0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512";

    const vault = await hre.ethers.getContractAt(
        "SecureVault",
        VAULT
    );

    const tx = await vault.withdraw(
        auth.recipient,
        auth.amount,
        auth.nonce,
        auth.validUntil,
        auth.signature
    );

    await tx.wait();
    console.log("✅ Withdrawal successful");
}

main().catch(console.error);
