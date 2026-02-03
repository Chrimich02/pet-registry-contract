# Pet Registry Smart Contract

Smart contract for managing pet registrations on the Ethereum blockchain. Each pet is identified by a unique chip ID and linked to its owner's wallet address.

Built for a university assignment on blockchain development.

## Features

- Register pets with chip ID, name, species, and age
- Update pet information (only by owner)
- Soft delete to preserve historical data
- Track all pets per user
- Event logging for all actions

## Tech Stack

**Language:** Solidity 0.8.19

**Environment:** Remix IDE, Ethereum VM

## How It Works

Each pet record contains:
- Chip ID (unique identifier)
- Name, species, age
- Owner address
- Registration timestamp
- Active status

Only the owner of a pet can modify or remove it. Removal is a "soft delete" that keeps the data but marks it as inactive.

## Contract Functions

**Main:**
- `registerPet(chipId, name, species, age)` — register new pet
- `updatePetName(chipId, newName)` — update pet name
- `increasePetAge(chipId, years)` — increase pet age
- `removePet(chipId, reason)` — soft delete pet
- `getPetInfo(chipId)` — get pet details

**Helper:**
- `getUserPets(address)` — get all chip IDs for a user
- `getMyPets()` — get caller's pets
- `chipIdExists(chipId)` — check if chip ID exists
- `getPetCount(address)` — count user's pets

## Gas Optimizations

- Mappings instead of arrays for O(1) lookups
- Proper use of storage vs memory
- Soft delete pattern to avoid expensive deletions

## Running It

1. Open [Remix IDE](https://remix.ethereum.org)
2. Create new file and paste the contract code
3. Compile with Solidity 0.8.19
4. Deploy to Remix VM
5. Interact with the contract functions

---

University of Piraeus | Blockchain Assignment
