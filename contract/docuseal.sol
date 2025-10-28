// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title DocuSeal Smart Contract
 * @dev A blockchain-based contract to handle digital document sealing and verification.
 */
contract Project {
    struct Document {
        string docHash; // Hash of the document stored off-chain (IPFS, etc.)
        address owner;  // Creator or uploader of the document
        uint256 timestamp; // When it was sealed
    }

    mapping(bytes32 => Document) private documents;
    event DocumentSealed(bytes32 indexed id, address indexed owner, string docHash, uint256 timestamp);
    event OwnershipTransferred(bytes32 indexed id, address indexed oldOwner, address indexed newOwner);

    /**
     * @dev Seal a new document on the blockchain.
     * @param _id Unique identifier (hash of document name or IPFS hash)
     * @param _docHash Off-chain hash of the document content
     */
    function sealDocument(bytes32 _id, string memory _docHash) external {
        require(documents[_id].owner == address(0), "Document already sealed");
        documents[_id] = Document(_docHash, msg.sender, block.timestamp);
        emit DocumentSealed(_id, msg.sender, _docHash, block.timestamp);
    }

    /**
     * @dev Verify if a document exists and return its metadata.
     */
    function verifyDocument(bytes32 _id) external view returns (Document memory) {
        require(documents[_id].owner != address(0), "Document not found");
        return documents[_id];
    }

    /**
     * @dev Transfer document ownership to another address.
     */
    function transferOwnership(bytes32 _id, address _newOwner) external {
        require(documents[_id].owner == msg.sender, "Not document owner");
        address oldOwner = documents[_id].owner;
        documents[_id].owner = _newOwner;
        emit OwnershipTransferred(_id, oldOwner, _newOwner);
    }
}
