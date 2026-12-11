# Who gets flagged, and why

Output of `01-bot-detection/sql/bot_likely_users.sql` on the synthetic dataset.

| bot_signal                                   |   users |   user_days |   conversions |   pct_of_user_days |   with_stale_browser |   with_foreign_domain |   with_zero_conversion_city |   with_out_of_market |
|:---------------------------------------------|--------:|------------:|--------------:|-------------------:|---------------------:|----------------------:|----------------------------:|---------------------:|
| Flagged: 2+ fingerprints                     |    5743 |        8687 |             0 |               11   |                   56 |                    33 |                        5738 |                 5712 |
| Flagged: out-of-market region                |    1864 |        1864 |             0 |                2.4 |                    0 |                     0 |                           0 |                 1864 |
| Flagged: stale browser                       |       4 |         211 |             0 |                0.3 |                    4 |                     0 |                           0 |                    0 |
| Interacted (not flagged)                     |   31668 |       66560 |          3147 |               84.5 |                    0 |                     0 |                          54 |                   70 |
| No interaction, no fingerprint (not flagged) |    1315 |        1416 |             0 |                1.8 |                    0 |                     0 |                           0 |                    0 |
