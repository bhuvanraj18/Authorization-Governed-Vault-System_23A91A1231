const hre = require("hardhat");

async function main() {
    const VAULT = "0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512";

    const [signer] = await hre.ethers.getSigners();

    const tx = await signer.sendTransaction({
        to: VAULT,
        value: hre.ethers.parseEther("1")
    });

    await tx.wait();

    console.log("✅ Deposit successful");
}

main().catch(console.error);
