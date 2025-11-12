# Botanical Specimens

**A horticultural collection NFT system on the Stacks blockchain**

## Overview

Botanical Specimens is a nature-themed NFT smart contract that enables users to cultivate, collect, and trade rare botanical specimens. Each specimen is a unique, non-fungible token representing rare plants, flowers, and flora from diverse habitats and biomes across the digital garden.

## Key Features

### 🌱 Specimen Cultivation
- **Botanist Cultivation**: Master botanist can cultivate specimens for any recipient
- **Public Cultivation**: Certified horticulturists can cultivate their own specimens
- **Propagation Mode**: Batch cultivate up to 10 specimens in a single propagation cycle

### 🌺 Specimen Properties
Each rare specimen contains:
- **Taxonomy**: Scientific classification and species name
- **Habitat**: The natural environment where it grows
- **Biome**: The ecological region or climate zone
- **Characteristics**: Unique traits, colors, and growth patterns

### 🛡️ Protection Features
- **Specimen Rootlock**: Protect specimens from unauthorized grafting (transfer)
- **Caretaker System**: Delegate specimen management to trusted gardeners
- **Grafting Permissions**: Grant blanket permissions to cultivation partners

### 💐 Botanical Marketplace
- List specimens for exchange with custom pricing
- 5% harvest fee on all transactions (configurable up to 20%)
- Automatic payment distribution to seed bank and cultivators
- Delist specimens at any time

### 🌸 Advanced Functions
- **Graft Specimens**: Transfer ownership between cultivators
- **Safe Graft**: Include cultivation notes for transaction records
- **Compost Specimens**: Permanently return specimens to the soil
- **Rootlock Management**: Enable/disable specimen protection

## Smart Contract Functions

### For Specimen Cultivators

```clarity
;; Cultivate your own specimen (requires certified horticulturist status or zero seed cost)
(public-cultivate-specimen taxonomy habitat biome characteristics)

;; Graft a specimen to another cultivator
(graft-specimen specimen-id sender recipient)

;; List specimen on the marketplace
(list-specimen-for-exchange specimen-id price)

;; Acquire a specimen from the marketplace
(acquire-specimen specimen-id)

;; Activate rootlock protection
(activate-rootlock specimen-id)

;; Compost a specimen
(compost-specimen specimen-id)
```

### For Master Botanist

```clarity
;; Cultivate specimen for any recipient
(cultivate-specimen recipient taxonomy habitat biome characteristics)

;; Cultivate multiple specimens (propagation)
(propagate-specimens recipient count base-taxonomy habitat biome)

;; Manage certified horticulturists
(add-certified-horticulturist user)
(batch-add-certified-horticulturists users)

;; Set seed cost for cultivation
(set-seed-cost new-cost)

;; Configure harvest fee
(set-harvest-fee new-fee)

;; Garden controls
(close-garden)
(open-garden)
```

### Read-Only Functions

```clarity
;; Get specimen information
(get-specimen-records specimen-id)
(get-specimen-cultivator specimen-id)
(get-specimen-market-value specimen-id)

;; Check collections and status
(specimen-balance-of cultivator)
(total-specimens-cultivated)
(is-specimen-rootlock-active specimen-id)

;; Get system configuration
(get-greenhouse-capacity)
(get-seed-cost)
(get-harvest-info)
```

## Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u100 | err-botanist-only | Action restricted to master botanist |
| u101 | err-not-specimen-cultivator | User doesn't cultivate the specimen |
| u102 | err-specimen-not-cultivated | Specimen doesn't exist |
| u103 | err-conservatory-sealed | Conservatory metadata is permanently locked |
| u104 | err-greenhouse-capacity-exceeded | Maximum specimens cultivated |
| u105 | err-propagation-limit-exceeded | Too many specimens in propagation |
| u106 | err-garden-dormant | Garden is closed (system offline) |
| u107 | err-invalid-harvest-fee | Harvest fee exceeds maximum |
| u108 | err-specimen-cultivated | Specimen already exists |
| u109 | err-insufficient-seeds | Not enough STX for cultivation |
| u110 | err-grafting-forbidden | Specimen rootlock is active |

## Configuration

### Default Settings
- **Greenhouse Capacity**: 10,000 specimens
- **Harvest Fee**: 5% (500 basis points)
- **Seed Cost**: 0 microSTX (free cultivation)
- **Garden**: Active
- **Conservatory**: Unsealed (metadata can be updated)

### Harvest System
The contract implements a marketplace harvest system:
- Default: 5% of exchange price
- Configurable: 0% to 20%
- Distributed to seed bank
- Remaining amount sent to specimen cultivator

## Security Considerations

1. **Rootlock Protection**: Specimens with active rootlocks cannot be grafted or composted
2. **Garden Control**: Botanist can close all operations
3. **Conservatory Sealing**: Metadata can be permanently locked
4. **Caretaker System**: Delegate management without transferring ownership
5. **Emergency Withdrawal**: Botanist can extract contract balance

## Horticultural Terminology

- **Cultivation**: Growing new specimens (minting)
- **Grafting**: Transferring specimens between cultivators
- **Composting**: Permanently returning specimens to the soil (burning)
- **Taxonomy**: Scientific classification of the specimen
- **Habitat**: Natural growing environment
- **Biome**: Ecological climate zone
- **Certified Horticulturist**: Authorized user who can cultivate specimens
- **Caretaker**: Delegated manager of specific specimens
- **Collection**: Total count of specimens cultivated
- **Propagation**: Batch cultivation process
- **Rootlock**: Protection mechanism preventing transfers

## Use Cases

- **Digital Plant Collection**: Collect rare and exotic plant-themed NFTs
- **Gardening Games**: Use specimens as in-game plants and seeds
- **Eco-Tokens**: Represent real-world conservation efforts
- **Botanical Education**: Educational content about plant species
- **Virtual Herbarium**: Digital museum of botanical specimens
- **Sustainability Badges**: Achievement tokens for environmental actions
- **Flower Arrangements**: Combine specimens into bouquets

## Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Development

Built with Clarity smart contract language for the Stacks blockchain.

### Requirements
- Stacks blockchain node
- Clarity CLI
- Clarinet for testing

### Testing
```bash
clarinet test
clarinet check
```

## Cultivation Workflow

### Growing Process
1. Acquire seeds (if required)
2. Record taxonomy classification
3. Identify natural habitat
4. Determine biome region
5. Document characteristics
6. Mint specimen NFT

### Grafting Process
1. Verify cultivator authorization
2. Check rootlock status
3. Update collection records
4. Transfer specimen ownership

### Exchange Process
1. List specimen with value
2. Calculate harvest fee
3. Process payments
4. Complete grafting

## Botanical Knowledge

Botanical Specimens incorporates real horticultural concepts:
- **Taxonomy**: Linnean classification system
- **Grafting**: Plant propagation technique
- **Propagation**: Creating new plants from existing ones
- **Habitat**: Natural growing conditions
- **Biomes**: Rainforest, desert, tundra, grassland, etc.
- **Rootlock**: Root systems that anchor plants
- **Composting**: Natural decomposition cycle
- **Seed Bank**: Repository of genetic diversity

## Example Specimens

- **Orchidaceae luminosa** - Bioluminescent orchid from tropical rainforest
- **Cactus crystallinus** - Crystal-forming desert cactus
- **Fern temporalis** - Time-sensitive fern from misty mountains
- **Rosa digitalis** - Digital rose from cyber gardens
- **Lotus celestialis** - Celestial lotus from sacred ponds
