# -*- coding: utf-8 -*-

from pyspark.sql import SparkSession
from pyspark.sql.functions import (
    col, posexplode, regexp_replace, lower,
    length, split, size, when
)

spark = SparkSession.builder \
    .appName("ShareGPT Preprocess") \
    .enableHiveSupport() \
    .getOrCreate()

raw_path = "/user/maria_dev/sharegpt/sample/sharegpt_sample_7000.json"
out_path = "/user/maria_dev/sharegpt/processed/messages"

df = spark.read.option("multiLine", "true").json(raw_path)

messages = df.select(
    col("id").alias("conversation_id"),
    posexplode(col("conversations")).alias("turn_index", "msg")
).select(
    col("conversation_id"),
    col("turn_index"),
    col("msg.from").alias("speaker"),
    regexp_replace(col("msg.value"), "<[^>]+>", " ").alias("text")
)

messages = messages.withColumn("text_lower", lower(col("text"))) \
    .withColumn("text_length", length(col("text"))) \
    .withColumn("word_count", size(split(col("text"), "\\s+"))) \
    .withColumn(
        "question_type",
        when(col("text_lower").rlike("python|java|javascript|code|error|bug|function|kubernetes|sql|html|css|linux"), "programming")
        .when(col("text_lower").rlike("translate|translation|spanish|german|japanese|korean|chinese|번역|영어로|한국어로"), "translation")
        .when(col("text_lower").rlike("summarize|summary|요약|정리"), "summary")
        .when(col("text_lower").rlike("write|draft|email|story|poem|essay|작성|써줘"), "writing")
        .when(col("text_lower").rlike("explain|what is|why|how|teach|설명|무엇|왜|어떻게"), "explanation")
        .otherwise("other")
    )

messages.write.mode("overwrite").parquet(out_path)

spark.sql("CREATE DATABASE IF NOT EXISTS sharegpt")
spark.sql("DROP TABLE IF EXISTS sharegpt.messages")

spark.sql("""
CREATE EXTERNAL TABLE sharegpt.messages (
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
LOCATION '/user/maria_dev/sharegpt/processed/messages'
""")

print("conversation count:", df.count())
print("message count:", messages.count())

spark.stop()
