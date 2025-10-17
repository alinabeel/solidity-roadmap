const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("Calculator", function () {
  let calculator;
  let owner;

  beforeEach(async function () {
    [owner] = await ethers.getSigners();

    const Calculator = await ethers.getContractFactory("Calculator");
    calculator = await Calculator.deploy();
    await calculator.waitForDeployment();
  });

  describe("Basic Arithmetic", function () {
    it("Should add two numbers correctly", async function () {
      const tx = await calculator.add(5, 3);
      await tx.wait();
      const count = await calculator.getCalculationCount();
      expect(count).to.equal(1);
    });

    it("Should multiply two numbers correctly", async function () {
      const tx = await calculator.multiply(4, 7);
      await tx.wait();
      const count = await calculator.getCalculationCount();
      expect(count).to.equal(1);
    });

    it("Should divide two numbers correctly", async function () {
      const tx = await calculator.divide(15, 3);
      await tx.wait();
      const count = await calculator.getCalculationCount();
      expect(count).to.equal(1);
    });

    it("Should handle division by zero", async function () {
      await expect(calculator.divide(5, 0)).to.be.revertedWithCustomError(
        calculator,
        "DivisionByZero"
      );
    });
  });

  describe("Advanced Functions", function () {
    it("Should calculate factorial correctly", async function () {
      const result = await calculator.factorial(5);
      expect(result).to.equal(120);
    });

    it("Should find maximum in array", async function () {
      const numbers = [1, 5, 3, 9, 2];
      const result = await calculator.max(numbers);
      expect(result).to.equal(9);
    });

    it("Should find minimum in array", async function () {
      const numbers = [1, 5, 3, 9, 2];
      const result = await calculator.min(numbers);
      expect(result).to.equal(1);
    });

    it("Should calculate average correctly", async function () {
      const numbers = [2, 4, 6, 8];
      const result = await calculator.average(numbers);
      expect(result).to.equal(5);
    });
  });

  describe("History and Statistics", function () {
    it("Should track calculation history", async function () {
      await calculator.add(1, 2);
      await calculator.multiply(3, 4);

      const count = await calculator.getCalculationCount();
      expect(count).to.equal(2);

      const recent = await calculator.getRecentCalculations(2);
      expect(recent.length).to.equal(2);
    });

    it("Should allow owner to clear history", async function () {
      await calculator.add(1, 2);
      await calculator.clearHistory();

      const count = await calculator.getCalculationCount();
      expect(count).to.equal(0);
    });

    it("Should not allow non-owner to clear history", async function () {
      const [, otherAccount] = await ethers.getSigners();
      await calculator.add(1, 2);

      await expect(
        calculator.connect(otherAccount).clearHistory()
      ).to.be.revertedWith("Only owner can clear history");
    });
  });
});
