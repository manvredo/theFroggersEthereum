// deploy.js
const hre = require("hardhat");

async function main() {
  // 🧪 Hole den Contract-Factory
  const TheFroggers = await hre.ethers.getContractFactory("TheFroggers");
  
  // 🐸 Deploy ohne Parameter (Constructor benötigt keine Parameter mehr)
  const contract = await TheFroggers.deploy();
  
  // ⏳ Warten, bis Deployment abgeschlossen ist
  await contract.waitForDeployment();
  
  // 📍 Contract-Adresse anzeigen
  console.log(`✅ TheFroggers deployed to: ${contract.target}`);
  console.log(`🔎 Etherscan: https://etherscan.io/address/${contract.target}`);
  
  // 🔐 Zeige Initial Signer (msg.sender)
  const signer = await contract.authorizedSigner();
  console.log(`🔑 Authorized Signer: ${signer}`);
  
  // 📊 Contract Info
  const contractInfo = await contract.getContractInfo();
  console.log(`📦 Max Supply: ${contractInfo._maxSupply}`);
  console.log(`🐸 Early Bird Supply: ${contractInfo._earlyBirdRemaining}`);
  console.log(`⏸️ Paused: ${contractInfo._paused}`);
}

main().catch((error) => {
  console.error("❌ Deployment failed:", error);
  process.exitCode = 1;
});