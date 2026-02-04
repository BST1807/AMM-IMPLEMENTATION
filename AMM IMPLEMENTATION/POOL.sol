pragma solidity ^0.8.18;
// create interface type that token addresses will follow
interface IERC20{
    function TransferFrom(address sender, address recipient, uint amount) external ;
    function Transfer(address recipient, uint amount) external ;
    function balanceOf(address user) external view returns(uint) ;
}

contract Pool{
// constructor giving addresses of tokens
IERC20 public tokenA;
IERC20 public tokenB;
//store amount to tokens
uint public reserveA;
uint public reserveB;

constructor(address _tokenA, address _tokenB){
    tokenA = IERC20(_tokenA);
    tokenB = IERC20(_tokenB);   
    reserveA=0;
    reserveB=0;
}
//add liquidity function,user calls this, pool uses TransferFrom function, arguments- tokennames
//will have two cases addressing first addition and later one's.For simplicit i am implementing
//that user will enter the amount such that 2a=b;
function addLiquidity(uint amounta, uint amountb) public {
    if (reserveA == 0 && reserveB == 0) {
        tokenA.TransferFrom(msg.sender, address(this), amounta);
        tokenB.TransferFrom(msg.sender, address(this), amountb);

        reserveA = amounta;
        reserveB = amountb;
    } else {
        require(amounta * reserveB == amountb * reserveA, "wrong ratio");

        tokenA.TransferFrom(msg.sender, address(this), amounta);
        tokenB.TransferFrom(msg.sender, address(this), amountb);

        reserveA += amounta;
        reserveB += amountb;
    }
}


//swap function, arguments-one of the token,user calls this
function swap(IERC20 tokenIn, uint amountIn) public {
    require(amountIn > 0, "invalid amount");

    if (address(tokenIn) == address(tokenA)) {
        // pull tokenA
        tokenA.TransferFrom(msg.sender, address(this), amountIn);

        uint amountOut = (amountIn * reserveB) / (reserveA + amountIn);
        require(amountOut <= reserveB, "insufficient liquidity");

        // update reserves
        reserveA += amountIn;
        reserveB -= amountOut;

        // send tokenB
        tokenB.Transfer(msg.sender, amountOut);
    } else if (address(tokenIn) == address(tokenB)) {
        tokenB.TransferFrom(msg.sender, address(this), amountIn);

        uint amountOut = (amountIn * reserveA) / (reserveB + amountIn);
        require(amountOut <= reserveA, "insufficient liquidity");

        reserveB += amountIn;
        reserveA -= amountOut;

        tokenA.Transfer(msg.sender, amountOut);
    } else {
        revert("invalid token");
    }
}


}




