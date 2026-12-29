# Python Interview Questions

A collection of 20 hands-on Jupyter notebooks covering common Python coding and data-engineering interview patterns. Most notebooks start with a straightforward (brute-force) solution and step through an optimized approach, often with a follow-up variation.

## Notebooks

| # | Notebook | Pattern / Topic | Approaches & Follow-ups | Visual |
|---|----------|----------------|-------------------------|--------|
| 01 | [01_frequency_counting.ipynb](01_frequency_counting.ipynb) | Frequency Counting | `dict` counting, `max(..., key=counts.get)`, `Counter.most_common()`; follow-up: first unique character | — |
| 02 | [02_dedupe_keep_order.ipynb](02_dedupe_keep_order.ipynb) | Deduplication (Preserve Order) | `seen` set + list, `dict.fromkeys()`; follow-up: first event per user | — |
| 03 | [03_two_Sum.ipynb](03_two_Sum.ipynb) | Hash Set / Lookup (Two Sum) | Brute-force nested loop, hash set complement lookup, returning pair indices with a `dict` | — |
| 04 | [04_Groupping_by_key.ipynb](04_Groupping_by_key.ipynb) | Grouping & Aggregation | Nested loop vs single-pass `dict` totals by city; follow-up: max sale per city | — |
| 05 | [05_set_operations.ipynb](05_set_operations.ipynb) | Set Operations | Nested loop, set membership lookup, direct set ops (`&`, `\|`, `-`) | [Venn diagram](images/set_operations_venn.jpg) |
| 06 | [06_custom_Sort.ipynb](06_custom_Sort.ipynb) | Custom Sorting | Multi-key sort with `(-score, name)` key function | — |
| 07 | [07_top_k.ipynb](07_top_k.ipynb) | Top-K / Heap | `heapq.nlargest()`; follow-up: `heapq.nsmallest()` | — |
| 08 | [08_second_highest.ipynb](08_second_highest.ipynb) | Single-Pass Tracking | Second largest unique value without sorting (two-pass vs single-pass, handles duplicates & negatives) | — |
| 09 | [09_two_pointers.ipynb](09_two_pointers.ipynb) | Two Pointers | Palindrome check: string slicing vs inward two-pointer scan | — |
| 10 | [10_sliding_window.ipynb](10_sliding_window.ipynb) | Sliding Window | Peak `k`-day sales window returning `(best_total, start_day)` | — |
| 11 | [11_prefix_sum.ipynb](11_prefix_sum.ipynb) | Prefix Sum | 1-indexed range sum queries `(a, b)`: repeated slicing vs prefix array | — |
| 12 | [12_consective_Streaks.ipynb](12_consective_Streaks.ipynb) | Consecutive Streaks | Prompt and sample input *(solution pending)* | — |
| 13 | [13_Merge_Intervals.ipynb](13_Merge_Intervals.ipynb) | Merge Intervals | Merge overlapping/touching bookings (iterative vs sorted single-pass); follow-up: total busy hours | [Interval plan](images/merge_overlapping_bookings.jpg) |
| 14 | [14_stack_brackets.ipynb](14_stack_brackets.ipynb) | Stack | Balanced brackets `() [] {}`: repeated string replacement vs stack | — |
| 15 | [15_Flatten_json.ipynb](15_Flatten_json.ipynb) | Recursion / Nested Data | Flatten nested `dict` into dot-separated keys | — |
| 16 | [16_parse_logs.ipynb](16_parse_logs.ipynb) | Log Parsing | Average response time per endpoint with `defaultdict`, skipping malformed lines | — |
| 17 | [17_join_lists.ipynb](17_join_lists.ipynb) | Hash Join | Enrich orders with product prices: nested loop vs `price_map` lookup | — |
| 18 | [18_chunking.ipynb](18_chunking.ipynb) | Batching / Chunking | Split IDs into fixed-size batches: manual loop vs `range` slicing helper | — |
| 19 | [19_reshape_records.ipynb](19_reshape_records.ipynb) | Data Reshaping | Convert columnar `dict` of lists to a list of row `dict`s | — |
| 20 | [20_binary_Search.ipynb](20_binary_Search.ipynb) | Binary Search | Linear scan vs binary search; follow-up: first position with duplicates | [Search plan](images/binary_search_plan.jpg) |

## Repository Structure

```text
Python-Interview-Questions/
├── 01_frequency_counting.ipynb ... 20_binary_Search.ipynb
├── images/
│   ├── binary_search_plan.jpg
│   ├── merge_overlapping_bookings.jpg
│   └── set_operations_venn.jpg
└── readme.md
```

## Getting Started

All notebooks use only the Python standard library (e.g., `collections`, `heapq`). No extra packages are required beyond Jupyter.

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

- `05_set_operations.ipynb`: In `ordered_both_months` ("Smart way"), `feb_Set = set()` should be initialized with `feb` (`set(feb)`).
- `12_consective_Streaks.ipynb`: Only contains the problem statement and sample input; solution still needs to be added.
- `16_parse_logs.ipynb`: Kept on the review list (`check 16_parse_logs` from the previous README).
- `18_chunking.ipynb`: The manual batching loop omits flushing the final partial batch (`[107]`), whereas the `chunk()` function handles it.
- `06_custom_Sort.ipynb`: `("Asha,90")` in `students` is missing a closing quote/comma split (`("Asha", 90)`).
