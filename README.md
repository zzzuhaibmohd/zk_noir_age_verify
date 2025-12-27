# Zero-Knowledge Age Verification

A zero-knowledge proof system for age verification using [Noir](https://noir-lang.org/). Users can prove they meet a minimum age requirement without revealing their actual age.

## Project Structure

```
circuits/
├── src/main.nr              # Noir circuit
├── Nargo.toml               # Project config
├── Prover.toml              # Proof inputs
└── builld_generate_verify_zkProof.sh  # Build script
```

## Prerequisites

- [Noir](https://noir-lang.org/) and [Nargo](https://noir-lang.org/getting_started/nargo_installation)
- [Barretenberg](https://github.com/AztecProtocol/barretenberg) backend

## Usage

1. Navigate to circuits directory:
   ```bash
   cd circuits
   ```

2. Run the workflow:
   ```bash
   chmod +x builld_generate_verify_zkProof.sh
   ./builld_generate_verify_zkProof.sh
   ```

The script builds the circuit, generates a proof, and verifies it using values from `Prover.toml`.

## Customizing Inputs

Edit `circuits/Prover.toml`:
```toml
age = 25        # Private age
min_age = 18    # Public minimum age
```

**Note:** Ensure `age >= min_age`, otherwise proof generation will fail.

## Running Tests

```bash
cd circuits
nargo test
```
