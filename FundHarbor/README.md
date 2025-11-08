# FundHarbor Smart Contract

## Overview

FundHarbor is a Clarity smart contract for the Stacks blockchain that provides secure digital asset management through a maritime-themed interface. Users can create personal "harbors" to safely dock (deposit) and sail (withdraw) STX tokens while maintaining detailed transaction histories.

## Features

- **Personal Harbor Creation**: Each user can commission their own harbor with custom designation and charter
- **Asset Management**: Securely deposit and withdraw STX tokens
- **Transaction Tracking**: Complete history of deposits, withdrawals, and balances
- **Administrative Controls**: Emergency pause functionality for security
- **Registry System**: Optional metadata storage for harbor identification

## Contract Constants

| Constant | Value | Description |
|----------|-------|-------------|
| `harbor-captain` | `tx-sender` | Contract deployer with admin privileges |
| `err-captain-only` | `u100` | Only captain can perform this action |
| `err-insufficient-cargo` | `u101` | Insufficient balance for withdrawal |
| `err-invalid-payload` | `u102` | Invalid amount (must be > 0) |
| `err-harbor-unavailable` | `u103` | Harbor not commissioned |
| `err-voyage-failed` | `u104` | Transaction failed |
| `err-harbor-occupied` | `u105` | Harbor already exists for this address |
| `err-restricted` | `u106` | Operations are currently halted |

## Data Structures

### Harbor Map
Stores the core financial data for each user:
- `cargo`: Current balance (in microSTX)
- `total-docked`: Lifetime deposits
- `total-sailed`: Lifetime withdrawals
- `commissioned-at`: Block height when harbor was created
- `last-voyage`: Block height of last transaction

### Harbor Registry Map
Stores optional metadata for each harbor:
- `designation`: Name or identifier (max 50 characters)
- `charter`: Description or purpose (max 200 characters)

## Public Functions

### User Functions

#### `commission-harbor`
Create a new harbor for your address.

**Parameters:**
- `designation` (string-ascii 50): Name for your harbor
- `charter` (string-ascii 200): Description or purpose

**Returns:** `(ok true)` on success

**Example:**
```clarity
(contract-call? .fundharbor commission-harbor "My Savings Harbor" "Long-term STX storage")
```

**Requirements:**
- Harbor operations must not be halted
- Caller must not already have a commissioned harbor

---

#### `dock-cargo`
Deposit STX tokens into your harbor.

**Parameters:**
- `payload` (uint): Amount to deposit in microSTX (1 STX = 1,000,000 microSTX)

**Returns:** `(ok payload)` with the deposited amount

**Example:**
```clarity
;; Deposit 10 STX (10,000,000 microSTX)
(contract-call? .fundharbor dock-cargo u10000000)
```

**Requirements:**
- Harbor must be commissioned
- Amount must be greater than 0
- Caller must have sufficient STX balance
- Harbor operations must not be halted

---

#### `sail-cargo`
Withdraw STX tokens from your harbor.

**Parameters:**
- `payload` (uint): Amount to withdraw in microSTX

**Returns:** `(ok payload)` with the withdrawn amount

**Example:**
```clarity
;; Withdraw 5 STX (5,000,000 microSTX)
(contract-call? .fundharbor sail-cargo u5000000)
```

**Requirements:**
- Harbor must be commissioned
- Amount must be greater than 0
- Harbor must have sufficient cargo (balance)
- Harbor operations must not be halted

---

#### `revise-harbor-registry`
Update your harbor's designation and charter.

**Parameters:**
- `designation` (string-ascii 50): New name
- `charter` (string-ascii 200): New description

**Returns:** `(ok true)` on success

**Example:**
```clarity
(contract-call? .fundharbor revise-harbor-registry "Updated Name" "New purpose")
```

### Administrative Functions

#### `toggle-harbor-operations`
Enable or disable all harbor operations (emergency pause).

**Authorization:** Harbor captain only

**Returns:** `(ok bool)` with the new status

**Example:**
```clarity
(contract-call? .fundharbor toggle-harbor-operations)
```

---

#### `captain-directive`
Transfer STX from contract to specified address (admin withdrawal).

**Authorization:** Harbor captain only

**Parameters:**
- `payload` (uint): Amount to transfer in microSTX
- `port` (principal): Destination address

**Returns:** `(ok payload)` with the transferred amount

**Example:**
```clarity
(contract-call? .fundharbor captain-directive u1000000 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Read-Only Functions

### `inspect-harbor`
Get complete harbor information for an address.

**Parameters:**
- `navigator` (principal): Address to inspect

**Returns:** Harbor data or `none`

---

### `check-harbor-cargo`
Get the current balance of a harbor.

**Parameters:**
- `navigator` (principal): Address to check

**Returns:** `(ok uint)` with balance or error

---

### `view-harbor-registry`
Get the registry information for a harbor.

**Parameters:**
- `navigator` (principal): Address to check

**Returns:** Registry data or `none`

---

### `count-registered-harbors`
Get the total number of commissioned harbors.

**Returns:** `(ok uint)` with count

---

### `total-aggregate-docked`
Get the total amount ever deposited across all harbors.

**Returns:** `(ok uint)` with total

---

### `check-operations-status`
Check if harbor operations are currently halted.

**Returns:** `(ok bool)` - `true` if halted, `false` if active

---

### `identify-harbor-captain`
Get the address of the harbor captain (contract deployer).

**Returns:** `(ok principal)` with captain address

## Usage Example

```clarity
;; 1. Commission a new harbor
(contract-call? .fundharbor commission-harbor "Trading Harbor" "For active trading")

;; 2. Deposit 100 STX
(contract-call? .fundharbor dock-cargo u100000000)

;; 3. Check your balance
(contract-call? .fundharbor check-harbor-cargo tx-sender)

;; 4. Withdraw 50 STX
(contract-call? .fundharbor sail-cargo u50000000)

;; 5. View your complete harbor info
(contract-call? .fundharbor inspect-harbor tx-sender)

;; 6. Update your harbor details
(contract-call? .fundharbor revise-harbor-registry "Savings Harbor" "Long-term storage")
```

## Security Considerations

1. **Single Harbor Per Address**: Each principal can only commission one harbor
2. **Emergency Pause**: The captain can halt all operations if needed
3. **No Direct Transfers**: Users cannot transfer harbors or cargo between addresses
4. **Balance Checks**: Withdrawals are automatically validated against available cargo
5. **Admin Privileges**: Only the deployer (harbor captain) has administrative access

## STX Amount Conversions

- 1 STX = 1,000,000 microSTX
- 0.1 STX = 100,000 microSTX
- 0.01 STX = 10,000 microSTX
- 0.001 STX = 1,000 microSTX

## Error Handling

The contract uses descriptive error codes to indicate failure reasons:
- Check return values for `(ok ...)` or `(err ...)`
- Use `unwrap!` or `try!` to handle errors in calling code
- All errors are defined as constants at the top of the contract