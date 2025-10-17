// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title NFT Marketplace
 * @dev A complete marketplace for buying, selling, and auctioning NFTs
 * @notice Professional-level NFT marketplace with advanced features
 *
 * KEY CONCEPTS COVERED:
 * - ERC721 (NFT standard)
 * - Marketplace mechanics
 * - Auction systems (English auction)
 * - Royalty payments
 * - Offer/Bid system
 * - Escrow patterns
 * - Interface implementation
 */

// Minimal ERC721 interface
interface IERC721 {
    function transferFrom(address from, address to, uint256 tokenId) external;
    function ownerOf(uint256 tokenId) external view returns (address);
    function getApproved(uint256 tokenId) external view returns (address);
    function isApprovedForAll(address owner, address operator) external view returns (bool);
}

// Royalty standard interface (EIP-2981)
interface IERC2981 {
    function royaltyInfo(uint256 tokenId, uint256 salePrice)
        external
        view
        returns (address receiver, uint256 royaltyAmount);
}

contract NFTMarketplace {

    // ========== STRUCTS ==========

    struct Listing {
        uint256 listingId;
        address nftContract;
        uint256 tokenId;
        address payable seller;
        uint256 price;
        bool active;
        uint256 listedAt;
    }

    struct Auction {
        uint256 auctionId;
        address nftContract;
        uint256 tokenId;
        address payable seller;
        uint256 startingPrice;
        uint256 highestBid;
        address payable highestBidder;
        uint256 endTime;
        bool active;
        bool settled;
    }

    struct Offer {
        address offerer;
        uint256 amount;
        uint256 expirationTime;
        bool active;
    }

    // ========== STATE VARIABLES ==========

    address payable public marketOwner;
    uint256 public marketFeePercent = 250; // 2.5% (basis points: 250/10000)

    uint256 public listingIdCounter;
    uint256 public auctionIdCounter;

    // Listings
    mapping(uint256 => Listing) public listings;
    mapping(address => mapping(uint256 => uint256)) public nftToListingId; // nftContract => tokenId => listingId

    // Auctions
    mapping(uint256 => Auction) public auctions;
    mapping(address => mapping(uint256 => uint256)) public nftToAuctionId;

    // Offers
    mapping(address => mapping(uint256 => Offer[])) public offers; // nftContract => tokenId => offers

    // Track sales
    mapping(address => uint256) public totalSales; // Total sales per NFT contract
    mapping(address => uint256) public userSales;  // Total sales per user

    // Reentrancy guard
    bool private locked;

    // ========== EVENTS ==========

    event Listed(
        uint256 indexed listingId,
        address indexed nftContract,
        uint256 indexed tokenId,
        address seller,
        uint256 price
    );

    event ListingCancelled(uint256 indexed listingId);

    event Sold(
        uint256 indexed listingId,
        address indexed buyer,
        uint256 price
    );

    event AuctionCreated(
        uint256 indexed auctionId,
        address indexed nftContract,
        uint256 indexed tokenId,
        uint256 startingPrice,
        uint256 endTime
    );

    event BidPlaced(
        uint256 indexed auctionId,
        address indexed bidder,
        uint256 amount
    );

    event AuctionSettled(
        uint256 indexed auctionId,
        address indexed winner,
        uint256 amount
    );

    event OfferMade(
        address indexed nftContract,
        uint256 indexed tokenId,
        address indexed offerer,
        uint256 amount
    );

    event OfferAccepted(
        address indexed nftContract,
        uint256 indexed tokenId,
        address seller,
        address buyer,
        uint256 amount
    );

    // ========== ERRORS ==========

    error NotOwner();
    error NotApproved();
    error InvalidPrice();
    error ListingNotActive();
    error AuctionNotActive();
    error BidTooLow();
    error AuctionNotEnded();
    error AlreadySettled();
    error NoOffers();
    error ReentrancyGuard();

    // ========== MODIFIERS ==========

    modifier nonReentrant() {
        if (locked) revert ReentrancyGuard();
        locked = true;
        _;
        locked = false;
    }

    modifier onlyMarketOwner() {
        require(msg.sender == marketOwner, "Only market owner");
        _;
    }

    // ========== CONSTRUCTOR ==========

    constructor() {
        marketOwner = payable(msg.sender);
    }

    // ========== LISTING FUNCTIONS ==========

    /**
     * @notice List an NFT for sale at a fixed price
     * @param _nftContract Address of the NFT contract
     * @param _tokenId Token ID to list
     * @param _price Sale price in wei
     */
    function listNFT(
        address _nftContract,
        uint256 _tokenId,
        uint256 _price
    ) external {
        require(_price > 0, "Price must be positive");

        IERC721 nft = IERC721(_nftContract);

        // Verify ownership
        if (nft.ownerOf(_tokenId) != msg.sender) revert NotOwner();

        // Verify approval
        if (nft.getApproved(_tokenId) != address(this) &&
            !nft.isApprovedForAll(msg.sender, address(this))) {
            revert NotApproved();
        }

        uint256 listingId = listingIdCounter++;

        listings[listingId] = Listing({
            listingId: listingId,
            nftContract: _nftContract,
            tokenId: _tokenId,
            seller: payable(msg.sender),
            price: _price,
            active: true,
            listedAt: block.timestamp
        });

        nftToListingId[_nftContract][_tokenId] = listingId;

        emit Listed(listingId, _nftContract, _tokenId, msg.sender, _price);
    }

    /**
     * @notice Cancel a listing
     * @param _listingId Listing ID to cancel
     */
    function cancelListing(uint256 _listingId) external {
        Listing storage listing = listings[_listingId];

        if (!listing.active) revert ListingNotActive();
        if (listing.seller != msg.sender) revert NotOwner();

        listing.active = false;

        emit ListingCancelled(_listingId);
    }

    /**
     * @notice Buy an NFT from a listing
     * @param _listingId Listing ID to purchase
     */
    function buyNFT(uint256 _listingId) external payable nonReentrant {
        Listing storage listing = listings[_listingId];

        if (!listing.active) revert ListingNotActive();
        require(msg.value == listing.price, "Incorrect payment amount");

        // Mark as sold
        listing.active = false;

        // Calculate fees
        (address royaltyReceiver, uint256 royaltyAmount) = _getRoyaltyInfo(
            listing.nftContract,
            listing.tokenId,
            listing.price
        );

        uint256 marketFee = (listing.price * marketFeePercent) / 10000;
        uint256 sellerProceeds = listing.price - marketFee - royaltyAmount;

        // Transfer NFT to buyer
        IERC721(listing.nftContract).transferFrom(
            listing.seller,
            msg.sender,
            listing.tokenId
        );

        // Distribute funds
        listing.seller.call{value: sellerProceeds}("");
        marketOwner.call{value: marketFee}("");

        if (royaltyAmount > 0 && royaltyReceiver != address(0)) {
            payable(royaltyReceiver).call{value: royaltyAmount}("");
        }

        // Update statistics
        totalSales[listing.nftContract] += listing.price;
        userSales[listing.seller] += listing.price;

        emit Sold(_listingId, msg.sender, listing.price);
    }

    /**
     * @notice Update listing price
     * @param _listingId Listing to update
     * @param _newPrice New price
     */
    function updateListingPrice(uint256 _listingId, uint256 _newPrice) external {
        Listing storage listing = listings[_listingId];

        if (!listing.active) revert ListingNotActive();
        if (listing.seller != msg.sender) revert NotOwner();
        require(_newPrice > 0, "Price must be positive");

        listing.price = _newPrice;
    }

    // ========== AUCTION FUNCTIONS ==========

    /**
     * @notice Create an auction for an NFT
     * @param _nftContract NFT contract address
     * @param _tokenId Token ID
     * @param _startingPrice Starting bid price
     * @param _durationHours Auction duration in hours
     */
    function createAuction(
        address _nftContract,
        uint256 _tokenId,
        uint256 _startingPrice,
        uint256 _durationHours
    ) external {
        require(_startingPrice > 0, "Starting price must be positive");
        require(_durationHours > 0 && _durationHours <= 720, "Invalid duration"); // Max 30 days

        IERC721 nft = IERC721(_nftContract);

        // Verify ownership and approval
        if (nft.ownerOf(_tokenId) != msg.sender) revert NotOwner();
        if (nft.getApproved(_tokenId) != address(this) &&
            !nft.isApprovedForAll(msg.sender, address(this))) {
            revert NotApproved();
        }

        uint256 auctionId = auctionIdCounter++;
        uint256 endTime = block.timestamp + (_durationHours * 1 hours);

        auctions[auctionId] = Auction({
            auctionId: auctionId,
            nftContract: _nftContract,
            tokenId: _tokenId,
            seller: payable(msg.sender),
            startingPrice: _startingPrice,
            highestBid: 0,
            highestBidder: payable(address(0)),
            endTime: endTime,
            active: true,
            settled: false
        });

        nftToAuctionId[_nftContract][_tokenId] = auctionId;

        emit AuctionCreated(auctionId, _nftContract, _tokenId, _startingPrice, endTime);
    }

    /**
     * @notice Place a bid on an auction
     * @param _auctionId Auction to bid on
     */
    function placeBid(uint256 _auctionId) external payable nonReentrant {
        Auction storage auction = auctions[_auctionId];

        if (!auction.active) revert AuctionNotActive();
        require(block.timestamp < auction.endTime, "Auction ended");

        // Check bid is high enough
        uint256 minBid = auction.highestBid == 0
            ? auction.startingPrice
            : auction.highestBid + ((auction.highestBid * 5) / 100); // 5% increment

        if (msg.value < minBid) revert BidTooLow();

        // Refund previous highest bidder
        if (auction.highestBidder != address(0)) {
            auction.highestBidder.call{value: auction.highestBid}("");
        }

        // Update auction
        auction.highestBid = msg.value;
        auction.highestBidder = payable(msg.sender);

        emit BidPlaced(_auctionId, msg.sender, msg.value);
    }

    /**
     * @notice Settle an auction after it ends
     * @param _auctionId Auction to settle
     */
    function settleAuction(uint256 _auctionId) external nonReentrant {
        Auction storage auction = auctions[_auctionId];

        if (!auction.active) revert AuctionNotActive();
        if (block.timestamp < auction.endTime) revert AuctionNotEnded();
        if (auction.settled) revert AlreadySettled();

        auction.active = false;
        auction.settled = true;

        // If no bids, return NFT to seller
        if (auction.highestBidder == address(0)) {
            emit AuctionSettled(_auctionId, address(0), 0);
            return;
        }

        // Calculate fees and royalties
        (address royaltyReceiver, uint256 royaltyAmount) = _getRoyaltyInfo(
            auction.nftContract,
            auction.tokenId,
            auction.highestBid
        );

        uint256 marketFee = (auction.highestBid * marketFeePercent) / 10000;
        uint256 sellerProceeds = auction.highestBid - marketFee - royaltyAmount;

        // Transfer NFT to winner
        IERC721(auction.nftContract).transferFrom(
            auction.seller,
            auction.highestBidder,
            auction.tokenId
        );

        // Distribute funds
        auction.seller.call{value: sellerProceeds}("");
        marketOwner.call{value: marketFee}("");

        if (royaltyAmount > 0 && royaltyReceiver != address(0)) {
            payable(royaltyReceiver).call{value: royaltyAmount}("");
        }

        // Update statistics
        totalSales[auction.nftContract] += auction.highestBid;
        userSales[auction.seller] += auction.highestBid;

        emit AuctionSettled(_auctionId, auction.highestBidder, auction.highestBid);
    }

    /**
     * @notice Cancel an auction (only if no bids)
     * @param _auctionId Auction to cancel
     */
    function cancelAuction(uint256 _auctionId) external {
        Auction storage auction = auctions[_auctionId];

        if (!auction.active) revert AuctionNotActive();
        if (auction.seller != msg.sender) revert NotOwner();
        require(auction.highestBidder == address(0), "Cannot cancel with bids");

        auction.active = false;
    }

    // ========== OFFER FUNCTIONS ==========

    /**
     * @notice Make an offer on an NFT
     * @param _nftContract NFT contract
     * @param _tokenId Token ID
     * @param _expirationHours How long offer is valid
     */
    function makeOffer(
        address _nftContract,
        uint256 _tokenId,
        uint256 _expirationHours
    ) external payable {
        require(msg.value > 0, "Offer must be positive");
        require(_expirationHours > 0 && _expirationHours <= 720, "Invalid expiration");

        offers[_nftContract][_tokenId].push(Offer({
            offerer: msg.sender,
            amount: msg.value,
            expirationTime: block.timestamp + (_expirationHours * 1 hours),
            active: true
        }));

        emit OfferMade(_nftContract, _tokenId, msg.sender, msg.value);
    }

    /**
     * @notice Accept an offer
     * @param _nftContract NFT contract
     * @param _tokenId Token ID
     * @param _offerIndex Index of offer to accept
     */
    function acceptOffer(
        address _nftContract,
        uint256 _tokenId,
        uint256 _offerIndex
    ) external nonReentrant {
        IERC721 nft = IERC721(_nftContract);

        // Verify ownership
        if (nft.ownerOf(_tokenId) != msg.sender) revert NotOwner();

        Offer storage offer = offers[_nftContract][_tokenId][_offerIndex];

        require(offer.active, "Offer not active");
        require(block.timestamp < offer.expirationTime, "Offer expired");

        offer.active = false;

        // Calculate fees
        (address royaltyReceiver, uint256 royaltyAmount) = _getRoyaltyInfo(
            _nftContract,
            _tokenId,
            offer.amount
        );

        uint256 marketFee = (offer.amount * marketFeePercent) / 10000;
        uint256 sellerProceeds = offer.amount - marketFee - royaltyAmount;

        // Transfer NFT
        nft.transferFrom(msg.sender, offer.offerer, _tokenId);

        // Distribute funds
        payable(msg.sender).call{value: sellerProceeds}("");
        marketOwner.call{value: marketFee}("");

        if (royaltyAmount > 0 && royaltyReceiver != address(0)) {
            payable(royaltyReceiver).call{value: royaltyAmount}("");
        }

        emit OfferAccepted(_nftContract, _tokenId, msg.sender, offer.offerer, offer.amount);
    }

    /**
     * @notice Cancel an offer and get refund
     * @param _nftContract NFT contract
     * @param _tokenId Token ID
     * @param _offerIndex Offer index
     */
    function cancelOffer(
        address _nftContract,
        uint256 _tokenId,
        uint256 _offerIndex
    ) external nonReentrant {
        Offer storage offer = offers[_nftContract][_tokenId][_offerIndex];

        require(offer.active, "Offer not active");
        require(offer.offerer == msg.sender, "Not your offer");

        offer.active = false;

        // Refund
        payable(msg.sender).call{value: offer.amount}("");
    }

    // ========== VIEW FUNCTIONS ==========

    /**
     * @notice Get listing details
     */
    function getListing(uint256 _listingId) external view returns (
        address nftContract,
        uint256 tokenId,
        address seller,
        uint256 price,
        bool active
    ) {
        Listing storage listing = listings[_listingId];
        return (
            listing.nftContract,
            listing.tokenId,
            listing.seller,
            listing.price,
            listing.active
        );
    }

    /**
     * @notice Get auction details
     */
    function getAuction(uint256 _auctionId) external view returns (
        address nftContract,
        uint256 tokenId,
        address seller,
        uint256 startingPrice,
        uint256 highestBid,
        address highestBidder,
        uint256 endTime,
        bool active
    ) {
        Auction storage auction = auctions[_auctionId];
        return (
            auction.nftContract,
            auction.tokenId,
            auction.seller,
            auction.startingPrice,
            auction.highestBid,
            auction.highestBidder,
            auction.endTime,
            auction.active
        );
    }

    /**
     * @notice Get all offers for an NFT
     */
    function getOffers(address _nftContract, uint256 _tokenId)
        external
        view
        returns (Offer[] memory)
    {
        return offers[_nftContract][_tokenId];
    }

    /**
     * @notice Get active offers count
     */
    function getActiveOffersCount(address _nftContract, uint256 _tokenId)
        external
        view
        returns (uint256)
    {
        uint256 count = 0;
        Offer[] storage tokenOffers = offers[_nftContract][_tokenId];

        for (uint256 i = 0; i < tokenOffers.length; i++) {
            if (tokenOffers[i].active && block.timestamp < tokenOffers[i].expirationTime) {
                count++;
            }
        }

        return count;
    }

    // ========== INTERNAL FUNCTIONS ==========

    /**
     * @dev Get royalty info if contract supports ERC2981
     */
    function _getRoyaltyInfo(
        address _nftContract,
        uint256 _tokenId,
        uint256 _salePrice
    ) internal view returns (address receiver, uint256 royaltyAmount) {
        try IERC2981(_nftContract).royaltyInfo(_tokenId, _salePrice) returns (
            address _receiver,
            uint256 _royaltyAmount
        ) {
            return (_receiver, _royaltyAmount);
        } catch {
            return (address(0), 0);
        }
    }

    // ========== ADMIN FUNCTIONS ==========

    /**
     * @notice Update market fee
     */
    function updateMarketFee(uint256 _newFeePercent) external onlyMarketOwner {
        require(_newFeePercent <= 1000, "Fee too high (max 10%)"); // Max 10%
        marketFeePercent = _newFeePercent;
    }

    /**
     * @notice Transfer marketplace ownership
     */
    function transferMarketOwnership(address payable _newOwner) external onlyMarketOwner {
        require(_newOwner != address(0), "Invalid address");
        marketOwner = _newOwner;
    }
}

/**
 * WHAT YOU LEARN:
 *
 * 1. ERC721 Interface:
 *    - How to interact with NFT contracts
 *    - Ownership verification
 *    - Approval checking
 *
 * 2. Marketplace Mechanics:
 *    - Fixed-price listings
 *    - Auction systems
 *    - Offer/bid systems
 *
 * 3. Royalty Payments (ERC2981):
 *    - Supporting creator royalties
 *    - Standards compliance
 *
 * 4. Fee Distribution:
 *    - Marketplace fees
 *    - Royalty splits
 *    - Multi-party payments
 *
 * 5. Escrow Patterns:
 *    - Holding funds safely
 *    - Conditional releases
 *
 * 6. Auction Mechanisms:
 *    - English auctions
 *    - Bid increments
 *    - Automatic refunds
 *
 * 7. Complex State Management:
 *    - Multiple systems in one contract
 *    - Efficient data structures
 */

