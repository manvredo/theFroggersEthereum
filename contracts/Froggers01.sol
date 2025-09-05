// SPDX-License-Identifier: MIT
pragma solidity ^0.8.4;

import "erc721a/contracts/ERC721A.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import "@openzeppelin/contracts/utils/cryptography/EIP712.sol";

contract TheFroggers is ERC721A, EIP712, ReentrancyGuard {
    using ECDSA for bytes32;

    // 🔢 Supply & Config
    uint256 public maxSupply = 10000;
    bool public paused = false;
    
    // 🐸 Early Bird System
    uint256 public earlyBirdSupply = 1000;        // Erste 1000 NFTs
    uint256 public earlyBirdMaxPerWallet = 3;     // Max 3 NFTs für Early Birds
    bool public earlyBirdActive = true;
    
    // 🚀 Mint Limits
    uint256 public maxPerWallet = 10;
    uint256 public maxPerTransaction = 5;
    
    // 🖼 URI Management
    string public baseURI;
    
    // 🔐 Lazy Minting System
    address public authorizedSigner;
    mapping(uint256 => bool) public usedNonces;
    
    // 👥 Tracking minted amounts per wallet
    mapping(address => uint256) public minted;
    
    // 🎫 Voucher Structure
    struct LazyMintVoucher {
        uint256 tokenId;
        address recipient;
        uint256 price;
        bool isEarlyBird;
        uint256 nonce;
        bytes signature;
    }
    
    // 📊 Events
    event Minted(address indexed to, uint256 amount, uint256 totalCost, string mintType);
    event EarlyBirdMint(address indexed to, uint256 amount);
    event LazyMinted(address indexed to, uint256 tokenId, uint256 price, bool isEarlyBird, uint256 nonce);
    event NonceUsed(uint256 nonce);
    event SignerUpdated(address indexed oldSigner, address indexed newSigner);
    
    // EIP712 Constants
    string private constant SIGNING_DOMAIN = "TheFroggers-LazyMint";
    string private constant SIGNATURE_VERSION = "1";
    bytes32 private constant VOUCHER_TYPEHASH = keccak256(
        "LazyMintVoucher(uint256 tokenId,address recipient,uint256 price,bool isEarlyBird,uint256 nonce)"
    );
    
    constructor() 
        ERC721A("TheFroggers", "FROG") 
        EIP712(SIGNING_DOMAIN, SIGNATURE_VERSION)
    {
        baseURI = "https://thefrogger.myfilebase.com/ipfs/QmZ1MMmBjTGig84VaZKr1FYxoMepyQHGb4wuJxYWyi9vns/";
        authorizedSigner = msg.sender;
    }
    
    // 🖼 tokenURI
    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        require(_exists(tokenId), "Token does not exist");
        return string(abi.encodePacked(baseURI, _toString(tokenId), ".json"));
    }
    
    // 🎫 Lazy Mint Function
    function lazyMint(LazyMintVoucher calldata voucher) external payable nonReentrant {
        require(!paused, "Minting is paused");
        require(voucher.recipient == msg.sender, "Voucher not for sender");
        require(!usedNonces[voucher.nonce], "Nonce already used");
        require(msg.value >= voucher.price, "Insufficient ETH");
        require(totalSupply() + 1 <= maxSupply, "Max supply reached");
        
        // Verify signature
        address signer = _verify(voucher);
        require(signer == authorizedSigner, "Invalid signature");
        
        // Early Bird specific checks
        if (voucher.isEarlyBird) {
            require(earlyBirdActive, "Early bird phase not active");
            require(totalSupply() < earlyBirdSupply, "Early bird supply exhausted");
            require(minted[msg.sender] + 1 <= earlyBirdMaxPerWallet, "Exceeds early bird limit per wallet");
        }
        
        // Regular mint limits
        require(minted[msg.sender] + 1 <= maxPerWallet, "Exceeds max per wallet");
        
        // Mark nonce as used
        usedNonces[voucher.nonce] = true;
        minted[msg.sender] += 1;
        _safeMint(msg.sender, 1);
        
        emit LazyMinted(msg.sender, voucher.tokenId, voucher.price, voucher.isEarlyBird, voucher.nonce);
        emit Minted(msg.sender, 1, voucher.price, voucher.isEarlyBird ? "EarlyBird" : "Public");
        
        if (voucher.isEarlyBird) {
            emit EarlyBirdMint(msg.sender, 1);
        }
        
        // Refund excess payment
        if (msg.value > voucher.price) {
            payable(msg.sender).transfer(msg.value - voucher.price);
        }
    }
    
    // 🔐 Signature Verification
    function _verify(LazyMintVoucher calldata voucher) internal view returns (address) {
        bytes32 digest = _hashTypedDataV4(keccak256(abi.encode(
            VOUCHER_TYPEHASH,
            voucher.tokenId,
            voucher.recipient,
            voucher.price,
            voucher.isEarlyBird,
            voucher.nonce
        )));
        
        return digest.recover(voucher.signature);
    }
    
    // 🔧 Signer Management (replaces Owner functions)
    function updateAuthorizedSigner(address newSigner) external {
        require(msg.sender == authorizedSigner, "Unauthorized");
        require(newSigner != address(0), "Invalid signer address");
        
        address oldSigner = authorizedSigner;
        authorizedSigner = newSigner;
        emit SignerUpdated(oldSigner, newSigner);
    }
    
    function setEarlyBirdActive(bool _active) external {
        require(msg.sender == authorizedSigner, "Unauthorized");
        earlyBirdActive = _active;
    }
    
    function setEarlyBirdSupply(uint256 _supply) external {
        require(msg.sender == authorizedSigner, "Unauthorized");
        require(_supply <= maxSupply, "Cannot exceed max supply");
        earlyBirdSupply = _supply;
    }
    
    function setEarlyBirdMaxPerWallet(uint256 _max) external {
        require(msg.sender == authorizedSigner, "Unauthorized");
        earlyBirdMaxPerWallet = _max;
    }
    
    function setBaseURI(string memory _uri) external {
        require(msg.sender == authorizedSigner, "Unauthorized");
        baseURI = _uri;
    }
    
    function pause(bool _state) external {
        require(msg.sender == authorizedSigner, "Unauthorized");
        paused = _state;
    }
    
    function setMaxSupply(uint256 _maxSupply) external {
        require(msg.sender == authorizedSigner, "Unauthorized");
        require(_maxSupply >= totalSupply(), "Cannot set below current supply");
        maxSupply = _maxSupply;
    }
    
    function setMaxPerWallet(uint256 _maxPerWallet) external {
        require(msg.sender == authorizedSigner, "Unauthorized");
        maxPerWallet = _maxPerWallet;
    }
    
    function setMaxPerTransaction(uint256 _maxPerTransaction) external {
        require(msg.sender == authorizedSigner, "Unauthorized");
        maxPerTransaction = _maxPerTransaction;
    }
    
    // 💸 Withdraw Contract Balance
    function withdraw() external nonReentrant {
        require(msg.sender == authorizedSigner, "Unauthorized");
        uint256 balance = address(this).balance;
        require(balance > 0, "No funds to withdraw");
        
        (bool success, ) = payable(authorizedSigner).call{value: balance}("");
        require(success, "Withdrawal failed");
    }
    
    // 🔍 View Functions
    function tokensOfOwner(address owner) external view returns (uint256[] memory) {
        unchecked {
            uint256 tokenIdsIdx;
            address currOwnershipAddr;
            uint256 tokenIdsLength = balanceOf(owner);
            uint256[] memory tokenIds = new uint256[](tokenIdsLength);
            TokenOwnership memory ownership;
            for (uint256 i = _startTokenId(); tokenIdsIdx != tokenIdsLength; ++i) {
                ownership = _ownershipAt(i);
                if (ownership.burned) {
                    continue;
                }
                if (ownership.addr != address(0)) {
                    currOwnershipAddr = ownership.addr;
                }
                if (currOwnershipAddr == owner) {
                    tokenIds[tokenIdsIdx++] = i;
                }
            }
            return tokenIds;
        }
    }
    
    function getMintingStats(address user) external view returns (
        uint256 totalMinted,
        uint256 remainingEarlyBird,
        uint256 remainingRegular
    ) {
        totalMinted = minted[user];
        
        if (earlyBirdActive && totalSupply() < earlyBirdSupply) {
            remainingEarlyBird = earlyBirdMaxPerWallet > minted[user] ? earlyBirdMaxPerWallet - minted[user] : 0;
        } else {
            remainingEarlyBird = 0;
        }
        
        remainingRegular = maxPerWallet > minted[user] ? maxPerWallet - minted[user] : 0;
    }
    
    function getContractInfo() external view returns (
        uint256 _totalSupply,
        uint256 _maxSupply,
        uint256 _currentPrice,
        bool _paused,
        bool _earlyBirdActive,
        uint256 _earlyBirdRemaining
    ) {
        uint256 earlyBirdRemaining = 0;
        if (earlyBirdActive && totalSupply() < earlyBirdSupply) {
            earlyBirdRemaining = earlyBirdSupply - totalSupply();
        }
        
        return (
            totalSupply(),
            maxSupply,
            0, // No fixed price anymore - determined by vouchers
            paused,
            earlyBirdActive,
            earlyBirdRemaining
        );
    }
    
    function numberMinted(address owner) external view returns (uint256) {
        return _numberMinted(owner);
    }
    
    function isNonceUsed(uint256 nonce) external view returns (bool) {
        return usedNonces[nonce];
    }
    
    function getVoucherHash(LazyMintVoucher calldata voucher) external view returns (bytes32) {
        return _hashTypedDataV4(keccak256(abi.encode(
            VOUCHER_TYPEHASH,
            voucher.tokenId,
            voucher.recipient,
            voucher.price,
            voucher.isEarlyBird,
            voucher.nonce
        )));
    }
    
    function getDomainSeparator() external view returns (bytes32) {
        return _domainSeparatorV4();
    }
    
    // 🎯 Starting token ID
    function _startTokenId() internal view virtual override returns (uint256) {
        return 0;
    }
}