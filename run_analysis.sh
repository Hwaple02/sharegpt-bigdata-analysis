#!/bin/bash

set -e

mkdir -p results

echo "[1] Spark preprocessing"
spark-submit --master "local[2]" --driver-memory 4g src/pipeline/preprocess.py

echo "[2] Hive analysis"
hive -f src/analyze/analysis.sql > results/hive_analysis_result.txt

echo "[DONE]"
echo "Saved: results/hive_analysis_result.txt"
