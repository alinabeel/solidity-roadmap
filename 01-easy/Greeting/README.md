# Greeting Contract

## 🎯 Learning Objectives

This project builds on SimpleStorage and introduces:

- ✅ Working with strings in Solidity
- ✅ Payable functions (receiving ETH)
- ✅ Mappings for key-value storage
- ✅ Withdrawal patterns
- ✅ Multiple return values
- ✅ String concatenation
- ✅ Receive and fallback functions

---

## 📋 Contract Overview

`Greeting` is a smart contract that stores greeting messages and can receive tips in ETH. It demonstrates:

- **String manipulation**: Store and concatenate strings
- **Payment handling**: Receive and withdraw ETH
- **Mappings**: Track tips per user
- **Statistics**: Return multiple values from one function

---

## 🔑 Key Concepts Explained

### 1. Working with Strings

```solidity
string private greeting;

function setGreeting(string memory _newGreeting) public {
    require(bytes(_newGreeting).length > 0, "Greeting cannot be empty");
    greeting = _newGreeting;
}
```

- **Strings** are dynamic arrays of characters
- Use `memory` keyword for string parameters
- Convert to `bytes` to check length
- Strings are more expensive than other types

### 2. String Concatenation

```solidity
function getPersonalizedGreeting(string memory _name) public view returns (string memory) {
    return string(abi.encodePacked(greeting, ", ", _name, "!"));
}
```

- `abi.encodePacked()` concatenates strings efficiently
- Must wrap result in `string()` conversion
- Example: "Hello" + ", " + "Alice" + "!" = "Hello, Alice!"

### 3. Payable Functions (Receiving ETH)

```solidity
function sendTip(string memory _message) public payable {
    require(msg.value > 0, "Tip must be greater than 0");
    totalTips += msg.value;
}
```

- **`payable`** keyword allows function to receive ETH
- **`msg.value`** is the amount of ETH sent (in wei)
- 1 ETH = 1,000,000,000,000,000,000 wei (18 zeros)
- Without `payable`, function will reject ETH

### 4. Mappings

```solidity
mapping(address => uint256) public tipsPerUser;

tipsPerUser[msg.sender] += msg.value;
```

- **Mappings** are like hash tables or dictionaries
- Format: `mapping(keyType => valueType)`
- Default value is 0 for uint256
- Not iterable (can't loop through all keys)
- Very gas-efficient

### 5. Contract Balance

```solidity
function getBalance() public view returns (uint256) {
    return address(this).balance;
}
```

- **`address(this)`** refers to the contract's address
- **`.balance`** gets the ETH balance
- Balance is in wei

### 6. Withdrawal Pattern

```solidity
function withdraw() public onlyOwner {
    uint256 balance = address(this).balance;
    (bool success, ) = owner.call{value: balance}("");
    require(success, "Withdrawal failed");
}
```

- **`.call{value: amount}("")`** is the modern way to send ETH
- Returns a boolean `success` status
- Always check if transfer succeeded
- Avoid `transfer()` and `send()` (outdated)

### 7. Receive Function

```solidity
receive() external payable {
    totalTips += msg.value;
}
```

- **`receive()`** is called when ETH is sent directly to contract
- Must be `external` and `payable`
- Has no `function` keyword
- Can't have parameters or return values

### 8. Multiple Return Values

```solidity
function getStats() public view returns (
    string memory greeting_,
    uint256 counter,
    uint256 tips,
    uint256 balance
) {
    return (greeting, greetingCounter, totalTips, address(this).balance);
}
```

- Functions can return multiple values
- Name return values for clarity (optional)
- Return as tuple: `return (val1, val2, val3)`

---

## 🚀 How to Deploy & Test

### Using Remix IDE

1. **Deploy**:
   - Paste contract code in Remix
   - Compile with Solidity 0.8.0+
   - In deploy section, enter initial greeting: `"Hello, World!"`
   - Click Deploy

2. **Test Basic Functions**:
   ```
   - Call getGreeting() → "Hello, World!"
   - Call setGreeting("Hi there!")
   - Call getGreeting() → "Hi there!"
   - Call getPersonalizedGreeting("Alice") → "Hi there, Alice!"
   ```

3. **Test Tipping**:
   ```
   - Set VALUE to 0.001 ETH (in the top of the page)
   - Call sendTip("Great contract!")
   - Call getBalance() → Should show balance in wei
   - Call getTipsByUser(yourAddress) → Shows your tips
   ```

4. **Test Withdrawal** (as owner):
   ```
   - Call withdraw()
   - Call getBalance() → Should be 0
   ```

---

## 🧪 Testing Scenarios

### Scenario 1: Basic Greeting Management
```
1. Deploy with "Hello, Blockchain!"
2. getGreeting() → "Hello, Blockchain!"
3. greetingCounter → 0
4. setGreeting("Welcome!")
5. getGreeting() → "Welcome!"
6. greetingCounter → 1
```

### Scenario 2: Personalized Greetings
```
1. setGreeting("Good morning")
2. getPersonalizedGreeting("Bob") → "Good morning, Bob!"
3. getPersonalizedGreeting("Carol") → "Good morning, Carol!"
```

### Scenario 3: Tipping System
```
From Account A:
1. sendTip("Love it!") with 0.01 ETH
2. getTipsByUser(accountA) → 10000000000000000 wei (0.01 ETH)

From Account B:
1. sendTip("Awesome!") with 0.005 ETH
2. getTipsByUser(accountB) → 5000000000000000 wei (0.005 ETH)

Check totals:
- totalTips → 15000000000000000 wei (0.015 ETH)
- getBalance() → 15000000000000000 wei
```

### Scenario 4: Withdrawal
```
As Owner:
1. getBalance() → 15000000000000000 wei
2. withdraw()
3. getBalance() → 0

As Non-Owner:
- withdraw() → FAILS with "Only owner can call this"
```

### Scenario 5: Statistics
```
1. getStats() returns all information at once:
   - greeting: "Welcome!"
   - counter: 5
   - tips: 15000000000000000
   - balance: 0 (after withdrawal)
```

---

## 📝 Practice Exercises

### Exercise 1: Add Language Support
Add ability to set greetings in different languages.

**Hint**:
```solidity
mapping(string => string) public greetingsByLanguage;

function setGreetingForLanguage(string memory language, string memory _greeting) public {
    greetingsByLanguage[language] = _greeting;
}
```

### Exercise 2: Greeting History
Store the last 10 greetings.

**Hint**:
```solidity
string[10] public greetingHistory;
uint256 public historyIndex;
```

### Exercise 3: Minimum Tip
Add a minimum tip amount requirement.

**Hint**:
```solidity
uint256 public constant MIN_TIP = 0.001 ether;
require(msg.value >= MIN_TIP, "Tip too small");
```

### Exercise 4: Top Tipper
Track and return the address that sent the most tips.

**Hint**:
```solidity
address public topTipper;
uint256 public topTipAmount;
// Update in sendTip()
```

---

## 💡 Understanding ETH Units

```
1 wei = 1 wei
1 gwei = 1,000,000,000 wei (10^9)
1 ether = 1,000,000,000,000,000,000 wei (10^18)
```

In Solidity you can use:
```solidity
1 wei
1 gwei
1 ether

// Example:
uint256 oneEth = 1 ether; // Same as 1000000000000000000
uint256 halfEth = 0.5 ether; // Same as 500000000000000000
```

---

## 🔍 Common Issues & Solutions

### Issue 1: "Value to send is empty"
**Solution**: Make sure to set the VALUE field before calling payable functions.

### Issue 2: "Greeting too long"
**Solution**: Keep greeting under 100 characters as per the validation.

### Issue 3: "Withdrawal failed"
**Solution**: Make sure contract has funds and you're calling from owner account.

### Issue 4: Can't see received ETH
**Solution**: Use `getBalance()` function. The balance is in wei, not ETH.

---

## 🆚 Comparison: String Storage vs Events

| Aspect | Storage (State Variable) | Events |
|--------|-------------------------|--------|
| Cost | Very expensive | Cheap |
| Retrieval | Direct access | Need to scan logs |
| From Contract | Yes | No |
| From Frontend | Yes | Yes |
| Permanent | Yes | Yes |

**Best Practice**: Store current state in variables, log history in events.

---

## 💡 Key Takeaways

1. **Strings** are expensive - use them sparingly
2. **Payable** keyword is required to receive ETH
3. **Mappings** are very efficient for key-value storage
4. **Withdrawal** pattern should always check for success
5. **Wei** is the smallest unit of ETH
6. **Receive** function handles direct ETH transfers
7. **Multiple returns** reduce number of function calls

---

## 🔗 Next Steps

After mastering this contract:
- Try the **Calculator Contract** for math operations
- Move to **Medium Projects** for token creation
- Learn about **ERC20** standard

---

## 📚 Additional Resources

- [Solidity Docs - Units](https://docs.soliditylang.org/en/latest/units-and-global-variables.html)
- [Ethereum Unit Converter](https://eth-converter.com/)
- [Withdrawal Pattern](https://docs.soliditylang.org/en/latest/common-patterns.html#withdrawal-pattern)

**Keep learning! 🚀**

