// SPDX-License-Identifier: AEL
pragma solidity ^0.8.10;
import "forge-std/Test.sol";

import "../DjedShu.sol";
import "../ShuOracleConverter.sol";
import "../mock/MockShuOracle.sol";
import "./Utilities.sol";

contract DjedShuTest is Test, Utilities {
    MockShuOracle public oracle;
    DjedShu public djed;

    function setUp() public {
        oracle = new MockShuOracle(ORACLE_EXCHANGE_RATE);
        djed = (new DjedShu){value: INITIAL_BALANCE}(
            address(new ShuOracleConverter(address(oracle))),
            SCALING_FACTOR,
            TREASURY,
            INITIAL_TREASURY_FEE,
            TREASURY_REVENUE_TARGET,
            RESERVE_RATIO_MIN,
            RESERVE_RATIO_MAX,
            FEE,
            THRESHOLD_NUMBER_SC,
            RESERVE_COIN_WHOLE_MINIMUM_PRICE,
            RESERVE_COIN_WHOLE_INITIAL_PRICE,
            TX_LIMIT
        );
        vm.deal(account1, 100 ether);
        vm.deal(account2, 100 ether);
    }

    function test_sellBothCoins_onlyReserveCoinsWithPriceSpread() public {
        vm.prank(account2);
        djed.buyReserveCoins{value: 10 ether}(account2, 0, address(0));
        vm.prank(account1);
        djed.buyStableCoins{value: 20 ether}(account1, 0, address(0));

        oracle.increasePrice();
        skip(1 hours); // next trade records 0.6: min price 0.5, max price 0.6

        uint256 amountRC = djed.reserveCoin().balanceOf(account2) / 2;
        vm.prank(account2);
        vm.expectRevert("sellBoth: ratio decreased");
        djed.sellBothCoins(0, amountRC, account2, 0, address(0));
    }
}
