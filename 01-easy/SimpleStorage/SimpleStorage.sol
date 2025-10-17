// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title SimpleStorage
 * @dev Store and retrieve a single value
 * @notice This is a beginner-friendly contract to learn basic Solidity concepts
 *
 * KEY CONCEPTS COVERED:
 * - Contract structure
 * - State variables
 * - Functions (view and state-changing)
 * - Events
 * - Visibility modifiers (public, private)
 */

contract SimpleStorage {

    // STATE VARIABLES
    // State variables are stored permanently on the blockchain
    // This costs gas to write, but anyone can read for free

    uint256 private favoriteNumber; // Private: only accessible within this contract
    address public owner; // Public: automatically creates a getter function

    // EVENTS
    // Events allow logging on the blockchain
    // Frontend applications can listen to these events
    event NumberUpdated(uint256 oldNumber, uint256 newNumber, address updatedBy);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    // CONSTRUCTOR
    // Runs once when the contract is deployed
    constructor() {
        owner = msg.sender; // msg.sender is the address deploying the contract
        favoriteNumber = 0;
    }

    // MODIFIERS
    // Modifiers can change the behavior of functions
    // They're commonly used for access control
    modifier onlyOwner() {
        require(msg.sender == owner, "Only the owner can call this function");
        _; // This is where the function body will be inserted
    }

    // FUNCTIONS

    /**
     * @notice Store a new favorite number
     * @param _number The number to store
     * @dev Only the owner can update the number
     */
    function setFavoriteNumber(uint256 _number) public onlyOwner {
        uint256 oldNumber = favoriteNumber;
        favoriteNumber = _number;

        // Emit an event to log this change
        emit NumberUpdated(oldNumber, _number, msg.sender);
    }

    /**
     * @notice Retrieve the stored favorite number
     * @return The favorite number
     * @dev This is a 'view' function - it doesn't modify state and costs no gas when called externally
     */
    function getFavoriteNumber() public view returns (uint256) {
        return favoriteNumber;
    }

    /**
     * @notice Add a value to the current favorite number
     * @param _toAdd The value to add
     * @dev Only the owner can call this
     */
    function addToFavoriteNumber(uint256 _toAdd) public onlyOwner {
        uint256 oldNumber = favoriteNumber;
        favoriteNumber += _toAdd;
        emit NumberUpdated(oldNumber, favoriteNumber, msg.sender);
    }

    /**
     * @notice Reset the favorite number to zero
     * @dev Only the owner can call this
     */
    function reset() public onlyOwner {
        uint256 oldNumber = favoriteNumber;
        favoriteNumber = 0;
        emit NumberUpdated(oldNumber, 0, msg.sender);
    }

    /**
     * @notice Transfer ownership to a new address
     * @param newOwner The address of the new owner
     * @dev Only the current owner can transfer ownership
     */
    function transferOwnership(address newOwner) public onlyOwner {
        require(newOwner != address(0), "New owner cannot be zero address");
        address oldOwner = owner;
        owner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }

    /**
     * @notice Check if an address is the owner
     * @param _address The address to check
     * @return bool True if the address is the owner
     */
    function isOwner(address _address) public view returns (bool) {
        return _address == owner;
    }
}

/**
 * DEPLOYMENT INSTRUCTIONS:
 *
 * Using Remix:
 * 1. Copy this code to Remix IDE (remix.ethereum.org)
 * 2. Select compiler version 0.8.0 or higher
 * 3. Click "Compile SimpleStorage.sol"
 * 4. Go to "Deploy & Run Transactions" tab
 * 5. Select "Injected Provider - MetaMask" for test network or "Remix VM" for testing
 * 6. Click "Deploy"
 * 7. Interact with deployed contract using the interface below
 *
 * Using Hardhat:
 * See the deployment script in the scripts folder
 */

