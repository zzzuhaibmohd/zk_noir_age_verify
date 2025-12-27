#!/bin/bash

# ============================================================================
# CONFIGURATION - Path and parameter definitions
# ============================================================================

# Directory paths
TARGET_DIR="./target"

# File paths
CIRCUITS_JSON="${TARGET_DIR}/circuits.json"
VERIFICATION_KEY="${TARGET_DIR}/vk"
VERIFIER_SOL="${TARGET_DIR}/Verifier.sol"
PROVER_TOML="Prover.toml"
WITNESS_FILE="${TARGET_DIR}/witness.gz"
PROOF_FILE="${TARGET_DIR}/proof"
PROOF_BIN="${TARGET_DIR}/proof.bin"
PUBLIC_INPUTS="${TARGET_DIR}/public_inputs"

# Proof generation parameters
SCHEME="ultra_honk"
ORACLE_HASH="keccak"

# Default prover inputs
DEFAULT_AGE=15
DEFAULT_MIN_AGE=18

# ============================================================================
# STEP 1: BUILD - Compile circuit and generate verifier files
# ============================================================================

echo "🔨 Compiling Noir circuit..."
nargo compile

echo "🔑 Writing verification key..."
bb write_vk \
  --oracle_hash "${ORACLE_HASH}" \
  -b "${CIRCUITS_JSON}" \
  -o "${TARGET_DIR}"

echo "📝 Writing Solidity verifier..."
bb write_solidity_verifier \
  -k "${VERIFICATION_KEY}" \
  -o "${VERIFIER_SOL}"

echo "✅ Build complete!"
echo ""

# ============================================================================
# STEP 2: GENERATE PROOF - Generate witness and proof
# ============================================================================

echo "🔨 Generating witness..."

# Create Prover.toml with inputs if it doesn't exist
if [ ! -f "${PROVER_TOML}" ]; then
  cat > "${PROVER_TOML}" << EOF
age = ${DEFAULT_AGE}
min_age = ${DEFAULT_MIN_AGE}
EOF
  echo "Created ${PROVER_TOML} with default inputs (age=${DEFAULT_AGE}, min_age=${DEFAULT_MIN_AGE})"
fi

# Generate witness using nargo
nargo execute witness

echo "🔐 Generating proof with bb CLI..."

# Check if witness file exists
if [ ! -f "${WITNESS_FILE}" ]; then
  echo "❌ Error: Witness file not found. Expected at ${WITNESS_FILE} or ${TARGET_DIR}/witness"
  exit 1
fi

# Generate proof
bb prove \
  -s "${SCHEME}" \
  -b "${CIRCUITS_JSON}" \
  -w "${WITNESS_FILE}" \
  -o "${TARGET_DIR}" \
  --oracle_hash "${ORACLE_HASH}"

echo "📋 Copying proof to target directory..."
cp "${PROOF_FILE}" "${PROOF_BIN}"


echo "✅ Proof generated successfully!"
echo "Proof location: ${PROOF_BIN}"
echo ""

# ============================================================================
# STEP 3: VERIFY PROOF - Verify the generated proof
# ============================================================================

echo "🔍 Verifying proof..."

# Validate that witness generation would succeed (to ensure proof matches current inputs)
if [ -f "${PROVER_TOML}" ]; then
  echo "🔍 Checking if current inputs satisfy circuit constraints..."
  if ! nargo execute witness > /dev/null 2>&1; then
    echo "⚠️  WARNING: Current inputs in ${PROVER_TOML} do NOT satisfy circuit constraints!"
    echo ""
  else
    echo "✅ Current inputs satisfy circuit constraints."
  fi
fi

# Verify the proof
bb verify \
  -p "${PROOF_FILE}" \
  -k "${VERIFICATION_KEY}" \
  -i "${PUBLIC_INPUTS}" \
  -s "${SCHEME}" \
  --oracle_hash "${ORACLE_HASH}"

if [ $? -eq 0 ]; then
  echo "✅ Proof verification successful!"
else
  echo "❌ Proof verification failed!"
  exit 1
fi

