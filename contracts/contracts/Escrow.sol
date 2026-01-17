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
    mapping(uint256 => Deal) public deals;

    event DealCreated(uint256 indexed dealId, address client, address seller, address token, uint256 amount);
    event Funded(uint256 indexed dealId);
    event Completed(uint256 indexed dealId);
    event Released(uint256 indexed dealId);
    event Refunded(uint256 indexed dealId);
    event Disputed(uint256 indexed dealId);

    constructor(address admin) Ownable(admin) {}

    function createDeal(address seller, address token, uint256 amount) external returns (uint256) {
        require(seller != address(0), "seller=0");
        require(token != address(0), "token=0");
        require(amount > 0, "amount=0");

        dealCount++;
        deals[dealCount] = Deal({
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
        Deal storage d = deals[dealId];
        require(d.client == msg.sender, "not client");
        require(d.status == Status.CREATED, "bad status");

        require(IERC20(d.token).transferFrom(msg.sender, address(this), d.amount), "transferFrom failed");
        d.status = Status.FUNDED;
        emit Funded(dealId);
    }

    // Seller signals "work done" (no funds move)
    function markCompleted(uint256 dealId) external {
        Deal storage d = deals[dealId];
        require(d.seller == msg.sender, "not seller");
        require(d.status == Status.FUNDED, "bad status");
        d.status = Status.COMPLETED;
        emit Completed(dealId);
    }

    // Admin (backend wallet) releases payment after verification
    function adminRelease(uint256 dealId) external onlyOwner nonReentrant {
        Deal storage d = deals[dealId];
        require(d.status == Status.COMPLETED, "not completed");

        require(IERC20(d.token).transfer(d.seller, d.amount), "transfer failed");
        d.status = Status.RELEASED;
        emit Released(dealId);
    }

    // Admin can refund (e.g., dispute resolved in client's favor)
    function adminRefund(uint256 dealId) external onlyOwner nonReentrant {
        Deal storage d = deals[dealId];
        require(
            d.status == Status.FUNDED || d.status == Status.COMPLETED || d.status == Status.DISPUTED,
            "bad status"
        );

        require(IERC20(d.token).transfer(d.client, d.amount), "transfer failed");
        d.status = Status.REFUNDED;
        emit Refunded(dealId);
    }

    function dispute(uint256 dealId) external {
        Deal storage d = deals[dealId];
        require(msg.sender == d.client || msg.sender == d.seller, "not party");
        require(d.status == Status.FUNDED || d.status == Status.COMPLETED, "bad status");
        d.status = Status.DISPUTED;
        emit Disputed(dealId);
    }
}
