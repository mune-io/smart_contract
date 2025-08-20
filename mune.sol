// SPDX-License-Identifier: MIT

pragma solidity ^0.8.20;

interface IERC20 {

    function transfer(address to, uint256 amount) external returns (bool);

    function decimals() external view returns (uint8);

    function balanceOf(address account) external view returns (uint256);

}

contract MUNTokenSale {

    address public owner;

    IERC20 public token;

    uint256 public rate; // Сколько MATIC за 1 MUN

    event TokensPurchased(address indexed buyer, uint256 amountMATIC, uint256 amountMUN);

    event RateChanged(uint256 newRate);

    event Withdrawn(address indexed to, uint256 amount);

    constructor(address _tokenAddress, uint256 _rate) {

        owner = msg.sender;

        token = IERC20(_tokenAddress);

        rate = _rate; // например 1631 (значит 1 MUN = 1631 MATIC)

    }

    modifier onlyOwner() {

        require(msg.sender == owner, "Not owner");

        _;

    }

    receive() external payable {

        buyTokens();

    }

    function buyTokens() public payable {

        require(msg.value > 0, "Send MATIC to buy tokens");

        uint8 decimals = token.decimals();

        // Сколько токенов можно купить на переданный MATIC

        // tokens = matic / rate

        uint256 tokensToSend = (msg.value * (10 ** uint256(decimals))) / (rate * 1 ether);

        require(tokensToSend > 0, "Not enough MATIC to buy even 1 token");

        require(token.balanceOf(address(this)) >= tokensToSend, "Not enough tokens in contract");

        require(token.transfer(msg.sender, tokensToSend), "Token transfer failed");

        emit TokensPurchased(msg.sender, msg.value, tokensToSend);

    }

    function setRate(uint256 newRate) external onlyOwner {

        rate = newRate;

        emit RateChanged(newRate);

    }

    function withdrawFunds() external onlyOwner {

        uint256 amount = address(this).balance;

        payable(owner).transfer(amount);

        emit Withdrawn(owner, amount);

    }

    function withdrawTokens() external onlyOwner {

        uint256 balance = token.balanceOf(address(this));

        require(token.transfer(owner, balance), "Token transfer failed");

    }

    function tokenBalance() public view returns (uint256) {

        return token.balanceOf(address(this));

    }

}