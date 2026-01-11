# scRNA-seq Analysis Environment with Pixi

A reproducible single-cell RNA-seq analysis environment setup using [Pixi](https://pixi.sh/), based on the NGS Learning Hub's GSE174609 periodontitis study workflow.

## Overview

This repository provides a complete, reproducible environment for single-cell RNA-seq analysis using Pixi - a modern package manager built on conda. It includes all necessary tools for:

- Quality control (FastQC, MultiQC)
- Sequence alignment (STAR, Cell Ranger)
- Single-cell analysis (Seurat, scater, DropletUtils)
- Batch correction (Harmony, batchelor)
- Cell type annotation (SingleR, celldex, scCATCH)

## Quick Start

### Prerequisites

- Linux or macOS system
- [Pixi installed](https://pixi.sh/latest/#installation)
- At least 10 GB disk space for dependencies

### Installation

```bash
# Clone this repository
git clone <repository-url>
cd ngs-101-scRNA-setup-with-pixi

# Install all dependencies (this will take 10-30 minutes)
pixi install
```

### Verify Installation

Run the end-to-end test script to verify all tools are installed correctly:

```bash
# Run full test suite
./scripts/test-setup.sh

# Run with cleanup (removes test outputs after verification)
./scripts/test-setup.sh --clean
```

The test script will:
- Check all command-line tools (fastqc, multiqc, STAR, samtools, etc.)
- Verify R packages (Seurat, scater, SingleR, etc.)
- Generate a detailed test report in `docs/test-report.md`

## Repository Structure

```
ngs-101-scRNA-setup-with-pixi/
├── README.md                 # This file
├── pixi.toml                # Pixi configuration with 4 environments
├── pixi.lock                # Lock file for reproducibility
├── .gitignore               # Git ignore patterns
├── scripts/
│   └── test-setup.sh        # End-to-end test script
└── docs/
    └── test-report.md       # Generated test report
```

## Environment Architecture

This project uses Pixi's **features and environments** to organize dependencies into logical stages:

### Environments

- **part1**: Basic QC tools (FastQC, MultiQC)
- **part2**: Alignment tools (STAR, samtools, Cell Ranger)
- **part3**: Core R analysis packages (Seurat, scater, DropletUtils)
- **part4**: Advanced analysis (Harmony, SingleR, celldex, scCATCH)

### Using Environments

```bash
# Activate specific environment
pixi shell -e part1    # QC tools only
pixi shell -e part2    # QC + alignment tools
pixi shell -e part3    # QC + alignment + R analysis
pixi shell -e part4    # All tools (default)

# Run command in specific environment
pixi run -e part3 R --version
```

## Platform-Specific Setup

### Linux (linux-64)

All packages install via conda. No additional setup needed.

```bash
pixi install
```

### macOS (osx-arm64)

Some Bioconductor packages aren't available via conda for ARM architecture. Install them via R after conda setup:

```bash
# Install conda packages first
pixi install

# Install platform-specific packages via R
pixi run install-bioc-part3  # DropletUtils, batchelor
pixi run install-bioc-part4  # SingleR, celldex
pixi run install-scCATCH     # scCATCH from GitHub
```

## Daily Workflow Commands

### Basic Commands

```bash
# Enter the environment
pixi shell

# Add new package
pixi add r-ggplot2

# Update packages
pixi update

# Remove package
pixi remove r-ggplot2
```

### Custom Tasks

The `pixi.toml` defines several custom tasks:

```bash
# Install platform-specific Bioconductor packages
pixi run install-bioc-part3  # DropletUtils, batchelor
pixi run install-bioc-part4  # SingleR, celldex
pixi run install-scCATCH     # scCATCH from GitHub

# Run the test suite
pixi run test
```

## Full Tutorial

For a comprehensive tutorial including:
- Step-by-step installation guide
- Detailed explanation of each environment
- Platform compatibility notes
- HPC integration tips
- Troubleshooting

See the full blog post: [Setting up scRNA-seq Analysis Environment with Pixi](https://example.com/blog/2026-01-09)

## Troubleshooting

### Common Issues

**Issue**: `Channel order error` when installing R packages

**Solution**: Ensure `conda-forge` comes before `bioconda` in channels list (already configured in `pixi.toml`)

---

**Issue**: Bioconductor packages fail to install on macOS ARM

**Solution**: Use the custom tasks to install via R instead:
```bash
pixi run install-bioc-part3
pixi run install-bioc-part4
```

---

**Issue**: `pixi install` takes too long

**Solution**: This is normal for the first installation. Pixi downloads ~10 GB of dependencies. Subsequent installations are cached.

---

**Issue**: Test script reports missing tools

**Solution**: Make sure you're in the correct environment:
```bash
pixi shell -e part4  # Activate all tools
./scripts/test-setup.sh
```

### Getting Help

- Check the test report: `cat docs/test-report.md`
- Read the full tutorial (see link above)
- Review Pixi documentation: https://pixi.sh/latest/
- Check tool-specific documentation in the `pixi.toml` file

## Contributing

Contributions are welcome! If you find issues or want to improve the setup:

1. Fork this repository
2. Create a feature branch
3. Test your changes with `./scripts/test-setup.sh`
4. Submit a pull request

## License

This project is provided as-is for educational purposes.

## Acknowledgments

- Based on the NGS Learning Hub GSE174609 periodontitis study workflow
- Built with [Pixi](https://pixi.sh/) package manager
- Uses tools from Bioconda and Conda-Forge communities
/