#!/bin/bash
# Jupyter Kernel Configuration Script

source venv/bin/activate

python -m ipykernel install --user \
    --name=big-data-spark \
    --display-name="Big Data Spark (Assignment)"

echo "✓ Kernel registered: Big Data Spark (Assignment)"
echo ""
echo "To verify, run: jupyter kernelspec list"
