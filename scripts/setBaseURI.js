// setBaseURI.js
const { ethers } = require("hardhat");

async function main() {
  const [deployer] = await ethers.getSigners();
  
  // Die Adresse des bereits deployten Vertrags
  const contractAddress = "0xd1C2E7bb9451468212c5785B2C85cD9C213566A3";
  
  // Neue baseURI definieren - HIER ANPASSEN
  const newBaseURI = "ipfs://QmTHmGaxRRmJLwdAyQ9NGHvJtM4Wv45Pq2F8hrrmY5opW1/"; // Mit Slash am Ende
  
  console.log("📤 Setting baseURI from:", deployer.address);
  
  // Den Vertrag laden
  const TheFroggers = await ethers.getContractAt("TheFroggers", contractAddress);
  
  // Aktuelle baseURI abrufen und anzeigen
  const currentBaseURI = await TheFroggers.baseURI();
  console.log("Aktuelle baseURI:", currentBaseURI);
  
  // setBaseURI-Funktion aufrufen
  console.log("Setze neue baseURI:", newBaseURI);
  const tx = await TheFroggers.setBaseURI(newBaseURI);
  await tx.wait();
  
  // Neue baseURI zur Bestätigung abrufen
  const updatedBaseURI = await TheFroggers.baseURI();
  console.log("✅ baseURI erfolgreich gesetzt zu:", updatedBaseURI);
}

main().catch((error) => {
  console.error("❌ Fehler beim Setzen der baseURI:", error);
  process.exitCode = 1;
});