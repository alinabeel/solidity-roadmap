# SimpleStorage Contract

## 🎯 Learning Objectives

This project teaches you the fundamental building blocks of Solidity:

- ✅ Basic contract structure
- ✅ State variables and data types
- ✅ Functions (view vs state-changing)
- ✅ Events and logging
- ✅ Access control with modifiers
- ✅ Constructor usage
- ✅ Visibility modifiers (public, private)

---

## 📋 Contract Overview

`SimpleStorage` is a basic smart contract that stores a single number on the blockchain. It demonstrates:

- **Owner management**: Only the contract owner can update the number
- **State management**: How to store and retrieve data
- **Event emission**: How to log activities on the blockchain
- **Access control**: Using modifiers to restrict function access

---

## 🔑 Key Concepts Explained

### 1. State Variables

```solidity
uint256 private favoriteNumber;
address public owner;
```

- **State variables** are stored permanently on the blockchain
- `uint256` is an unsigned integer (0 to 2^256-1)
- `private` means only accessible within this contract
- `public` automatically creates a getter function
- `address` is a 20-byte Ethereum address

### 2. Constructor

```solidity
constructor() {
    owner = msg.sender;
    favoriteNumber = 0;
}
```

- Runs **once** when the contract is deployed
- `msg.sender` is the address that called the function (deployer in constructor)
- Used to initialize state variables

### 3. Modifiers

```solidity
modifier onlyOwner() {
    require(msg.sender == owner, "Only the owner can call this function");
    _;
}
```

- Modifiers change function behavior
- Used for access control and validation
- `_` represents where the function code runs
- `require()` reverts the transaction if the condition is false

### 4. View Functions (No Gas Cost)

```solidity
function getFavoriteNumber() public view returns (uint256) {
    return favoriteNumber;
}
```

- `view` functions don't modify state
- Reading data is **FREE** when called externally
- Can read state but not write

### 5. State-Changing Functions (Gas Cost)

```solidity
function setFavoriteNumber(uint256 _number) public onlyOwner {
    favoriteNumber = _number;
}
```

- These functions **modify** the blockchain state
- Cost gas to execute
- Change state variables

### 6. Events

```solidity
event NumberUpdated(uint256 oldNumber, uint256 newNumber, address updatedBy);

emit NumberUpdated(oldNumber, _number, msg.sender);
```

- Events log activities on the blockchain
- Frontend apps can listen to events
- Indexed parameters allow filtering
- Much cheaper than storing data

---

## 🚀 How to Deploy & Test

### Method 1: Using Remix IDE (Easiest)

1. **Open Remix**: Go to https://remix.ethereum.org/
2. **Create File**: Create a new file called `SimpleStorage.sol`
3. **Paste Code**: Copy the contract code
4. **Compile**:
   - Click on "Solidity Compiler" tab (left sidebar)
   - Select compiler version `0.8.0` or higher
   - Click "Compile SimpleStorage.sol"
5. **Deploy**:
   - Click "Deploy & Run Transactions" tab
   - Environment: Choose "Remix VM (London)" for testing
   - Click "Deploy"
6. **Interact**:
   - See deployed contract below
   - Try calling functions

### Method 2: Using Hardhat

1. **Install Dependencies**:
```bash
npm init -y
npm install --save-dev hardhat
npx hardhat
```

2. **Create Project Structure**:
```
project/
├── contracts/
│   └── SimpleStorage.sol
├── scripts/
│   └── deploy.js
└── hardhat.config.js
```

3. **Compile**:
```bash
npx hardhat compile
```

4. **Deploy**:
```bash
npx hardhat run scripts/deploy.js --network localhost
```

---

## 🧪 Testing Your Contract

### Test Cases to Try

1. **Deploy the Contract**
   - You become the owner
   - Initial favorite number is 0

2. **Get Initial Value**
   - Call `getFavoriteNumber()`
   - Should return 0

3. **Set a New Number**
   - Call `setFavoriteNumber(42)`
   - Call `getFavoriteNumber()` again
   - Should return 42

4. **Add to Number**
   - Current value: 42
   - Call `addToFavoriteNumber(8)`
   - Call `getFavoriteNumber()`
   - Should return 50

5. **Reset**
   - Call `reset()`
   - Call `getFavoriteNumber()`
   - Should return 0

6. **Test Access Control**
   - Switch to a different account in Remix
   - Try calling `setFavoriteNumber(100)`
   - Should fail with "Only the owner can call this function"

7. **Transfer Ownership**
   - Switch back to owner account
   - Call `transferOwnership(newAddress)`
   - Original owner can no longer update
   - New owner can update

---

## 📝 Practice Exercises

### Exercise 1: Add a Name Storage
Modify the contract to also store a favorite name (string).

**Hint**:
```solidity
string private favoriteName;
```

### Exercise 2: Count Updates
Add a counter that tracks how many times the number has been updated.

**Hint**:
```solidity
uint256 public updateCount;
// Increment in setFavoriteNumber()
```

### Exercise 3: History Tracking
Create an array to store the last 5 favorite numbers.

**Hint**:
```solidity
uint256[5] private history;
```

### Exercise 4: Minimum/Maximum Values
Add validation to only allow numbers between 1 and 1000.

**Hint**:
```solidity
require(_number >= 1 && _number <= 1000, "Number out of range");
```

---

## 🔍 Common Issues & Solutions

### Issue 1: "Gas estimation failed"
**Solution**: You might be calling a restricted function from a non-owner account. Switch accounts.

### Issue 2: "Transaction reverted"
**Solution**: Check the error message. Usually it's an access control issue or failed `require()` statement.

### Issue 3: "Contract not deployed"
**Solution**: Make sure to click "Deploy" button and wait for transaction confirmation.

---

## 💡 Key Takeaways

1. **State variables** cost gas to write but are free to read
2. **View functions** don't cost gas when called externally
3. **Events** are cheaper than storage for historical data
4. **Modifiers** make code cleaner and reusable
5. **require()** is used for input validation and access control
6. **msg.sender** is the address calling the function

---

## 🔗 Next Steps

After mastering this contract, move on to:
- **Greeting Contract**: Learn about strings and multiple state variables
- **Calculator Contract**: Practice with different math operations
- Then proceed to **Medium Level Projects**

---

## 📚 Additional Resources

- [Solidity Docs - Contracts](https://docs.soliditylang.org/en/latest/contracts.html)
- [Solidity by Example](https://solidity-by-example.org/)
- [OpenZeppelin Best Practices](https://docs.openzeppelin.com/learn/)

**Great job on starting your Solidity journey! 🎉**

