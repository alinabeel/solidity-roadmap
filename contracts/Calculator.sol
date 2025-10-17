// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title Calculator
 * @dev Perform basic arithmetic operations on the blockchain
 * @notice Learn about math operations, error handling, and safe arithmetic
 *
 * KEY CONCEPTS COVERED:
 * - Math operations (add, subtract, multiply, divide)
 * - Safe arithmetic (overflow/underflow protection)
 * - Custom errors
 * - Memory vs storage
 * - Arrays
 */

contract Calculator {

    // STATE VARIABLES
    address public owner;
    uint256 public calculationCount;

    // Store calculation history
    struct Calculation {
        uint256 operand1;
        uint256 operand2;
        string operation;
        uint256 result;
        uint256 timestamp;
        address calculator;
    }

    Calculation[] public calculations;

    // CUSTOM ERRORS (More gas efficient than require strings)
    error DivisionByZero();
    error InvalidOperation();
    error Overflow();

    // EVENTS
    event CalculationPerformed(
        uint256 indexed calculationId,
        string operation,
        uint256 operand1,
        uint256 operand2,
        uint256 result,
        address indexed calculator
    );

    // CONSTRUCTOR
    constructor() {
        owner = msg.sender;
        calculationCount = 0;
    }

    // BASIC ARITHMETIC FUNCTIONS

    /**
     * @notice Add two numbers
     * @param a First number
     * @param b Second number
     * @return The sum of a and b
     * @dev Solidity 0.8+ has built-in overflow protection
     */
    function add(uint256 a, uint256 b) public returns (uint256) {
        uint256 result = a + b;
        _recordCalculation(a, b, "add", result);
        return result;
    }

    /**
     * @notice Subtract two numbers
     * @param a First number
     * @param b Second number (subtracted from a)
     * @return The difference (a - b)
     */
    function subtract(uint256 a, uint256 b) public returns (uint256) {
        require(a >= b, "Result would be negative");
        uint256 result = a - b;
        _recordCalculation(a, b, "subtract", result);
        return result;
    }

    /**
     * @notice Multiply two numbers
     * @param a First number
     * @param b Second number
     * @return The product of a and b
     */
    function multiply(uint256 a, uint256 b) public returns (uint256) {
        uint256 result = a * b;
        _recordCalculation(a, b, "multiply", result);
        return result;
    }

    /**
     * @notice Divide two numbers
     * @param a Dividend
     * @param b Divisor
     * @return The quotient (a / b)
     */
    function divide(uint256 a, uint256 b) public returns (uint256) {
        if (b == 0) revert DivisionByZero();
        uint256 result = a / b;
        _recordCalculation(a, b, "divide", result);
        return result;
    }

    /**
     * @notice Get the modulo (remainder) of division
     * @param a Dividend
     * @param b Divisor
     * @return The remainder (a % b)
     */
    function modulo(uint256 a, uint256 b) public returns (uint256) {
        if (b == 0) revert DivisionByZero();
        uint256 result = a % b;
        _recordCalculation(a, b, "modulo", result);
        return result;
    }

    /**
     * @notice Calculate power (a^b) with gas optimization
     * @param base The base number
     * @param exponent The power to raise to
     * @return The result of base^exponent
     * @dev Limited to reasonable values to prevent gas exhaustion
     */
    function power(uint256 base, uint256 exponent) public returns (uint256) {
        require(exponent <= 100, "Exponent too large (max 100)");
        uint256 result = 1;
        for (uint256 i = 0; i < exponent; i++) {
            result *= base;
        }
        _recordCalculation(base, exponent, "power", result);
        return result;
    }

    /**
     * @notice Calculate square root (approximate)
     * @param x The number to find square root of
     * @return y The square root
     * @dev Uses Babylonian method
     */
    function sqrt(uint256 x) public returns (uint256 y) {
        if (x == 0) return 0;
        else if (x <= 3) return 1;

        uint256 z = (x + 1) / 2;
        y = x;
        while (z < y) {
            y = z;
            z = (x / z + z) / 2;
        }

        _recordCalculation(x, 0, "sqrt", y);
        return y;
    }

    // ADVANCED FUNCTIONS

    /**
     * @notice Calculate average of an array of numbers
     * @param numbers Array of numbers to average
     * @return The average value
     */
    function average(uint256[] memory numbers) public pure returns (uint256) {
        require(numbers.length > 0, "Array cannot be empty");

        uint256 sum = 0;
        for (uint256 i = 0; i < numbers.length; i++) {
            sum += numbers[i];
        }

        return sum / numbers.length;
    }

    /**
     * @notice Find the maximum value in an array
     * @param numbers Array of numbers
     * @return The maximum value
     */
    function max(uint256[] memory numbers) public pure returns (uint256) {
        require(numbers.length > 0, "Array cannot be empty");

        uint256 maximum = numbers[0];
        for (uint256 i = 1; i < numbers.length; i++) {
            if (numbers[i] > maximum) {
                maximum = numbers[i];
            }
        }

        return maximum;
    }

    /**
     * @notice Find the minimum value in an array
     * @param numbers Array of numbers
     * @return The minimum value
     */
    function min(uint256[] memory numbers) public pure returns (uint256) {
        require(numbers.length > 0, "Array cannot be empty");

        uint256 minimum = numbers[0];
        for (uint256 i = 1; i < numbers.length; i++) {
            if (numbers[i] < minimum) {
                minimum = numbers[i];
            }
        }

        return minimum;
    }

    /**
     * @notice Calculate factorial
     * @param n The number to calculate factorial of
     * @return The factorial of n
     * @dev Limited to n <= 20 to prevent overflow
     */
    function factorial(uint256 n) public pure returns (uint256) {
        require(n <= 20, "Number too large (max 20)");

        if (n == 0) return 1;

        uint256 result = 1;
        for (uint256 i = 2; i <= n; i++) {
            result *= i;
        }

        return result;
    }

    // HISTORY & STATISTICS

    /**
     * @notice Get a specific calculation from history
     * @param index The index in the calculations array
     * @return operand1 First operand
     * @return operand2 Second operand
     * @return operation The operation performed
     * @return result The calculation result
     * @return timestamp When the calculation was performed
     * @return calculator Address of who performed the calculation
     */
    function getCalculation(uint256 index) public view returns (
        uint256 operand1,
        uint256 operand2,
        string memory operation,
        uint256 result,
        uint256 timestamp,
        address calculator
    ) {
        require(index < calculations.length, "Invalid index");
        Calculation memory calc = calculations[index];
        return (
            calc.operand1,
            calc.operand2,
            calc.operation,
            calc.result,
            calc.timestamp,
            calc.calculator
        );
    }

    /**
     * @notice Get total number of calculations performed
     * @return The count of calculations
     */
    function getCalculationCount() public view returns (uint256) {
        return calculations.length;
    }

    /**
     * @notice Get all calculations by a specific address
     * @param user The address to check
     * @return Array of calculation IDs
     */
    function getCalculationsByUser(address user) public view returns (uint256[] memory) {
        uint256 count = 0;

        // First, count how many calculations this user made
        for (uint256 i = 0; i < calculations.length; i++) {
            if (calculations[i].calculator == user) {
                count++;
            }
        }

        // Create array of the right size
        uint256[] memory userCalculations = new uint256[](count);
        uint256 index = 0;

        // Fill the array with calculation IDs
        for (uint256 i = 0; i < calculations.length; i++) {
            if (calculations[i].calculator == user) {
                userCalculations[index] = i;
                index++;
            }
        }

        return userCalculations;
    }

    /**
     * @notice Get the last N calculations
     * @param n Number of recent calculations to retrieve
     * @return Array of calculation IDs
     */
    function getRecentCalculations(uint256 n) public view returns (uint256[] memory) {
        uint256 count = calculations.length;
        uint256 returnCount = n > count ? count : n;

        uint256[] memory recent = new uint256[](returnCount);

        for (uint256 i = 0; i < returnCount; i++) {
            recent[i] = count - returnCount + i;
        }

        return recent;
    }

    // INTERNAL HELPER FUNCTIONS

    /**
     * @dev Internal function to record calculations
     */
    function _recordCalculation(
        uint256 a,
        uint256 b,
        string memory operation,
        uint256 result
    ) internal {
        calculations.push(Calculation({
            operand1: a,
            operand2: b,
            operation: operation,
            result: result,
            timestamp: block.timestamp,
            calculator: msg.sender
        }));

        emit CalculationPerformed(
            calculations.length - 1,
            operation,
            a,
            b,
            result,
            msg.sender
        );

        calculationCount++;
    }

    /**
     * @notice Clear all calculation history (owner only)
     */
    function clearHistory() public {
        require(msg.sender == owner, "Only owner can clear history");
        delete calculations;
        calculationCount = 0;
    }
}

/**
 * WHAT YOU LEARN FROM THIS CONTRACT:
 *
 * 1. Math Operations:
 *    - Basic arithmetic (+, -, *, /, %)
 *    - Power and square root
 *    - Factorial
 *
 * 2. Arrays:
 *    - Dynamic arrays
 *    - Memory vs storage arrays
 *    - Iterating through arrays
 *
 * 3. Structs:
 *    - Defining complex data types
 *    - Storing structs in arrays
 *    - Accessing struct members
 *
 * 4. Custom Errors:
 *    - More gas efficient than require strings
 *    - Clear error handling
 *
 * 5. Safe Arithmetic:
 *    - Overflow/underflow protection (Solidity 0.8+)
 *    - Input validation
 *
 * 6. Memory Management:
 *    - Memory keyword for temporary data
 *    - Storage for persistent data
 *    - Gas optimization
 */

