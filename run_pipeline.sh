#!/bin/bash
set -e

echo "========================================"
echo " ShareGPT Big Data Analysis Pipeline"
echo "========================================"

PROJECT_DIR=$(pwd)

RAW_DIR="$PROJECT_DIR/data/raw"
SAMPLE_DIR="$PROJECT_DIR/data/sample"
RESULT_DIR="$PROJECT_DIR/results"

HDFS_BASE="/user/maria_dev/sharegpt"
HDFS_SAMPLE="$HDFS_BASE/sample"
HDFS_PROCESSED="$HDFS_BASE/processed/messages"

RAW_FILE1="$RAW_DIR/sg_90k_part1.json"
RAW_FILE2="$RAW_DIR/sg_90k_part2.json"
SAMPLE_FILE="$SAMPLE_DIR/sharegpt_sample_7000.json"

URL1="https://huggingface.co/datasets/RyokoAI/ShareGPT52K/resolve/main/sg_90k_part1.json?download=true"
URL2="https://huggingface.co/datasets/RyokoAI/ShareGPT52K/resolve/main/sg_90k_part2.json?download=true"

echo "[0] Create local directories"
mkdir -p "$RAW_DIR" "$SAMPLE_DIR" "$RESULT_DIR"

echo "[1] Download raw data if not exists"

if [ ! -f "$RAW_FILE1" ]; then
    wget -O "$RAW_FILE1" "$URL1"
else
    echo "$RAW_FILE1 already exists. Skip download."
fi

if [ ! -f "$RAW_FILE2" ]; then
    wget -O "$RAW_FILE2" "$URL2"
else
    echo "$RAW_FILE2 already exists. Skip download."
fi

echo "[2] Check raw data size"
ls -lh "$RAW_DIR"

echo "[3] Create 7000 conversation sample if not exists"

if [ ! -f "$SAMPLE_FILE" ]; then
    python src/ingest/make_sample.py \
        "$RAW_FILE1" \
        "$SAMPLE_FILE" \
        7000 \
        42
else
    echo "$SAMPLE_FILE already exists. Skip sampling."
fi

echo "[4] Check sample data size"
ls -lh "$SAMPLE_FILE"

echo "[5] Create HDFS directories"
hdfs dfs -mkdir -p "$HDFS_SAMPLE"

echo "[6] Upload sample data to HDFS"
hdfs dfs -put -f "$SAMPLE_FILE" "$HDFS_SAMPLE/"

echo "[7] Check HDFS sample"
hdfs dfs -ls -h "$HDFS_SAMPLE"

echo "[8] Run Spark preprocessing"
spark-submit \
    --master "local[2]" \
    --driver-memory 4g \
    src/pipeline/preprocess.py

echo "[9] Open HDFS permission for Hive"
hdfs dfs -chmod -R 777 "$HDFS_BASE"

echo "[10] Create Hive external table"
hive -f src/analyze/create_table.sql

echo "[11] Run Hive analysis"
hive -f src/analyze/analysis.sql > "$RESULT_DIR/hive_analysis_result.txt"

echo "[12] Final result"
cat "$RESULT_DIR/hive_analysis_result.txt"

echo "========================================"
echo " Pipeline completed successfully"
echo " Result saved to: results/hive_analysis_result.txt"
echo "========================================"
