# Drilldown evidence pack (week of 2026-11-23 vs previous 4-week average)

Output of `02-anomaly-explainer/sql/drilldown.sql` on the synthetic dataset.

| dimension       | value          |   sessions_baseline |   sessions_now |   sessions_pct |   conv_baseline |   conv_now |   conv_pct |   cvr_baseline_pct |   cvr_now_pct |
|:----------------|:---------------|--------------------:|---------------:|---------------:|----------------:|-----------:|-----------:|-------------------:|--------------:|
| browser         | Chrome         |                6025 |           5898 |           -2.1 |             233 |        200 |      -14.3 |               3.87 |          3.39 |
| browser         | Edge           |                 842 |            877 |            4.2 |              39 |         41 |        4.5 |               4.66 |          4.68 |
| browser         | Firefox        |                 450 |            421 |           -6.3 |              18 |         15 |      -14.3 |               3.89 |          3.56 |
| browser         | Safari         |                2595 |           2538 |           -2.2 |             125 |         42 |      -66.5 |               4.83 |          1.65 |
| channel_group   | Direct         |                1732 |           1777 |            2.6 |              62 |         41 |      -33.9 |               3.58 |          2.31 |
| channel_group   | Email          |                 525 |            519 |           -1.1 |              47 |         27 |      -41.9 |               8.86 |          5.2  |
| channel_group   | Organic Search |                3054 |           3079 |            0.8 |             113 |         74 |      -34.5 |               3.7  |          2.4  |
| channel_group   | Paid Search    |                1971 |           1981 |            0.5 |             123 |         92 |      -25.2 |               6.24 |          4.64 |
| channel_group   | Paid Social    |                1770 |           1517 |          -14.3 |              53 |         46 |      -12.8 |               2.98 |          3.03 |
| channel_group   | Referral       |                 859 |            861 |            0.3 |              18 |         18 |        0   |               2.1  |          2.09 |
| device_category | desktop        |                3468 |           3474 |            0.2 |             101 |         76 |      -24.8 |               2.91 |          2.19 |
| device_category | mobile         |                4271 |           4171 |           -2.3 |             199 |        146 |      -26.6 |               4.66 |          3.5  |
| device_category | tablet         |                2173 |           2089 |           -3.8 |             115 |         76 |      -34.1 |               5.3  |          3.64 |
| region          | APAC           |                 238 |            297 |           24.8 |               0 |          0 |      nan   |               0    |          0    |
| region          | EMEA           |                2238 |           2239 |            0.1 |              92 |         73 |      -20.2 |               4.09 |          3.26 |
| region          | LATAM          |                2743 |           2461 |          -10.3 |             139 |         93 |      -32.9 |               5.05 |          3.78 |
| region          | NA             |                4693 |           4737 |            0.9 |             185 |        132 |      -28.7 |               3.95 |          2.79 |
