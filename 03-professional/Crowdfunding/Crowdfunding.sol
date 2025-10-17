// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title Decentralized Crowdfunding Platform
 * @dev A complete crowdfunding system with multiple campaigns
 * @notice Professional-level DApp with complex interactions
 *
 * KEY CONCEPTS COVERED:
 * - Multi-contract architecture patterns
 * - Factory pattern (creating campaigns)
 * - Refund mechanisms
 * - Goal-based funding
 * - Milestone-based releases
 * - Reentrancy protection
 * - Pull payment pattern
 */

contract Crowdfunding {

    // ========== STRUCTS ==========

    struct Campaign {
        uint256 id;
        string title;
        string description;
        address payable creator;
        uint256 goalAmount;
        uint256 raisedAmount;
        uint256 deadline;
        uint256 createdAt;
        CampaignStatus status;
        bool fundsWithdrawn;
    }

    struct Contribution {
        address contributor;
        uint256 amount;
        uint256 timestamp;
        bool refunded;
    }

    struct Milestone {
        string description;
        uint256 amount;
        bool completed;
        bool fundsReleased;
        uint256 votesFor;
        uint256 votesAgainst;
        mapping(address => bool) hasVoted;
    }

    enum CampaignStatus {
        Active,
        Successful,
        Failed,
        Cancelled
    }

    // ========== STATE VARIABLES ==========

    uint256 public campaignCount;
    uint256 public platformFeePercent = 2; // 2% platform fee
    address payable public platformOwner;
    uint256 public totalFundsRaised;

    mapping(uint256 => Campaign) public campaigns;
    mapping(uint256 => mapping(address => uint256)) public contributions;
    mapping(uint256 => address[]) public campaignContributors;
    mapping(uint256 => Contribution[]) public contributionHistory;
    mapping(uint256 => Milestone[]) public campaignMilestones;

    // Reentrancy guard
    bool private locked;

    // ========== EVENTS ==========

    event CampaignCreated(
        uint256 indexed campaignId,
        address indexed creator,
        string title,
        uint256 goal,
        uint256 deadline
    );

    event ContributionMade(
        uint256 indexed campaignId,
        address indexed contributor,
        uint256 amount
    );

    event CampaignStatusChanged(
        uint256 indexed campaignId,
        CampaignStatus newStatus
    );

    event FundsWithdrawn(
        uint256 indexed campaignId,
        address indexed creator,
        uint256 amount
    );

    event RefundIssued(
        uint256 indexed campaignId,
        address indexed contributor,
        uint256 amount
    );

    event MilestoneAdded(
        uint256 indexed campaignId,
        uint256 milestoneIndex,
        string description
    );

    event MilestoneCompleted(
        uint256 indexed campaignId,
        uint256 milestoneIndex
    );

    // ========== ERRORS ==========

    error CampaignNotFound();
    error CampaignEnded();
    error CampaignNotEnded();
    error GoalNotReached();
    error AlreadyWithdrawn();
    error NoContribution();
    error AlreadyRefunded();
    error Unauthorized();
    error InvalidAmount();
    error ReentrancyGuard();

    // ========== MODIFIERS ==========

    modifier nonReentrant() {
        if (locked) revert ReentrancyGuard();
        locked = true;
        _;
        locked = false;
    }

    modifier onlyPlatformOwner() {
        require(msg.sender == platformOwner, "Only platform owner");
        _;
    }

    modifier onlyCampaignCreator(uint256 _campaignId) {
        if (campaigns[_campaignId].creator != msg.sender) revert Unauthorized();
        _;
    }

    modifier campaignExists(uint256 _campaignId) {
        if (_campaignId >= campaignCount) revert CampaignNotFound();
        _;
    }

    // ========== CONSTRUCTOR ==========

    constructor() {
        platformOwner = payable(msg.sender);
    }

    // ========== CAMPAIGN CREATION ==========

    /**
     * @notice Create a new crowdfunding campaign
     * @param _title Campaign title
     * @param _description Detailed description
     * @param _goalAmount Funding goal in wei
     * @param _durationDays How long the campaign runs
     * @return campaignId The ID of the created campaign
     */
    function createCampaign(
        string memory _title,
        string memory _description,
        uint256 _goalAmount,
        uint256 _durationDays
    ) public returns (uint256) {
        require(bytes(_title).length > 0, "Title required");
        require(bytes(_description).length > 0, "Description required");
        require(_goalAmount > 0, "Goal must be positive");
        require(_durationDays > 0 && _durationDays <= 365, "Invalid duration");

        uint256 campaignId = campaignCount++;
        Campaign storage campaign = campaigns[campaignId];

        campaign.id = campaignId;
        campaign.title = _title;
        campaign.description = _description;
        campaign.creator = payable(msg.sender);
        campaign.goalAmount = _goalAmount;
        campaign.deadline = block.timestamp + (_durationDays * 1 days);
        campaign.createdAt = block.timestamp;
        campaign.status = CampaignStatus.Active;

        emit CampaignCreated(
            campaignId,
            msg.sender,
            _title,
            _goalAmount,
            campaign.deadline
        );

        return campaignId;
    }

    /**
     * @notice Add milestone to campaign
     * @param _campaignId Campaign ID
     * @param _description Milestone description
     * @param _amount Amount to release for this milestone
     */
    function addMilestone(
        uint256 _campaignId,
        string memory _description,
        uint256 _amount
    ) public campaignExists(_campaignId) onlyCampaignCreator(_campaignId) {
        require(campaigns[_campaignId].status == CampaignStatus.Active, "Campaign not active");
        require(_amount > 0, "Amount must be positive");

        Milestone storage newMilestone = campaignMilestones[_campaignId].push();
        newMilestone.description = _description;
        newMilestone.amount = _amount;
        newMilestone.completed = false;
        newMilestone.fundsReleased = false;

        emit MilestoneAdded(_campaignId, campaignMilestones[_campaignId].length - 1, _description);
    }

    // ========== CONTRIBUTIONS ==========

    /**
     * @notice Contribute ETH to a campaign
     * @param _campaignId Campaign to contribute to
     */
    function contribute(uint256 _campaignId) public payable campaignExists(_campaignId) nonReentrant {
        Campaign storage campaign = campaigns[_campaignId];

        if (block.timestamp >= campaign.deadline) revert CampaignEnded();
        if (campaign.status != CampaignStatus.Active) revert CampaignEnded();
        if (msg.value == 0) revert InvalidAmount();

        // Record contribution
        if (contributions[_campaignId][msg.sender] == 0) {
            campaignContributors[_campaignId].push(msg.sender);
        }

        contributions[_campaignId][msg.sender] += msg.value;
        campaign.raisedAmount += msg.value;
        totalFundsRaised += msg.value;

        // Add to history
        contributionHistory[_campaignId].push(Contribution({
            contributor: msg.sender,
            amount: msg.value,
            timestamp: block.timestamp,
            refunded: false
        }));

        emit ContributionMade(_campaignId, msg.sender, msg.value);

        // Auto-finalize if goal reached
        if (campaign.raisedAmount >= campaign.goalAmount) {
            campaign.status = CampaignStatus.Successful;
            emit CampaignStatusChanged(_campaignId, CampaignStatus.Successful);
        }
    }

    // ========== CAMPAIGN FINALIZATION ==========

    /**
     * @notice Finalize campaign after deadline
     * @param _campaignId Campaign to finalize
     */
    function finalizeCampaign(uint256 _campaignId) public campaignExists(_campaignId) {
        Campaign storage campaign = campaigns[_campaignId];

        if (block.timestamp < campaign.deadline) revert CampaignNotEnded();
        if (campaign.status != CampaignStatus.Active &&
            campaign.status != CampaignStatus.Successful) {
            revert Unauthorized();
        }

        if (campaign.raisedAmount >= campaign.goalAmount) {
            campaign.status = CampaignStatus.Successful;
        } else {
            campaign.status = CampaignStatus.Failed;
        }

        emit CampaignStatusChanged(_campaignId, campaign.status);
    }

    /**
     * @notice Cancel campaign (creator only, before deadline)
     * @param _campaignId Campaign to cancel
     */
    function cancelCampaign(uint256 _campaignId)
        public
        campaignExists(_campaignId)
        onlyCampaignCreator(_campaignId)
    {
        Campaign storage campaign = campaigns[_campaignId];

        if (block.timestamp >= campaign.deadline) revert CampaignEnded();
        require(campaign.status == CampaignStatus.Active, "Campaign not active");

        campaign.status = CampaignStatus.Cancelled;
        emit CampaignStatusChanged(_campaignId, CampaignStatus.Cancelled);
    }

    // ========== WITHDRAWALS ==========

    /**
     * @notice Withdraw funds (creator, if successful)
     * @param _campaignId Campaign to withdraw from
     */
    function withdrawFunds(uint256 _campaignId)
        public
        campaignExists(_campaignId)
        onlyCampaignCreator(_campaignId)
        nonReentrant
    {
        Campaign storage campaign = campaigns[_campaignId];

        if (campaign.status != CampaignStatus.Successful) revert GoalNotReached();
        if (campaign.fundsWithdrawn) revert AlreadyWithdrawn();

        uint256 amount = campaign.raisedAmount;

        // Calculate platform fee
        uint256 platformFee = (amount * platformFeePercent) / 100;
        uint256 creatorAmount = amount - platformFee;

        campaign.fundsWithdrawn = true;

        // Transfer funds
        (bool successCreator, ) = campaign.creator.call{value: creatorAmount}("");
        require(successCreator, "Transfer to creator failed");

        if (platformFee > 0) {
            (bool successPlatform, ) = platformOwner.call{value: platformFee}("");
            require(successPlatform, "Transfer to platform failed");
        }

        emit FundsWithdrawn(_campaignId, campaign.creator, creatorAmount);
    }

    // ========== REFUNDS ==========

    /**
     * @notice Get refund if campaign failed or cancelled
     * @param _campaignId Campaign to get refund from
     */
    function getRefund(uint256 _campaignId)
        public
        campaignExists(_campaignId)
        nonReentrant
    {
        Campaign storage campaign = campaigns[_campaignId];

        if (campaign.status != CampaignStatus.Failed &&
            campaign.status != CampaignStatus.Cancelled) {
            revert Unauthorized();
        }

        uint256 contributedAmount = contributions[_campaignId][msg.sender];
        if (contributedAmount == 0) revert NoContribution();

        // Reset contribution to prevent re-entrancy
        contributions[_campaignId][msg.sender] = 0;

        // Transfer refund
        (bool success, ) = payable(msg.sender).call{value: contributedAmount}("");
        require(success, "Refund transfer failed");

        emit RefundIssued(_campaignId, msg.sender, contributedAmount);
    }

    // ========== MILESTONE MANAGEMENT ==========

    /**
     * @notice Mark milestone as completed (creator)
     * @param _campaignId Campaign ID
     * @param _milestoneIndex Milestone index
     */
    function completeMilestone(
        uint256 _campaignId,
        uint256 _milestoneIndex
    ) public campaignExists(_campaignId) onlyCampaignCreator(_campaignId) {
        require(_milestoneIndex < campaignMilestones[_campaignId].length, "Invalid milestone");

        Milestone storage milestone = campaignMilestones[_campaignId][_milestoneIndex];
        require(!milestone.completed, "Already completed");

        milestone.completed = true;
        emit MilestoneCompleted(_campaignId, _milestoneIndex);
    }

    /**
     * @notice Vote on milestone completion (contributors only)
     * @param _campaignId Campaign ID
     * @param _milestoneIndex Milestone index
     * @param _approve True to approve, false to reject
     */
    function voteOnMilestone(
        uint256 _campaignId,
        uint256 _milestoneIndex,
        bool _approve
    ) public campaignExists(_campaignId) {
        require(contributions[_campaignId][msg.sender] > 0, "Not a contributor");
        require(_milestoneIndex < campaignMilestones[_campaignId].length, "Invalid milestone");

        Milestone storage milestone = campaignMilestones[_campaignId][_milestoneIndex];
        require(!milestone.hasVoted[msg.sender], "Already voted");

        milestone.hasVoted[msg.sender] = true;

        if (_approve) {
            milestone.votesFor += contributions[_campaignId][msg.sender];
        } else {
            milestone.votesAgainst += contributions[_campaignId][msg.sender];
        }
    }

    // ========== VIEW FUNCTIONS ==========

    /**
     * @notice Get campaign details
     */
    function getCampaign(uint256 _campaignId) public view campaignExists(_campaignId) returns (
        uint256 id,
        string memory title,
        string memory description,
        address creator,
        uint256 goalAmount,
        uint256 raisedAmount,
        uint256 deadline,
        CampaignStatus status,
        bool fundsWithdrawn
    ) {
        Campaign storage c = campaigns[_campaignId];
        return (
            c.id,
            c.title,
            c.description,
            c.creator,
            c.goalAmount,
            c.raisedAmount,
            c.deadline,
            c.status,
            c.fundsWithdrawn
        );
    }

    /**
     * @notice Get contribution amount for an address
     */
    function getContribution(uint256 _campaignId, address _contributor)
        public
        view
        returns (uint256)
    {
        return contributions[_campaignId][_contributor];
    }

    /**
     * @notice Get all contributors for a campaign
     */
    function getContributors(uint256 _campaignId)
        public
        view
        returns (address[] memory)
    {
        return campaignContributors[_campaignId];
    }

    /**
     * @notice Get campaign progress percentage
     */
    function getCampaignProgress(uint256 _campaignId)
        public
        view
        campaignExists(_campaignId)
        returns (uint256)
    {
        Campaign storage campaign = campaigns[_campaignId];
        if (campaign.goalAmount == 0) return 0;
        return (campaign.raisedAmount * 100) / campaign.goalAmount;
    }

    /**
     * @notice Get time remaining in campaign
     */
    function getTimeRemaining(uint256 _campaignId)
        public
        view
        campaignExists(_campaignId)
        returns (uint256)
    {
        Campaign storage campaign = campaigns[_campaignId];
        if (block.timestamp >= campaign.deadline) return 0;
        return campaign.deadline - block.timestamp;
    }

    /**
     * @notice Get milestone count for campaign
     */
    function getMilestoneCount(uint256 _campaignId) public view returns (uint256) {
        return campaignMilestones[_campaignId].length;
    }

    // ========== ADMIN FUNCTIONS ==========

    /**
     * @notice Update platform fee (owner only)
     */
    function updatePlatformFee(uint256 _newFeePercent) public onlyPlatformOwner {
        require(_newFeePercent <= 10, "Fee too high (max 10%)");
        platformFeePercent = _newFeePercent;
    }

    /**
     * @notice Transfer platform ownership
     */
    function transferPlatformOwnership(address payable _newOwner) public onlyPlatformOwner {
        require(_newOwner != address(0), "Invalid address");
        platformOwner = _newOwner;
    }
}

/**
 * WHAT YOU LEARN FROM THIS CONTRACT:
 *
 * 1. Complex State Management:
 *    - Multiple interconnected mappings
 *    - Nested data structures
 *    - Status tracking
 *
 * 2. Reentrancy Protection:
 *    - Reentrancy guard pattern
 *    - Checks-Effects-Interactions pattern
 *
 * 3. Factory Pattern:
 *    - Creating multiple campaigns from one contract
 *    - Unique IDs for each instance
 *
 * 4. Financial Logic:
 *    - Goal-based funding
 *    - Platform fees
 *    - Refund mechanisms
 *
 * 5. Time-Based Operations:
 *    - Deadlines
 *    - Countdown logic
 *
 * 6. Multi-Party Interactions:
 *    - Creators, contributors, platform owner
 *    - Different permissions for each
 *
 * 7. Real-World DApp Architecture:
 *    - Complete crowdfunding platform
 *    - Production-ready patterns
 */

