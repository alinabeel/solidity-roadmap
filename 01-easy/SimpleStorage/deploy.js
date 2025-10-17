/**
 * SimpleStorage Deployment Script
 *
 * This script deploys the SimpleStorage contract using Hardhat
 */

const hre = require("hardhat");

async function main() {
  console.log("🚀 Starting SimpleStorage deployment...");

  // Get the deployer's account
  const [deployer] = await hre.ethers.getSigners();
  console.log("📝 Deploying contract with account:", deployer.address);
  console.log("💰 Account balance:", (await deployer.getBalance()).toString());

  // Deploy the contract
  const SimpleStorage = await hre.ethers.getContractFactory("SimpleStorage");
  const simpleStorage = await SimpleStorage.deploy();

  await simpleStorage.deployed();

  console.log("✅ SimpleStorage deployed to:", simpleStorage.address);
  console.log("👤 Owner:", await simpleStorage.owner());
  console.log("🔢 Initial favorite number:", (await simpleStorage.getFavoriteNumber()).toString());

  // Optional: Interact with the contract
  console.log("\n📝 Testing contract functions...");

  // Set a favorite number
  const setTx = await simpleStorage.setFavoriteNumber(42);
  await setTx.wait();
  console.log("✅ Set favorite number to 42");

  // Get the favorite number
  const favoriteNumber = await simpleStorage.getFavoriteNumber();
  console.log("🔢 Current favorite number:", favoriteNumber.toString());

  console.log("\n🎉 Deployment and testing complete!");
}

// Error handling
main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error("❌ Error:", error);
    process.exit(1);
  });

