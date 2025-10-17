// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title MyToken (ERC20 Standard Implementation)
 * @dev Implementation of a basic ERC20 token
 * @notice This is a full-featured ERC20 token for learning
 *
 * KEY CONCEPTS COVERED:
 * - ERC20 token standard
 * - Token minting and burning
 * - Allowances and delegated transfers
 * - Token economics
 * - Access control patterns
 */

contract MyToken {

    // TOKEN DETAILS
    string public name;
    string public symbol;
    uint8 public decimals;
    uint256 public totalSupply;

    // STATE VARIABLES
    address public owner;
    bool public mintingEnabled;
    uint256 public maxSupply;

    // BALANCES
    // Maps addresses to their token balances
    mapping(address => uint256) public balanceOf;

    // ALLOWANCES
    // Maps owner => spender => amount
    // Allows spender to withdraw from owner's account up to amount
    mapping(address => mapping(address => uint256)) public allowance;

    // EVENTS (ERC20 Standard)
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    // ADDITIONAL EVENTS
    event Mint(address indexed to, uint256 amount);
    event Burn(address indexed from, uint256 amount);
    event MintingDisabled();

    // ERRORS
    error InsufficientBalance(uint256 available, uint256 required);
    error InsufficientAllowance(uint256 available, uint256 required);
    error MaxSupplyExceeded();
    error MintingDisabled();
    error ZeroAddress();

    // MODIFIERS
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this");
        _;
    }

    /**
     * @notice Constructor to initialize the token
     * @param _name Token name (e.g., "My Token")
     * @param _symbol Token symbol (e.g., "MTK")
     * @param _decimals Number of decimals (usually 18)
     * @param _initialSupply Initial supply (will be sent to deployer)
     * @param _maxSupply Maximum supply that can ever exist
     */
    constructor(
        string memory _name,
        string memory _symbol,
        uint8 _decimals,
        uint256 _initialSupply,
        uint256 _maxSupply
    ) {
        name = _name;
        symbol = _symbol;
        decimals = _decimals;
        owner = msg.sender;
        mintingEnabled = true;
        maxSupply = _maxSupply;

        // Mint initial supply to deployer
        _mint(msg.sender, _initialSupply);
    }

    // ========== CORE ERC20 FUNCTIONS ==========

    /**
     * @notice Transfer tokens to a recipient
     * @param _to Recipient address
     * @param _value Amount to transfer
     * @return success True if transfer succeeded
     */
    function transfer(address _to, uint256 _value) public returns (bool success) {
        _transfer(msg.sender, _to, _value);
        return true;
    }

    /**
     * @notice Approve spender to withdraw from your account
     * @param _spender Address authorized to spend
     * @param _value Amount they can spend
     * @return success True if approval succeeded
     */
    function approve(address _spender, uint256 _value) public returns (bool success) {
        if (_spender == address(0)) revert ZeroAddress();

        allowance[msg.sender][_spender] = _value;
        emit Approval(msg.sender, _spender, _value);
        return true;
    }

    /**
     * @notice Transfer tokens from one address to another (using allowance)
     * @param _from Address to transfer from
     * @param _to Address to transfer to
     * @param _value Amount to transfer
     * @return success True if transfer succeeded
     */
    function transferFrom(
        address _from,
        address _to,
        uint256 _value
    ) public returns (bool success) {
        // Check allowance
        uint256 currentAllowance = allowance[_from][msg.sender];
        if (currentAllowance < _value) {
            revert InsufficientAllowance(currentAllowance, _value);
        }

        // Update allowance
        allowance[_from][msg.sender] = currentAllowance - _value;

        // Perform transfer
        _transfer(_from, _to, _value);

        return true;
    }

    // ========== MINTING & BURNING ==========

    /**
     * @notice Mint new tokens (owner only)
     * @param _to Address to receive minted tokens
     * @param _amount Amount to mint
     */
    function mint(address _to, uint256 _amount) public onlyOwner {
        if (!mintingEnabled) revert MintingDisabled();
        if (totalSupply + _amount > maxSupply) revert MaxSupplyExceeded();

        _mint(_to, _amount);
    }

    /**
     * @notice Burn your own tokens
     * @param _amount Amount to burn
     */
    function burn(uint256 _amount) public {
        _burn(msg.sender, _amount);
    }

    /**
     * @notice Burn tokens from another address (requires allowance)
     * @param _from Address to burn from
     * @param _amount Amount to burn
     */
    function burnFrom(address _from, uint256 _amount) public {
        // Check allowance
        uint256 currentAllowance = allowance[_from][msg.sender];
        if (currentAllowance < _amount) {
            revert InsufficientAllowance(currentAllowance, _amount);
        }

        // Update allowance
        allowance[_from][msg.sender] = currentAllowance - _amount;

        // Burn tokens
        _burn(_from, _amount);
    }

    // ========== UTILITY FUNCTIONS ==========

    /**
     * @notice Increase allowance for a spender
     * @param _spender Address to increase allowance for
     * @param _addedValue Amount to add to allowance
     * @return success True if successful
     */
    function increaseAllowance(address _spender, uint256 _addedValue) public returns (bool) {
        if (_spender == address(0)) revert ZeroAddress();

        allowance[msg.sender][_spender] += _addedValue;
        emit Approval(msg.sender, _spender, allowance[msg.sender][_spender]);
        return true;
    }

    /**
     * @notice Decrease allowance for a spender
     * @param _spender Address to decrease allowance for
     * @param _subtractedValue Amount to subtract from allowance
     * @return success True if successful
     */
    function decreaseAllowance(address _spender, uint256 _subtractedValue) public returns (bool) {
        if (_spender == address(0)) revert ZeroAddress();

        uint256 currentAllowance = allowance[msg.sender][_spender];
        require(currentAllowance >= _subtractedValue, "Decreased allowance below zero");

        allowance[msg.sender][_spender] = currentAllowance - _subtractedValue;
        emit Approval(msg.sender, _spender, allowance[msg.sender][_spender]);
        return true;
    }

    /**
     * @notice Permanently disable minting
     * @dev This is irreversible!
     */
    function disableMinting() public onlyOwner {
        mintingEnabled = false;
        emit MintingDisabled();
    }

    /**
     * @notice Transfer ownership to a new address
     * @param _newOwner Address of new owner
     */
    function transferOwnership(address _newOwner) public onlyOwner {
        if (_newOwner == address(0)) revert ZeroAddress();
        owner = _newOwner;
    }

    // ========== INTERNAL FUNCTIONS ==========

    /**
     * @dev Internal transfer function
     */
    function _transfer(address _from, address _to, uint256 _value) internal {
        if (_to == address(0)) revert ZeroAddress();

        uint256 fromBalance = balanceOf[_from];
        if (fromBalance < _value) {
            revert InsufficientBalance(fromBalance, _value);
        }

        balanceOf[_from] = fromBalance - _value;
        balanceOf[_to] += _value;

        emit Transfer(_from, _to, _value);
    }

    /**
     * @dev Internal mint function
     */
    function _mint(address _to, uint256 _amount) internal {
        if (_to == address(0)) revert ZeroAddress();

        totalSupply += _amount;
        balanceOf[_to] += _amount;

        emit Transfer(address(0), _to, _amount);
        emit Mint(_to, _amount);
    }

    /**
     * @dev Internal burn function
     */
    function _burn(address _from, uint256 _amount) internal {
        uint256 accountBalance = balanceOf[_from];
        if (accountBalance < _amount) {
            revert InsufficientBalance(accountBalance, _amount);
        }

        balanceOf[_from] = accountBalance - _amount;
        totalSupply -= _amount;

        emit Transfer(_from, address(0), _amount);
        emit Burn(_from, _amount);
    }

    // ========== VIEW FUNCTIONS ==========

    /**
     * @notice Get token info
     * @return Token name, symbol, decimals, total supply
     */
    function getTokenInfo() public view returns (
        string memory,
        string memory,
        uint8,
        uint256
    ) {
        return (name, symbol, decimals, totalSupply);
    }

    /**
     * @notice Calculate percentage of total supply an address holds
     * @param _account Address to check
     * @return Percentage (multiplied by 100 for precision)
     */
    function percentageOfSupply(address _account) public view returns (uint256) {
        if (totalSupply == 0) return 0;
        return (balanceOf[_account] * 10000) / totalSupply; // Returns basis points (1% = 100)
    }
}

/**
 * WHAT IS ERC20?
 *
 * ERC20 is a standard interface for tokens on Ethereum. Any token implementing
 * these functions is ERC20-compliant and will work with wallets and exchanges.
 *
 * Required ERC20 Functions:
 * - totalSupply() - Get total token supply
 * - balanceOf(address) - Get balance of an address
 * - transfer(address, uint256) - Transfer tokens
 * - transferFrom(address, address, uint256) - Transfer tokens on behalf of someone
 * - approve(address, uint256) - Approve someone to spend your tokens
 * - allowance(address, address) - Check spending approval
 *
 * Required ERC20 Events:
 * - Transfer(from, to, value)
 * - Approval(owner, spender, value)
 *
 * REAL-WORLD EXAMPLES:
 * - USDT (Tether) - Stablecoin
 * - LINK (Chainlink) - Oracle token
 * - UNI (Uniswap) - Governance token
 * - DAI (MakerDAO) - Decentralized stablecoin
 */

