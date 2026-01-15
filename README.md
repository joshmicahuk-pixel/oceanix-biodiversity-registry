A blockchain-based smart contract system for marine life protection and biodiversity tracking built on Stacks using Clarity.

## Overview

The Oceanix Biodiversity Registry is a decentralized platform designed to protect and monitor marine biodiversity. This system enables researchers, conservationists, and organizations to register marine species, track their protection status, report sightings, and manage conservation efforts through transparent blockchain technology.

## Core Features

### 🐠 Species Registration
- Register new marine species with detailed taxonomic information
- Store species characteristics, habitat information, and conservation status
- Assign unique species IDs for tracking and reference

### 🛡️ Protection Status Management
- Set and update conservation status (Vulnerable, Endangered, Critical, etc.)
- Track protection level changes over time
- Maintain historical records of status updates

### 📍 Sighting Reports
- Log marine life sightings with location and timestamp data
- Associate sightings with registered species
- Build comprehensive distribution and population data

### 🏛️ Authority Management
- Role-based access control for researchers and conservation authorities
- Secure species registration and status updates
- Transparent governance for data integrity

### 📊 Data Analytics
- Query species information and sighting data
- Generate conservation reports and statistics
- Track biodiversity trends and patterns

## Technical Implementation

### Smart Contract Architecture
- **Language**: Clarity (Stacks blockchain)
- **Pattern**: Single contract design with comprehensive functionality
- **Security**: Built-in access controls and data validation

### Core Data Structures
- **Species Registry**: Complete taxonomic and ecological information
- **Protection Status**: Conservation levels and update history
- **Sighting Reports**: Location-based observation data
- **Authority Registry**: Researcher and organization permissions

## Getting Started

### Prerequisites
- [Clarinet CLI](https://docs.hiro.so/clarinet) installed
- Node.js (v16 or higher)
- Basic understanding of Clarity smart contracts

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd oceanix-biodiversity-registry
```

2. Install dependencies:
```bash
npm install
```

3. Check contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

### Development

1. Add new contract features:
```bash
clarinet contract new <contract-name>
```

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Interactive console:
```bash
clarinet console
```

## Contract Functions

### Public Functions
- `register-species`: Add new marine species to the registry
- `update-protection-status`: Modify species conservation status
- `report-sighting`: Log marine life observations
- `add-researcher`: Grant researcher permissions
- `remove-researcher`: Revoke researcher access

### Read-Only Functions
- `get-species-info`: Retrieve species details
- `get-protection-status`: Check current conservation status
- `get-sighting-count`: Count observations for a species
- `get-total-species`: Get total registered species count
- `is-researcher`: Verify researcher permissions

## Data Models

### Species Information
```clarity
{
  species-id: uint,
  common-name: (string-ascii 100),
  scientific-name: (string-ascii 100),
  family: (string-ascii 50),
  habitat-type: (string-ascii 50),
  max-depth: uint,
  min-depth: uint,
  registered-by: principal,
  registration-date: uint
}
```

### Protection Status
```clarity
{
  status: (string-ascii 20),
  updated-by: principal,
  update-date: uint,
  notes: (string-ascii 200)
}
```

## Usage Examples

### Registering a Species
```clarity
(contract-call? .biodiversity-registry register-species
  "Great White Shark"
  "Carcharodon carcharias"
  "Lamnidae"
  "Pelagic"
  u1200
  u0)
```

### Reporting a Sighting
```clarity
(contract-call? .biodiversity-registry report-sighting
  u1
  u34123000  ;; latitude
  u-118456000 ;; longitude
  u2)
```

## Conservation Impact

This registry serves multiple conservation purposes:

1. **Data Collection**: Centralized marine biodiversity database
2. **Transparency**: Open access to conservation status and trends
3. **Collaboration**: Global platform for researchers and organizations
4. **Protection**: Evidence-based conservation decision making
5. **Education**: Public access to marine life information

## Contributing

We welcome contributions from marine biologists, blockchain developers, and conservation enthusiasts. Please read our contribution guidelines and submit pull requests for improvements.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contact

For questions, suggestions, or collaboration opportunities, please reach out to the Oceanix team.

## Acknowledgments

- Marine conservation organizations worldwide
- Stacks blockchain community
- Open-source contributors and researchers

---

*Protecting our oceans, one species at a time* 🌊