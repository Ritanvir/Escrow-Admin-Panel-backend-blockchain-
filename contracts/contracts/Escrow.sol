// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract Escrow is ReentrancyGuard, Ownable {
    enum Status { CREATED, FUNDED, COMPLETED, RELEASED, REFUNDED, DISPUTED }

    struct Deal {
        address client;
        address seller;
        address token;
        uint256 amount;
        Status status;
    }

    uint256 public dealCount;
    mapping(uint256 => Deal) private _deals;

    event DealCreated(uint256 indexed dealId, address indexed client, address indexed seller, address token, uint256 amount);
    event Funded(uint256 indexed dealId);
    event Completed(uint256 indexed dealId);
    event Released(uint256 indexed dealId);
    event Refunded(uint256 indexed dealId);
    event Disputed(uint256 indexed dealId);
    event AdminUpdated(address indexed oldAdmin, address indexed newAdmin);

    constructor(address admin) Ownable(admin) {
        require(admin != address(0), "admin=0");
    }

    // optional: rotate admin wallet (backend wallet change)
    function setAdmin(address newAdmin) external onlyOwner {
        require(newAdmin != address(0), "admin=0");
        address old = owner();
        _transferOwnership(newAdmin);
        emit AdminUpdated(old, newAdmin);
    }

    function dealExists(uint256 dealId) public view returns (bool) {
        return dealId > 0 && dealId <= dealCount;
    }

    function getDeal(uint256 dealId) external view returns (Deal memory) {
        require(dealExists(dealId), "deal not found");
        return _deals[dealId];
    }

    function statusOf(uint256 dealId) external view returns (Status) {
        require(dealExists(dealId), "deal not found");
        return _deals[dealId].status;
    }

    function createDeal(address seller, address token, uint256 amount) external returns (uint256) {
        require(seller != address(0), "seller=0");
        require(token != address(0), "token=0");
        require(amount > 0, "amount=0");

        dealCount++;
        _deals[dealCount] = Deal({
            client: msg.sender,
            seller: seller,
            token: token,
            amount: amount,
            status: Status.CREATED
        });

        emit DealCreated(dealCount, msg.sender, seller, token, amount);
        return dealCount;
    }

    function fund(uint256 dealId) external nonReentrant {
        require(dealExists(dealId), "deal not found");
        Deal storage d = _deals[dealId];

        require(d.client == msg.sender, "not client");
        require(d.status == Status.CREATED, "bad status");

        bool ok = IERC20(d.token).transferFrom(msg.sender, address(this), d.amount);
        require(ok, "transferFrom failed");

        d.status = Status.FUNDED;
        emit Funded(dealId);
    }

    // Seller signals "work done" (no funds move)
    function markCompleted(uint256 dealId) external {
        require(dealExists(dealId), "deal not found");
        Deal storage d = _deals[dealId];

        require(d.seller == msg.sender, "not seller");
        require(d.status == Status.FUNDED, "bad status");

        d.status = Status.COMPLETED;
        emit Completed(dealId);
    }

    function dispute(uint256 dealId) external {
        require(dealExists(dealId), "deal not found");
        Deal storage d = _deals[dealId];

        require(msg.sender == d.client || msg.sender == d.seller, "not party");
        require(d.status == Status.FUNDED || d.status == Status.COMPLETED, "bad status");

        d.status = Status.DISPUTED;
        emit Disputed(dealId);
    }

    // Admin releases payment after verification
    function adminRelease(uint256 dealId) external onlyOwner nonReentrant {
        require(dealExists(dealId), "deal not found");
        Deal storage d = _deals[dealId];

        require(d.status == Status.COMPLETED, "not completed");
        // optional hardening: don't allow release if disputed
        // (already blocked by require above, but kept for clarity)
        // require(d.status != Status.DISPUTED, "disputed");

        bool ok = IERC20(d.token).transfer(d.seller, d.amount);
        require(ok, "transfer failed");

        d.status = Status.RELEASED;
        emit Released(dealId);
    }

    // Admin can refund (e.g., dispute resolved in client's favor)
    function adminRefund(uint256 dealId) external onlyOwner nonReentrant {
        require(dealExists(dealId), "deal not found");
        Deal storage d = _deals[dealId];

        require(
            d.status == Status.FUNDED || d.status == Status.COMPLETED || d.status == Status.DISPUTED,
            "bad status"
        );

        bool ok = IERC20(d.token).transfer(d.client, d.amount);
        require(ok, "transfer failed");

        d.status = Status.REFUNDED;
        emit Refunded(dealId);
    }
}
