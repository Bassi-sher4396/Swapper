//SPDX-License-Identifier:MIT
pragma solidity >=0.8.0 <0.9.0;
import {MasterContract} from "../src/MasterContract.sol";
import {Flashswaps} from "../src/Flashswaps.sol";
import {Zapper} from "../src/Zapper.sol";
import {UniswapV2Factory} from "uniswapv2-solc0.8/contracts/UniswapV2Factory.sol";
import {UniswapV2Router} from "uniswapv2-solc0.8/contracts/UniswapV2Router.sol";
import {Deploy} from "../script/Deploy.s.sol";
import {MockERC20} from "./mocks/ERC20Mock.sol";
import {Test , console} from "forge-std/Test.sol";
import {IERC20} from "uniswapv2-solc0.8/contracts/interfaces/IERC20.sol";
import {IUniswapV2Pair} from "uniswapv2-solc0.8/contracts/interfaces/IUniswapV2Pair.sol";
contract TestContract is Test {
    Deploy deployer;
    MasterContract master;
    Flashswaps flash;
    Zapper zap;
    address public factory;
    address  public router;
    address public tokenA;
    address public tokenB ;
    address user = makeAddr("user");
    uint256 startingBalance = 10000000000000000000000000000000000000000000000000000000000 * 1e18;
    function setUp() external {
        deployer = new Deploy();
(master,flash ,zap, factory, router, tokenA,tokenB) = deployer.run() ;
MockERC20(tokenA)._mint(user, startingBalance);
MockERC20(tokenB)._mint(user, startingBalance);

    }
//     function testRouterInternals() public {
//     console.log("=== Router Internal Check ===");
    
//     address routerFactory = UniswapV2Router(payable(router)).factory();
//     address routerWETH = UniswapV2Router(payable(router)).WETH();
    
//     console.log("Router factory:", routerFactory);
//     console.log("Our factory:", factory);
//     console.log("Factory match:", routerFactory == factory);
//     console.log("Factory code size:", routerFactory.code.length);
    
//     console.log("Router WETH:", routerWETH);
//     console.log("WETH code size:", routerWETH.code.length);
    
//     // Test if WETH works
//     vm.startPrank(user);
//     try MockERC20(routerWETH)._mint(user, 1000 * 1e18) {
//         console.log("WETH mint successful");
//         console.log("WETH balance:", MockERC20(routerWETH).balanceOf(user));
//     } catch {
//         console.log("ERROR: WETH mint failed!");
//     }
//     vm.stopPrank();
// }
// function testStepByStepRouter() public {
//     console.log("=== Step by Step Router Debug ===");
    
//     vm.startPrank(user);
    
//     uint256 amount = 1000000 * 1e18;
    
//     // Step 1: Check approvals
//     MockERC20(tokenA).approve(router, amount);
//     MockERC20(tokenB).approve(router, amount);
//     console.log(" Approvals done");
    
//     // Step 2: Check what the router will do internally
//     address pair = UniswapV2Factory(factory).getPair(tokenA, tokenB);
//     console.log("Existing pair:", pair);
    
//     if (pair == address(0)) {
//         console.log("Pair will be created");
        
//         // Step 3: Manually replicate what router does
//         // First, router calls factory.createPair()
//         pair = UniswapV2Factory(factory).createPair(tokenA, tokenB);
//         console.log("Pair created:", pair);
        
//         // Step 4: Router calculates optimal amounts (since reserves are 0,0 it should use desired amounts)
//         console.log(" Optimal amounts should be desired amounts");
        
//         // Step 5: Router transfers tokens to pair
//         console.log("Before transfer - User tokenA:", MockERC20(tokenA).balanceOf(user));
//         console.log("Before transfer - User tokenB:", MockERC20(tokenB).balanceOf(user));
        
//         // Manually do what router should do
//         MockERC20(tokenA).transfer(pair, amount);
//         MockERC20(tokenB).transfer(pair, amount);
//         console.log("Tokens transferred to pair");
        
//         console.log("After transfer - Pair tokenA:", MockERC20(tokenA).balanceOf(pair));
//         console.log("After transfer - Pair tokenB:", MockERC20(tokenB).balanceOf(pair));
        
//         // Step 6: Call mint on pair
//         uint256 liquidity = IUniswapV2Pair(pair).mint(user);
//         console.log(" Liquidity minted:", liquidity);
        
//         console.log("Manual process completed successfully!");
//     }
    
//     vm.stopPrank();
// }
// //     function testPairDirectly() public {
// //     // First create the pair
// //     address pair = UniswapV2Factory(factory).createPair(tokenA, tokenB);
// //     console.log("Pair created:", pair);
    
// //     vm.startPrank(user);
    
// //     uint256 amount = 1000000 * 1e18;
    
// //     // Transfer tokens directly to pair
// //     MockERC20(tokenA).transfer(pair, amount);
// //     MockERC20(tokenB).transfer(pair, amount);
    
// //     console.log("Tokens transferred to pair");
// //     console.log("Pair tokenA balance:", MockERC20(tokenA).balanceOf(pair));
// //     console.log("Pair tokenB balance:", MockERC20(tokenB).balanceOf(pair));
    
// //     // Call mint directly on pair
// //     try IUniswapV2Pair(pair).mint(user) returns (uint256 liquidity) {
// //         console.log("Direct pair mint succeeded!");
// //         console.log("Liquidity minted:", liquidity);
// //     } catch Error(string memory reason) {
// //         console.log("Direct pair mint failed:", reason);
// //     } catch {
// //         console.log("Direct pair mint failed - no reason");
// //     }
    
// //     vm.stopPrank();
// // }
// //     function testTokenOwnership() public {
// //     console.log("=== Token Ownership Debug ===");
// //     console.log("User address:", user);
// //     console.log("Deploy contract address:", address(deployer));
    
// //     console.log("TokenA balance - User:", MockERC20(tokenA).balanceOf(user));
// //     console.log("TokenA balance - Deployer:", MockERC20(tokenA).balanceOf(address(deployer)));
// //     console.log("TokenA total supply:", MockERC20(tokenA).totalSupply());
    
// //     console.log("TokenB balance - User:", MockERC20(tokenB).balanceOf(user));  
// //     console.log("TokenB balance - Deployer:", MockERC20(tokenB).balanceOf(address(deployer)));
// //     console.log("TokenB total supply:", MockERC20(tokenB).totalSupply());
// // }
//     function testAddLiquidity() public {
// address pair =  UniswapV2Factory(factory).getPair(tokenA,tokenB);    
// uint256 userStartBalance = MockERC20(tokenA).balanceOf(user);
//   uint256 userStart1Balance = MockERC20(tokenB).balanceOf(user);
//   uint256 totalStart = userStartBalance + userStart1Balance ;
// vm.startPrank(user);
// MockERC20(tokenA).approve(address(master),100000000000000000000000000 * 1e18);
// MockERC20(tokenB).approve(address(master),100000000000000000000000000 * 1e18);
//  (uint256 amountA , uint256 amountB)  = master.AddLiquidity(tokenA, tokenB, 100000000000000000000000000 * 1e18, 100000000000000000000000000 * 1e18, 0, 0);
//  vm.stopPrank();
// uint256 totalSupply = IUniswapV2Pair(pair).totalSupply();
// console.log(totalSupply);
// assert(totalSupply > 0);
//    }
// function testRouterOnly() public {
//     console.log("=== Testing Router Directly ===");
    
//     vm.startPrank(user);
    
//     uint256 amount = 100000 * 1e18;
    
//     MockERC20(tokenA).approve(router, amount);
//     MockERC20(tokenB).approve(router, amount);
    
//     console.log("Approvals done, calling router...");
    
//     try UniswapV2Router(payable(router)).addLiquidity( // Add payable cast here
//         tokenA,
//         tokenB, 
//         amount,
//         amount,
//         0,
//         0,
//         user,
//         block.timestamp + 1000
//     ) returns (uint256 amountA, uint256 amountB, uint256 liquidity) {
//         console.log("Router call succeeded!");
//         console.log("AmountA:", amountA);
//         console.log("AmountB:", amountB);
//         console.log("Liquidity:", liquidity);
//     } catch Error(string memory reason) {
//         console.log("Router failed:", reason);
//     } catch {
//         console.log("Router failed with no reason");
//     }
    
//     vm.stopPrank();
// }
// function testDeploymentSanity() public {
//     console.log("=== Deployment Sanity Check ===");
    
//     // Check if contracts deployed successfully
//     console.log("Factory address:", factory);
//     console.log("Router address:", router); 
//     console.log("Factory code size:", factory.code.length);
//     console.log("Router code size:", router.code.length);
    
//     // Check factory settings
//     try UniswapV2Factory(factory).feeToSetter() returns (address feeToSetter) {
//         console.log("Factory feeToSetter:", feeToSetter);
//     } catch {
//         console.log("ERROR: Factory feeToSetter() failed!");
//     }
    
//     // Check router configuration
//     try UniswapV2Router(payable(router)).factory() returns (address routerFactory) {
//         console.log("Router's factory:", routerFactory);
//         console.log("Factory match:", routerFactory == factory);
//     } catch {
//         console.log("ERROR: Router factory() failed!");
//     }
    
//     try UniswapV2Router(payable(router)).WETH() returns (address routerWETH) {
//         console.log("Router's WETH:", routerWETH);
//         console.log("Our WETH:", tokenA); // You're using reth/sheth as tokens
//         console.log("WETH code size:", routerWETH.code.length);
//     } catch {
//         console.log("ERROR: Router WETH() failed!");
//     }
// }
}