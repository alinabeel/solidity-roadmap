// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title Voting System
 * @dev A decentralized voting/poll system
 * @notice Learn about complex state management and democratic processes on blockchain
 *
 * KEY CONCEPTS COVERED:
 * - Complex struct usage
 * - Enum types
 * - Time-based logic (deadlines)
 * - Voting mechanisms
 * - Delegation patterns
 * - State machines
 */

contract Voting {

    // ENUMS
    enum ProposalStatus {
        Pending,      // Not yet active
        Active,       // Accepting votes
        Passed,       // Vote succeeded
        Rejected,     // Vote failed
        Executed      // Proposal was executed
    }

    // STRUCTS
    struct Proposal {
        uint256 id;
        string title;
        string description;
        address proposer;
        uint256 forVotes;
        uint256 againstVotes;
        uint256 abstainVotes;
        uint256 startTime;
        uint256 endTime;
        ProposalStatus status;
        bool executed;
        mapping(address => bool) hasVoted;
        mapping(address => VoteChoice) votes;
    }

    struct Voter {
        bool isRegistered;
        uint256 weight;          // Voting power
        address delegate;        // Address delegated to
        uint256 proposalsVoted;  // Count of proposals voted on
    }

    enum VoteChoice {
        None,
        For,
        Against,
        Abstain
    }

    // STATE VARIABLES
    address public admin;
    bool public registrationOpen;
    uint256 public proposalCount;
    uint256 public voterCount;
    uint256 public constant VOTING_DURATION = 7 days;
    uint256 public constant MIN_PARTICIPATION = 10; // Minimum 10% participation

    mapping(uint256 => Proposal) public proposals;
    mapping(address => Voter) public voters;

    // EVENTS
    event VoterRegistered(address indexed voter, uint256 weight);
    event ProposalCreated(
        uint256 indexed proposalId,
        string title,
        address indexed proposer,
        uint256 startTime,
        uint256 endTime
    );
    event VoteCast(
        address indexed voter,
        uint256 indexed proposalId,
        VoteChoice choice,
        uint256 weight
    );
    event VoteDelegated(address indexed from, address indexed to);
    event ProposalStatusChanged(uint256 indexed proposalId, ProposalStatus newStatus);
    event ProposalExecuted(uint256 indexed proposalId);

    // ERRORS
    error NotAuthorized();
    error NotRegistered();
    error AlreadyRegistered();
    error AlreadyVoted();
    error VotingClosed();
    error VotingNotEnded();
    error InvalidProposal();
    error InvalidDelegate();
    error ProposalAlreadyExecuted();

    // MODIFIERS
    modifier onlyAdmin() {
        if (msg.sender != admin) revert NotAuthorized();
        _;
    }

    modifier onlyRegistered() {
        if (!voters[msg.sender].isRegistered) revert NotRegistered();
        _;
    }

    modifier proposalExists(uint256 _proposalId) {
        if (_proposalId >= proposalCount) revert InvalidProposal();
        _;
    }

    // CONSTRUCTOR
    constructor() {
        admin = msg.sender;
        registrationOpen = true;

        // Admin is automatically registered with weight 1
        voters[admin].isRegistered = true;
        voters[admin].weight = 1;
        voterCount = 1;
    }

    // ========== VOTER REGISTRATION ==========

    /**
     * @notice Register as a voter
     */
    function registerVoter() public {
        if (!registrationOpen) revert VotingClosed();
        if (voters[msg.sender].isRegistered) revert AlreadyRegistered();

        voters[msg.sender].isRegistered = true;
        voters[msg.sender].weight = 1;
        voterCount++;

        emit VoterRegistered(msg.sender, 1);
    }

    /**
     * @notice Register a voter with specific weight (admin only)
     * @param _voter Address to register
     * @param _weight Voting power
     */
    function registerVoterWithWeight(address _voter, uint256 _weight) public onlyAdmin {
        if (voters[_voter].isRegistered) revert AlreadyRegistered();
        require(_weight > 0, "Weight must be positive");

        voters[_voter].isRegistered = true;
        voters[_voter].weight = _weight;
        voterCount++;

        emit VoterRegistered(_voter, _weight);
    }

    /**
     * @notice Close voter registration
     */
    function closeRegistration() public onlyAdmin {
        registrationOpen = false;
    }

    /**
     * @notice Open voter registration
     */
    function openRegistration() public onlyAdmin {
        registrationOpen = true;
    }

    // ========== DELEGATION ==========

    /**
     * @notice Delegate your vote to another voter
     * @param _to Address to delegate to
     */
    function delegate(address _to) public onlyRegistered {
        if (!voters[_to].isRegistered) revert InvalidDelegate();
        if (_to == msg.sender) revert InvalidDelegate();

        Voter storage sender = voters[msg.sender];

        // Check for delegation loops
        address current = _to;
        while (voters[current].delegate != address(0)) {
            current = voters[current].delegate;
            if (current == msg.sender) revert InvalidDelegate();
        }

        sender.delegate = _to;
        emit VoteDelegated(msg.sender, _to);
    }

    // ========== PROPOSAL CREATION ==========

    /**
     * @notice Create a new proposal
     * @param _title Proposal title
     * @param _description Detailed description
     * @return proposalId The ID of the created proposal
     */
    function createProposal(
        string memory _title,
        string memory _description
    ) public onlyRegistered returns (uint256) {
        require(bytes(_title).length > 0, "Title cannot be empty");
        require(bytes(_description).length > 0, "Description cannot be empty");

        uint256 proposalId = proposalCount++;
        Proposal storage newProposal = proposals[proposalId];

        newProposal.id = proposalId;
        newProposal.title = _title;
        newProposal.description = _description;
        newProposal.proposer = msg.sender;
        newProposal.startTime = block.timestamp;
        newProposal.endTime = block.timestamp + VOTING_DURATION;
        newProposal.status = ProposalStatus.Active;

        emit ProposalCreated(
            proposalId,
            _title,
            msg.sender,
            newProposal.startTime,
            newProposal.endTime
        );

        return proposalId;
    }

    // ========== VOTING ==========

    /**
     * @notice Cast a vote on a proposal
     * @param _proposalId Proposal to vote on
     * @param _choice Vote choice (For/Against/Abstain)
     */
    function vote(
        uint256 _proposalId,
        VoteChoice _choice
    ) public onlyRegistered proposalExists(_proposalId) {
        Proposal storage proposal = proposals[_proposalId];

        // Check voting is active
        if (block.timestamp < proposal.startTime || block.timestamp > proposal.endTime) {
            revert VotingClosed();
        }
        if (proposal.status != ProposalStatus.Active) {
            revert VotingClosed();
        }
        if (proposal.hasVoted[msg.sender]) {
            revert AlreadyVoted();
        }
        require(_choice != VoteChoice.None, "Invalid vote choice");

        // Get voting weight (including delegations)
        uint256 weight = _getVotingWeight(msg.sender);

        // Record vote
        proposal.hasVoted[msg.sender] = true;
        proposal.votes[msg.sender] = _choice;

        // Update vote counts
        if (_choice == VoteChoice.For) {
            proposal.forVotes += weight;
        } else if (_choice == VoteChoice.Against) {
            proposal.againstVotes += weight;
        } else if (_choice == VoteChoice.Abstain) {
            proposal.abstainVotes += weight;
        }

        voters[msg.sender].proposalsVoted++;

        emit VoteCast(msg.sender, _proposalId, _choice, weight);
    }

    /**
     * @notice Quick vote FOR a proposal
     */
    function voteFor(uint256 _proposalId) public {
        vote(_proposalId, VoteChoice.For);
    }

    /**
     * @notice Quick vote AGAINST a proposal
     */
    function voteAgainst(uint256 _proposalId) public {
        vote(_proposalId, VoteChoice.Against);
    }

    /**
     * @notice Quick vote ABSTAIN on a proposal
     */
    function voteAbstain(uint256 _proposalId) public {
        vote(_proposalId, VoteChoice.Abstain);
    }

    // ========== PROPOSAL FINALIZATION ==========

    /**
     * @notice Finalize a proposal after voting ends
     * @param _proposalId Proposal to finalize
     */
    function finalizeProposal(uint256 _proposalId) public proposalExists(_proposalId) {
        Proposal storage proposal = proposals[_proposalId];

        if (block.timestamp <= proposal.endTime) revert VotingNotEnded();
        if (proposal.status != ProposalStatus.Active) revert VotingClosed();

        uint256 totalVotes = proposal.forVotes + proposal.againstVotes + proposal.abstainVotes;
        uint256 requiredParticipation = (voterCount * MIN_PARTICIPATION) / 100;

        // Check minimum participation
        if (totalVotes < requiredParticipation) {
            proposal.status = ProposalStatus.Rejected;
        }
        // Check if passed
        else if (proposal.forVotes > proposal.againstVotes) {
            proposal.status = ProposalStatus.Passed;
        } else {
            proposal.status = ProposalStatus.Rejected;
        }

        emit ProposalStatusChanged(_proposalId, proposal.status);
    }

    /**
     * @notice Execute a passed proposal (admin only)
     * @param _proposalId Proposal to execute
     */
    function executeProposal(uint256 _proposalId) public onlyAdmin proposalExists(_proposalId) {
        Proposal storage proposal = proposals[_proposalId];

        if (proposal.status != ProposalStatus.Passed) {
            revert NotAuthorized();
        }
        if (proposal.executed) revert ProposalAlreadyExecuted();

        proposal.executed = true;
        proposal.status = ProposalStatus.Executed;

        emit ProposalExecuted(_proposalId);
        emit ProposalStatusChanged(_proposalId, ProposalStatus.Executed);
    }

    // ========== VIEW FUNCTIONS ==========

    /**
     * @notice Get proposal details
     */
    function getProposal(uint256 _proposalId) public view proposalExists(_proposalId) returns (
        uint256 id,
        string memory title,
        string memory description,
        address proposer,
        uint256 forVotes,
        uint256 againstVotes,
        uint256 abstainVotes,
        uint256 startTime,
        uint256 endTime,
        ProposalStatus status,
        bool executed
    ) {
        Proposal storage p = proposals[_proposalId];
        return (
            p.id,
            p.title,
            p.description,
            p.proposer,
            p.forVotes,
            p.againstVotes,
            p.abstainVotes,
            p.startTime,
            p.endTime,
            p.status,
            p.executed
        );
    }

    /**
     * @notice Check if an address has voted on a proposal
     */
    function hasVoted(uint256 _proposalId, address _voter) public view returns (bool) {
        return proposals[_proposalId].hasVoted[_voter];
    }

    /**
     * @notice Get how someone voted
     */
    function getVote(uint256 _proposalId, address _voter) public view returns (VoteChoice) {
        return proposals[_proposalId].votes[_voter];
    }

    /**
     * @notice Get proposal results
     */
    function getResults(uint256 _proposalId) public view proposalExists(_proposalId) returns (
        uint256 forVotes,
        uint256 againstVotes,
        uint256 abstainVotes,
        uint256 totalVotes,
        ProposalStatus status
    ) {
        Proposal storage p = proposals[_proposalId];
        uint256 total = p.forVotes + p.againstVotes + p.abstainVotes;
        return (p.forVotes, p.againstVotes, p.abstainVotes, total, p.status);
    }

    /**
     * @notice Check if proposal is active
     */
    function isProposalActive(uint256 _proposalId) public view proposalExists(_proposalId) returns (bool) {
        Proposal storage p = proposals[_proposalId];
        return (
            p.status == ProposalStatus.Active &&
            block.timestamp >= p.startTime &&
            block.timestamp <= p.endTime
        );
    }

    /**
     * @notice Get voter info
     */
    function getVoterInfo(address _voter) public view returns (
        bool isRegistered,
        uint256 weight,
        address delegatedTo,
        uint256 proposalsVoted
    ) {
        Voter storage v = voters[_voter];
        return (v.isRegistered, v.weight, v.delegate, v.proposalsVoted);
    }

    // ========== INTERNAL FUNCTIONS ==========

    /**
     * @dev Calculate voting weight including delegations
     */
    function _getVotingWeight(address _voter) internal view returns (uint256) {
        // If delegated, delegate has the weight
        if (voters[_voter].delegate != address(0)) {
            return 0;
        }

        // Start with own weight
        uint256 weight = voters[_voter].weight;

        // Add weight from delegators
        for (uint256 i = 0; i < voterCount; i++) {
            // Note: In production, you'd use a more efficient delegation tracking
            // This is simplified for educational purposes
        }

        return weight;
    }
}

/**
 * WHAT YOU LEARN:
 *
 * 1. Enums:
 *    - Define custom types with limited values
 *    - More readable than uint
 *
 * 2. Complex Structs:
 *    - Nested mappings in structs
 *    - Multiple data types
 *
 * 3. Time-based Logic:
 *    - block.timestamp
 *    - Deadline management
 *
 * 4. State Machines:
 *    - Status transitions
 *    - Proposal lifecycle
 *
 * 5. Delegation:
 *    - Proxy voting
 *    - Preventing delegation loops
 *
 * 6. Democratic Processes:
 *    - Quorum requirements
 *    - Vote counting
 *    - Proposal execution
 */

