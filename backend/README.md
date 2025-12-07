# DAO Treasury Backend (Hardhat)

## Requirements
- Node.js (>=16)
- npm

## Setup
1. Install dependencies
```bash
cd backend
npm install
```

2. Start local Hardhat node (in separate terminal)
```bash
npx hardhat node
```

3. Deploy to local node (uses first account of local node)
```bash
npx hardhat run --network localhost scripts/deploy.js
```

4. Interact via scripts, or use the frontend included in ../frontend to connect with Metamask and the local node.
