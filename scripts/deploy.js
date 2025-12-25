const hre = require("hardhat");
const fs = require("fs");

async function main() {
    const [deployer] = await hre.ethers.getSigners();
    console.log("Deploying contracts with the account:", deployer.address);

    // 1. Deploy AuthorizationManager
    // Pass deployer as initial signer
    const AuthorizationManager = await hre.ethers.getContractFactory("AuthorizationManager");
    const authManager = await AuthorizationManager.deploy(deployer.address);
    await authManager.waitForDeployment();
    const authManagerAddress = await authManager.getAddress();
    console.log("AuthorizationManager deployed to:", authManagerAddress);

    // 2. Deploy SecureVault
    const SecureVault = await hre.ethers.getContractFactory("SecureVault");
    const vault = await SecureVault.deploy(authManagerAddress);
    await vault.waitForDeployment();
    const vaultAddress = await vault.getAddress();
    console.log("SecureVault deployed to:", vaultAddress);

    // Output for evaluation/other scripts
    const deploymentInfo = {
        network: hre.network.name,
        authorizationManager: authManagerAddress,
        secureVault: vaultAddress,
        signer: deployer.address
    };

    console.log("Deployment Info:", JSON.stringify(deploymentInfo, null, 2));

    // Save to file if needed? The stdout is usually enough but file is safer for docker-compose parsing if needed.
    // The docker prompt says "Output deployed contract addresses to logs or a file".
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});
