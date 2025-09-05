// checkTokenURI.js
const { ethers } = require("hardhat");

async function main() {
  // Die Adresse des bereits deployten Vertrags (ETHEREUM)
  const contractAddress = "0xYOUR_ETH_CONTRACT_ADDRESS"; // UPDATE NEEDED
  
  // Contract laden
  const TheFroggers = await ethers.getContractAt("TheFroggers", contractAddress);
  
  // TokenId zum Überprüfen (0-basiert in Ihrem neuen Contract)
  const tokenId = 0; // ← ändern auf 1, 2, etc. je nachdem welche Token Sie prüfen möchten
  
  // Prüfen, ob das Token existiert
  const totalSupply = await TheFroggers.totalSupply();
  if (tokenId >= totalSupply) {
    console.log(`⚠️ Token #${tokenId} existiert noch nicht! Aktuelle TotalSupply: ${totalSupply}`);
    return;
  }
  
  // TokenURI abrufen
  console.log(`🔍 Frage tokenURI für Token #${tokenId} ab ...`);
  try {
    const tokenURI = await TheFroggers.tokenURI(tokenId);
    console.log("📦 tokenURI gefunden:", tokenURI);
    
    // BaseURI zum Vergleich abrufen
    const baseURI = await TheFroggers.baseURI();
    console.log("🏠 Base URI:", baseURI);
    
    // Wenn IPFS-Link → direkte Vorschau ergänzen
    if (tokenURI.startsWith("ipfs://")) {
      const ipfsGatewayURI = tokenURI.replace("ipfs://", "https://ipfs.io/ipfs/");
      console.log("🌐 IPFS-Gateway-Link:", ipfsGatewayURI);
      
      // Alternativer Gateway
      const cloudflareURI = tokenURI.replace("ipfs://", "https://cloudflare-ipfs.com/ipfs/");
      console.log("☁️ Cloudflare-Gateway-Link:", cloudflareURI);
    }
    
    // Metadaten-Format überprüfen
    console.log("\n📋 Metadaten-Abruf...")
    try {
      // Versuchen, die Metadaten abzurufen
      let metadataUrl;
      if (tokenURI.startsWith("ipfs://")) {
        metadataUrl = tokenURI.replace("ipfs://", "https://ipfs.io/ipfs/");
      } else {
        metadataUrl = tokenURI;
      }
      
      console.log("🔄 Rufe Metadaten ab von:", metadataUrl);
      console.log("⚠️ Hinweis: Dies ist ein manueller Schritt. Öffnen Sie den Link im Browser, um die JSON-Daten zu sehen.");
    } catch (error) {
      console.log("⚠️ Konnte Metadaten nicht abrufen:", error.message);
    }
    
    // 🔎 Etherscan Link für Token
    console.log(`🔎 Etherscan Token: https://etherscan.io/token/${contractAddress}?a=${tokenId}`);
    console.log(`🧭 OpenSea: https://opensea.io/assets/ethereum/${contractAddress}/${tokenId}`);
    
  } catch (error) {
    console.error("❌ Fehler beim Abrufen der tokenURI:", error.message);
  }
}

main().catch((err) => {
  console.error("❌ Fehler beim Abrufen der tokenURI:", err);
  process.exitCode = 1;
});