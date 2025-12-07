// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Treasury {
    address public owner;
    address public dao;

    struct Vault {
        string name;
        uint256 balance;
        uint256 maxSingleSpend;
        bool isActive;
    }

    uint256 public vaultCount;
    mapping(uint256 => Vault) public vaults;

    constructor() {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    modifier onlyDAO() {
        require(msg.sender == dao, "Not DAO");
        _;
    }

    function setDAO(address _dao) external onlyOwner {
        dao = _dao;
    }

    function createVault(string calldata _name, uint256 _maxSingleSpend)
        external onlyOwner returns (uint256)
    {
        uint256 id = vaultCount;
        vaults[id] = Vault(_name, 0, _maxSingleSpend, true);
        vaultCount++;
        return id;
    }

    function deposit(uint256 _vaultId) external payable {
        require(vaults[_vaultId].isActive, "Inactive vault");
        vaults[_vaultId].balance += msg.value;
    }

    function transferFromVault(
        uint256 _vaultId,
        address payable _to,
        uint256 _amount
    ) external onlyDAO {
        Vault storage v = vaults[_vaultId];
        require(v.isActive, "Inactive vault");
        require(_amount <= v.balance, "Not enough balance");
        require(_amount <= v.maxSingleSpend, "Too large");

        v.balance -= _amount;

        (bool ok,) = _to.call{value: _amount}("");
        require(ok, "Transfer failed");
    }
}
