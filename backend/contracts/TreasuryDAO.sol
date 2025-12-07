// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IGovernanceToken {
    function balanceOf(address account) external view returns (uint256);
}

interface ITreasury {
    function transferFromVault(uint256 vaultId, address payable to, uint256 amount) external;
}

contract TreasuryDAO {

    IGovernanceToken public token;
    ITreasury public treasury;

    uint256 public proposalCount;

    struct Proposal {
        string description;
        uint256 vaultId;
        address payable recipient;
        uint256 amount;
        uint256 yesVotes;
        uint256 noVotes;
        uint256 deadline;
        bool executed;
    }

    mapping(uint256 => Proposal) public proposals;
    mapping(uint256 => mapping(address => bool)) public voted;

    uint256 public minTokensToPropose;
    uint256 public votingPeriod;

    constructor(
        address _token,
        address _treasury,
        uint256 _minTokensToPropose,
        uint256 _votingPeriod
    ) {
        token = IGovernanceToken(_token);
        treasury = ITreasury(_treasury);
        minTokensToPropose = _minTokensToPropose;
        votingPeriod = _votingPeriod;
    }

    function createProposal(
        string calldata _description,
        uint256 _vaultId,
        address payable _recipient,
        uint256 _amount
    ) external returns (uint256) {
        require(token.balanceOf(msg.sender) >= minTokensToPropose, "Not enough tokens");

        uint256 id = proposalCount;

        proposals[id] = Proposal({
            description: _description,
            vaultId: _vaultId,
            recipient: _recipient,
            amount: _amount,
            yesVotes: 0,
            noVotes: 0,
            deadline: block.timestamp + votingPeriod,
            executed: false
        });

        proposalCount++;
        return id;
    }

    function vote(uint256 _id, bool support) external {
        Proposal storage p = proposals[_id];

        require(block.timestamp < p.deadline, "Voting ended");
        require(!voted[_id][msg.sender], "Already voted");

        uint256 weight = token.balanceOf(msg.sender);

        require(weight > 0, "No tokens");

        voted[_id][msg.sender] = true;

        if (support) p.yesVotes += weight;
        else p.noVotes += weight;
    }

    function execute(uint256 _id) external {
        Proposal storage p = proposals[_id];

        require(!p.executed, "Already executed");
        require(block.timestamp >= p.deadline, "Voting not ended");
        require(p.yesVotes > p.noVotes, "Proposal failed");

        p.executed = true;
        treasury.transferFromVault(p.vaultId, p.recipient, p.amount);
    }
}
