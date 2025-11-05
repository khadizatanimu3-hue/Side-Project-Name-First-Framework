## Description

This pull request introduces two comprehensive smart contracts that revolutionize the side project development workflow:

- **README-Driven Abandonment**: A contract for managing project documentation and tracking abandonment patterns
- **Tech Stack Roulette**: A random library selection system for creating exciting (and incompatible) technology combinations

Both contracts are fully implemented with 150+ lines of clean Clarity code, validation logic, and proper error handling.

## Changes Made

### Contracts Implemented

#### 1. readme-driven-abandonment.clar (275 lines)

**Features:**
- Project registration with metadata tracking
- README template creation and management
- Badge system for project documentation
- Abandonment tracking with timestamps
- User statistics including enthusiasm scores
- Star count tracking for projects

**Key Functions:**
- `create-readme-template` - Create customizable README templates
- `register-project` - Register new projects with associated templates
- `add-badge-to-project` - Add badges to project documentation
- `abandon-project` - Mark projects as abandoned with lifetime tracking
- `increment-star-count` - Track project popularity
- `update-template-usage` - Monitor template usage statistics

**Data Structures:**
- 5 comprehensive data maps for projects, templates, badges, and statistics
- 3 data variables tracking totals across the system
- Proper principal-based ownership and access control

#### 2. tech-stack-roulette.clar (293 lines)

**Features:**
- Library pool management across categories
- Pseudo-random selection algorithm for tech stacks
- Incompatibility tracking between libraries
- User selection history and statistics
- Conflict score calculation
- Popularity metrics for libraries

**Key Functions:**
- `add-library` - Add libraries to the selection pool
- `report-incompatibility` - Report conflicts between libraries
- `create-random-selection` - Generate random 6-library tech stacks
- `update-library-popularity` - Maintain popularity scores
- `update-user-stats` - Track user selection patterns

**Data Structures:**
- 6 data maps for libraries, categories, conflicts, and selections
- 3 data variables for system-wide metrics
- Advanced random selection using block height entropy

### Technical Implementation

- ✅ All contracts pass `clarinet check` validation
- ✅ Proper error handling with descriptive error codes
- ✅ Read-only functions for efficient data queries
- ✅ Private helper functions for code reusability
- ✅ Comprehensive input validation
- ✅ Owner-based access controls where appropriate
- ✅ Clean, readable code structure with comments

### Code Quality

- No cross-contract dependencies (as specified)
- No trait usage (as specified)
- Uses Clarity native types (uint, principal, string-ascii, string-utf8)
- Follows Clarity best practices
- Clear function naming conventions
- Logical separation of concerns

## Testing

Both contracts have been validated with:
- Syntax checking via `clarinet check`
- Type validation
- Function signature verification

Test scaffolding has been generated for both contracts in the `tests/` directory.

## Files Changed

```
contracts/readme-driven-abandonment.clar (new)
contracts/tech-stack-roulette.clar (new)
tests/readme-driven-abandonment.test.ts (new)
tests/tech-stack-roulette.test.ts (new)
Clarinet.toml (updated)
```

## Configuration

The contracts have been registered in `Clarinet.toml` and are ready for deployment to Devnet, Testnet, or Mainnet.

## Usage Examples

### README-Driven Abandonment

```clarity
;; Create a template
(contract-call? .readme-driven-abandonment create-readme-template 
    "Hackathon Special"
    "# {{PROJECT_NAME}}..."
    (list "build-passing" "coverage-100")
    (list "Features" "Installation" "Usage"))

;; Register a project
(contract-call? .readme-driven-abandonment register-project
    "My Awesome Project"
    "This will definitely get finished"
    u1)
```

### Tech Stack Roulette

```clarity
;; Add libraries to the pool
(contract-call? .tech-stack-roulette add-library
    "React"
    "Frontend"
    "18.2.0"
    u95)

;; Generate random selection
(contract-call? .tech-stack-roulette create-random-selection u85)
```

## Impact

This implementation provides:
- A decentralized project documentation system
- Verifiable randomness for technology selection
- On-chain tracking of development patterns
- Statistical analysis of project lifecycles
- A foundation for future DApp integration

## Notes

- Contracts are independent with no inter-contract calls
- All timestamps use `stacks-block-height` for consistency
- Random selection algorithm uses block height for entropy
- User data is stored by principal for secure access control

## Checklist

- [x] Contracts implement all specified features
- [x] Code exceeds 150 line requirement per contract
- [x] All contracts pass `clarinet check`
- [x] No cross-contract calls
- [x] No trait usage
- [x] Clean Clarity syntax
- [x] Proper error handling
- [x] Descriptive function names
- [x] Logical code organization
- [x] Configuration files updated
