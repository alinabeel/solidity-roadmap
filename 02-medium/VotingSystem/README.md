# Voting System Contract

## 🎯 Learning Objectives

This project introduces governance and complex state management:

- ✅ Enum types and state machines
- ✅ Complex struct usage with nested mappings
- ✅ Time-based logic and deadlines
- ✅ Delegation patterns
- ✅ Democratic voting mechanisms
- ✅ Quorum and participation requirements
- ✅ Proposal lifecycle management

---

## 📋 Contract Overview

`Voting` is a decentralized voting system for creating and voting on proposals. It demonstrates:

- **Proposal creation**: Any registered voter can create proposals
- **Voting mechanisms**: For, Against, Abstain
- **Delegation**: Transfer your voting power to others
- **Time-based voting**: Proposals have start and end times
- **Automated finalization**: Determine if proposals pass or fail
- **Execution tracking**: Mark proposals as executed

---

## 🔑 Key Concepts Explained

### 1. Enums (Enumerated Types)

```solidity
enum ProposalStatus {
    Pending,      // Value: 0
    Active,       // Value: 1
    Passed,       // Value: 2
    Rejected,     // Value: 3
    Executed      // Value: 4
}

enum VoteChoice {
    None,       // Value: 0
    For,        // Value: 1
    Against,    // Value: 2
    Abstain     // Value: 3
}
```

**Why use enums?**
- **Readable**: `status == ProposalStatus.Active` vs `status == 1`
- **Safe**: Can't assign invalid values
- **Gas efficient**: Stored as uint8

### 2. Complex Structs with Nested Mappings

```solidity
struct Proposal {
    uint256 id;
    string title;
    address proposer;
    uint256 forVotes;
    ProposalStatus status;
    mapping(address => bool) hasVoted;        // Nested mapping!
    mapping(address => VoteChoice) votes;      // Another nested mapping!
}
```

**Key points**:
- Structs can contain mappings
- Can't return structs with mappings directly
- Mappings inside structs are very powerful

### 3. Time-Based Logic

```solidity
uint256 public constant VOTING_DURATION = 7 days;

proposal.startTime = block.timestamp;
proposal.endTime = block.timestamp + VOTING_DURATION;

// Check if voting is active
if (block.timestamp > proposal.endTime) {
    revert VotingClosed();
}
```

**Time units in Solidity**:
```solidity
1 seconds = 1
1 minutes = 60 seconds
1 hours = 60 minutes
1 days = 24 hours
1 weeks = 7 days
```

**`block.timestamp`**:
- Current block's timestamp
- Unix timestamp (seconds since Jan 1, 1970)
- Can be manipulated by miners (±15 seconds)
- Don't use for critical random number generation

### 4. State Machines

```
Proposal Lifecycle:

  [Created]
      ↓
   Active
      ↓
  [Voting Ends]
      ↓
  Passed / Rejected
      ↓
  Executed
```

```solidity
// State transitions
if (proposal.forVotes > proposal.againstVotes) {
    proposal.status = ProposalStatus.Passed;
} else {
    proposal.status = ProposalStatus.Rejected;
}
```

### 5. Delegation (Proxy Voting)

```solidity
function delegate(address _to) public {
    voters[msg.sender].delegate = _to;
}
```

**How it works**:
```
Alice (weight: 1) → delegates to Bob
Bob (weight: 1) → now has weight 2 when voting
```

**Delegation loop prevention**:
```solidity
// Check for loops
address current = _to;
while (voters[current].delegate != address(0)) {
    current = voters[current].delegate;
    if (current == msg.sender) revert InvalidDelegate();
}
```

Prevents: Alice → Bob → Charlie → Alice (infinite loop!)

### 6. Quorum and Participation

```solidity
uint256 public constant MIN_PARTICIPATION = 10; // 10%

uint256 totalVotes = forVotes + againstVotes + abstainVotes;
uint256 requiredParticipation = (voterCount * MIN_PARTICIPATION) / 100;

if (totalVotes < requiredParticipation) {
    proposal.status = ProposalStatus.Rejected;
}
```

**Quorum**: Minimum participation required for vote validity

Example:
- 100 registered voters
- Minimum 10% participation
- Need at least 10 votes for proposal to be valid

### 7. Weighted Voting

```solidity
struct Voter {
    uint256 weight;  // Voting power
}

// Admin can set different weights
registerVoterWithWeight(expertAddress, 5); // Expert has 5x power
```

**Use cases**:
- Token-based voting (1 token = 1 vote)
- Reputation-based systems
- Shareholder voting

### 8. Accessing Nested Mapping Data

```solidity
// Can't return entire Proposal struct (has mappings)
// Must return individual fields
function getProposal(uint256 _proposalId) public view returns (
    uint256 id,
    string memory title,
    uint256 forVotes,
    ProposalStatus status
) {
    Proposal storage p = proposals[_proposalId];
    return (p.id, p.title, p.forVotes, p.status);
}

// Separate function for nested mapping data
function hasVoted(uint256 _proposalId, address _voter) public view returns (bool) {
    return proposals[_proposalId].hasVoted[_voter];
}
```

---

## 🚀 How to Deploy & Test

### Using Remix IDE

1. **Deploy**: No constructor parameters needed

2. **Register Voters**:
   ```
   From Account 1:
   - registerVoter()

   From Account 2:
   - registerVoter()

   From Account 3:
   - registerVoter()

   Check: voterCount() → 4 (including admin)
   ```

3. **Create Proposal**:
   ```
   From Account 1:
   - createProposal(
       "Increase Budget",
       "Proposal to increase the project budget by 20%"
     )

   Returns: proposalId (0)
   ```

4. **Vote on Proposal**:
   ```
   From Account 1:
   - voteFor(0)

   From Account 2:
   - voteAgainst(0)

   From Account 3:
   - voteAbstain(0)
   ```

5. **Check Results**:
   ```
   - getResults(0) → Shows vote counts
   - hasVoted(0, Account1) → true
   - getVote(0, Account1) → VoteChoice.For (1)
   ```

6. **Wait for Voting to End** (or use Remix to increase time)

7. **Finalize Proposal**:
   ```
   - finalizeProposal(0)
   - getProposal(0) → Check status
   ```

8. **Execute if Passed**:
   ```
   From Admin:
   - executeProposal(0)
   ```

---

## 🧪 Testing Scenarios

### Scenario 1: Simple Majority Vote
```
Setup:
- 5 registered voters
- Create proposal "Hire new developer"

Voting:
- User1: voteFor(0)
- User2: voteFor(0)
- User3: voteAgainst(0)
- User4: voteFor(0)

Results:
- For: 4
- Against: 1
- Status: Passed ✅
```

### Scenario 2: Rejected Due to Low Participation
```
Setup:
- 100 registered voters
- Min participation: 10% (10 votes)
- Create proposal

Voting:
- Only 5 people vote

Results:
- Total votes: 5
- Required: 10
- Status: Rejected ❌ (quorum not met)
```

### Scenario 3: Delegation
```
Setup:
- Alice (weight: 1)
- Bob (weight: 1)
- Alice delegates to Bob

Voting:
- Bob votes For
- Bob's effective weight: 2 (his + Alice's)

Result:
- For votes: 2
```

### Scenario 4: Weighted Voting
```
Setup:
- Admin registers:
  * Regular user (weight: 1)
  * Expert user (weight: 5)
  * Core team (weight: 10)

Voting on proposal:
- Regular votes For: +1
- Expert votes Against: +5
- Core team votes For: +10

Results:
- For: 11
- Against: 5
- Passed ✅
```

### Scenario 5: Multiple Proposals
```
Time T=0:
- Create Proposal A (ends T+7days)
- Create Proposal B (ends T+7days)

Time T+1day:
- Vote on both proposals

Time T+8days:
- Finalize both proposals
- Execute passed proposals
```

---

## 📝 Practice Exercises

### Exercise 1: Add Proposal Cancellation
Allow proposer to cancel their own proposal before voting ends.

**Hint**:
```solidity
function cancelProposal(uint256 _proposalId) public {
    require(msg.sender == proposals[_proposalId].proposer);
    require(isProposalActive(_proposalId));
    proposals[_proposalId].status = ProposalStatus.Rejected;
}
```

### Exercise 2: Add Minimum Proposal Threshold
Require minimum voting weight to create proposals.

**Hint**:
```solidity
uint256 public constant MIN_PROPOSER_WEIGHT = 100;
require(voters[msg.sender].weight >= MIN_PROPOSER_WEIGHT);
```

### Exercise 3: Add Voting Power by Token Balance
Integrate with ERC20 token for voting weight.

**Hint**:
```solidity
interface IERC20 {
    function balanceOf(address) external view returns (uint256);
}

function _getVotingWeight(address _voter) internal view returns (uint256) {
    return token.balanceOf(_voter);
}
```

### Exercise 4: Add Quadratic Voting
Implement quadratic voting (cost increases quadratically).

**Hint**:
```solidity
// Cost = votes^2
// 1 vote = 1 token
// 2 votes = 4 tokens
// 3 votes = 9 tokens
```

---

## 💡 Real-World Examples

### 1. DAOs (Decentralized Autonomous Organizations)
- **MakerDAO**: Voting on protocol changes
- **Uniswap**: Governance token holders vote
- **Compound**: Proposal and voting system

### 2. Corporate Governance
- Shareholder voting
- Board elections
- Policy changes

### 3. Community Decisions
- NFT project direction
- Treasury allocation
- Feature prioritization

---

## 🔍 Advanced Patterns

### Pattern 1: Timelock
Execute proposals only after a delay:
```solidity
uint256 public constant EXECUTION_DELAY = 2 days;
uint256 public earliestExecution = block.timestamp + EXECUTION_DELAY;
```

### Pattern 2: Vote Snapshots
Record balances at proposal creation to prevent vote manipulation:
```solidity
mapping(uint256 => mapping(address => uint256)) public votingPowerSnapshot;
```

### Pattern 3: Multi-sig Execution
Require multiple admins to execute:
```solidity
mapping(uint256 => mapping(address => bool)) public executionApprovals;
```

---

## ⚠️ Security Considerations

### 1. Front-Running
**Issue**: Miners can see votes before they're mined
**Solution**: Commit-reveal voting scheme

### 2. Timestamp Manipulation
**Issue**: Miners can manipulate `block.timestamp` by ±15 seconds
**Solution**: Don't use for critical random numbers

### 3. Delegation Loops
**Issue**: A→B→C→A creates infinite loop
**Solution**: Loop detection (implemented in contract)

### 4. Sybil Attacks
**Issue**: One person creates multiple accounts
**Solution**: Weighted voting, token-gating, KYC

---

## 💡 Key Takeaways

1. **Enums** make code readable and safe
2. **Structs with mappings** enable complex data structures
3. **Time-based logic** uses `block.timestamp` and time units
4. **Delegation** allows proxy voting
5. **Quorum** ensures minimum participation
6. **State machines** manage proposal lifecycle
7. **Weighted voting** allows different voting powers
8. Can't return structs with mappings - must return fields individually

---

## 🔗 Next Steps

After mastering voting systems:
1. Add **token-weighted voting** (integrate ERC20)
2. Create **governance token** with built-in voting
3. Move to **Professional Projects**: Build full DAO
4. Study **Snapshot** (off-chain voting)
5. Learn **Governor contracts** (OpenZeppelin)

---

## 📚 Additional Resources

- [OpenZeppelin Governor](https://docs.openzeppelin.com/contracts/4.x/governance)
- [Compound Governance](https://compound.finance/governance)
- [Snapshot (Off-chain Voting)](https://snapshot.org/)
- [DAO Best Practices](https://ethereum.org/en/dao/)

**You're building the future of governance! 🗳️**

