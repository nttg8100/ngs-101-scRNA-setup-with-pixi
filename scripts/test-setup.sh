#!/bin/bash
set -e

TEST_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLEAN=false
SKIP_INSTALL=false

while [[ $# -gt 0 ]]; do
  case $1 in
    --clean) CLEAN=true; shift ;;
    --skip-install) SKIP_INSTALL=true; shift ;;
    *) echo "Unknown option: $1"; exit 1 ;;
  esac
done

cd "$TEST_DIR"

# Detect platform
PLATFORM=$(uname -s | tr '[:upper:]' '[:lower:]')
ARCH=$(uname -m)
if [[ "$PLATFORM" == "darwin" && "$ARCH" == "arm64" ]]; then
  DETECTED_PLATFORM="osx-arm64"
elif [[ "$PLATFORM" == "linux" ]]; then
  DETECTED_PLATFORM="linux-64"
else
  DETECTED_PLATFORM="$PLATFORM-$ARCH"
fi

echo "Platform: $DETECTED_PLATFORM"

# Check pixi
if ! command -v pixi &> /dev/null; then
  echo "Error: pixi not found"
  exit 1
fi

# Clean
if [[ "$CLEAN" == true ]]; then
  echo "Cleaning..."
  rm -rf .pixi pixi.lock
fi

# Install
if [[ "$SKIP_INSTALL" != true ]]; then
  echo "Installing..."
  pixi install
fi

# Test part1 environment
echo "Testing part1..."
pixi run -e part1 fastqc --version > /dev/null || { echo "Error: fastqc failed"; exit 1; }
pixi run -e part1 multiqc --version > /dev/null || { echo "Error: multiqc failed"; exit 1; }
pixi run -e part1 samtools --version > /dev/null || { echo "Error: samtools failed"; exit 1; }

# Test part2 environment
echo "Testing part2..."
pixi run -e part2 R --version > /dev/null || { echo "Error: R failed"; exit 1; }
pixi run -e part2 Rscript -e "library(Seurat)" > /dev/null 2>&1 && echo "Seurat: OK" || { echo "Error: Seurat failed"; exit 1; }

# Test part3 environment
echo "Testing part3..."
pixi run -e part3 R --version > /dev/null || { echo "Error: R in part3 failed"; exit 1; }
pixi run -e part3 Rscript -e "library(harmony)" > /dev/null 2>&1 && echo "harmony: OK" || { echo "Error: harmony failed"; exit 1; }
pixi run -e part3 Rscript -e "library(ggplot2)" > /dev/null 2>&1 && echo "ggplot2: OK" || { echo "Error: ggplot2 failed"; exit 1; }

if [[ "$DETECTED_PLATFORM" == "linux-64" ]]; then
  pixi run -e part3 Rscript -e "library(batchelor)" > /dev/null 2>&1 && echo "batchelor: OK" || echo "Warning: batchelor not installed"
fi

# Test part4 environment
echo "Testing part4..."
pixi run -e part4 R --version > /dev/null || { echo "Error: R in part4 failed"; exit 1; }
pixi run -e part4 Rscript -e "library(HGNChelper)" > /dev/null 2>&1 && echo "HGNChelper: OK" || { echo "Error: HGNChelper failed"; exit 1; }
pixi run -e part4 Rscript -e "library(openxlsx)" > /dev/null 2>&1 && echo "openxlsx: OK" || { echo "Error: openxlsx failed"; exit 1; }

if [[ "$DETECTED_PLATFORM" == "linux-64" ]]; then
  pixi run -e part4 Rscript -e "library(SingleR)" > /dev/null 2>&1 && echo "SingleR: OK" || echo "Warning: SingleR not installed"
  pixi run -e part4 Rscript -e "library(celldex)" > /dev/null 2>&1 && echo "celldex: OK" || echo "Warning: celldex not installed"
fi

echo "Done"
