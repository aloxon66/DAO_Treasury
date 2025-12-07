import React, { useEffect, useState } from 'react';
import { ethers } from 'ethers';

function App() {
  const [provider, setProvider] = useState(null);
  const [account, setAccount] = useState(null);
  const [daoAddress, setDaoAddress] = useState(''); // set after deploy
  const [tokenAddress, setTokenAddress] = useState('');
  const [proposals, setProposals] = useState([]);

  useEffect(() => {
    if (window.ethereum) {
      const prov = new ethers.providers.Web3Provider(window.ethereum);
      setProvider(prov);
    }
  }, []);

  async function connect() {
    if (!provider) return alert('Install MetaMask');
    const accounts = await provider.send('eth_requestAccounts', []);
    setAccount(accounts[0]);
  }

  return (
    <div style={{ padding: 20, fontFamily: 'Arial, sans-serif' }}>
      <h2>Simple DAO Frontend (Minimal)</h2>
      <p>Connect your wallet to interact with the DAO deployed on a local node.</p>
      {!account ? (
        <button onClick={connect}>Connect Wallet</button>
      ) : (
        <div>
          <div>Connected: {account}</div>
          <p>Use the Hardhat deploy script to deploy contracts and then paste the DAO and Token addresses in the inputs below to interact.</p>
        </div>
      )}
      <div style={{ marginTop: 20 }}>
        <label>DAO Contract Address: </label>
        <input value={daoAddress} onChange={(e)=>setDaoAddress(e.target.value)} style={{ width: 600 }} />
      </div>
      <div style={{ marginTop: 10 }}>
        <label>Token Contract Address: </label>
        <input value={tokenAddress} onChange={(e)=>setTokenAddress(e.target.value)} style={{ width: 600 }} />
      </div>
      <p style={{ marginTop: 10 }}><i>Frontend only includes address inputs and basic connect flow. For full interactions (create proposal, vote, execute) extend this file using ethers.js contract calls to the ABI in backend/artifacts.</i></p>
    </div>
  );
}

export default App;
