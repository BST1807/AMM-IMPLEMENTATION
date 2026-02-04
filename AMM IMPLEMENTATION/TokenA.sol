//in this i had some doubt regarding tranfer from function, check that later, understood the
// thing was i was assuming that only pool contract will call tranferfrom function and since
//tokens have to sent to pool contract so i was hardcoding to with msg.sender, but that's
// not the right approach, incase of router it will call transferfrom function but tokens
// need to be sent to pool contract
pragma solidity ^0.8.18;

contract TokenA{
uint public totalSupply;


//ALLOW USER TO HOLD BALANCE
mapping(address user => uint balance)  private userBalances;

//approve pool contract to use tokens 
 mapping(address => mapping(address => uint256)) private allowances;
 constructor(uint initialSupply){
    totalSupply= initialSupply;
    userBalances[msg.sender]= initialSupply;
}
 function approve(address spender, uint256 amount) public returns(bool){
    allowances[msg.sender][spender] = amount;
    return true;
 }

//function to see the balance
function balanceOf(address user) public view returns(uint){
    return userBalances[user];
}
// function see the allowance
function allowedbalance(address owner, address spender) public view returns(uint256){
     return allowances[owner][spender];
}
//function allowing pool to fetch token so that it can work with tokens that it does not hold
function TransferFrom(address from, address to, uint amount) public{

require(allowances[from][msg.sender]>=amount,"pool is not allowed to fetch this amount");
require(userBalances[from]>=amount);
require(to != address(0), "invalid recipient");
allowances[from][msg.sender]-=amount;
userBalances[from]-=amount;
userBalances[to]+=amount;
}


//function allowing pool to send tokens that it holds to user
function Transfer(address to, uint amount) public{
//who calls it-pool contract=> msg.sender=pool contract
//arguments- to, amount
require(userBalances[msg.sender]>=amount, "Not enough balance");
require(to!=address(0), "Invalid address");
userBalances[msg.sender]-=amount;
userBalances[to]+=amount;
}

}
