// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Strings.sol";

interface IERC5192 {
    event Locked(uint256 indexed tokenId);

    function locked(uint256 tokenId) external view returns (bool);
}

contract SBT is ERC721, IERC5192, Ownable {
    using Strings for uint256;

    // Thay bằng domain thật của bạn
    string private constant BASE_URI = "https://api.yourproject.com/soul/";

    mapping(address => uint256) public addressToTokenId; // address → tokenId (dễ lookup)
    mapping(uint256 => address) public tokenIdToAddress; // ngược lại
    uint256 private _nextTokenId = 1;

    bool private isLocked;
    error ErrLocked();

    modifier checkLock() {
        if (isLocked) revert ErrLocked();
        _;
    }

    constructor(
        string memory _name,
        string memory _symbol,
        bool _isLocked
    ) ERC721(_name, _symbol) Ownable(msg.sender) {
        isLocked = _isLocked;
    }

    // ERC-5192
    function locked(uint256) external pure returns (bool) {
        return true;
    }

    // Người dùng tự mint (1 lần duy nhất)
    function mint() external {
        require(addressToTokenId[msg.sender] == 0, "Already has Soul");

        uint256 tokenId = _nextTokenId++;
        addressToTokenId[msg.sender] = tokenId;
        tokenIdToAddress[tokenId] = msg.sender;

        _safeMint(msg.sender, tokenId);
        emit Locked(tokenId); // ERC-5192
    }

    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId,
        bytes memory data
    ) public override checkLock {
        super.safeTransferFrom(from, to, tokenId, data);
    }

    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId
    ) public override checkLock {
        super.safeTransferFrom(from, to, tokenId, "");
    }

    function transferFrom(
        address from,
        address to,
        uint256 tokenId
    ) public override checkLock {
        super.transferFrom(from, to, tokenId);
    }

    function approve(
        address approved,
        uint256 tokenId
    ) public override checkLock {
        super.approve(approved, tokenId);
    }

    function setApprovalForAll(
        address operator,
        bool approved
    ) public override checkLock {
        super.setApprovalForAll(operator, approved);
    }

    function tokenURI(
        uint256 tokenId
    ) public view override returns (string memory) {
        _requireOwned(tokenId); // revert nếu token không tồn tại
        return string(abi.encodePacked(BASE_URI, tokenId.toString()));
    }

    function setBaseURI(string calldata newURI) external onlyOwner {}

    function supportsInterface(
        bytes4 interfaceId
    ) public view virtual override returns (bool) {
        return
            interfaceId == type(IERC5192).interfaceId ||
            super.supportsInterface(interfaceId);
    }
}
