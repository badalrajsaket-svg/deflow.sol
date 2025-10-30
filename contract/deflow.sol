// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title Deflow
 * @dev A decentralized flow management system for handling value transfers and data tracking.
 */
contract Deflow {
    // State variables
    address public owner;
    uint256 public totalTransactions;
    uint256 public totalValueTransferred;

    struct Transaction {
        address sender;
        address receiver;
        uint256 amount;
        uint256 timestamp;
    }

    mapping(uint256 => Transaction) public transactions;

    event FlowCreated(address indexed from, address indexed to, uint256 amount);
    event Withdrawn(address indexed by, uint256 amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "Not authorized");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    /**
     * @dev Create a value flow between sender and receiver.
     * Records transaction details and emits an event.
     */
    function createFlow(address payable _to) external payable {
        require(msg.value > 0, "Must send some ether");
        _to.transfer(msg.value);

        totalTransactions++;
        totalValueTransferred += msg.value;

        transactions[totalTransactions] = Transaction({
            sender: msg.sender,
            receiver: _to,
            amount: msg.value,
            timestamp: block.timestamp
        });

        emit FlowCreated(msg.sender, _to, msg.value);
    }

    /**
     * @dev Withdraw contract funds (only owner).
     */
    function withdraw(uint256 _amount) external onlyOwner {
        require(address(this).balance >= _amount, "Insufficient balance");
        payable(owner).transfer(_amount);
        emit Withdrawn(owner, _amount);
    }

    /**
     * @dev View contract balance.
     */
    function getContractBalance() external view returns (uint256) {
        return address(this).balance;
    }
}

