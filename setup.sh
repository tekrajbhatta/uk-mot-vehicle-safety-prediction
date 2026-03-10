#!/bin/bash
# Big Data Assignment - Environment Setup Script

set -e  # Exit on error

echo "=========================================="
echo "Big Data Assignment - Setup"
echo "=========================================="

# Check Python version
python_version=$(python3 --version 2>&1 | awk '{print $2}')
echo "✓ Python version: $python_version"

# Create virtual environment
if [ ! -d "venv" ]; then
    echo "Creating virtual environment..."
    python3 -m venv venv
    echo "✓ Virtual environment created"
else
    echo "✓ Virtual environment already exists"
fi

# Activate environment
source venv/bin/activate

# Upgrade pip
echo "Upgrading pip..."
pip install --upgrade pip --quiet

# Install dependencies
echo "Installing dependencies from requirements.txt..."
pip install -r requirements.txt --quiet

echo "✓ All dependencies installed"

# Register Jupyter kernel
echo "Registering Jupyter kernel..."
python -m ipykernel install --user --name=big-data-spark --display-name="Big Data Spark (Assignment)" --quiet

echo "✓ Jupyter kernel registered"

# Create output directories
mkdir -p model_results visualizations/eda_plots tableau_exports

echo ""
echo "=========================================="
echo "Setup Complete!"
echo "=========================================="
echo ""
echo "To activate the environment, run:"
echo "  source venv/bin/activate"
echo ""
echo "To start Jupyter, run:"
echo "  jupyter notebook"
echo ""
echo "Select kernel: 'Big Data Spark (Assignment)'"
echo "=========================================="
