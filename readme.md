# Python & PySpark Interview Questions

A collection of 40 hands-on Jupyter notebooks covering common Python coding and PySpark data-engineering interview patterns:

- **`Python-Questions/`** — 20 Python notebooks (mostly brute-force → optimized, with follow-up variations).
- **`Pyspark_Patterns/`** — 20 PySpark notebooks (common pitfall → fix → follow-up), plus a combined script (`20_pyspark_patterns.py`) and notes PDF (`PySpark_Patterns_Notes.pdf`).

## Python Questions

| # | Notebook | Pattern / Topic | Approaches & Follow-ups | Visual |
|---|----------|----------------|-------------------------|--------|
| 01 | [01_frequency_counting.ipynb](Python-Questions/01_frequency_counting.ipynb) | Frequency Counting | `dict` counting, `max(..., key=counts.get)`, `Counter.most_common()`; follow-up: first unique character | — |
| 02 | [02_dedupe_keep_order.ipynb](Python-Questions/02_dedupe_keep_order.ipynb) | Deduplication (Preserve Order) | `seen` set + list, `dict.fromkeys()`; follow-up: first event per user | — |
| 03 | [03_two_Sum.ipynb](Python-Questions/03_two_Sum.ipynb) | Hash Set / Lookup (Two Sum) | Brute-force nested loop, hash set complement lookup, returning pair indices with a `dict` | — |
| 04 | [04_Groupping_by_key.ipynb](Python-Questions/04_Groupping_by_key.ipynb) | Grouping & Aggregation | Nested loop vs single-pass `dict` totals by city; follow-up: max sale per city | — |
| 05 | [05_set_operations.ipynb](Python-Questions/05_set_operations.ipynb) | Set Operations | Nested loop, set membership lookup, direct set ops (`&`, `\|`, `-`) | [Venn diagram](images/set_operations_venn.jpg) |
| 06 | [06_custom_Sort.ipynb](Python-Questions/06_custom_Sort.ipynb) | Custom Sorting | Multi-key sort with `(-score, name)` key function | — |
| 07 | [07_top_k.ipynb](Python-Questions/07_top_k.ipynb) | Top-K / Heap | `heapq.nlargest()`; follow-up: `heapq.nsmallest()` | — |
| 08 | [08_second_highest.ipynb](Python-Questions/08_second_highest.ipynb) | Single-Pass Tracking | Second largest unique value without sorting (two-pass vs single-pass, handles duplicates & negatives) | — |
| 09 | [09_two_pointers.ipynb](Python-Questions/09_two_pointers.ipynb) | Two Pointers | Palindrome check: string slicing vs inward two-pointer scan | — |
| 10 | [10_sliding_window.ipynb](Python-Questions/10_sliding_window.ipynb) | Sliding Window | Peak `k`-day sales window returning `(best_total, start_day)` | — |
| 11 | [11_prefix_sum.ipynb](Python-Questions/11_prefix_sum.ipynb) | Prefix Sum | 1-indexed range sum queries `(a, b)`: repeated slicing vs prefix array | — |
| 12 | [12_consective_Streaks.ipynb](Python-Questions/12_consective_Streaks.ipynb) | Consecutive Streaks | Prompt and sample input *(solution pending)* | — |
| 13 | [13_Merge_Intervals.ipynb](Python-Questions/13_Merge_Intervals.ipynb) | Merge Intervals | Merge overlapping/touching bookings (iterative vs sorted single-pass); follow-up: total busy hours | [Interval plan](images/merge_overlapping_bookings.jpg) |
| 14 | [14_stack_brackets.ipynb](Python-Questions/14_stack_brackets.ipynb) | Stack | Balanced brackets `() [] {}`: repeated string replacement vs stack | — |
| 15 | [15_Flatten_json.ipynb](Python-Questions/15_Flatten_json.ipynb) | Recursion / Nested Data | Flatten nested `dict` into dot-separated keys | — |
| 16 | [16_parse_logs.ipynb](Python-Questions/16_parse_logs.ipynb) | Log Parsing | Average response time per endpoint with `defaultdict`, skipping malformed lines | — |
| 17 | [17_join_lists.ipynb](Python-Questions/17_join_lists.ipynb) | Hash Join | Enrich orders with product prices: nested loop vs `price_map` lookup | — |
| 18 | [18_chunking.ipynb](Python-Questions/18_chunking.ipynb) | Batching / Chunking | Split IDs into fixed-size batches: manual loop vs `range` slicing helper | — |
| 19 | [19_reshape_records.ipynb](Python-Questions/19_reshape_records.ipynb) | Data Reshaping | Convert columnar `dict` of lists to a list of row `dict`s | — |
| 20 | [20_binary_Search.ipynb](Python-Questions/20_binary_Search.ipynb) | Binary Search | Linear scan vs binary search; follow-up: first position with duplicates | [Search plan](images/binary_search_plan.jpg) |

## PySpark Patterns

| # | Notebook | Pattern / Topic | Fix & Follow-ups |
|---|----------|----------------|------------------|
| 01 | [01_deduplication_keep_the_latest_row.ipynb](Pyspark_Patterns/01_deduplication_keep_the_latest_row.ipynb) | Deduplication: Keep the Latest Row | `row_number()` over window vs `dropDuplicates`; follow-up: `max_by()` without a window |
| 02 | [02_top_n_per_group.ipynb](Pyspark_Patterns/02_top_n_per_group.ipynb) | Top N per Group | `dense_rank()` partitioned by dept; follow-up: `row_number` vs `rank` vs `dense_rank` |
| 03 | [03_running_total.ipynb](Pyspark_Patterns/03_running_total.ipynb) | Running Total | `sum()` with `orderBy` window; follow-up: handling ties with `rowsBetween(unboundedPreceding, currentRow)` |
| 04 | [04_moving_average.ipynb](Pyspark_Patterns/04_moving_average.ipynb) | Moving Average | 3-day rolling average via `rowsBetween(-2, 0)`; follow-up: show only when 3 full days exist |
| 05 | [05_month_over_month_growth.ipynb](Pyspark_Patterns/05_month_over_month_growth.ipynb) | Month-over-Month Growth | Parse month to number before ordering + `lag()`; follow-up: `lag` vs `lead` |
| 06 | [06_gaps_and_islands.ipynb](Pyspark_Patterns/06_gaps_and_islands.ipynb) | Gaps and Islands | `date_sub(login_date, row_number)` streak grouping; follow-up: longest streak |
| 07 | [07_sessionization.ipynb](Pyspark_Patterns/07_sessionization.ipynb) | Sessionization | Flag >30-min gaps with `lag()` + running sum for session IDs; follow-up: one row per session |
| 08 | [08_pivot_and_unpivot.ipynb](Pyspark_Patterns/08_pivot_and_unpivot.ipynb) | Pivot and Unpivot | `groupBy().pivot().sum()`; follow-up: `unpivot()` back to long format |
| 09 | [09_semi_and_anti_joins.ipynb](Pyspark_Patterns/09_semi_and_anti_joins.ipynb) | Semi and Anti Joins | `left_semi` and `left_anti` joins; follow-up: `NOT IN` pitfall with `NULL`s (`spark.sql`) |
| 10 | [10_self_join.ipynb](Pyspark_Patterns/10_self_join.ipynb) | Self Join | Left self-join with aliases to keep CEO row; follow-up: employees earning more than their manager |
| 11 | [11_fill_missing_dates.ipynb](Pyspark_Patterns/11_fill_missing_dates.ipynb) | Fill Missing Dates | Generate date spine via `sequence` + `explode`, left join + `fillna(0)`; follow-up: every day per store via `crossJoin` |
| 12 | [12_overlapping_ranges.ipynb](Pyspark_Patterns/12_overlapping_ranges.ipynb) | Overlapping Ranges | Self-join with `a.start < b.end` and `b.start < a.end`; follow-up: `<=` to treat back-to-back as overlap |
| 13 | [13_first_and_last_value.ipynb](Pyspark_Patterns/13_first_and_last_value.ipynb) | First and Last Value | `first()` / `last()` with `rowsBetween(unboundedPreceding, unboundedFollowing)`; follow-up: `min_by` / `max_by` |
| 14 | [14_new_vs_returning_customers.ipynb](Pyspark_Patterns/14_new_vs_returning_customers.ipynb) | New vs Returning Customers | `min(month)` over customer window + `pivot`; follow-up: cohort retention (`came_back`) |
| 15 | [15_conditional_aggregation.ipynb](Pyspark_Patterns/15_conditional_aggregation.ipynb) | Conditional Aggregation | `sum(when(..., 1).otherwise(0))`; follow-ups: `count(when(..., 1))` + conversion rate, and SQL equivalent (`spark.sql`) |
| 16 | [16_string_aggregation.ipynb](Pyspark_Patterns/16_string_aggregation.ipynb) | String Aggregation | `array_sort` on `collect_list(struct(order_date, product))` + `concat_ws`; follow-up: `array_distinct` keeping date order |
| 17 | [17_explode_and_flatten_json.ipynb](Pyspark_Patterns/17_explode_and_flatten_json.ipynb) | Explode and Flatten JSON | `explode_outer` + `customer.*`; follow-up: `posexplode_outer` *(classic Spark: uses `sparkContext`)* |
| 18 | [18_nulls_done_right.ipynb](Pyspark_Patterns/18_nulls_done_right.ipynb) | Nulls Done Right | Null-safe filtering with `~eqNullSafe()`; follow-up: null-safe joins |
| 19 | [19_compare_two_snapshots.ipynb](Pyspark_Patterns/19_compare_two_snapshots.ipynb) | Compare Two Snapshots | Full outer join to classify `new`/`deleted`/`changed`/`unchanged`; follow-up: `sha2(concat_ws(...), 256)` hash comparison |
| 20 | [20_broadcast_joins_and_skew.ipynb](Pyspark_Patterns/20_broadcast_joins_and_skew.ipynb) | Broadcast Joins and Skew | `F.broadcast()` for small dimension table; follow-up: salting hot keys *(classic Spark: uses `_jdf`)* |

Additional files in `Pyspark_Patterns/`:
- [20_pyspark_patterns.py](Pyspark_Patterns/20_pyspark_patterns.py) — all 20 PySpark patterns in a single `# %%` cell-delimited Python script.
- [PySpark_Patterns_Notes.pdf](Pyspark_Patterns/PySpark_Patterns_Notes.pdf) — companion reference notes PDF.

## Repository Structure

```text
Python-Interview-Questions/
├── Python-Questions/
│   └── 01_frequency_counting.ipynb ... 20_binary_Search.ipynb
├── Pyspark_Patterns/
│   ├── 01_deduplication_keep_the_latest_row.ipynb ... 20_broadcast_joins_and_skew.ipynb
│   ├── 20_pyspark_patterns.py
│   ├── PySpark_Patterns_Notes.pdf
│   └── test.ipynb
├── images/
│   ├── binary_search_plan.jpg
│   ├── merge_overlapping_bookings.jpg
│   └── set_operations_venn.jpg
└── readme.md
```

## Getting Started

- **Python notebooks** (`Python-Questions/`) use only the Python standard library (e.g., `collections`, `heapq`).
- **PySpark notebooks** (`Pyspark_Patterns/`) target **Spark 3.5** (tested on 3.5.1) using `local[1]` so output order stays deterministic. Note that patterns **17** and **20** use classic Spark features (`sparkContext` and `_jdf`) and will not run on Databricks serverless / Spark Connect.

1. Activate your virtual environment (if using the local `myvenv`):
   ```powershell
   .\myvenv\Scripts\Activate.ps1
   ```
2. Open the folder in VS Code (with the Jupyter extension) or launch Jupyter:
   ```powershell
   jupyter notebook
   ```
3. Run the notebooks in order or jump directly to any pattern above.

## Notes / To Review

- `Python-Questions/05_set_operations.ipynb`: In `ordered_both_months` ("Smart way"), `feb_Set = set()` should be initialized with `feb` (`set(feb)`).
- `Python-Questions/06_custom_Sort.ipynb`: `("Asha,90")` in `students` is missing a closing quote/comma split (`("Asha", 90)`).
- `Python-Questions/12_consective_Streaks.ipynb`: Only contains the problem statement and sample input; solution still needs to be added.
- `Python-Questions/16_parse_logs.ipynb`: Kept on the review list (`check 16_parse_logs` from the previous README).
- `Python-Questions/18_chunking.ipynb`: The manual batching loop omits flushing the final partial batch (`[107]`), whereas the `chunk()` function handles it.
