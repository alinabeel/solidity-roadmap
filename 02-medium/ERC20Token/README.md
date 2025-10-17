# ERC20 Token Contract

## 🎯 Learning Objectives

This medium-level project teaches you about token standards:

- ✅ ERC20 token standard (industry standard)
- ✅ Token economics (minting, burning, supply)
- ✅ Allowances and delegated transfers
- ✅ Access control patterns
- ✅ Token metadata
- ✅ Real-world token concepts
- ✅ Advanced mapping patterns

---

## 📋 Contract Overview

`MyToken` is a full-featured ERC20 token implementation. It demonstrates:

- **Standard compliance**: All ERC20 required functions
- **Token minting**: Create new tokens (with max supply limit)
- **Token burning**: Destroy tokens to reduce supply
- **Allowances**: Let others spend your tokens
- **Access control**: Owner-only functions
- **Token metadata**: Name, symbol, decimals

---

## 🔑 Key Concepts Explained

### 1. What is ERC20?

ERC20 is the **most important** standard in Ethereum. It defines how tokens should work so that:
- Wallets can display any ERC20 token
- Exchanges can list any ERC20 token
- DeFi protocols can interact with any ERC20 token

**Real-world examples**:
- USDT, USDC (stablecoins)
- LINK (Chainlink oracle)
- UNI (Uniswap governance)
- DAI (MakerDAO stablecoin)

### 2. Token Decimals

```solidity
uint8 public decimals = 18;
```

Most tokens use 18 decimals (like ETH).

**Example**:
```
User balance: 1,500,000,000,000,000,000 (1.5 tokens with 18 decimals)
Display as: 1.5 MTK

If decimals = 2:
User balance: 150 (1.5 tokens with 2 decimals)
Display as: 1.50 MTK
```

**Why 18 decimals?**
- Allows fractional amounts
- Standard for compatibility
- Matches ETH denomination

### 3. Token Balances (Mapping)

```solidity
mapping(address => uint256) public balanceOf;

// Usage:
balanceOf[userAddress] = 1000; // User has 1000 tokens
```

- **Mapping** stores balance for each address
- Default value is 0 (empty addresses have 0 tokens)
- Very gas-efficient

### 4. Allowances (Nested Mapping)

```solidity
mapping(address => mapping(address => uint256)) public allowance;

// Example:
allowance[Alice][Bob] = 100;
// Alice allows Bob to spend 100 of Alice's tokens
```

**Why needed?**
- For automated transfers
- DEX trading (Uniswap, etc.)
- Payment systems
- Staking contracts

**Flow**:
```
1. Alice approves Bob for 100 tokens
2. Bob calls transferFrom(Alice, Bob, 100)
3. Tokens move from Alice to Bob
4. Allowance is reduced to 0
```

### 5. The Transfer Function

```solidity
function transfer(address _to, uint256 _value) public returns (bool) {
    _transfer(msg.sender, _to, _value);
    return true;
}
```

**Steps**:
1. Check sender has enough tokens
2. Subtract from sender
3. Add to recipient
4. Emit Transfer event

### 6. The TransferFrom Function

```solidity
function transferFrom(address _from, address _to, uint256 _value) public returns (bool) {
    // 1. Check allowance
    // 2. Reduce allowance
    // 3. Transfer tokens
}
```

**Use case**: DEX trading
```
1. You approve Uniswap for 1000 USDT
2. You trade on Uniswap
3. Uniswap calls transferFrom to move your USDT
```

### 7. Minting Tokens

```solidity
function mint(address _to, uint256 _amount) public onlyOwner {
    totalSupply += _amount;
    balanceOf[_to] += _amount;
    emit Transfer(address(0), _to, _amount);
}
```

**Creates new tokens from nothing**
- Increases total supply
- Only owner can mint
- Limited by max supply

**Real examples**:
- Central banks "print money"
- Some DeFi protocols mint rewards
- Stablecoins mint when you deposit collateral

### 8. Burning Tokens

```solidity
function burn(uint256 _amount) public {
    balanceOf[msg.sender] -= _amount;
    totalSupply -= _amount;
    emit Transfer(msg.sender, address(0), _amount);
}
```

**Destroys tokens permanently**
- Decreases total supply
- Makes remaining tokens more scarce
- Deflationary mechanism

**Real examples**:
- BNB burns tokens quarterly
- ETH burns gas fees (EIP-1559)
- Some tokens burn on every transfer

### 9. Total Supply vs Max Supply

```solidity
uint256 public totalSupply;  // Current circulating supply
uint256 public maxSupply;    // Maximum that can ever exist
```

**Example**:
- Bitcoin: 21 million max supply
- Your token: Set in constructor
- Can't mint beyond max supply

### 10. Events and Indexing

```solidity
event Transfer(address indexed from, address indexed to, uint256 value);
```

**`indexed` keyword**:
- Allows filtering events by that parameter
- Maximum 3 indexed parameters
- Frontend can search "all transfers TO address X"

---

## 🚀 How to Deploy & Test

### Using Remix IDE

1. **Deploy**:
   ```
   Name: "My Token"
   Symbol: "MTK"
   Decimals: 18
   Initial Supply: 1000000000000000000000000 (1,000,000 * 10^18)
   Max Supply: 10000000000000000000000000 (10,000,000 * 10^18)
   ```

2. **Check Initial State**:
   ```
   name() → "My Token"
   symbol() → "MTK"
   decimals() → 18
   totalSupply() → 1000000000000000000000000
   balanceOf(deployer) → 1000000000000000000000000
   owner() → deployer address
   ```

3. **Test Transfer**:
   ```
   From Account 1:
   - transfer(Account2, 100000000000000000000) // 100 tokens
   - balanceOf(Account1) → decreased by 100 tokens
   - balanceOf(Account2) → increased by 100 tokens
   ```

4. **Test Allowance**:
   ```
   From Account 1:
   - approve(Account2, 50000000000000000000) // Allow 50 tokens
   - allowance(Account1, Account2) → 50000000000000000000

   From Account 2:
   - transferFrom(Account1, Account3, 30000000000000000000) // 30 tokens
   - allowance(Account1, Account2) → 20000000000000000000 (reduced)
   - balanceOf(Account3) → 30000000000000000000
   ```

5. **Test Minting** (as owner):
   ```
   - mint(Account2, 100000000000000000000) // Mint 100 tokens
   - totalSupply() → increased by 100 tokens
   - balanceOf(Account2) → increased by 100 tokens
   ```

6. **Test Burning**:
   ```
   From Account 2:
   - burn(50000000000000000000) // Burn 50 tokens
   - totalSupply() → decreased by 50 tokens
   - balanceOf(Account2) → decreased by 50 tokens
   ```

---

## 🧪 Testing Scenarios

### Scenario 1: Token Distribution
```
Initial: Owner has 1,000,000 tokens

1. transfer(User1, 100,000 tokens)
2. transfer(User2, 50,000 tokens)
3. transfer(User3, 25,000 tokens)

Result:
- Owner: 825,000 tokens
- User1: 100,000 tokens
- User2: 50,000 tokens
- User3: 25,000 tokens
- Total: 1,000,000 tokens (unchanged)
```

### Scenario 2: DEX Simulation
```
Simulating a decentralized exchange:

User1 (trader):
1. approve(DEXContract, 1000 tokens)

DEXContract:
2. transferFrom(User1, LiquidityPool, 1000 tokens)
3. transfer(User1, 0.5 ETH equivalent)

Result: User1 traded tokens through DEX
```

### Scenario 3: Minting and Supply Cap
```
Current supply: 1,000,000
Max supply: 10,000,000

Owner:
1. mint(User1, 5,000,000) ✅ Success (total: 6M)
2. mint(User2, 4,000,000) ✅ Success (total: 10M)
3. mint(User3, 1) ❌ REVERTS - MaxSupplyExceeded

Result: Can't exceed max supply
```

### Scenario 4: Burning Mechanism
```
User has: 1,000 tokens
Total supply: 1,000,000 tokens

User:
1. burn(100 tokens)

Result:
- User balance: 900 tokens
- Total supply: 999,900 tokens
- Tokens permanently destroyed
```

### Scenario 5: Allowance Management
```
Alice approves Bob:
1. approve(Bob, 500)
2. increaseAllowance(Bob, 200) → allowance: 700
3. decreaseAllowance(Bob, 300) → allowance: 400

Bob transfers:
4. transferFrom(Alice, Carol, 200)
   → Allowance reduced to 200
```

---

## 📝 Practice Exercises

### Exercise 1: Add Transfer Tax
Implement a 1% tax on all transfers that goes to owner.

**Hint**:
```solidity
uint256 tax = _value / 100; // 1%
uint256 netAmount = _value - tax;
balanceOf[owner] += tax;
```

### Exercise 2: Add Pausable
Add ability to pause all transfers.

**Hint**:
```solidity
bool public paused;
modifier whenNotPaused() {
    require(!paused, "Contract is paused");
    _;
}
```

### Exercise 3: Add Blacklist
Prevent certain addresses from transferring.

**Hint**:
```solidity
mapping(address => bool) public blacklisted;

function blacklist(address _addr) public onlyOwner {
    blacklisted[_addr] = true;
}
```

### Exercise 4: Add Vesting
Lock tokens for a period before they can be transferred.

**Hint**:
```solidity
mapping(address => uint256) public unlockTime;
```

---

## 💡 Gas Optimization Tips

### 1. Batch Transfers
Instead of calling `transfer()` multiple times, create `batchTransfer()`:
```solidity
function batchTransfer(address[] memory recipients, uint256[] memory amounts) public {
    for (uint i = 0; i < recipients.length; i++) {
        _transfer(msg.sender, recipients[i], amounts[i]);
    }
}
```

### 2. Use Custom Errors
Custom errors save gas compared to require strings.

### 3. Minimize Storage Reads
```solidity
// ❌ Multiple reads
if (balanceOf[msg.sender] >= amount) {
    balanceOf[msg.sender] -= amount;
}

// ✅ Single read
uint256 balance = balanceOf[msg.sender];
if (balance >= amount) {
    balanceOf[msg.sender] = balance - amount;
}
```

---

## 🔍 Common Pitfalls & Solutions

### Pitfall 1: Forgetting Decimals
```
// ❌ Wrong: Trying to send 1 token
transfer(recipient, 1);

// ✅ Correct: Send 1 token with 18 decimals
transfer(recipient, 1 * 10**18);
// Or use: transfer(recipient, 1 ether);
```

### Pitfall 2: Unlimited Allowance
```
// ❌ Dangerous: Unlimited approval
approve(dex, type(uint256).max);

// ✅ Better: Specific amount
approve(dex, 1000 * 10**18);
```

### Pitfall 3: Not Checking Allowance Before TransferFrom
Always check allowance exists before transferFrom.

---

## 🆚 ERC20 vs Other Standards

| Standard | Purpose | Examples |
|----------|---------|----------|
| ERC20 | Fungible tokens | USDT, LINK, DAI |
| ERC721 | NFTs (unique items) | CryptoPunks, BAYC |
| ERC1155 | Multi-token (fungible + NFT) | Gaming items |

---

## 💡 Key Takeaways

1. **ERC20** is the standard for fungible tokens
2. **Decimals** allow fractional tokens (usually 18)
3. **Allowances** enable smart contract interactions
4. **Minting** creates new tokens, **burning** destroys them
5. **Events** must be emitted for wallets to track transfers
6. **Total supply** can change, **max supply** is the limit
7. Always check balance before transfer
8. Always check allowance before transferFrom

---

## 🔗 Real-World Integration

Your ERC20 token can now work with:
- **MetaMask** - Will display automatically
- **Uniswap** - Can be traded
- **Etherscan** - Will show transfers
- **Hardware wallets** - Ledger, Trezor
- **Other DeFi protocols** - Aave, Compound, etc.

---

## 🔗 Next Steps

After mastering ERC20:
- Build a **Voting System** with token-based voting
- Create a **Staking Contract** for your token
- Move to **Professional Projects** (NFT Marketplace, DeFi)

---

## 📚 Additional Resources

- [ERC20 Standard](https://eips.ethereum.org/EIPS/eip-20)
- [OpenZeppelin ERC20](https://docs.openzeppelin.com/contracts/4.x/erc20)
- [Token Standards Comparison](https://ethereum.org/en/developers/docs/standards/tokens/)

**Congratulations on creating your first token! 🎉**

