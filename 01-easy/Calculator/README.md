# Calculator Contract

## 🎯 Learning Objectives

This project introduces more advanced Solidity concepts:

- ✅ Mathematical operations
- ✅ Arrays and loops
- ✅ Structs for complex data types
- ✅ Custom errors (gas efficient)
- ✅ Memory vs Storage
- ✅ Pure vs View functions
- ✅ Algorithm implementation

---

## 📋 Contract Overview

`Calculator` is a smart contract that performs mathematical operations and stores calculation history. It demonstrates:

- **Basic arithmetic**: Addition, subtraction, multiplication, division
- **Advanced math**: Power, square root, factorial
- **Array operations**: Average, min, max
- **History tracking**: Store all calculations on-chain
- **Gas optimization**: Using custom errors and efficient algorithms

---

## 🔑 Key Concepts Explained

### 1. Structs (Complex Data Types)

```solidity
struct Calculation {
    uint256 operand1;
    uint256 operand2;
    string operation;
    uint256 result;
    uint256 timestamp;
    address calculator;
}

Calculation[] public calculations;
```

- **Structs** group related data together
- Similar to objects in other languages
- Can be stored in arrays
- More gas-efficient than multiple arrays

### 2. Arrays in Solidity

```solidity
// Dynamic array (can grow)
Calculation[] public calculations;

// Fixed-size array
uint256[10] myArray;

// Function parameter (memory)
function average(uint256[] memory numbers) public pure returns (uint256)
```

- **Dynamic arrays** can change size with `.push()`
- **Fixed arrays** have set size
- **Memory arrays** are temporary
- **Storage arrays** are persistent

### 3. Memory vs Storage

```solidity
// Storage - persistent, expensive
Calculation[] public calculations; // stored on blockchain

// Memory - temporary, cheaper
function average(uint256[] memory numbers) // exists only during function call
```

| Aspect | Storage | Memory |
|--------|---------|--------|
| Lifetime | Permanent | Function call only |
| Cost | Expensive | Cheaper |
| Location | Blockchain | EVM memory |
| Use for | State variables | Function parameters |

### 4. Custom Errors (Gas Efficient)

```solidity
// Define custom errors
error DivisionByZero();
error InvalidOperation();

// Use them
function divide(uint256 a, uint256 b) public returns (uint256) {
    if (b == 0) revert DivisionByZero();
    return a / b;
}
```

**Comparison**:
```solidity
// Old way (more expensive)
require(b != 0, "Cannot divide by zero");

// New way (cheaper gas)
if (b == 0) revert DivisionByZero();
```

### 5. Pure vs View Functions

```solidity
// VIEW - reads state but doesn't modify
function getCalculationCount() public view returns (uint256) {
    return calculations.length; // reads storage
}

// PURE - doesn't read or modify state
function factorial(uint256 n) public pure returns (uint256) {
    // only uses parameters, no state access
    uint256 result = 1;
    for (uint256 i = 2; i <= n; i++) {
        result *= i;
    }
    return result;
}
```

| Function Type | Reads State | Modifies State | Gas Cost (external call) |
|---------------|-------------|----------------|--------------------------|
| Pure | ❌ | ❌ | Free |
| View | ✅ | ❌ | Free |
| Regular | ✅ | ✅ | Costs gas |

### 6. Safe Arithmetic (Solidity 0.8+)

```solidity
// Solidity 0.8+ automatically checks for overflow/underflow
uint256 a = 2**256 - 1; // max uint256
uint256 b = a + 1; // REVERTS automatically (no overflow)

// Before 0.8, this would overflow to 0 (dangerous!)
```

**Protection built-in**:
- Addition overflow ✅
- Subtraction underflow ✅
- Multiplication overflow ✅

### 7. Loops and Algorithms

```solidity
// Finding maximum in array
function max(uint256[] memory numbers) public pure returns (uint256) {
    uint256 maximum = numbers[0];
    for (uint256 i = 1; i < numbers.length; i++) {
        if (numbers[i] > maximum) {
            maximum = numbers[i];
        }
    }
    return maximum;
}
```

**Gas considerations**:
- Loops cost gas for each iteration
- Large arrays = high gas costs
- Always limit loop iterations

### 8. Block Variables

```solidity
calculations.push(Calculation({
    timestamp: block.timestamp, // Current block time
    calculator: msg.sender // Who called the function
}));
```

**Available block variables**:
- `block.timestamp` - Current block time (seconds since Unix epoch)
- `block.number` - Current block number
- `block.difficulty` - Current block difficulty
- `msg.sender` - Address calling the function
- `msg.value` - ETH sent with call

---

## 🚀 How to Deploy & Test

### Using Remix IDE

1. **Deploy**:
   - Paste contract code
   - Compile with Solidity 0.8.0+
   - Deploy (no constructor parameters needed)

2. **Test Basic Operations**:
   ```
   add(10, 5) → 15
   subtract(10, 5) → 5
   multiply(10, 5) → 50
   divide(10, 5) → 2
   modulo(10, 3) → 1
   ```

3. **Test Advanced Operations**:
   ```
   power(2, 10) → 1024
   sqrt(16) → 4
   factorial(5) → 120
   ```

4. **Test Array Operations**:
   ```
   average([10, 20, 30]) → 20
   max([5, 15, 10]) → 15
   min([5, 15, 10]) → 5
   ```

5. **Check History**:
   ```
   getCalculationCount() → number of calculations
   getCalculation(0) → first calculation details
   getRecentCalculations(5) → last 5 calculation IDs
   ```

---

## 🧪 Testing Scenarios

### Scenario 1: Basic Arithmetic
```javascript
1. add(100, 50) → 150
2. subtract(100, 50) → 50
3. multiply(100, 50) → 5000
4. divide(100, 50) → 2
5. getCalculationCount() → 4
```

### Scenario 2: Edge Cases
```javascript
1. divide(10, 0) → REVERTS with DivisionByZero()
2. subtract(5, 10) → REVERTS with "Result would be negative"
3. power(2, 150) → REVERTS with "Exponent too large"
4. factorial(25) → REVERTS with "Number too large"
```

### Scenario 3: Advanced Math
```javascript
1. power(2, 8) → 256
2. sqrt(144) → 12
3. sqrt(145) → 12 (approximate)
4. factorial(0) → 1
5. factorial(5) → 120 (5! = 5*4*3*2*1)
```

### Scenario 4: Array Operations
```javascript
1. average([100, 200, 300]) → 200
2. max([1, 999, 500]) → 999
3. min([1, 999, 500]) → 1
4. average([]) → REVERTS with "Array cannot be empty"
```

### Scenario 5: History Tracking
```javascript
// After performing several operations:
1. getCalculationCount() → 10
2. getCalculation(0) → Details of first calculation
3. getRecentCalculations(3) → IDs: [7, 8, 9]
4. getCalculationsByUser(myAddress) → All my calculation IDs
```

---

## 📝 Practice Exercises

### Exercise 1: Add Percentage Calculation
Add a function to calculate percentage.

**Hint**:
```solidity
function percentage(uint256 value, uint256 percent) public pure returns (uint256) {
    return (value * percent) / 100;
}
```

### Exercise 2: Add GCD (Greatest Common Divisor)
Implement the Euclidean algorithm.

**Hint**:
```solidity
function gcd(uint256 a, uint256 b) public pure returns (uint256) {
    while (b != 0) {
        uint256 temp = b;
        b = a % b;
        a = temp;
    }
    return a;
}
```

### Exercise 3: Add Median Function
Find the middle value in an array.

**Hint**: Sort the array first, then return middle element.

### Exercise 4: Add Exponential Moving Average
Calculate EMA for an array of numbers.

**Hint**: Research EMA formula and implement iteratively.

---

## 💡 Gas Optimization Tips

### 1. Use Custom Errors
```solidity
// ❌ Expensive (stores string on blockchain)
require(b != 0, "Cannot divide by zero");

// ✅ Cheaper (just error signature)
if (b == 0) revert DivisionByZero();
```

### 2. Use Memory for Temporary Data
```solidity
// ✅ Cheaper for function parameters
function average(uint256[] memory numbers)

// ❌ More expensive (would modify storage)
function average(uint256[] storage numbers)
```

### 3. Minimize Storage Writes
```solidity
// ❌ Multiple storage writes
calculations[index].operand1 = a;
calculations[index].operand2 = b;

// ✅ Single storage write
calculations.push(Calculation({
    operand1: a,
    operand2: b,
    ...
}));
```

### 4. Limit Loop Iterations
```solidity
// ✅ Prevent gas exhaustion
require(exponent <= 100, "Exponent too large");
for (uint256 i = 0; i < exponent; i++) {
    // ...
}
```

---

## 🔍 Understanding Solidity Math

### Integer Division
```solidity
divide(7, 2) → 3 (not 3.5)
```
Solidity doesn't have decimals for uint. It rounds down!

### Modulo (Remainder)
```solidity
modulo(10, 3) → 1  // 10 ÷ 3 = 3 remainder 1
modulo(15, 4) → 3  // 15 ÷ 4 = 3 remainder 3
```

### Overflow Protection (0.8+)
```solidity
// This would revert (overflow)
uint256 max = 2**256 - 1;
max + 1; // REVERTS!

// Before 0.8, would silently overflow to 0 (very dangerous!)
```

---

## 🆚 When to Use Each Function Type

| Use Case | Function Type | Example |
|----------|---------------|---------|
| Just calculating | Pure | factorial, average |
| Reading state | View | getCalculationCount |
| Modifying state | Regular | add, subtract |

---

## 💡 Key Takeaways

1. **Structs** organize related data efficiently
2. **Arrays** can be dynamic or fixed-size
3. **Memory** is temporary and cheaper than storage
4. **Pure functions** don't access state (cheapest)
5. **Custom errors** save gas compared to require strings
6. **Solidity 0.8+** has built-in overflow protection
7. **Loops** cost gas - limit iterations
8. **Integer math** has no decimals - be careful!

---

## 🔗 Next Steps

Congratulations on completing the **Easy Level** projects! 🎉

You now understand:
- ✅ Basic Solidity syntax
- ✅ State management
- ✅ Functions and modifiers
- ✅ Events and logging
- ✅ Data structures (arrays, structs)
- ✅ Math operations

**Ready for Medium Level?**
Move on to:
1. **ERC20 Token** - Create your own cryptocurrency
2. **Voting System** - Build a decentralized voting platform
3. **Simple Bank** - Manage deposits and withdrawals

---

## 📚 Additional Resources

- [Solidity Math](https://docs.soliditylang.org/en/latest/units-and-global-variables.html)
- [Arrays in Solidity](https://docs.soliditylang.org/en/latest/types.html#arrays)
- [Custom Errors](https://blog.soliditylang.org/2021/04/21/custom-errors/)
- [Gas Optimization](https://ethereum.org/en/developers/docs/gas/)

**Excellent progress! Keep building! 🚀**

