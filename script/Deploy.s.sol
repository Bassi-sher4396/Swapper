//SPDX-License-Identifier:MIT
import {MasterContract} from "../src/MasterContract.sol";
import {Flashswaps} from "../src/Flashswaps.sol";
import {Zapper} from "../src/Zapper.sol";
import {UniswapV2Factory} from "uniswapv2-solc0.8/contracts/UniswapV2Factory.sol";
import {UniswapV2Router} from "uniswapv2-solc0.8/contracts/UniswapV2Router.sol";
import {Script} from "forge-std/Script.sol";
import {IERC20} from "uniswapv2-solc0.8/contracts/interfaces/IERC20.sol";
import {MockERC20} from "../test/mocks/ERC20Mock.sol";

contract Deploy is Script {
    function run()
        external
        returns (MasterContract, Flashswaps, Zapper, address _Factory, address _Router, address _reth , address _sheth)
    {
        UniswapV2Router router;
        UniswapV2Factory factory;
        IERC20 weth;
        IERC20 sheth;
        IERC20 reth;
        vm.startBroadcast();
        weth = new MockERC20("WETH","_WETH",0);
         sheth = new MockERC20("SHETH","_SHETH",0);
         reth = new MockERC20("RETH","_RHETH",0);
        factory = new UniswapV2Factory(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        router = new UniswapV2Router(address(factory), address(weth));
        MasterContract master = new MasterContract(address(factory), address(router));
        Flashswaps flash = new Flashswaps(address(factory), address(router));
        Zapper zap = new Zapper(address(factory), address(router));
        vm.stopBroadcast();
        return (master, flash, zap, address(factory), address(router),address(reth),address(sheth));
    }
}
