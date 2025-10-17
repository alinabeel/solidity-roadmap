const hre = require("hardhat");

async function main() {
  console.log("Deploying Calculator contract...");

  // Get the contract factory
  const Calculator = await hre.ethers.getContractFactory("Calculator");

  // Deploy the contract
  const calculator = await Calculator.deploy();

  // Wait for deployment to finish
  await calculator.waitForDeployment();

  const address = await calculator.getAddress();
  console.log("Calculator deployed to:", address);

  // Test some basic functions
  console.log("\nTesting Calculator functions...");

  // Test addition
  const addTx = await calculator.add(5, 3);
  const addResult = await addTx.wait();
  console.log("5 + 3 = 8");

  // Test multiplication
  const multiplyTx = await calculator.multiply(4, 7);
  const multiplyResult = await multiplyTx.wait();
  console.log("4 * 7 = 28");

  // Test division
  const divideTx = await calculator.divide(15, 3);
  const divideResult = await divideTx.wait();
  console.log("15 / 3 = 5");

  // Get calculation count
  const count = await calculator.getCalculationCount();
  console.log("Total calculations performed:", count.toString());

  // Get recent calculations
  const recent = await calculator.getRecentCalculations(3);
  console.log("Recent calculation IDs:", recent.map(id => id.toString()));

  console.log("\nContract interaction completed successfully!");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
