require("@nomicfoundation/hardhat-toolbox");
require("dotenv").config();

module.exports = {
  solidity: "0.8.28",
  networks: {
    localhost: {
      url: "http://127.0.0.1:8545",
    },
    // Polygon Mainnet
    polygon: {
      url: process.env.POLYGON_RPC_URL || "https://polygon-rpc.com",
      chainId: 137,
      accounts: [`0x${process.env.PRIVATE_KEY}`],
      gasPrice: 150000000000, // 150 Gwei, anpassen je nach Netzwerkbedingungen
    },
    // Ethereum Mainnet (für späteren Launch)
    ethereum: {
      url: process.env.ETHEREUM_RPC_URL || "https://mainnet.infura.io/v3/YOUR-PROJECT-ID", 
      chainId: 1,
      accounts: [`0x${process.env.PRIVATE_KEY}`],
    },
  },
  etherscan: {
    // Direkter API-Key statt eines Objekts mit netzwerkspezifischen Keys
    apiKey: "1YHYBNH8EC26ER7P14H4UKN455CJK4S2A3"
  },
};







