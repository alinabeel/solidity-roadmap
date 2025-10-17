// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title Greeting
 * @dev Store and retrieve greeting messages
 * @notice Learn about string manipulation and multiple functions
 *
 * KEY CONCEPTS COVERED:
 * - Working with strings
 * - Multiple state variables
 * - Payable functions (receiving ETH)
 * - Balance management
 * - Withdrawal patterns
 */

contract Greeting {

    // STATE VARIABLES
    string private greeting;           // Current greeting message
    address public owner;              // Contract owner
    uint256 public greetingCounter;    // How many times greeting was changed
    uint256 public totalTips;          // Total tips received

    // Mapping to track tips from each address
    mapping(address => uint256) public tipsPerUser;

    // EVENTS
    event GreetingChanged(string oldGreeting, string newGreeting, address changedBy);
    event TipReceived(address indexed tipper, uint256 amount, string message);
    event FundsWithdrawn(address indexed owner, uint256 amount);

    // CONSTRUCTOR
    constructor(string memory _initialGreeting) {
        owner = msg.sender;
        greeting = _initialGreeting;
        greetingCounter = 0;
        totalTips = 0;
    }

    // MODIFIERS
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this");
        _;
    }

    // FUNCTIONS

    /**
     * @notice Get the current greeting
     * @return The current greeting message
     */
    function getGreeting() public view returns (string memory) {
        return greeting;
    }

    /**
     * @notice Update the greeting message
     * @param _newGreeting The new greeting to set
     */
    function setGreeting(string memory _newGreeting) public {
        require(bytes(_newGreeting).length > 0, "Greeting cannot be empty");
        require(bytes(_newGreeting).length <= 100, "Greeting too long (max 100 chars)");

        string memory oldGreeting = greeting;
        greeting = _newGreeting;
        greetingCounter++;

        emit GreetingChanged(oldGreeting, _newGreeting, msg.sender);
    }

    /**
     * @notice Get a personalized greeting
     * @param _name The name to include in the greeting
     * @return A personalized greeting message
     */
    function getPersonalizedGreeting(string memory _name) public view returns (string memory) {
        return string(abi.encodePacked(greeting, ", ", _name, "!"));
    }

    /**
     * @notice Send a tip to the contract owner with a message
     * @param _message Optional message with the tip
     * @dev This function is payable - it can receive ETH
     */
    function sendTip(string memory _message) public payable {
        require(msg.value > 0, "Tip must be greater than 0");

        totalTips += msg.value;
        tipsPerUser[msg.sender] += msg.value;

        emit TipReceived(msg.sender, msg.value, _message);
    }

    /**
     * @notice Get the contract's ETH balance
     * @return The balance in wei
     */
    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }

    /**
     * @notice Get tips sent by a specific address
     * @param _user The address to check
     * @return The amount of tips sent by that address
     */
    function getTipsByUser(address _user) public view returns (uint256) {
        return tipsPerUser[_user];
    }

    /**
     * @notice Owner can withdraw all funds
     */
    function withdraw() public onlyOwner {
        uint256 balance = address(this).balance;
        require(balance > 0, "No funds to withdraw");

        // Transfer funds to owner
        (bool success, ) = owner.call{value: balance}("");
        require(success, "Withdrawal failed");

        emit FundsWithdrawn(owner, balance);
    }

    /**
     * @notice Owner can withdraw a specific amount
     * @param _amount Amount to withdraw in wei
     */
    function withdrawAmount(uint256 _amount) public onlyOwner {
        require(_amount > 0, "Amount must be greater than 0");
        require(address(this).balance >= _amount, "Insufficient balance");

        (bool success, ) = owner.call{value: _amount}("");
        require(success, "Withdrawal failed");

        emit FundsWithdrawn(owner, _amount);
    }

    /**
     * @notice Reset the greeting to default
     */
    function resetGreeting() public onlyOwner {
        string memory oldGreeting = greeting;
        greeting = "Hello, World!";
        greetingCounter++;

        emit GreetingChanged(oldGreeting, greeting, msg.sender);
    }

    /**
     * @notice Get contract statistics
     * @return greeting_ Current greeting
     * @return counter How many times greeting was changed
     * @return tips Total tips received
     * @return balance Current contract balance
     */
    function getStats() public view returns (
        string memory greeting_,
        uint256 counter,
        uint256 tips,
        uint256 balance
    ) {
        return (
            greeting,
            greetingCounter,
            totalTips,
            address(this).balance
        );
    }

    /**
     * @notice Fallback function to receive ETH
     * @dev Called when ETH is sent without data
     */
    receive() external payable {
        totalTips += msg.value;
        tipsPerUser[msg.sender] += msg.value;
        emit TipReceived(msg.sender, msg.value, "Direct transfer");
    }
}

/**
 * WHAT YOU LEARN FROM THIS CONTRACT:
 *
 * 1. String Handling:
 *    - Storing and retrieving strings
 *    - String concatenation with abi.encodePacked
 *    - String length validation
 *
 * 2. Payable Functions:
 *    - Receiving ETH (msg.value)
 *    - Checking contract balance
 *    - Withdrawal patterns
 *
 * 3. Mappings:
 *    - Key-value storage
 *    - Tracking per-user data
 *
 * 4. Multiple Return Values:
 *    - Returning structs of data
 *    - Named return values
 *
 * 5. Receive Function:
 *    - Handling direct ETH transfers
 *    - Fallback mechanisms
 */

