//SPDX-License-Identifier:MIT
pragma solidity >=0.8.0 <0.9.0;

import {IUniswapV2Router} from "uniswapv2-solc0.8/contracts/interfaces/IUniswapV2Router.sol";
import {IUniswapV2Factory} from "uniswapv2-solc0.8/contracts/interfaces/IUniswapV2Factory.sol";
import {IERC20} from "uniswapv2-solc0.8/contracts/interfaces/IERC20.sol";

contract Zapper {
    address public immutable I_FACTORY;
    address public immutable I_ROUTER;

    address public pair;

    error notEnoughMoneySent();
    error lowBalance();

    event ZappedIn(address indexed tokenA, address indexed tokenB, uint256 indexed liquidity);

    mapping(address => uint256) public liquidityByZap;

    constructor(address factory, address router) {
        I_FACTORY = factory;
        I_ROUTER = router;
    }
    /*
    @dev wee need approval before zapping   
    */

    function zapIn(uint256 amountIn, address tokenIn, address tokenB, uint256 deadline) public {
        pair = IUniswapV2Factory(I_FACTORY).getPair(tokenIn, tokenB);
        bool success = IERC20(tokenIn).transferFrom(msg.sender, address(this), amountIn);
        if (!success) {
            revert notEnoughMoneySent();
        }
        uint256 amountHalf = amountIn / 2;
        address[] memory path = new address[](2);
        path[0] = tokenIn;
        path[1] = tokenB;
        IERC20(tokenIn).approve(I_ROUTER, amountHalf);
        uint256[] memory amounts = IUniswapV2Router(I_ROUTER).getAmountsOut(amountHalf, path);
        uint256 amountMin = (amounts[1] * 95) / 100; // controlling the slippage upto 5 percent
        IUniswapV2Router(I_ROUTER).swapExactTokensForTokens(amountHalf, amountMin, path, address(this), deadline);
        if (IERC20(tokenB).balanceOf(address(this)) < amountMin) {
            revert lowBalance();
        }
        uint256 liquidity;
        IERC20(tokenIn).approve(I_ROUTER, IERC20(tokenIn).balanceOf(address(this)));
        IERC20(tokenB).approve(I_ROUTER, IERC20(tokenB).balanceOf(address(this)));
        (,, liquidity) = IUniswapV2Router(I_ROUTER).addLiquidity(
            tokenIn, tokenB, amountHalf, IERC20(tokenB).balanceOf(address(this)), 0, 0, msg.sender, deadline
        );
        liquidityByZap[msg.sender] += liquidity;
        emit ZappedIn(tokenIn, tokenB, liquidity);
    }
}
