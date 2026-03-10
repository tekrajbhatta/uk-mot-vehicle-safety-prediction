# UK MOT Big Data Classification Project

## Overview
Binary classification of vehicle roadworthiness using UK MOT 2023 dataset (4.2M records) with Apache Spark MLlib.

**Student:** Tek Raj Bhatt (ID: 250069, CUID: 16544288)  
**Module:** STW7082CEM - Big Data Management and Data Visualisation  
**Institution:** Softwarica College of IT and E-Commerce (Coventry University, UK)  
**GitHub Repository:** https://github.com/tekrajbhatta/uk-mot-vehicle-safety-prediction.git

## Dataset
- **Source:** UK Government Open Data (data.gov.uk) - DVSA MOT 2023
- **License:** Open Government Licence v3.0
- **Original Size:** 42.2M records (5.6 GB total)
  - `test_result.csv`: 42.2M records, 3.66 GB
  - `test_item.csv`: 89.3M records, 1.98 GB
- **Sample Used:** 10% stratified random sample (~4.2M records)
- **Final Features:** 9 (2 categorical + 7 numerical)
- **Target:** Binary classification (Safe vs Unsafe to Drive)
  - Safe (0): Pass + Pass with Rectification (~81%)
  - Unsafe (1): Fail + Abort categories (~19%)

## Models
1. **Logistic Regression** (Baseline) - Linear classifier
2. **Random Forest** (100 trees, depth 8, class-weighted, CV-optimized) - Best performer
3. **Gradient Boosted Trees** (50 iterations, depth 4, downsampled data)

## System Requirements
- **OS:** Ubuntu 22.04
- **Python:** 3.10+
- **Apache Spark:** 3.5.7
- **Hadoop:** 3.3.6 (HDFS)
- **RAM:** 16GB minimum
- **CPU:** Multi-core (8+ cores recommended)
- **Storage:** 10GB free space

## Setup Instructions

### 1. Clone Repository
```bash
git clone https://github.com/tekrajbhatta/uk-mot-vehicle-safety-prediction.git
cd uk-mot-vehicle-safety-prediction
```

### 2. Run Automated Setup
```bash
chmod +x setup.sh
./setup.sh
```

**Or manually:**

### 3. Create Virtual Environment
```bash
python3 -m venv venv
source venv/bin/activate
```

### 4. Install Dependencies
```bash
pip install --upgrade pip
pip install -r requirements.txt
```

### 5. Register Jupyter Kernel
```bash
python -m ipykernel install --user --name=big-data-spark --display-name="Big Data Spark (Assignment)"
```

### 6. Configure Spark Environment
Ensure these environment variables are set (add to `~/.bashrc` or `~/.profile`):
```bash
export SPARK_HOME=/usr/local/spark
export HADOOP_HOME=/usr/local/hadoop
export PYSPARK_PYTHON=python3
export PYSPARK_DRIVER_PYTHON=jupyter
export PYSPARK_DRIVER_PYTHON_OPTS='notebook'
export PATH=$SPARK_HOME/bin:$HADOOP_HOME/bin:$PATH
```

### 7. Start HDFS
```bash
start-dfs.sh
# Verify HDFS is running
jps  # Should show NameNode, DataNode
# Access HDFS UI: http://localhost:9870
```

### 8. Upload Dataset to HDFS
```bash
# Create HDFS directory
hdfs dfs -mkdir -p /user/tekrajbhatt/mot_data

# Upload datasets (ensure files are in local directory first)
hdfs dfs -put test_result.csv /user/tekrajbhatt/mot_data/
hdfs dfs -put test_item.csv /user/tekrajbhatt/mot_data/

# Verify upload
hdfs dfs -ls /user/tekrajbhatt/mot_data/
```

### 9. Launch Jupyter
```bash
cd ~/spark-projects/uk-mot-vehicle-safety-prediction
jupyter notebook
```
Select kernel: **Big Data Spark (Assignment)**

## Project Structure
```
uk-mot-vehicle-safety-prediction/
├── 01_assignment_big_data.ipynb     # Data preprocessing & EDA
├── 02_model_training.ipynb          # Model training & evaluation
├── venv/                             # Virtual environment (git-ignored)
├── model_results/                    # Trained models & metrics
│   ├── lr_results.pkl
│   ├── rf_results.pkl
│   ├── gbt_results.pkl
│   ├── rf_feature_importance.csv
│   └── gbt_feature_importance.csv
├── visualizations/                   # Generated plots
│   ├── eda_plots/                   # Exploratory analysis
│   └── model_comparison/            # Model evaluation plots
├── tableau_exports/                  # CSV exports for Tableau
├── requirements.txt                  # Python dependencies
├── setup.sh                         # Automated setup script
├── jupyter_config.sh                # Kernel registration script
├── README.md                        # This file
└── .gitignore                       # Git ignore rules
```

## Running the Analysis

### Step 1: Data Preprocessing & EDA
```bash
jupyter notebook 01_assignment_big_data.ipynb
```

**What it does:**
- Loads 42.2M records from HDFS
- Creates 10% stratified random sample (4.2M records)
- Performs feature engineering (creates 8 derived features)
- Removes data leakage features (is_retest, is_new_vehicle, is_old_vehicle)
- Generates EDA visualizations (class distribution, correlations, temporal patterns)
- Saves train/test split (70/30) to HDFS

**Runtime:** ~15-25 minutes

**Outputs:**
- Training data: `hdfs://localhost:9000/user/tekrajbhatt/processed/train_data.parquet` (~2.9M records)
- Testing data: `hdfs://localhost:9000/user/tekrajbhatt/processed/test_data.parquet` (~1.2M records)
- Preprocessing pipeline: `hdfs://localhost:9000/user/tekrajbhatt/models/preprocessing_pipeline`
- EDA plots: `visualizations/eda_plots/`
- Tableau exports: `tableau_exports/`

### Step 2: Model Training & Evaluation
```bash
jupyter notebook 02_model_training.ipynb
```

**What it does:**
- Loads preprocessed data from HDFS
- Removes high-cardinality features (make, model) for tree-based models
- Trains 3 classification models with class imbalance handling:
  - Logistic Regression (baseline, all features)
  - Random Forest (class-weighted, 9 features, **with cross-validated hyperparameter tuning**)
  - Gradient Boosted Trees (downsampled training data, 9 features)
- **Hyperparameter Optimization:** 2-fold CV testing 4 Random Forest configurations
- Evaluates all models using 5 core metrics (accuracy, precision, recall, F1-score, ROC-AUC)
- Generates comparison visualizations
- Saves models to HDFS

**Runtime:** ~40-60 minutes (includes 591s for Random Forest CV tuning)

**Outputs:**
- Trained models saved to HDFS: `hdfs://localhost:9000/user/tekrajbhatt/models/`
- Performance metrics: `model_results/*.pkl`
- Feature importance: `model_results/*_feature_importance.csv`
- Comparison plots: `visualizations/model_comparison/`

## Results

### Model Performance Summary
| Model | Accuracy | Precision | Recall | F1-Score | ROC-AUC | Training Time |
|-------|----------|-----------|--------|----------|---------|---------------|
| Logistic Regression | 81.02% | 26.55% | 0.23% | 0.45% | 63.35% | 3.2s |
| **Random Forest (CV-Tuned)** | **56.35%** | **25.47%** | **67.96%** | **37.06%** | **64.46%** | **591.8s** |
| Gradient Boosted Trees | 78.68% | 33.86% | 13.37% | 19.17% | 65.42% | 68.8s |

**Winner: Random Forest (Hyperparameter Optimized)** 🏆
- **Best F1-Score:** 37.06% (improved from 36.52% baseline)
- **Best Recall:** 67.96% (catches 68% of actual failures - up from 65.21%)
- **Optimization Method:** 2-fold cross-validation across 4 hyperparameter combinations
- **Optimal Config:** 100 trees (vs 50 baseline), max depth 8 (vs 5 baseline)
- **ROC-AUC Improvement:** 0.47 percentage points (0.6460 vs 0.6415)
- **Safety-appropriate:** Prioritizes catching failures over false alarms
- **Trade-off:** Lower accuracy due to high false positive rate (acceptable for vehicle safety)

### Cross-Validation Results (Random Forest Tuning)
| Rank | numTrees | maxDepth | Avg ROC-AUC | Notes |
|------|----------|----------|-------------|-------|
| 1 | 100 | 8 | 0.6460 | ✅ **Best - Selected** |
| 2 | 50 | 8 | 0.6457 | Depth matters more than tree count |
| 3 | 100 | 5 | 0.6418 | Baseline with more trees |
| 4 | 50 | 5 | 0.6415 | Original baseline config |

**Key Insights:**
- Tree depth (8 vs 5) had greater impact than tree count (100 vs 50)
- Deeper trees (depth 8) consistently outperformed shallow trees across all tree counts
- Optimal configuration improved ROC-AUC by 0.45 percentage points over baseline
- Cross-validation process: 2 folds × 4 configurations = 8 total model fits

### Key Findings
1. **Hyperparameter Tuning (Random Forest):**
   - **Cross-Validation:** 2-fold CV testing 4 configurations (numTrees × maxDepth)
   - **Parameter Grid:** numTrees ∈ {50, 100}, maxDepth ∈ {5, 8}
   - **Best Config:** 100 trees, depth 8 (ROC-AUC: 0.6460)
   - **Baseline Config:** 50 trees, depth 5 (ROC-AUC: 0.6415)
   - **Performance Gain:** +0.54% F1-Score, +2.75% Recall
   - **Training Time:** 591.8s for full CV process (includes 8 model fits)

2. **Class Imbalance Handling:**
   - Random Forest: Class weighting (Safe: 0.617, Unsafe: 2.646)
   - GBT: Majority class downsampling (2:1 ratio)
   - Logistic Regression: No special handling (failed to predict minority class)

3. **Feature Importance (Random Forest - CV-Tuned):**
   - test_mileage: 48.42% (improved from 43.8%)
   - vehicle_age_years: 34.97% (improved from 43.7%)
   - mileage_per_year: 7.13% (up from 6.5%)
   - cylinder_capacity: 3.67% (up from 3.0%)
   - postcode_area: 3.38% (up from 1.4%)
   - fuel_type: 2.10%
   - All other features: <0.3% combined

4. **Removed Features (Data Leakage/Feature Dominance):**
   - `is_retest`: 99% pass rate for retests (post-repair data leakage)
   - `is_new_vehicle`: 96% feature importance causing model collapse
   - `is_old_vehicle`: Redundant with continuous vehicle_age_years
   - `make`, `model`: High cardinality (2,186 / 17,024 categories) causing memory issues

## HDFS Data Locations
```
hdfs://localhost:9000/user/tekrajbhatt/
├── mot_data/                          # Original datasets
│   ├── test_result.csv (42.2M records, 3.66GB)
│   └── test_item.csv (89.3M records, 1.98GB)
├── processed/                         # Preprocessed data
│   ├── train_data.parquet (2.9M records, 70%)
│   └── test_data.parquet (1.2M records, 30%)
└── models/                            # Saved models
    ├── preprocessing_pipeline
    ├── logistic_regression
    ├── random_forest
    └── gradient_boosted_trees
```

## Troubleshooting

### Spark Memory Issues
If you encounter `Py4JError` or JVM crashes:
```python
# In notebook: Increase driver memory
spark = SparkSession.builder \
    .config("spark.driver.memory", "12g") \
    .config("spark.executor.memory", "4g") \
    .config("spark.driver.maxResultSize", "2g") \
    .getOrCreate()
```

### HDFS Connection Issues
```bash
# Restart HDFS
stop-dfs.sh
start-dfs.sh

# Check if running
jps  # Should show NameNode, DataNode, SecondaryNameNode

# Access HDFS web UI
# http://localhost:9870
```

### Kernel Not Found in Jupyter
```bash
# List existing kernels
jupyter kernelspec list

# Re-register kernel
python -m ipykernel install --user --name=big-data-spark --display-name="Big Data Spark (Assignment)"

# Remove old kernel (if needed)
jupyter kernelspec uninstall big-data-spark
```

### Virtual Environment Issues
```bash
# Deactivate current environment
deactivate

# Remove and recreate
rm -rf venv/
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

### Import Errors (Missing Libraries)
```bash
# Ensure virtual environment is activated
source venv/bin/activate

# Reinstall all dependencies
pip install --upgrade pip
pip install -r requirements.txt
```

## Technical Specifications

### Feature Engineering
**Original Features (14):**
- 4 categorical: make, model, fuel_type, postcode_area
- 10 numerical: cylinder_capacity, test_mileage, vehicle_age_years, mileage_per_year, test_month, is_new_vehicle, is_old_vehicle, is_high_mileage, is_retest, is_winter_test

**Final Features (9):**
- 2 categorical: fuel_type, postcode_area
- 7 numerical: cylinder_capacity, test_mileage, vehicle_age_years, mileage_per_year, test_month, is_high_mileage, is_winter_test

**Removed Features:**
- make, model (high cardinality: 2186, 17024 unique values)
- is_retest (data leakage: 99% pass rate)
- is_new_vehicle, is_old_vehicle (feature dominance: 96% importance)

### Spark Configuration
```python
spark = SparkSession.builder \
    .appName("MOT_ML_Analysis") \
    .master("local[*]") \
    .config("spark.driver.memory", "10g") \
    .config("spark.executor.memory", "4g") \
    .config("spark.sql.shuffle.partitions", "200") \
    .config("spark.driver.maxResultSize", "2g") \
    .config("spark.sql.adaptive.enabled", "true") \
    .getOrCreate()
```

## Visualizations Generated

### EDA Visualizations (Notebook 01)
1. Class distribution (binary target)
2. Feature correlations heatmap
3. Vehicle age distribution
4. Test volume by month
5. Failure rate trends

### Model Comparison Visualizations (Notebook 02)
1. Metrics comparison (bar chart)
2. Confusion matrices (all 3 models)
3. ROC curves (all 3 models)
4. Feature importance comparison (RF vs GBT)
5. Training time vs F1-score
6. **Cross-validation performance grid** (new - hyperparameter tuning results)

### Tableau Interactive Dashboards (6 Dashboards)
1. **Executive Summary** - KPIs, total tests, pass rates, failure counts
2. **Geographic Analysis** - UK postcode area heatmap showing regional failure patterns
3. **Temporal Trends** - Monthly test volume and pass rate patterns
4. **Vehicle Demographics** - Age group and fuel type performance analysis
5. **Manufacturer Performance** - Top/bottom vehicle makes by pass rate
6. **Interactive Filter Dashboard** - Cross-dimensional filtering for stakeholder exploration

**Data Exports for Tableau:**
- `age_group_summary.csv` - Vehicle age category statistics
- `geographic_summary.csv` - Regional failure patterns by postcode
- `fuel_type_summary.csv` - Fuel type performance comparison
- `monthly_trends.csv` - Temporal patterns throughout 2023
- `pass_rate_by_make.csv` - Manufacturer reliability rankings
- `mot_sample_1M.csv` - 1M record sample for detailed analysis

## Academic Context

This project demonstrates:
- **Big Data processing** using Apache Spark on 4.2M+ records
- **Distributed storage** with HDFS for fault-tolerant data management
- **Feature engineering** for tabular data with domain knowledge
- **Imbalanced classification** techniques (class weighting, downsampling)
- **Hyperparameter optimization** using cross-validated grid search
- **Model comparison** across linear and ensemble methods (LR, RF, GBT)
- **Production ML pipeline** (preprocessing, training, evaluation, deployment)
- **Interactive data visualization** (Matplotlib, Seaborn, Tableau)
- **Reproducible research** with automated setup scripts and version control

## Citations & References

**Dataset:**
- UK Driver and Vehicle Standards Agency (DVSA). (2023). *MOT Testing Data*. data.gov.uk. Open Government Licence v3.0.

**Tools & Frameworks:**
- Apache Spark 3.5.7 - https://spark.apache.org/
- Apache Hadoop 3.3.6 - https://hadoop.apache.org/
- Scikit-learn - https://scikit-learn.org/

**Academic References:**
- Domingos, P. (2012). A few useful things to know about machine learning. *Communications of the ACM*.
- Rajaraman, A., & Ullman, J. D. (2011). *Mining of Massive Datasets*. Cambridge University Press.

## License
Educational project - Softwarica College of IT and E-Commerce, Nepal  
Affiliated with Coventry University, UK

## Contact
**Student:** Tek Raj Bhatt  
**Student ID:** 250069  
**CUID:** 16544288  
**Institution:** Softwarica College of IT and E-Commerce  
**Module:** STW7082CEM - Big Data Management and Data Visualisation
