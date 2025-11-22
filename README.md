# Quarantine Monitoring System

## Overview

The Quarantine Monitoring System is a blockchain-based public health platform designed to track quarantine periods for animals involved in bite incidents, coordinate veterinary examinations, and prevent rabies transmission. This system ensures compliance with quarantine requirements, maintains transparent health status documentation, and facilitates safe animal release when appropriate.

## Purpose

This platform addresses the critical need for systematic monitoring of animal quarantine in rabies prevention programs. By leveraging blockchain technology, the system ensures:

- **Transparent Tracking**: All quarantine activities are permanently recorded and publicly verifiable
- **Health Monitoring**: Systematic veterinary examination documentation
- **Compliance Enforcement**: Automated tracking of quarantine period completion
- **Public Safety**: Prevention of rabies transmission through proper quarantine management
- **Data Integrity**: Immutable records for public health investigations

## Key Features

### 1. Quarantine Case Management
- Register bite incidents with complete details
- Track animal information and owner contact data
- Document incident circumstances and severity
- Assign unique quarantine case identifiers
- Monitor multiple animals under quarantine simultaneously

### 2. Veterinary Examination Coordination
- Schedule and document regular veterinary examinations
- Record health status observations
- Track clinical signs and symptoms
- Document veterinarian assessments
- Maintain complete examination history

### 3. Quarantine Period Tracking
- Automated calculation of quarantine end dates
- Real-time quarantine status monitoring
- Extension capability for special circumstances
- Quarantine violation documentation
- Compliance verification

### 4. Animal Health Documentation
- Daily health status updates
- Clinical symptom tracking
- Behavioral observation recording
- Weight and vital sign monitoring
- Photographic evidence support

### 5. Release Management
- Automated release eligibility determination
- Veterinary clearance requirements
- Release certificate generation
- Owner notification coordination
- Post-quarantine follow-up tracking

### 6. Public Health Reporting
- Rabies risk assessment documentation
- Public health authority notifications
- Outbreak monitoring support
- Statistical reporting capabilities
- Data export for epidemiological studies

## Smart Contract Architecture

### Core Components

#### Bite Quarantine Monitor Contract
The main contract that orchestrates all quarantine monitoring activities:

- **Case Registration**: Register new quarantine cases with incident details
- **Examination Scheduling**: Coordinate veterinary examination appointments
- **Health Monitoring**: Track daily health status and observations
- **Compliance Tracking**: Monitor quarantine period adherence
- **Release Processing**: Manage animal release and clearance
- **Reporting**: Generate public health reports and statistics

### Data Structures

- **Quarantine Cases**: Complete incident and animal information
- **Examination Records**: Veterinary assessment documentation
- **Health Status Logs**: Daily observation entries
- **Release Records**: Clearance and release documentation
- **Violation Logs**: Non-compliance incident tracking

## Use Cases

### Public Health Departments
- Monitor all active quarantine cases in jurisdiction
- Track compliance with quarantine requirements
- Generate epidemiological reports
- Coordinate with veterinary services
- Investigate potential rabies exposures

### Veterinary Clinics
- Document examination findings
- Update animal health status
- Issue clearance certificates
- Communicate with public health authorities
- Maintain professional records

### Animal Control Officers
- Register new bite incidents
- Verify quarantine compliance
- Document violations
- Coordinate animal release
- Support enforcement actions

### Pet Owners
- Track their animal's quarantine status
- View examination schedules
- Receive release notifications
- Access quarantine certificates
- Understand compliance requirements

## Technical Specifications

### Built With
- **Clarity Smart Contracts**: Core logic implementation
- **Stacks Blockchain**: Decentralized infrastructure
- **Clarinet**: Development and testing framework

### Security Features
- Role-based access control for different user types
- Immutable audit trails for all transactions
- Privacy protection for owner information
- Authorization requirements for sensitive operations
- Data validation and integrity checks

### Compliance Standards
- CDC rabies prevention guidelines
- State and local health regulations
- Veterinary medical records requirements
- HIPAA considerations for related human cases
- Animal welfare standards

## Getting Started

### Prerequisites
- Clarinet installed
- Node.js and npm
- Stacks wallet for testnet/mainnet deployment

### Installation

```bash
# Clone the repository
git clone https://github.com/fareedahuthman307/Quarantine-monitoring.git

# Navigate to project directory
cd Quarantine-monitoring

# Install dependencies
npm install

# Run contract checks
clarinet check

# Run tests
npm test
```

### Development Workflow

```bash
# Check contract syntax
clarinet check

# Run tests with coverage
npm test

# Deploy to devnet
clarinet integrate

# Run console for testing
clarinet console
```

## Contract Deployment

### Devnet
```bash
clarinet integrate
```

### Testnet
```bash
clarinet deploy --testnet
```

### Mainnet
```bash
clarinet deploy --mainnet
```

## Testing

The project includes comprehensive test coverage for all contract functions:

```bash
# Run all tests
npm test

# Run with coverage report
npm run test:coverage

# Run specific test file
npm test -- bite-quarantine-monitor.test.ts
```

## API Documentation

### Public Functions

#### `register-quarantine-case`
Register a new animal quarantine case following a bite incident.

#### `record-veterinary-examination`
Document a veterinary examination with health assessment.

#### `update-health-status`
Record daily health observations for quarantined animals.

#### `extend-quarantine-period`
Extend quarantine duration when medically necessary.

#### `process-release`
Clear and release an animal upon successful quarantine completion.

#### `document-violation`
Record non-compliance with quarantine requirements.

### Read-Only Functions

#### `get-case-details`
Retrieve complete information for a quarantine case.

#### `get-examination-history`
Access all veterinary examinations for a case.

#### `check-quarantine-status`
Determine current quarantine status and eligibility for release.

#### `get-active-cases`
Query all currently active quarantine cases.

#### `verify-release-eligibility`
Check if an animal meets release criteria.

## Contributing

This is a public health platform designed for rabies prevention. Contributions should maintain compliance with public health standards and animal welfare requirements.

## License

This project is licensed under the MIT License.

## Support

For issues, questions, or contributions, please open an issue in the GitHub repository.

## Disclaimer

This system is designed to support public health quarantine operations but does not replace professional veterinary judgment, proper training, or adherence to regulatory requirements. All users must comply with applicable laws, regulations, and public health guidelines.

## Public Health Notice

Rabies is a fatal disease. All bite incidents should be reported to local health authorities immediately. This system supports but does not replace standard public health procedures for rabies prevention and control.

## Version History

- **v1.0.0**: Initial release with core quarantine monitoring functionality
  - Quarantine case registration
  - Veterinary examination coordination
  - Health status tracking
  - Release management
  - Compliance monitoring
  - Public health reporting
