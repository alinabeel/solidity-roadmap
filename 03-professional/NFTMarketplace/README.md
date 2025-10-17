# NFT Marketplace Contract

## 🎯 Learning Objectives

This advanced project demonstrates NFT marketplace development:

- ✅ ERC721 NFT standard interaction
- ✅ Marketplace mechanics (listings, sales)
- ✅ English auction system
- ✅ Offer/bid system
- ✅ Royalty payments (ERC2981)
- ✅ Multi-party fee distribution
- ✅ Escrow patterns
- ✅ Interface implementation

---

## 📋 Project Overview

A **complete NFT marketplace** similar to OpenSea or Rarible, featuring:

✅ Fixed-price listings  
✅ Time-based auctions  
✅ Direct offers  
✅ Automatic royalty payments  
✅ Platform fees  
✅ Bid management  
✅ Multi-NFT support  

---

## 🏗️ Architecture Overview

```
NFT Marketplace
├── Listing System
│   ├── Create listings (fixed price)
│   ├── Buy instantly
│   └── Cancel/update listings
├── Auction System
│   ├── Create auctions
│   ├── Place bids
│   ├── Settle auctions
│   └── Automatic refunds
├── Offer System
│   ├── Make offers
│   ├── Accept offers
│   └── Cancel offers
└── Payment Distribution
    ├── Seller proceeds
    ├── Platform fees
    └── Creator royalties
```

---

## 🔑 Key Concepts Explained

### 1. ERC721 (NFT Standard)

```solidity
interface IERC721 {
    function transferFrom(address from, address to, uint256 tokenId) external;
    function ownerOf(uint256 tokenId) external view returns (address);
    function getApproved(uint256 tokenId) external view returns (address);
    function isApprovedForAll(address owner, address operator) external view returns (bool);
}
```

**ERC721 basics**:
- Each token has unique ID
- Ownership tracked on-chain
- Transfer requires approval
- Non-fungible (each token unique)

**Real-world examples**:
- **CryptoPunks** - First major NFT project
- **Bored Ape Yacht Club** - Popular PFP collection
- **Art Blocks** - Generative art NFTs
- **ENS Domains** - Domain names as NFTs

### 2. NFT Approval System

```solidity
// User must approve marketplace before listing
nft.approve(marketplaceAddress, tokenId);

// Or approve for all tokens
nft.setApprovalForAll(marketplaceAddress, true);

// Marketplace checks approval
require(nft.getApproved(tokenId) == address(this), "Not approved");
```

**Why approval needed?**
- NFT owner keeps ownership until sale
- Marketplace can transfer on behalf when sold
- More efficient than transferring to escrow

**Flow**:
```
1. User owns NFT
2. User approves Marketplace
3. User lists NFT (still owns it)
4. Buyer purchases
5. Marketplace transfers NFT (using approval)
6. Buyer now owns NFT
```

### 3. Fixed-Price Listings

```solidity
struct Listing {
    address nftContract;
    uint256 tokenId;
    address seller;
    uint256 price;
    bool active;
}

function listNFT(address _nftContract, uint256 _tokenId, uint256 _price) external {
    // Verify ownership and approval
    // Create listing
    // Emit event
}

function buyNFT(uint256 _listingId) external payable {
    // Verify payment
    // Transfer NFT
    // Distribute funds
}
```

**Benefits**:
- Instant purchase
- No waiting
- Predictable price
- Simple UX

### 4. English Auction System

```solidity
struct Auction {
    address seller;
    uint256 startingPrice;
    uint256 highestBid;
    address highestBidder;
    uint256 endTime;
    bool active;
}

function placeBid(uint256 _auctionId) external payable {
    require(msg.value > highestBid + minIncrement);
    
    // Refund previous highest bidder
    highestBidder.call{value: highestBid}("");
    
    // Update highest bid
    highestBid = msg.value;
    highestBidder = msg.sender;
}
```

**English Auction** (most common):
- Bids increase over time
- Highest bidder wins
- Previous bidders get refunded
- Time-limited

**Other auction types** (not implemented):
- **Dutch auction**: Price decreases over time
- **Sealed bid**: Bids hidden until end
- **Vickrey**: Winner pays 2nd highest bid

### 5. Minimum Bid Increment

```solidity
uint256 minBid = auction.highestBid == 0
    ? auction.startingPrice
    : auction.highestBid + ((auction.highestBid * 5) / 100); // 5% increment

require(msg.value >= minBid, "Bid too low");
```

**Why minimum increments?**
- Prevents spam bidding (1 wei increases)
- Makes auction competitive
- Saves gas for bidders

**Standard increments**:
- **OpenSea**: 5%
- **eBay**: Variable (5-10%)
- **Sotheby's**: 10-20%

### 6. Royalty Payments (ERC2981)

```solidity
interface IERC2981 {
    function royaltyInfo(uint256 tokenId, uint256 salePrice)
        external view returns (address receiver, uint256 royaltyAmount);
}

function _getRoyaltyInfo(...) internal view returns (address, uint256) {
    try IERC2981(nftContract).royaltyInfo(tokenId, salePrice) returns (
        address receiver,
        uint256 royaltyAmount
    ) {
        return (receiver, royaltyAmount);
    } catch {
        return (address(0), 0);
    }
}
```

**What are royalties?**
- Original creator gets % of each sale
- Paid automatically on secondary sales
- Standard: 5-10%
- Benefits creators long-term

**Example**:
```
Artist mints NFT → Sells for 1 ETH
Buyer 1 resells → 2 ETH (artist gets 0.2 ETH royalty)
Buyer 2 resells → 5 ETH (artist gets 0.5 ETH royalty)
```

### 7. Fee Distribution (Three-Way Split)

```solidity
uint256 salePrice = 10 ETH;
uint256 royalty = 0.5 ETH;    // 5% to creator
uint256 marketFee = 0.25 ETH;  // 2.5% to platform
uint256 seller = 9.25 ETH;     // Rest to seller

// Distribute
seller.call{value: sellerAmount}("");
creator.call{value: royalty}("");
platform.call{value: marketFee}("");
```

**Fee comparison**:
| Platform | Fee | Royalty |
|----------|-----|---------|
| OpenSea | 2.5% | Up to 10% |
| Rarible | 2.5% | Up to 50% |
| LooksRare | 2% | Up to 10% |
| Our Contract | 2.5% | Variable |

### 8. Offer System

```solidity
struct Offer {
    address offerer;
    uint256 amount;
    uint256 expirationTime;
    bool active;
}

// User makes offer (sends ETH with transaction)
function makeOffer(...) external payable {
    offers[nftContract][tokenId].push(Offer(...));
}

// NFT owner accepts offer
function acceptOffer(...) external {
    // Transfer NFT
    // Distribute funds
}
```

**Benefits**:
- Negotiation without listing
- Multiple offers per NFT
- Time-limited offers
- Funds held in escrow

**Use cases**:
- Unlisted NFTs
- Bundle deals
- Private sales
- Collection offers

### 9. Basis Points for Fees

```solidity
uint256 public marketFeePercent = 250; // 2.5% (250/10000)

uint256 fee = (salePrice * marketFeePercent) / 10000;
```

**Why basis points?**
- Avoids decimals (Solidity has no floats)
- Precise: 1 basis point = 0.01%
- Standard in finance

**Examples**:
- 250 basis points = 2.5%
- 1000 basis points = 10%
- 50 basis points = 0.5%

### 10. Automatic Bid Refunds

```solidity
function placeBid(uint256 _auctionId) external payable {
    // New bid must be higher
    require(msg.value > highestBid);
    
    // Refund previous highest bidder
    if (highestBidder != address(0)) {
        highestBidder.call{value: highestBid}("");
    }
    
    // Update to new highest
    highestBid = msg.value;
    highestBidder = msg.sender;
}
```

**Why automatic refunds?**
- User doesn't need to claim manually
- Better UX
- Funds not locked

**Trade-off**:
- Risk: Recipient can reject payment (DoS)
- Mitigation: Use pull payment for safety

---

## 🚀 How to Use

### For NFT Owners

#### 1. Approve the Marketplace
```javascript
// Approve single NFT
await nftContract.approve(marketplaceAddress, tokenId);

// Or approve all
await nftContract.setApprovalForAll(marketplaceAddress, true);
```

#### 2. List NFT for Fixed Price
```javascript
await marketplace.listNFT(
    nftContractAddress,
    tokenId,
    ethers.utils.parseEther("1") // 1 ETH
);
```

#### 3. Or Create Auction
```javascript
await marketplace.createAuction(
    nftContractAddress,
    tokenId,
    ethers.utils.parseEther("0.5"), // Starting price
    72 // Duration: 72 hours
);
```

#### 4. Accept Offer
```javascript
// View offers
const offers = await marketplace.getOffers(nftContract, tokenId);

// Accept best offer
await marketplace.acceptOffer(nftContract, tokenId, offerIndex);
```

### For Buyers

#### 1. Buy Listed NFT
```javascript
await marketplace.buyNFT(listingId, {
    value: ethers.utils.parseEther("1")
});
```

#### 2. Bid on Auction
```javascript
await marketplace.placeBid(auctionId, {
    value: ethers.utils.parseEther("0.6")
});
```

#### 3. Settle Auction (After End Time)
```javascript
await marketplace.settleAuction(auctionId);
```

#### 4. Make Offer
```javascript
await marketplace.makeOffer(
    nftContract,
    tokenId,
    48, // Valid for 48 hours
    { value: ethers.utils.parseEther("0.8") }
);
```

---

## 🧪 Testing Scenarios

### Scenario 1: Simple Buy/Sell
```
Alice owns NFT #123

Step 1: Alice approves marketplace
Step 2: Alice lists NFT for 1 ETH
Step 3: Bob buys for 1 ETH

Result:
- Bob owns NFT #123
- Alice receives: 0.975 ETH (after 2.5% fee)
- Platform receives: 0.025 ETH
```

### Scenario 2: Auction with Multiple Bidders
```
Alice creates auction for NFT #456
Starting price: 0.5 ETH
Duration: 3 days

Timeline:
Day 1, 10:00 - Bob bids 0.5 ETH
Day 1, 15:00 - Carol bids 0.6 ETH (Bob refunded 0.5 ETH)
Day 2, 09:00 - Dave bids 0.7 ETH (Carol refunded 0.6 ETH)
Day 3, 20:00 - Auction ends

Day 4: Anyone settles auction
Result:
- Dave wins NFT #456
- Alice receives: 0.6825 ETH (0.7 - 2.5% fee)
- Platform receives: 0.0175 ETH
```

### Scenario 3: Offer System
```
Bob wants NFT #789 (not listed)

Step 1: Bob makes offer of 2 ETH (valid 48 hours)
Step 2: Carol makes offer of 2.5 ETH (valid 24 hours)
Step 3: Alice (owner) reviews offers
Step 4: Alice accepts Carol's offer (higher)

Result:
- Carol owns NFT #789
- Alice receives payment
- Bob gets refund of 2 ETH
```

### Scenario 4: With Creator Royalties
```
Creator: Alice
Current Owner: Bob
Buyer: Carol

NFT contract has 10% royalty set

Carol buys NFT for 10 ETH

Distribution:
- Alice (creator): 1 ETH (10% royalty)
- Platform: 0.25 ETH (2.5% fee)
- Bob (seller): 8.75 ETH (remainder)
```

---

## 📝 Practice Exercises

### Exercise 1: Add Collection Offers
Allow offers on entire collections, not just individual NFTs.

**Hint**:
```solidity
struct CollectionOffer {
    address offerer;
    address collection;
    uint256 amount;
    bool active;
}
```

### Exercise 2: Add Dutch Auction
Price decreases over time.

**Hint**:
```solidity
function getCurrentPrice(uint256 _auctionId) public view returns (uint256) {
    uint256 elapsed = block.timestamp - startTime;
    uint256 decrease = (startingPrice * elapsed) / duration;
    return startingPrice - decrease;
}
```

### Exercise 3: Add Bundle Sales
Sell multiple NFTs together.

**Hint**:
```solidity
struct Bundle {
    address[] nftContracts;
    uint256[] tokenIds;
    uint256 price;
}
```

### Exercise 4: Add Lazy Minting
Mint NFT only when first bought.

**Hint**: Store metadata hash, mint on purchase.

---

## ⚠️ Security Considerations

### 1. Reentrancy (Protected ✅)
```solidity
modifier nonReentrant() {
    if (locked) revert ReentrancyGuard();
    locked = true;
    _;
    locked = false;
}
```

### 2. Approval Check
Always verify NFT approval before operations:
```solidity
require(
    nft.getApproved(tokenId) == address(this) ||
    nft.isApprovedForAll(owner, address(this)),
    "Not approved"
);
```

### 3. Ownership Verification
```solidity
require(nft.ownerOf(tokenId) == msg.sender, "Not owner");
```

### 4. Payment DoS Attack
**Issue**: Malicious bidder can reject refund, blocking auction.
**Solution**: Use pull payment pattern (not implemented in basic version).

### 5. Front-Running
**Issue**: Bot sees your bid, submits higher with more gas.
**Mitigation**: Private transactions (Flashbots) or sealed bids.

---

## 💡 Gas Optimization Tips

### 1. Batch Operations
```solidity
function batchListNFTs(
    address[] calldata nftContracts,
    uint256[] calldata tokenIds,
    uint256[] calldata prices
) external {
    for (uint i = 0; i < nftContracts.length; i++) {
        // List each NFT
    }
}
```

### 2. Use Events for History
Don't store full history on-chain - use events for frontend.

### 3. Pack Struct Variables
```solidity
struct Listing {
    uint128 price;    // 16 bytes
    uint64 listedAt;  // 8 bytes
    bool active;      // 1 byte
    // All fit in one 32-byte slot!
}
```

---

## 🆚 Comparison with Real Marketplaces

| Feature | Our Contract | OpenSea | Rarible |
|---------|--------------|---------|---------|
| Fixed Price | ✅ | ✅ | ✅ |
| Auctions | ✅ English | ✅ Multiple types | ✅ |
| Offers | ✅ | ✅ | ✅ |
| Bundles | ❌ | ✅ | ❌ |
| Collections | ❌ | ✅ | ✅ |
| Royalties | ✅ ERC2981 | ✅ Custom | ✅ |
| Fee | 2.5% | 2.5% | 2.5% |

---

## 💡 Key Takeaways

1. **ERC721** is the standard for NFTs
2. **Approval** system allows marketplace to transfer
3. **Escrow** holds funds safely during auctions
4. **Royalties** benefit original creators forever
5. **Basis points** handle precise percentages
6. **Auctions** need refund mechanisms
7. **Offers** provide negotiation flexibility
8. **Reentrancy protection** is critical

---

## 🔗 Production Considerations

To make this production-ready:

1. **Frontend**: React + Ethers.js + IPFS
2. **Metadata**: Store on IPFS/Arweave
3. **Indexing**: Use TheGraph for queries
4. **Multi-chain**: Deploy on Polygon, BSC
5. **Lazy Minting**: Gas-free minting
6. **Meta-transactions**: Gasless listings
7. **Batch operations**: List multiple NFTs
8. **Collection stats**: Floor price, volume
9. **Search/Filter**: Off-chain database
10. **Notifications**: WebSocket for bids

---

## 🔗 Next Steps

Congratulations! 🎉 You've completed all projects!

**What's next?**
1. **Audit your code**: Learn security analysis
2. **Deploy to testnet**: Sepolia, Mumbai
3. **Build frontend**: React + Web3
4. **Study real protocols**: Uniswap, Aave, OpenSea
5. **Contribute to open source**: GitHub
6. **Join hackathons**: ETHGlobal, Gitcoin
7. **Keep learning**: Layer 2, ZK-proofs, MEV

---

## 📚 Additional Resources

- [ERC721 Standard](https://eips.ethereum.org/EIPS/eip-721)
- [ERC2981 Royalties](https://eips.ethereum.org/EIPS/eip-2981)
- [OpenZeppelin NFT](https://docs.openzeppelin.com/contracts/4.x/erc721)
- [OpenSea Docs](https://docs.opensea.io/)
- [NFT Best Practices](https://ethereum.org/en/developers/docs/standards/tokens/erc-721/)

**You're now a Solidity developer! 🚀**

Build amazing DApps and change the world! 🌍

