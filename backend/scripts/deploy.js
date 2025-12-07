const { ethers } = require("hardhat");

async function main() {
  const [deployer] = await ethers.getSigners();
  console.log("Deploying contracts with:", deployer.address);

  const DAOToken = await ethers.getContractFactory("DAOToken");
  const initialSupply = ethers.utils.parseUnits("1000000", 18);
  const token = await DAOToken.deploy(initialSupply);
  await token.deployed();
  console.log("DAOToken deployed to:", token.address);

  const quorum = ethers.utils.parseUnits("1000", 18);
  const SimpleDAO = await ethers.getContractFactory("SimpleDAO");
  const dao = await SimpleDAO.deploy(token.address, quorum);
  await dao.deployed();
  console.log("SimpleDAO deployed to:", dao.address);

  console.log("Funding DAO with 10 ETH from deployer...");
  const tx = await deployer.sendTransaction({ to: dao.address, value: ethers.utils.parseEther("10") });
  await tx.wait();
  console.log("DAO funded.");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
