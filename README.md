
## Overview

MedDAO is a blockchain-based platform that tokenizes specialist medical consultations, enabling patients to securely request, pay for, and receive second opinions from verified medical specialists. The platform uses Clarity smart contracts on the Stacks blockchain to ensure transparency, immutability, and trust in the medical consultation process.

## Key Features

### 1. Specialist Registration & Verification
- Medical specialists can register on the platform with their credentials
- Verification system to ensure only qualified professionals participate
- Specialists set their consultation fees and availability
- Reputation system based on completed consultations

### 2. Consultation Request System
- Patients can submit consultation requests with encrypted medical data references
- Specialists can accept or decline consultation requests
- Automated escrow system for consultation payments
- Time-bound consultation delivery mechanism

### 3. Token-Based Payment System
- STX-based payment for medical consultations
- Automatic fund release upon consultation completion
- Refund mechanism for expired or declined consultations
- Platform fee collection for sustainability

### 4. Review & Reputation System
- Patients can rate and review completed consultations
- Specialist reputation scores affect visibility and trust
- Immutable record of all consultations and reviews
- Quality assurance through transparent feedback

### 5. Dispute Resolution
- Built-in dispute mechanism for consultation quality issues
- Admin arbitration system for complex disputes
- Refund and penalty mechanisms for validated disputes
- Transparent dispute resolution history

## Smart Contract Architecture

The MedDAO platform consists of a single comprehensive smart contract (`med-dao.clar`) that manages:

- Specialist profiles and verification status
- Patient consultation requests and histories
- Payment escrow and distribution
- Review and reputation management
- Platform administration and governance

## Installation

```bash
# Clone the repository
git clone <repository-url>
cd med-dao

# Check contract syntax
clarinet check

# Run tests
clarinet test

# Deploy to devnet
clarinet deploy --devnet
```

## Usage

### For Specialists

1. **Register as a Specialist**
   - Submit credentials and consultation fee
   - Wait for platform verification
   - Set availability and specialization

2. **Accept Consultations**
   - Review incoming consultation requests
   - Accept requests within your specialization
   - Deliver consultation within agreed timeframe

3. **Build Reputation**
   - Provide quality consultations
   - Receive positive reviews from patients
   - Increase visibility and trust score

### For Patients

1. **Request a Consultation**
   - Select a verified specialist
   - Submit medical case reference (encrypted off-chain)
   - Pay consultation fee (held in escrow)

2. **Receive Second Opinion**
   - Specialist reviews your case
   - Receive detailed consultation response
   - Payment automatically released to specialist

3. **Review Experience**
   - Rate the consultation quality
   - Provide feedback for other patients
   - Help maintain platform quality

## Technical Details

### Data Structures

- **Specialists**: Profile, verification status, consultation fee, completed count, reputation score
- **Consultations**: Patient, specialist, status, payment amount, timestamps, medical references
- **Reviews**: Rating, comment, timestamp, consultation reference
- **Platform Settings**: Admin address, platform fee percentage, verification requirements

### Consultation States

1. `pending` - Consultation requested, awaiting specialist acceptance
2. `active` - Specialist accepted, consultation in progress
3. `completed` - Specialist delivered consultation, payment released
4. `disputed` - Quality dispute raised by patient
5. `cancelled` - Cancelled by patient or expired
6. `refunded` - Payment returned to patient

### Security Features

- Principal-based access control
- Escrow payment protection
- Time-locked consultation delivery
- Admin-only verification and dispute resolution
- Immutable consultation records

## Development

### Prerequisites

- Clarinet CLI installed
- Node.js and npm (for testing)
- Stacks wallet for deployment

### Project Structure

```
med-dao/
├── contracts/
│   └── med-dao.clar         # Main smart contract
├── tests/
│   └── med-dao.test.ts      # Contract tests
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── docs/
│   ├── pr-description.md
│   ├── pr-title.txt
│   └── commit-message.txt
├── Clarinet.toml
├── package.json
└── README.md
```

### Testing

```bash
# Check contract syntax
clarinet check

# Run all tests
npm test

# Run specific test
clarinet test tests/med-dao.test.ts
```

## Roadmap

- [ ] Multi-specialty consultation routing
- [ ] Insurance integration
- [ ] Telemedicine session scheduling
- [ ] HIPAA-compliant data storage integration
- [ ] Mobile app interface
- [ ] International specialist network

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Make your changes with tests
4. Ensure `clarinet check` passes
5. Submit a pull request

## License

MIT License - See LICENSE file for details

## Disclaimer

This platform is for medical second opinions only and does not replace primary medical care. Always consult with licensed healthcare providers for medical decisions. The platform does not store medical data on-chain; only references to encrypted off-chain storage.

## Support

For issues, questions, or contributions:
- Open an issue on GitHub
- Contact: support@meddao.io
- Documentation: https://docs.meddao.io

---

**Built with Clarity on Stacks Blockchain** 🏥⛓️
