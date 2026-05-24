import sys
from awsglue.transforms import *
from awsglue.utils import getResolvedOptions
from pyspark.context import SparkContext
from awsglue.context import GlueContext
from awsglue.job import Job
from pyspark.sql.functions import col, sum as _sum, count, round as _round, current_timestamp

args = getResolvedOptions(sys.argv, ['JOB_NAME', 'SOURCE_BUCKET', 'DEST_BUCKET'])

sc = SparkContext()
glueContext = GlueContext(sc)
spark = glueContext.spark_session
job = Job(glueContext)
job.init(args['JOB_NAME'], args)

# Read CSV from source bucket
source_path = f"s3://{args['SOURCE_BUCKET']}/input/"
df = spark.read.option("header", "true").option("inferSchema", "true").csv(source_path)

# Aggregation: Revenue, Cost, Profit, Orders by Region
df_aggregated = df.groupBy("Region").agg(
    count("*").alias("TotalOrders"),
    _round(_sum("TotalRevenue"), 2).alias("TotalRevenue"),
    _round(_sum("TotalCost"), 2).alias("TotalCost"),
    _round(_sum("TotalProfit"), 2).alias("TotalProfit"),
    _round(_sum("UnitsSold"), 0).alias("TotalUnitsSold")
).withColumn("ProfitMarginPct", _round((col("TotalProfit") / col("TotalRevenue")) * 100, 2)) \
 .withColumn("processed_at", current_timestamp()) \
 .orderBy(col("TotalRevenue").desc())

# Write aggregated results as Parquet to destination bucket
dest_path = f"s3://{args['DEST_BUCKET']}/output/"
df_aggregated.write.mode("overwrite").parquet(dest_path)

job.commit()
