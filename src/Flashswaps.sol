//SPDX-License-Identifier:MIT
pragma solidity >=0.8.0 <0.9.0;

import {IUniswapV2Router} from "uniswapv2-solc0.8/contracts/interfaces/IUniswapV2Router.sol";
import {IUniswapV2Pair} from "uniswapv2-solc0.8/contracts/interfaces/IUniswapV2Pair.sol";
import {IUniswapV2Factory} from "uniswapv2-solc0.8/contracts/interfaces/IUniswapV2Factory.sol";
import {IERC20} from "uniswapv2-solc0.8/contracts/interfaces/IERC20.sol";
import {IUniswapV2Callee} from "uniswapv2-solc0.8/contracts/interfaces/IUniswapV2Callee.sol";

contract Flashswaps is IUniswapV2Callee {
    address public immutable I_FACTORY;
    address public immutable I_ROUTER;
    address public pair;

    error thisFucntionCanOnlyBeCalledByPAir();
    error TransactionReverted();

    event FlashswapDone(uint256 indexed amount0, uint256 indexed amount1, address indexed borrower);

    constructor(address factory, address router) {
        I_FACTORY = factory;
        I_ROUTER = router;
    }

    /*
    *@dev we need pre approval of the user so that we can pay  */

    function flashswap(uint256 amount0Out, uint256 amount1Out, address token0, address token1) public {
        pair = IUniswapV2Factory(I_FACTORY).getPair(token0, token1);
        bytes memory data = abi.encode(token0, token1, msg.sender);
        IUniswapV2Pair(pair).swap(amount0Out, amount1Out, address(this), data);
    }

    function uniswapV2Call(address sender, uint256 amount0, uint256 amount1, bytes calldata data) public override {
        if (msg.sender != pair) {
            revert thisFucntionCanOnlyBeCalledByPAir();
        }
        assert(sender == address(this));

        (address token0, address token1, address borrower) = abi.decode(data, (address, address, address));

        if (amount0 > 0) IERC20(token0).transfer(borrower, amount0);

        if (amount1 > 0) IERC20(token1).transfer(borrower, amount1);

        if (amount0 > 0) {
            uint256 fee = ((amount0 * 3) / 997) + 1;
            uint256 totalRepayment0 = amount0 + fee;
            bool success = IERC20(token0).transferFrom(borrower, address(this), totalRepayment0);

            if (!success) {
                revert TransactionReverted();
            }
            IERC20(token0).transfer(pair, totalRepayment0);
        }
        if (amount1 > 0) {
            uint256 fee = ((amount1 * 3) / 997) + 1;
            uint256 totalRepayment1 = amount1 + fee;
            bool success = IERC20(token1).transferFrom(borrower, address(this), totalRepayment1);
            if (!success) {
                revert TransactionReverted();
            }
            IERC20(token1).transfer(pair, totalRepayment1);
        }

        emit FlashswapDone(amount0, amount1, borrower);
    }
}
