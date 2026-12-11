# Traffic impact by channel

Output of `01-bot-detection/sql/traffic_impact.sql` on the synthetic dataset.

| channel_group   |   user_days_all |   user_days_clean |   pct_bot_likely |   cvr_all_pct |   cvr_clean_pct |
|:----------------|----------------:|------------------:|-----------------:|--------------:|----------------:|
| Direct          |           18972 |             10365 |             45.4 |          2.62 |            4.79 |
| Referral        |            4394 |              3387 |             22.9 |          2.98 |            3.87 |
| Organic Search  |           22013 |             20865 |              5.2 |          3.99 |            4.21 |
| Email           |            4097 |              4097 |              0   |          8.01 |            8.01 |
| Paid Search     |           15580 |             15580 |              0   |          5.78 |            5.78 |
| Paid Social     |           13682 |             13682 |              0   |          2.99 |            2.99 |
