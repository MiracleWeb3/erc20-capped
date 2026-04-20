# CappedToken — Capped ERC-20 with Foundry test suite

A production-style Solidity ERC-20 on OpenZeppelin 5.x with:

- Owner-gated minting (`onlyOwner`)
- Immutable `MAX_SUPPLY` cap (cannot be raised after deploy)
- `burn()` / `burnFrom()` via `ERC20Burnable`
- Custom error `MaxSupplyExceeded(attempted, maxSupply)` — cheaper than `require` strings
- Full Foundry test suite — 10 tests, including a fuzz invariant

## Stack

- Solidity `^0.8.24`
- OpenZeppelin Contracts `5.x`
- Foundry (forge, cast, anvil)

## Install

```bash
# one-time Foundry install (on Windows: run in git-bash)
curl -L https://foundry.paradigm.xyz | bash
foundryup

# dependencies are tracked as git submodules — after cloning this repo:
git submodule update --init --recursive
```

## Test

```bash
forge test -vv
```

Expected output: `10 passed; 0 failed`.

## Deploy to Sepolia

```bash
cp .env.example .env
# edit .env, fill PRIVATE_KEY (testnet only!), SEPOLIA_RPC_URL, ETHERSCAN_API_KEY
source .env

forge script script/Deploy.s.sol \
  --rpc-url sepolia \
  --broadcast \
  --verify
```

Etherscan verification is automatic when `--verify` + `ETHERSCAN_API_KEY` are set.

## Design notes

### Why an immutable cap?
Once `MAX_SUPPLY` is set in the constructor, the contract has no
function that can change it — not even the owner. Any holder can
verify this by reading the source on Etherscan. This is a stronger
guarantee than a mutable cap protected by `onlyOwner`.

### Why a custom error instead of `require`?
`revert MaxSupplyExceeded(attempted, maxSupply)` costs ~50 gas
vs ~200+ for a string revert, and the two arguments are available
to front-ends to show a useful message.

### Why `_mint` in the constructor and not in a separate init?
This contract is non-upgradeable. There is no proxy, so the
constructor runs exactly once on deploy and is the safest place
to seed supply.
