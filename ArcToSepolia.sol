// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

interface ITokenMessenger {
    function depositForBurn(
        uint256 amount,
        uint32 destinationDomain,
        bytes32 mintRecipient,
        address burnToken
    ) external returns (uint64 nonce);
}

interface IMessageTransmitter {
    function receiveMessage(bytes calldata message, bytes calldata attestation) external returns (bool);
}

contract ArcSepoliaBidirectionalBridge is Ownable {
    IERC20 public immutable usdc;
    ITokenMessenger public immutable tokenMessenger;
    IMessageTransmitter public immutable messageTransmitter;

    uint32 public constant SEPOLIA_DOMAIN = 0;     // Ethereum Sepolia
    uint32 public constant ARC_DOMAIN = 26;        // Arc Testnet

    event BridgedOut(address indexed sender, uint256 amount, uint32 destDomain, bytes32 recipient);
    event BridgedIn(address indexed recipient, uint256 amount);

    constructor(address _tokenMessenger, address _messageTransmitter) Ownable(msg.sender) {
        usdc = IERC20(0x3600000000000000000000000000000000000000);           // Arc 原生 USDC
        tokenMessenger = ITokenMessenger(_tokenMessenger);
        messageTransmitter = IMessageTransmitter(_messageTransmitter);
    }

    // ==================== 跨出：Arc Testnet → Ethereum Sepolia ====================
    function bridgeOutToSepolia(uint256 amount, bytes32 mintRecipient) external {
        require(amount > 0, "Amount must be greater than 0");

        usdc.transferFrom(msg.sender, address(this), amount);
        usdc.approve(address(tokenMessenger), amount);

        tokenMessenger.depositForBurn(
            amount,
            SEPOLIA_DOMAIN,
            mintRecipient,
            address(usdc)
        );

        emit BridgedOut(msg.sender, amount, SEPOLIA_DOMAIN, mintRecipient);
    }

    // ==================== 跨入：Sepolia → Arc Testnet ====================
    function bridgeIn(bytes calldata message, bytes calldata attestation) external {
        bool success = messageTransmitter.receiveMessage(message, attestation);
        require(success, "Receive message failed");

        emit BridgedIn(msg.sender, 0); // amount 可通过事件或后续查询获得
    }

    // 辅助函数：把普通地址转为 bytes32（调用时使用）
    function addressToBytes32(address addr) external pure returns (bytes32) {
        return bytes32(uint256(uint160(addr)));
    }

    // 紧急救援 USDC（仅 Owner）
    function rescueUSDC(uint256 amount) external onlyOwner {
        usdc.transfer(owner(), amount);
    }
}