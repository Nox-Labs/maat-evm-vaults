// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.22;

import {MaatVaultV1} from "../../src/core/MaatVaultV1.sol";
import {MaatAddressProviderV1} from
    "../../src/periphery/MaatAddressProviderV1.sol";
import {MaatOracleGlobalPPS} from "../../src/periphery/MaatOracleGlobalPPS.sol";
import {LiFiExecutorProxy} from "../../src/periphery/LiFiExecutorProxy.sol";
import {MaatSharesBridge} from "../../src/periphery/MaatSharesBridge.sol";

import {Create3Deployer} from
    "@maat-finance/management-v1/script/Create3Deployer.sol";

import {CREATE3Factory} from
    "@layerzerolabs/create3-factory/contracts/CREATE3Factory.sol";

import {TransparentUpgradeableProxy} from
    "@openzeppelin/contracts/proxy/transparent/TransparentUpgradeableProxy.sol";

abstract contract DeployCore {
    function _deploy_MaatVault(
        address _create3Factory,
        address _owner,
        address _assetAddress,
        uint256 _minAmount,
        address _addressProvider,
        address _commander,
        address _watcher,
        uint32 _chainEid,
        string memory _forSalt
    ) internal returns (MaatVaultV1 maatVault) {
        bytes memory params = abi.encode(
            _owner,
            _assetAddress,
            _minAmount,
            _addressProvider,
            _commander,
            _watcher,
            _chainEid
        );

        address addr = Create3Deployer.create3Deploy(
            _create3Factory, type(MaatVaultV1).creationCode, params, _forSalt
        );

        maatVault = MaatVaultV1(payable(addr));
    }

    function _deploy_MaatAddressProviderV1(
        address _create3Factory,
        address _proxyAdmin,
        address _providerAdmin,
        string memory _forSalt
    ) internal returns (MaatAddressProviderV1 addressProvider) {
        CREATE3Factory factory = CREATE3Factory(_create3Factory);

        MaatAddressProviderV1 implementation = new MaatAddressProviderV1();

        bytes32 salt = keccak256(abi.encodePacked(_forSalt));
        bytes memory _deployedCode =
            type(TransparentUpgradeableProxy).creationCode;

        bytes memory params = abi.encode(
            implementation,
            _proxyAdmin,
            abi.encodeWithSignature("initialize(address)", _providerAdmin)
        );

        bytes memory creationCode = abi.encodePacked(_deployedCode, params);

        address addr = factory.deploy(salt, creationCode);

        addressProvider = MaatAddressProviderV1(addr);
    }

    function _deploy_MaatOracleGlobalPPS(
        address _create3Factory,
        address _admin,
        uint256 _delta,
        address _addressProvider,
        string memory _forSalt
    ) internal returns (MaatOracleGlobalPPS oracle) {
        bytes memory params = abi.encode(_admin, _delta, _addressProvider);

        address addr = Create3Deployer.create3Deploy(
            _create3Factory,
            type(MaatOracleGlobalPPS).creationCode,
            params,
            _forSalt
        );

        oracle = MaatOracleGlobalPPS(addr);
    }

    function _deploy_MaatSharesBridge(
        address _create3Factory,
        address _addressProvider,
        address _endpoint,
        address _delegate,
        string memory _forSalt
    ) internal returns (MaatSharesBridge sharesBridge) {
        bytes memory params = abi.encode(_addressProvider, _endpoint, _delegate);

        address addr = Create3Deployer.create3Deploy(
            _create3Factory,
            type(MaatSharesBridge).creationCode,
            params,
            _forSalt
        );

        sharesBridge = MaatSharesBridge(addr);
    }

    function _deploy_LiFiExecutorProxy(
        address _create3Factory,
        address _addressProvider,
        address _executor,
        address _owner,
        string memory _forSalt
    ) internal returns (LiFiExecutorProxy proxy) {
        bytes memory params = abi.encode(_owner, _executor, _addressProvider);

        address addr = Create3Deployer.create3Deploy(
            _create3Factory,
            type(LiFiExecutorProxy).creationCode,
            params,
            _forSalt
        );

        proxy = LiFiExecutorProxy(addr);
    }

    function _setup_MaatVault(MaatVaultV1 vault, address[] memory strategists)
        internal
    {
        for (uint256 i = 0; i < strategists.length; i++) {
            vault.addStrategy(strategists[i]);
        }
    }
}
