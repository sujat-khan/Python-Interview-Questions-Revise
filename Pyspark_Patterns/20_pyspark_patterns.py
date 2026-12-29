"""
20 PySpark Patterns: all the code from the video
NamasteSQL (namastesql.com), by Ankit Bansal

How to run it
  - Needs Spark 3.5 (tested on 3.5.1). Local install, Docker or a classic Spark cluster.
  - Run the setup below once. After that, every pattern runs on its own, in any order.
  - VS Code and Jupyter (with jupytext) show each "# %%" as a separate cell.
  - Databricks serverless / Spark Connect: patterns 17 and 20 use classic Spark features
    (sparkContext and _jdf) and will not run there.
"""

# %% Setup
import json
import re
from pyspark.sql import SparkSession, functions as F, Window

# local[1] = one worker thread, so your output comes in the same order as in the video
spark = (SparkSession.builder.master("local[1]").appName("20 PySpark Patterns")
         .getOrCreate())
spark.sparkContext.setLogLevel("ERROR")


# ============================================================================================
# PATTERN 01: Deduplication: Keep the Latest Row
# ============================================================================================
# A new row is added every time a customer changes their email. Return one row per customer:
# the one with the latest updated_at.

# %% 01 · data
rows = [(101, "asha@old.com",   "2026-01-05"),
        (102, "ravi@mail.com",  "2026-01-07"),
        (101, "asha@new.com",   "2026-03-12"),
        (103, "meera@mail.com", "2026-02-01"),
        (102, "ravi@work.com",  "2026-02-20"),
        (101, "asha@mid.com",   "2026-02-09")]
df = spark.createDataFrame(rows, ["customer_id", "email", "updated_at"])
df.show()

# %% 01 · the first thing most people try
# Why it is wrong: dropDuplicates keeps any one row per customer. It can be the old email.
df.dropDuplicates(["customer_id"]).show()

# %% 01 · the fix
# Number the rows of each customer, newest first. Keep number 1.
w = (Window.partitionBy("customer_id")
           .orderBy(F.col("updated_at").desc()))
ranked = df.withColumn("rn", F.row_number().over(w))
ranked.show()

# %% 01 · the fix, next step
latest = ranked.filter(F.col("rn") == 1).drop("rn")
latest.show()

# %% 01 · follow-up: without a window
df.groupBy("customer_id") \
  .agg(F.max_by("email", "updated_at").alias("email"),
       F.max("updated_at").alias("updated_at")) \
  .orderBy("customer_id").show()


# ============================================================================================
# PATTERN 02: Top N per Group
# ============================================================================================
# Return the top 2 salaries in each department. If two people earn the same, keep both.

# %% 02 · data
rows = [("Sales",       "Meera",  85),
        ("Engineering", "Ravi",   90),
        ("HR",          "Vikram", 65),
        ("Engineering", "Asha",   95),
        ("Sales",       "Sara",   60),
        ("Engineering", "Kiran",  80),
        ("HR",          "Pooja",  50),
        ("Engineering", "Neha",   90),
        ("Sales",       "Arjun",  70)]
df = spark.createDataFrame(rows, ["dept", "name", "salary"])
df.show()

# %% 02 · the first thing most people try
# Why it is wrong: orderBy + limit(2) gives the top 2 of the whole table, not of each
# department.
df.orderBy(F.col("salary").desc()).limit(2).show()

# %% 02 · the fix
# Rank inside each group, then keep rank 1 to N.
w = (Window.partitionBy("dept")
           .orderBy(F.col("salary").desc()))
ranked = df.withColumn("rnk", F.dense_rank().over(w))
ranked.show()

# %% 02 · the fix, next step
top2 = ranked.filter(F.col("rnk") <= 2).drop("rnk")
top2.show()

# %% 02 · follow-up: row_number vs rank vs dense_rank
(df.withColumn("row_number", F.row_number().over(w))
   .withColumn("rank", F.rank().over(w))
   .withColumn("dense_rank", F.dense_rank().over(w))
   .filter(F.col("dept") == "Engineering").show())


# ============================================================================================
# PATTERN 03: Running Total
# ============================================================================================
# For every store, show the running total of sales, day by day. Each day = all the sales so
# far for that store.

# %% 03 · data
rows = [("Delhi",  "2026-01-01", 100),
        ("Mumbai", "2026-01-01",  80),
        ("Delhi",  "2026-01-02",  50),
        ("Mumbai", "2026-01-03",  40),
        ("Delhi",  "2026-01-04",  70),
        ("Mumbai", "2026-01-02",  60),
        ("Delhi",  "2026-01-03",  30)]
df = spark.createDataFrame(rows, ["store", "sale_date", "amount"])
df.show()

# %% 03 · the first thing most people try
# Why it is wrong: A window without orderBy gives the full total on every row.
w = Window.partitionBy("store")
df.withColumn("running", F.sum("amount").over(w)).show()

# %% 03 · the fix
# Add orderBy to the window. Each row then sums everything up to itself.
w = (Window.partitionBy("store")
           .orderBy("sale_date"))
result = df.withColumn("running", F.sum("amount").over(w))
result.show()

# %% 03 · follow-up: two sales on the same day
ties = spark.createDataFrame([("2026-01-01", 100), ("2026-01-02", 50),
                              ("2026-01-02", 30)], ["sale_date", "amount"])
w2 = Window.orderBy("sale_date")
rows_w = w2.rowsBetween(Window.unboundedPreceding, Window.currentRow)
(ties.withColumn("default", F.sum("amount").over(w2))
     .withColumn("rows", F.sum("amount").over(rows_w)).show())


# ============================================================================================
# PATTERN 04: Moving Average
# ============================================================================================
# For every day, show the 3-day moving average of sales: the average of that day and the two
# days before it.

# %% 04 · data
rows = [("2026-01-01", 100),
        ("2026-01-02", 120),
        ("2026-01-03", 80),
        ("2026-01-04", 140),
        ("2026-01-05", 160),
        ("2026-01-06", 90),
        ("2026-01-07", 110)]
df = spark.createDataFrame(rows, ["day", "sales"])
df.show()

# %% 04 · the first thing most people try
# Why it is wrong: orderBy alone averages everything so far, not just the last 3 days.
w = Window.orderBy("day")
df.withColumn("avg_3d", F.round(F.avg("sales").over(w), 1)).show()

# %% 04 · the fix
# Limit the window with rowsBetween(-2, 0): two rows before, up to this row.
w = Window.orderBy("day").rowsBetween(-2, 0)
result = df.withColumn("avg_3d", F.round(F.avg("sales").over(w), 1))
result.show()

# %% 04 · follow-up: only show it when there are 3 full days
full = (df.withColumn("n", F.count("sales").over(w))
          .withColumn("avg_3d", F.when(F.col("n") == 3,
                      F.round(F.avg("sales").over(w), 1))))
full.show()


# ============================================================================================
# PATTERN 05: Month-over-Month Growth
# ============================================================================================
# For every month, show the growth vs the previous month, as a percentage. growth = (this
# month − last month) ÷ last month × 100

# %% 05 · data
rows = [("Jan", 100), ("Feb", 120), ("Mar", 90),
        ("Apr", 135), ("May", 135), ("Jun", 162)]
df = spark.createDataFrame(rows, ["month", "revenue"])
df.show()

# %% 05 · the first thing most people try
# Why it is wrong: Ordering by the month name sorts A to Z, so April comes first.
w = Window.orderBy("month")
df.withColumn("prev", F.lag("revenue").over(w)).show()

# %% 05 · the fix
# Turn the month into a number, order by it, then use lag for the previous value.
df2 = df.withColumn("month_no",
        F.month(F.to_date(F.concat(F.lit("2026-"), "month"), "yyyy-MMM")))
df2.show()

# %% 05 · the fix, next step
w = Window.orderBy("month_no")
prev = F.lag("revenue").over(w)
growth = F.round((F.col("revenue") - prev) / prev * 100, 1)
result = df2.withColumn("prev", prev).withColumn("growth_pct", growth)
result.show()

# %% 05 · follow-up: lag looks back, lead looks forward
df2.select("month", "revenue",
           F.lag("revenue").over(w).alias("prev"),
           F.lead("revenue").over(w).alias("next")).show()


# ============================================================================================
# PATTERN 06: Gaps and Islands
# ============================================================================================
# A user's login days. Find every streak of back-to-back days: its start, its end, and how
# many days it lasted.

# %% 06 · data
days = ["2026-01-01", "2026-01-02", "2026-01-03", "2026-01-05",
        "2026-01-06", "2026-01-09", "2026-01-10"]
df = (spark.createDataFrame([(d,) for d in days], ["login_date"])
           .withColumn("login_date", F.to_date("login_date")))
df.show()

# %% 06 · the first thing most people try
# Why it is wrong: min and max over all the days gives one long streak and hides the gaps.
df.agg(F.min("login_date").alias("start"),
       F.max("login_date").alias("end"),
       F.count("*").alias("days")).show()

# %% 06 · the fix
# Date minus row number stays the same inside a streak. Group by it.
w = Window.orderBy("login_date")
step = (df.withColumn("rn", F.row_number().over(w))
          .withColumn("grp", F.date_sub("login_date", F.col("rn"))))
step.show()

# %% 06 · the fix, next step
streaks = (step.groupBy("grp")
                .agg(F.min("login_date").alias("start"),
                     F.max("login_date").alias("end"),
                     F.count("*").alias("days"))
                .drop("grp").orderBy("start"))
streaks.show()

# %% 06 · follow-up: the longest streak
streaks.orderBy(F.col("days").desc()).limit(1).show()


# ============================================================================================
# PATTERN 07: Sessionization
# ============================================================================================
# One user's clicks. A session ends after more than 30 minutes of no clicks. Give every
# click a session number.

# %% 07 · data
rows = [("09:40", "home"), ("09:50", "search"), ("10:05", "product"),
        ("11:30", "home"), ("11:35", "cart"), ("13:00", "home")]
df = spark.createDataFrame(rows, ["event_time", "page"])
df.show()

# %% 07 · the first thing most people try
# Why it is wrong: Grouping by hour splits one session in two when it crosses the hour.
hour = F.substring("event_time", 1, 2).alias("hour")
df.groupBy(hour).count().orderBy("hour").show()

# %% 07 · the fix
# Mark a 1 where the gap is over 30 minutes. A running total of the marks is the session
# number.
w = Window.orderBy("event_time")
minutes = F.unix_timestamp("event_time", "HH:mm") / 60
step = df.withColumn("gap_min",
                     (minutes - F.lag(minutes).over(w)).cast("int"))
step.show()

# %% 07 · the fix, next step
gap = F.col("gap_min")
is_new = (gap.isNull() | (gap > 30)).cast("int")
sessions = (step.withColumn("new", is_new)
                .withColumn("session", F.sum("new").over(w)))
sessions.show()

# %% 07 · follow-up: one line per session
(sessions.groupBy("session")
         .agg(F.min("event_time").alias("start"), F.max("event_time").alias("end"),
              F.count("*").alias("clicks"))
         .orderBy("session").show())


# ============================================================================================
# PATTERN 08: Pivot and Unpivot
# ============================================================================================
# Turn the sales into one row per region and one column per quarter, with the total amount
# in each cell.

# %% 08 · data
rows = [("North", "Q1",  60),
        ("South", "Q1",  80),
        ("North", "Q2", 150),
        ("North", "Q1",  40),
        ("South", "Q3",  90),
        ("North", "Q3", 120)]
df = spark.createDataFrame(rows, ["region", "quarter", "amount"])
df.show()

# %% 08 · the first thing most people try
# Why it is wrong: groupBy on region and quarter still gives one line per pair, not one row
# per region.
(df.groupBy("region", "quarter").sum("amount")
   .orderBy("region", "quarter").show())

# %% 08 · the fix
# groupBy the row key, pivot the column key, then aggregate.
wide = (df.groupBy("region")
          .pivot("quarter")
          .sum("amount").orderBy("region"))
wide.show()

# %% 08 · follow-up: and back again (unpivot)
long = wide.unpivot("region", ["Q1", "Q2", "Q3"], "quarter", "amount")
long.show()


# ============================================================================================
# PATTERN 09: Semi and Anti Joins
# ============================================================================================
# 1. Customers who have placed an order. 2. Customers who have never ordered.

# %% 09 · data
customers = spark.createDataFrame(
    [(101, "Asha"), (102, "Ravi"), (103, "Meera"), (104, "Kiran")], ["customer_id", "name"])
orders = spark.createDataFrame(
    [(1, 101), (2, 103), (3, 101), (4, None)], "order_id int, customer_id int")
customers.show()
orders.show()

# %% 09 · the first thing most people try
# Why it is wrong: A normal join repeats a customer for every order and adds the order
# columns.
customers.join(orders, "customer_id").orderBy("order_id").show()

# %% 09 · the fix
# left_semi keeps rows with a match. left_anti keeps rows without one.
ordered = customers.join(orders, "customer_id", "left_semi")
ordered.show()

# %% 09 · the fix, next step
never = customers.join(orders, "customer_id", "left_anti")
never.orderBy("customer_id").show()

# %% 09 · follow-up: why not just NOT IN?
customers.createOrReplaceTempView("customers")
orders.createOrReplaceTempView("orders")
spark.sql("""SELECT * FROM customers
             WHERE customer_id NOT IN (SELECT customer_id FROM orders)""").show()


# ============================================================================================
# PATTERN 10: Self Join
# ============================================================================================
# Show every employee with their manager's name. The manager is an employee too, in the same
# table.

# %% 10 · data
rows = [(101, "Asha",  200, None),
        (102, "Ravi",  120, 101),
        (103, "Meera", 150, 101),
        (104, "Kiran", 130, 102),
        (105, "Neha",  110, 102),
        (106, "Arjun", 160, 103)]
df = spark.createDataFrame(rows, "emp_id int, name string, salary int, manager_id int")
df.show()

# %% 10 · the first thing most people try
# Why it is wrong: An inner join drops the CEO, who has no manager.
e, m = df.alias("e"), df.alias("m")
(e.join(m, F.col("e.manager_id") == F.col("m.emp_id"))
  .orderBy("e.emp_id")
  .select(F.col("e.name").alias("employee"),
          F.col("m.name").alias("manager")).show())

# %% 10 · the fix
# Give the table two names, then left join it to itself.
e, m = df.alias("e"), df.alias("m")
result = (e.join(m, F.col("e.manager_id") == F.col("m.emp_id"),
                 "left")
           .orderBy("e.emp_id")
           .select(F.col("e.name").alias("employee"),
                   F.col("m.name").alias("manager")))
result.show()

# %% 10 · follow-up: who earns more than their manager?
(e.join(m, F.col("e.manager_id") == F.col("m.emp_id"))
  .filter(F.col("e.salary") > F.col("m.salary"))
  .select("e.name", "e.salary", F.col("m.name").alias("manager"),
          F.col("m.salary").alias("mgr_salary")).show())


# ============================================================================================
# PATTERN 11: Fill Missing Dates
# ============================================================================================
# Show sales for every day from the first to the last date. Days with no sales should show
# 0.

# %% 11 · data
rows = [("2026-01-01", 100), ("2026-01-02", 80),
        ("2026-01-04", 120), ("2026-01-07", 90)]
df = (spark.createDataFrame(rows, ["day", "sales"])
        .withColumn("day", F.to_date("day")))
df.show()

# %% 11 · the first thing most people try
# Why it is wrong: fillna(0) cannot fill a row that does not exist.
df.fillna(0).orderBy("day").show()

# %% 11 · the fix
# Build every date with sequence + explode, left join the sales, then fill with 0.
bounds = df.agg(F.min("day").alias("start"),
                F.max("day").alias("end"))
all_days = bounds.select(
    F.explode(F.sequence("start", "end")).alias("day"))
all_days.show()

# %% 11 · the fix, next step
filled = (all_days.join(df, "day", "left")
            .fillna(0, ["sales"]).orderBy("day"))
filled.show()

# %% 11 · follow-up: every day for every store
sales2 = spark.createDataFrame([("A", "2026-01-01", 5), ("A", "2026-01-03", 7),
                                ("B", "2026-01-02", 4)], ["store", "day", "qty"]) \
            .withColumn("day", F.to_date("day"))
days3 = spark.sql("SELECT explode(sequence(DATE'2026-01-01', DATE'2026-01-03')) AS day")
grid = sales2.select("store").distinct().crossJoin(days3)
grid.join(sales2, ["store", "day"], "left").fillna(0).orderBy("store", "day").show()


# ============================================================================================
# PATTERN 12: Overlapping Ranges
# ============================================================================================
# Meeting room bookings. Find every pair of bookings that overlap. Back-to-back (one ends
# when the next starts) is fine.

# %% 12 · data
rows = [(1, "09:00", "11:00"),
        (2, "10:00", "13:00"),
        (3, "13:00", "14:00"),
        (4, "08:00", "15:00"),
        (5, "16:00", "17:00")]
df = spark.createDataFrame(rows, ["id", "start", "end"])
df.show()

# %% 12 · the first thing most people try
# Why it is wrong: Checking only that A starts inside B misses pairs where B starts inside
# A.
a, b = df.alias("a"), df.alias("b")
(a.join(b, (F.col("a.id") < F.col("b.id")) &
           F.col("a.start").between(F.col("b.start"), F.col("b.end")))
  .select(F.col("a.id").alias("id1"), F.col("b.id").alias("id2"))
  .orderBy("id1", "id2").show())

# %% 12 · the fix
# Two ranges overlap when each one starts before the other ends.
a, b = df.alias("a"), df.alias("b")
pairs = (a.join(b, (F.col("a.id") < F.col("b.id")) &
                   (F.col("a.start") < F.col("b.end")) &
                   (F.col("b.start") < F.col("a.end")))
          .select(F.col("a.id").alias("id1"),
                  F.col("b.id").alias("id2"))
          .orderBy("id1", "id2"))
pairs.show()

# %% 12 · follow-up: what if back-to-back also counts as a clash?
(a.join(b, (F.col("a.id") < F.col("b.id")) &
           (F.col("a.start") <= F.col("b.end")) &
           (F.col("b.start") <= F.col("a.end")))
  .select(F.col("a.id").alias("id1"), F.col("b.id").alias("id2"))
  .orderBy("id1", "id2").show())


# ============================================================================================
# PATTERN 13: First and Last Value
# ============================================================================================
# On every order, show the customer's first product and their latest product.

# %% 13 · data
rows = [("Asha", "2026-01-05", "laptop"),
        ("Ravi", "2026-01-08", "phone"),
        ("Asha", "2026-01-20", "mouse"),
        ("Ravi", "2026-02-01", "case"),
        ("Asha", "2026-02-10", "bag")]
df = spark.createDataFrame(rows, ["customer", "order_date", "product"])
df.show()

# %% 13 · the first thing most people try
# Why it is wrong: With orderBy, the window stops at the current row, so last returns this
# row's own product.
w = Window.partitionBy("customer").orderBy("order_date")
(df.withColumn("first", F.first("product").over(w))
   .withColumn("last", F.last("product").over(w)).show())

# %% 13 · the fix
# Open the window to the whole group: unboundedPreceding to unboundedFollowing.
w = Window.partitionBy("customer").orderBy("order_date")
w_all = w.rowsBetween(Window.unboundedPreceding,
                      Window.unboundedFollowing)
result = (df.withColumn("first", F.first("product").over(w_all))
            .withColumn("last", F.last("product").over(w_all)))
result.show()

# %% 13 · follow-up: just one line per customer
(df.groupBy("customer")
   .agg(F.min_by("product", "order_date").alias("first"),
        F.max_by("product", "order_date").alias("last"))
   .orderBy("customer").show())


# ============================================================================================
# PATTERN 14: New vs Returning Customers
# ============================================================================================
# For each month, count the new customers (first order ever) and the returning customers
# (ordered before).

# %% 14 · data
rows = [("Asha", "2026-01-05"), ("Ravi", "2026-01-12"),
        ("Asha", "2026-02-03"), ("Neha", "2026-02-10"),
        ("Ravi", "2026-02-20"), ("Kiran", "2026-03-02"),
        ("Asha", "2026-03-15")]
df = (spark.createDataFrame(rows, ["customer", "order_date"])
        .withColumn("month", F.substring("order_date", 1, 7)))
df.show()

# %% 14 · the first thing most people try
# Why it is wrong: Counting distinct customers per month mixes new and old together.
(df.groupBy("month")
   .agg(F.countDistinct("customer").alias("customers"))
   .orderBy("month").show())

# %% 14 · the fix
# Find each customer's first month with min over a window. Same month = new, later =
# returning.
w = Window.partitionBy("customer")
tagged = df.withColumn("first_month", F.min("month").over(w))
tagged = tagged.withColumn("type",
    F.when(F.col("month") == F.col("first_month"), "new")
     .otherwise("returning"))
tagged.orderBy("customer", "order_date").show()

# %% 14 · the fix, next step
result = (tagged.groupBy("month").pivot("type")
                .agg(F.countDistinct("customer")).fillna(0))
result.orderBy("month").show()

# %% 14 · follow-up: of each month's new customers, how many came back later?
(tagged.groupBy("first_month")
   .agg(F.countDistinct("customer").alias("new"),
        F.countDistinct(F.when(F.col("type") == "returning", F.col("customer")))
         .alias("came_back"))
   .orderBy("first_month").show())


# ============================================================================================
# PATTERN 15: Conditional Aggregation
# ============================================================================================
# For each device, count the views, carts and buys, all in one line per device.

# %% 15 · data
rows = [("u1", "mobile", "view"), ("u2", "web", "view"),
        ("u1", "mobile", "cart"), ("u3", "mobile", "view"),
        ("u2", "web", "cart"), ("u1", "mobile", "buy"),
        ("u4", "web", "view"), ("u4", "web", "cart"),
        ("u5", "web", "view"), ("u4", "web", "buy")]
df = spark.createDataFrame(rows, ["user", "device", "event"])
df.show()

# %% 15 · the first thing most people try
# Why it is wrong: count on a 1 / 0 flag counts the zeros too. count only skips nulls.
buy = F.when(F.col("event") == "buy", 1).otherwise(0)
(df.groupBy("device").agg(F.count(buy).alias("buys"))
   .orderBy("device").show())

# %% 15 · the fix
# Make a 1 / 0 flag with when, then sum it.
def flag(e): return F.when(F.col("event") == e, 1).otherwise(0)
funnel = (df.groupBy("device")
            .agg(F.sum(flag("view")).alias("views"),
                 F.sum(flag("cart")).alias("carts"),
                 F.sum(flag("buy")).alias("buys")))
funnel.orderBy("device").show()

# %% 15 · follow-up: count works too, with no otherwise. And the conversion rate.
buys = F.count(F.when(F.col("event") == "buy", 1))
views = F.count(F.when(F.col("event") == "view", 1))
(df.groupBy("device")
   .agg(buys.alias("buys"), views.alias("views"),
        F.round(buys / views, 2).alias("conversion"))
   .orderBy("device").show())


# ============================================================================================
# PATTERN 16: String Aggregation
# ============================================================================================
# One line per customer, with all their products in one text, in the order they bought them.

# %% 16 · data
rows = [("Asha", "2026-01-20", "mouse"),
        ("Ravi", "2026-01-08", "phone"),
        ("Asha", "2026-01-05", "laptop"),
        ("Ravi", "2026-02-01", "case"),
        ("Asha", "2026-02-10", "bag"),
        ("Asha", "2026-02-15", "mouse")]
df = spark.createDataFrame(rows, ["customer", "order_date", "product"])
df.show()

# %% 16 · the first thing most people try
# Why it is wrong: collect_list does not promise any order.
(df.groupBy("customer")
   .agg(F.concat_ws(", ", F.collect_list("product"))
         .alias("products"))
   .orderBy("customer").show(truncate=False))

# %% 16 · the fix
# Collect (date, product) pairs, sort them, then join the products into one text.
pairs = F.collect_list(F.struct("order_date", "product"))
result = (df.groupBy("customer")
            .agg(F.array_sort(pairs).alias("items"))
            .select("customer",
                    F.concat_ws(", ", "items.product").alias("products")))
result.orderBy("customer").show(truncate=False)

# %% 16 · follow-up: each product only once, still in date order
(df.groupBy("customer")
   .agg(F.array_sort(pairs).alias("items"))
   .select("customer",
           F.concat_ws(", ", F.array_distinct("items.product"))
            .alias("products"))
   .orderBy("customer").show(truncate=False))


# ============================================================================================
# PATTERN 17: Explode and Flatten JSON
# ============================================================================================
# Turn nested orders into a flat table: one line per item, with the customer's name and
# city. Every order must appear.

# %% 17 · data
orders = [
  {"order_id": 1, "customer": {"name": "Asha", "city": "Delhi"},
   "items": [{"product": "laptop", "qty": 1}, {"product": "mouse", "qty": 2}]},
  {"order_id": 2, "customer": {"name": "Ravi", "city": "Pune"},
   "items": [{"product": "phone", "qty": 1}]},
  {"order_id": 3, "customer": {"name": "Neha", "city": "Delhi"},
   "items": []}]
rdd = spark.sparkContext.parallelize([json.dumps(o) for o in orders])
df = spark.read.json(rdd)
df.show(truncate=False)

# %% 17 · the first thing most people try
# Why it is wrong: explode drops an order whose item list is empty.
(df.select("order_id", "customer.name",
           F.explode("items").alias("item"))
   .select("order_id", "name", "item.product", "item.qty").show())

# %% 17 · the fix
# explode_outer keeps it, with nulls. customer.* opens the nested fields.
flat = (df.select("order_id", "customer.*",
                  F.explode_outer("items").alias("item"))
          .select("order_id", "city", "name",
                  "item.product", "item.qty"))
flat.show()

# %% 17 · follow-up: number the items inside each order
(df.select("order_id", F.posexplode_outer("items").alias("pos", "item"))
   .select("order_id", (F.col("pos") + 1).alias("item_no"), "item.product")
   .show())


# ============================================================================================
# PATTERN 18: Nulls Done Right
# ============================================================================================
# Find every customer who is not from Delhi. Customers with no city (null) are not from
# Delhi either.

# %% 18 · data
rows = [(1, "Asha", "Delhi"),
        (2, "Ravi", "Pune"),
        (3, "Neha", None),
        (4, "Kiran", "Mumbai"),
        (5, "Meera", None)]
df = spark.createDataFrame(rows, "id int, name string, city string")
df.show()

# %% 18 · the first thing most people try
# Why it is wrong: city != "Delhi" also drops the rows where city is null.
df.filter(F.col("city") != "Delhi").show()

# %% 18 · the fix
# null != "Delhi" is null, not true. eqNullSafe always gives true or false.
not_delhi = df.filter(~F.col("city").eqNullSafe("Delhi"))
# the long way: (F.col("city") != "Delhi") | F.col("city").isNull()
not_delhi.fillna("unknown", ["city"]).show()

# %% 18 · follow-up: null keys never match in a join
a = spark.createDataFrame([("Asha", None), ("Ravi", "Pune")], "name string, city string")
b = spark.createDataFrame([(None, 0), ("Pune", 5)], "city string, fee int")
print("normal join:   ", a.join(b, "city").count())
print("null-safe join:", a.join(b, a.city.eqNullSafe(b.city)).count())


# ============================================================================================
# PATTERN 19: Compare Two Snapshots
# ============================================================================================
# Yesterday's and today's customer table. Label every customer new, deleted, changed or
# unchanged.

# %% 19 · data
cols = ["id", "name", "city"]
old = spark.createDataFrame([(1, "Asha", "Delhi"), (2, "Ravi", "Pune"),
                             (3, "Neha", "Mumbai"), (4, "Kiran", "Delhi")], cols)
new = spark.createDataFrame([(1, "Asha", "Delhi"), (2, "Ravi", "Goa"),
                             (4, "Kiran", "Delhi"), (5, "Meera", "Pune")], cols)
old.show()
new.show()

# %% 19 · the first thing most people try
# Why it is wrong: An inner join only sees ids in both tables. New and deleted rows
# disappear.
(old.alias("o").join(new.alias("n"), "id")
   .select("id",
           F.when(F.col("o.city") == F.col("n.city"), "unchanged")
            .otherwise("changed").alias("status"))
   .orderBy("id").show())

# %% 19 · the fix
# Full outer join. Missing on the old side = new, missing on the new side = deleted.
j = old.alias("o").join(new.alias("n"), "id", "full")
status = (F.when(F.col("o.name").isNull(), "new")
           .when(F.col("n.name").isNull(), "deleted")
           .when(F.col("o.city") != F.col("n.city"), "changed")
           .otherwise("unchanged"))
result = j.select("id",
                  F.col("o.city").alias("old_city"),
                  F.col("n.city").alias("new_city"),
                  status.alias("status"))
result.orderBy("id").show()

# %% 19 · follow-up: many columns? compare one hash instead
check = ["name", "city"]
def h(d): return d.withColumn("h", F.sha2(F.concat_ws("|", *check), 256))
(h(old).alias("o").join(h(new).alias("n"), "id", "full")
   .filter(~F.col("o.h").eqNullSafe(F.col("n.h")))
   .select("id").orderBy("id").show())


# ============================================================================================
# PATTERN 20: Broadcast Joins and Skew
# ============================================================================================
# Join a big orders table to a tiny countries table, fast. 80% of the orders are from one
# country.

# %% 20 · data
orders = (spark.range(10000).withColumnRenamed("id", "order_id")
    .withColumn("code", F.when(F.col("order_id") % 10 < 8, "IN")
                         .when(F.col("order_id") % 10 == 8, "US")
                         .otherwise("UK")))
countries = spark.createDataFrame(
    [("IN", "India"), ("US", "United States"), ("UK", "United Kingdom")],
    ["code", "country"])

NOISE = r"#\d+L?|, (\[plan|ENSURE|Build|Inner).*| Hashed.*"
def plan(df):  # print only the join and shuffle steps Spark will run
    text = df._jdf.queryExecution().executedPlan().toString()
    for line in text.split("\n"):
        step = re.sub(NOISE, "", line.strip(" :+-"))
        if "Join" in step or "Exchange" in step: print(step)

orders.groupBy("code").count().orderBy("code").show()

# %% 20 · the first thing most people try (as if Spark can't tell countries is small)
# Why it is wrong: A normal shuffle join moves both tables. All rows of the biggest key land
# on one task.
spark.conf.set("spark.sql.autoBroadcastJoinThreshold", -1)
plan(orders.join(countries, "code"))

# %% 20 · the fix
# Broadcast the small table: every worker gets a copy and the big table does not move.
joined = orders.join(F.broadcast(countries), "code")
plan(joined)
joined.groupBy("country").count().orderBy("country").show()

# %% 20 · follow-up: both tables big? salt the hot key
N = 4
s_orders = orders.withColumn("salt", F.col("order_id") % N)
s_countries = countries.withColumn("salt", F.explode(F.sequence(F.lit(0), F.lit(N - 1))))
j = s_orders.join(s_countries, ["code", "salt"])
j.groupBy("code", "salt").count().orderBy("code", "salt").show()

# back to the default join setting (pattern 20 switched it off)
spark.conf.unset("spark.sql.autoBroadcastJoinThreshold")
