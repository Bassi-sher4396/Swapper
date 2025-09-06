//SPDX-License-Identifier:MIT
pragma solidity >=0.8.0 <0.9.0;

import {IUniswapV2Router} from "uniswapv2-solc0.8/contracts/interfaces/IUniswapV2Router.sol";
import {IUniswapV2Pair} from "uniswapv2-solc0.8/contracts/interfaces/IUniswapV2Pair.sol";
import {IUniswapV2Factory} from "uniswapv2-solc0.8/contracts/interfaces/IUniswapV2Factory.sol";
import {IERC20} from "uniswapv2-solc0.8/contracts/interfaces/IERC20.sol";

contract MasterContract {
    address public immutable I_FACTORY;
    address public immutable I_ROUTER;
    address[] public LPs;
    mapping(address => uint256) public liquidityOwnedByLP;

    event LiquidityAdded(uint256 indexed amountA, uint256 indexed amountB, address indexed sender);
    event LiquidityRemoved(uint256 indexed amountA, uint256 indexed amountB, address indexed borrower);
    event TokenSwapped(uint256 indexed amountA, uint256 indexed amountB, address indexed swapper);

    error tokenNotReceived();
    error NotsubmittedenoughLiquidity();

    constructor(address factory, address router) {
        I_FACTORY = factory;
        I_ROUTER = router;
    }
    /*
    here also pre approvals required
    */

    function AddLiquidity(
        address tokenA,
        address tokenB,
        uint256 amountADesired,
        uint256 amountBDesired,
        uint256 amountAMin,
        uint256 amountBMin
    ) public returns(uint256 ,uint256){
        bool success1 = IERC20(tokenA).transferFrom(msg.sender, address(this), amountADesired);
        if (success1 != true) {
            revert tokenNotReceived();
        }
        IERC20(tokenA).approve(I_ROUTER, amountADesired);

        bool success2 = IERC20(tokenB).transferFrom(msg.sender, address(this), amountBDesired);
        if (success2 != true) {
            revert tokenNotReceived();
        }
        IERC20(tokenB).approve(I_ROUTER, amountBDesired);
        LPs.push(msg.sender);
        (uint256 amountA, uint256 amountB, uint256 liquidity) = IUniswapV2Router(I_ROUTER).addLiquidity(
            tokenA, tokenB, amountADesired, amountBDesired, amountAMin, amountBMin, msg.sender, block.timestamp + 1
        );
        liquidityOwnedByLP[msg.sender] += liquidity;
        emit LiquidityAdded(amountA, amountB, msg.sender);
        return(amountA,amountB);
    }

    function RemoveLiquidity(
        address tokenA,
        address tokenB,
        uint256 liquidity,
        uint256 amountAMin,
        uint256 amountBMin,
        uint256 deadline
    ) public {
        address pair = IUniswapV2Factory(I_FACTORY).getPair(tokenA, tokenB);
        if (liquidityOwnedByLP[msg.sender] < liquidity) {
            revert NotsubmittedenoughLiquidity();
        }

        bool success = IUniswapV2Pair(pair).transferFrom(msg.sender, address(this), liquidity);
        if (!success) {
            revert tokenNotReceived();
        }
        IUniswapV2Pair(pair).approve(I_ROUTER, liquidity);
        liquidityOwnedByLP[msg.sender] -= liquidity;
        (uint256 amountA, uint256 amountB) = IUniswapV2Router(I_ROUTER).removeLiquidity(
            tokenA, tokenB, liquidity, amountAMin, amountBMin, msg.sender, deadline
        );
        emit LiquidityRemoved(amountA, amountB, msg.sender);
    }

    function SwapExactTokensForTokens(
        uint256 amountIn,
        uint256 amountOutMin,
        address tokenIn,
        address tokenOut,
        uint256 deadline
    ) public {
        bool success = IERC20(tokenIn).transferFrom(msg.sender, address(this), amountIn);
        if (!success) {
            revert tokenNotReceived();
        }
        IERC20(tokenIn).approve(I_ROUTER, amountIn);
        address[] memory path = new address[](2);
        path[0] = tokenIn;
        path[1] = tokenOut;
        uint256[] memory amounts =
            IUniswapV2Router(I_ROUTER).swapExactTokensForTokens(amountIn, amountOutMin, path, msg.sender, deadline);
        emit TokenSwapped(amounts[0], amounts[1], msg.sender);
    }
}
