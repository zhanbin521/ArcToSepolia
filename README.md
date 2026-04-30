# Arc ↔ Ethereum Sepolia 双向 USDC 跨链桥

一个基于 **Circle CCTP (Cross-Chain Transfer Protocol)** 的简单双向跨链合约，支持：

- **跨出 (Out)**：从 Arc Testnet 将 USDC 跨链到 Ethereum Sepolia
- **跨入 (In)**：从 Ethereum Sepolia 将 USDC 跨链到 Arc Testnet

该合约专为测试目的设计，使用 Remix IDE 部署在 Arc Testnet 上。

## 项目信息

- **网络**：Arc Testnet ↔ Ethereum Sepolia Testnet
- **Gas 代币**：Arc Testnet 上使用原生 USDC 支付 Gas
- **部署合约地址**（Arc Testnet）：0xf84C1cbaaDe09695ECDAAd3769d5264ae9aFf2dd
- **Solidity 版本**：0.8.24
- **协议**：Circle CCTP V2

## 关键合约地址（Arc Testnet）

| 合约名称              | 地址                                           | 说明                  |
|-----------------------|------------------------------------------------|-----------------------|
| USDC (原生)           | `0x3600000000000000000000000000000000000000` | Arc 原生 USDC + Gas   |
| TokenMessengerV2      | `0x8FE6B999Dc680CcFDD5Bf7EB0974218be2542DAA` | 发起跨链烧铸          |
| MessageTransmitterV2  | `0xE737e5cEBEEBa77EFE34D4aa090756590b1CE275` | 接收跨链消息并铸造    |

**目标链参数**：
- Ethereum Sepolia Domain ID = `0`
- Arc Testnet Domain ID = `26`

## 功能说明

### 1. bridgeOutToSepolia（从 Arc 跨出到 Sepolia）

- 用户调用此函数将 USDC 从 Arc 烧毁（burn）
- USDC 将在 Ethereum Sepolia 上被铸造（mint）到指定地址

### 2. bridgeIn（从 Sepolia 跨入到 Arc）

- 在 Sepolia 上完成 burn 后，获取 Circle 的 `message` + `attestation`
- 调用此函数在 Arc 上完成 mint

### 3. 辅助函数

- `addressToBytes32(address)`：将普通地址转换为 bytes32 格式（CCTP 要求）

## 使用步骤

### 测试跨出（Arc → Sepolia）

1. 确保 MetaMask 连接 **Arc Testnet** 并有测试 USDC
2. Approve USDC 给 Bridge 合约
3. 调用 `addressToBytes32(你的 Sepolia 地址)` 获取 bytes32
4. 调用 `bridgeOutToSepolia(amount, mintRecipient)`

### 测试跨入（Sepolia → Arc）

1. 在 Sepolia 上使用 TokenMessenger 发起跨链（destinationDomain = 26）
2. 通过 Circle Attestation API 获取 message 和 attestation
3. 在 Arc 上调用 `bridgeIn(message, attestation)`

## 安全与注意事项

- 本合约仅用于测试网
- 小额测试优先（建议从 1~10 USDC 开始）
- 生产环境请进行专业安全审计
- CCTP 跨链需要等待 Circle Attestation，通常几分钟内完成
- Arc Testnet Gas 费用用 USDC 支付，金额稳定

## 技术栈

- Solidity ^0.8.24
- OpenZeppelin (Ownable)
- Circle CCTP V2
- Remix IDE 部署

## 未来计划

- 支持更多目标链（BSC、Base 等）
- 集成 Circle Attestation API 自动完成跨入
- 添加 Pausable、黑白名单等管理功能
- 前端 DApp 支持（Next.js + wagmi/viem）

## 参考文档

- [Arc 官方文档](https://docs.arc.network)
- [Circle CCTP 文档](https://developers.circle.com/stablecoins/cctp-getting-started)
- [Arc Testnet 合约地址](https://docs.arc.network/arc/references/contract-addresses)

---

**作者**：James  
**部署地址**：`0xf84C1cbaaDe09695ECDAAd3769d5264ae9aFf2dd` (Arc Testnet)

欢迎 Star 与 Fork！测试中遇到问题欢迎 Issue。
