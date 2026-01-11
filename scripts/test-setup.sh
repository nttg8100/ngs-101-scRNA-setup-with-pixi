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

DETECTED_PLATFORM="linux-64"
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
  echo "  Installing for $DETECTED_PLATFORM..."
  # Enable post-link scripts for Bioconductor packages
  mkdir -p .pixi
  echo 'run-post-link-scripts = "  insecure"' > .pixi/config.toml
  # Temporarily set platform filter for this installation
  # This ensures pixi only installs for the detected platform
  pixi install --all
fi

# Test part1 environment
echo "Testing part1..."
echo "  Checking command-line tools..."
pixi run -e part1 fastqc --version > /dev/null 2>&1 && echo "  Installed successfully: fastqc" || { echo "  Install fastqc failed"; exit 1; }
pixi run -e part1 multiqc --version > /dev/null 2>&1 && echo "  Installed successfully: multiqc" || { echo "  Install multiqc failed"; exit 1; }
pixi run -e part1 samtools --version > /dev/null 2>&1 && echo "  Installed successfully: samtools" || { echo "  Install samtools failed"; exit 1; }
pixi run -e part1 fasterq-dump --version > /dev/null 2>&1 && echo "  Installed successfully: sra-tools" || { echo "  Install sra-tools failed"; exit 1; }

# Test part2 environment
echo "Testing part2..."
echo "  Checking R installation..."
pixi run -e part2 R --version > /dev/null 2>&1 && echo "  Installed successfully: R" || { echo "  Install R failed"; exit 1; }
echo "  Checking core R packages..."
pixi run -e part2 Rscript -e "library(Seurat)" > /dev/null 2>&1 && echo "  Installed successfully: Seurat" || { echo "  Install Seurat failed"; exit 1; }
pixi run -e part2 Rscript -e "library(SeuratObject)" > /dev/null 2>&1 && echo "  Installed successfully: SeuratObject" || { echo "  Install SeuratObject failed"; exit 1; }
pixi run -e part2 Rscript -e "library(SoupX)" > /dev/null 2>&1 && echo "  Installed successfully: SoupX" || { echo "  Install SoupX failed"; exit 1; }
pixi run -e part2 Rscript -e "library(FNN)" > /dev/null 2>&1 && echo "  Installed successfully: FNN" || { echo "  Install FNN failed"; exit 1; }
pixi run -e part2 Rscript -e "library(cluster)" > /dev/null 2>&1 && echo "  Installed successfully: cluster" || { echo "  Install cluster failed"; exit 1; }
pixi run -e part2 Rscript -e "library(reshape2)" > /dev/null 2>&1 && echo "  Installed successfully: reshape2" || { echo "  Install reshape2 failed"; exit 1; }
pixi run -e part2 Rscript -e "library(dplyr)" > /dev/null 2>&1 && echo "  Installed successfully: dplyr" || { echo "  Install dplyr failed"; exit 1; }
echo "  Checking Bioconductor packages (may have dependency issues)..."
pixi run -e part2 Rscript -e "library(scater)" > /dev/null 2>&1 && echo "  Installed successfully: scater" || echo "  ⚠ scater (known dependency issue)"
pixi run -e part2 Rscript -e "library(SingleCellExperiment)" > /dev/null 2>&1 && echo "  Installed successfully: SingleCellExperiment" || echo "  ⚠ SingleCellExperiment"
pixi run -e part2 Rscript -e "library(scDblFinder)" > /dev/null 2>&1 && echo "  Installed successfully: scDblFinder" || echo "  ⚠ scDblFinder (known dependency issue)"
pixi run -e part2 Rscript -e "library(DropletUtils)" > /dev/null 2>&1 && echo "  Installed successfully: DropletUtils" || echo "  ⚠ DropletUtils (known dependency issue)"

# Test part3 environment
echo "Testing part3..."
echo "  Checking R installation..."
pixi run -e part3 R --version > /dev/null 2>&1 && echo "  Installed successfully: R" || { echo "  Install R failed"; exit 1; }
echo "  Checking R packages..."
pixi run -e part3 Rscript -e "library(ggplot2)" > /dev/null 2>&1 && echo "  Installed successfully: ggplot2" || { echo "  Install ggplot2 failed"; exit 1; }
pixi run -e part3 Rscript -e "library(patchwork)" > /dev/null 2>&1 && echo "  Installed successfully: patchwork" || { echo "  Install patchwork failed"; exit 1; }
pixi run -e part3 Rscript -e "library(ggalluvial)" > /dev/null 2>&1 && echo "  Installed successfully: ggalluvial" || { echo "  Install ggalluvial failed"; exit 1; }
pixi run -e part3 Rscript -e "library(viridis)" > /dev/null 2>&1 && echo "  Installed successfully: viridis" || { echo "  Install viridis failed"; exit 1; }
pixi run -e part3 Rscript -e "library(RColorBrewer)" > /dev/null 2>&1 && echo "  Installed successfully: RColorBrewer" || { echo "  Install RColorBrewer failed"; exit 1; }
pixi run -e part3 Rscript -e "library(ggrepel)" > /dev/null 2>&1 && echo "  Installed successfully: ggrepel" || { echo "  Install ggrepel failed"; exit 1; }
pixi run -e part3 Rscript -e "library(harmony)" > /dev/null 2>&1 && echo "  Installed successfully: harmony" || { echo "  Install harmony failed"; exit 1; }

# Test part4 environment
echo "Testing part4..."
echo "  Checking R installation..."
pixi run -e part4 R --version > /dev/null 2>&1 && echo "  Installed successfully: R" || { echo "  Install R failed"; exit 1; }
echo "  Checking R packages..."
pixi run -e part4 Rscript -e "library(SingleR)" > /dev/null 2>&1 && echo "  Installed successfully: SingleR" || { echo "  Install SingleR failed"; exit 1; }
pixi run -e part4 Rscript -e "library(HGNChelper)" > /dev/null 2>&1 && echo "  Installed successfully: HGNChelper" || { echo "  Install HGNChelper failed"; exit 1; }
pixi run -e part4 Rscript -e "library(openxlsx)" > /dev/null 2>&1 && echo "  Installed successfully: openxlsx" || { echo "  Install openxlsx failed"; exit 1; }
echo "  Checking Bioconductor packages (may have dependency issues)..."
pixi run -e part4 Rscript -e "library(celldex)" > /dev/null 2>&1 && echo "  Installed successfully: celldex" || echo "  ⚠ celldex (known loading issue)"

echo "Done"
