CREATE DATABASE IF NOT EXISTS sharegpt;

USE sharegpt;

CREATE EXTERNAL TABLE IF NOT EXISTS messages (
    conversation_id STRING,
    turn_index INT,
    speaker STRING,
    text STRING,
    text_lower STRING,
    text_length INT,
    word_count INT,
    question_type STRING
)
STORED AS PARQUET
LOCATION '/user/maria_dev/sharegpt/processed/messages';
