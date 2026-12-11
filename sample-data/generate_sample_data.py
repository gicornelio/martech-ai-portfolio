"""Generate the synthetic web-sessions dataset used by projects 01 and 02.

Everything here is invented. It mimics the shape of a GA4-style session table
(one row per session) and plants three known problems so the queries and
agents have something real to find:

1. Bot-like traffic: a small pool of users on a stale Chrome build, coming from
   data-center cities (some outside the acquisition markets), with ~0s
   engagement and zero conversions.
   Bots also hit a country domain that doesn't match their location (foreign domain).
1b. An out-of-market surge: in October, thousands of one-page Direct visits from a
   country outside the acquisition markets, with no interaction and no conversions,
   plus a few real visitors from the same country who browse normally.
2. A media drop: Paid Social traffic in LATAM falls ~45% in the last week.
3. A tracking break: conversions from Safari fall ~65% in the last week while
   Safari traffic stays flat.

Run:  python3 sample-data/generate_sample_data.py
(writes sample-data/web_sessions.csv.gz; DuckDB reads the .gz directly)
"""

import csv
import gzip
import random
from datetime import date, timedelta
from pathlib import Path

random.seed(42)

START = date(2026, 10, 5)   # Monday
END = date(2026, 11, 29)    # Sunday -> 8 full weeks
LAST_WEEK_START = date(2026, 11, 23)

GEO = {
    "NA": {"United States": ["New York", "Chicago", "Austin", "Seattle"], "Canada": ["Toronto", "Vancouver"]},
    "LATAM": {"Brazil": ["Sao Paulo", "Rio de Janeiro", "Curitiba"], "Mexico": ["Mexico City", "Guadalajara"]},
    "EMEA": {"United Kingdom": ["London", "Manchester"], "Germany": ["Berlin", "Munich"]},
}
LANG = {"United States": "en-us", "Canada": "en-ca", "Brazil": "pt-br", "Mexico": "es-mx",
        "United Kingdom": "en-gb", "Germany": "de-de"}
REGION_WEIGHT = {"NA": 1.0, "LATAM": 0.7, "EMEA": 0.5}

CHANNELS = {  # base daily sessions per region at weight 1.0, conversion rate
    "Organic Search": (180, 0.040),
    "Paid Search": (135, 0.060),
    "Paid Social": (120, 0.030),
    "Direct": (90, 0.050),
    "Email": (36, 0.080),
    "Referral": (30, 0.045),
}
BROWSERS = [("Chrome", 0.55, range(128, 132)), ("Safari", 0.30, range(17, 19)),
            ("Edge", 0.10, range(128, 132)), ("Firefox", 0.05, range(130, 133))]
# Bot fingerprints: data-center cities. The first three are inside the
# acquisition markets; the last two are outside them (out-of-market region).
DATACENTER_CITIES = [("NA", "United States", "Ashburn"), ("NA", "United States", "Boardman"),
                     ("NA", "United States", "Council Bluffs"),
                     ("APAC", "Singapore", "Singapore"), ("EMEA", "Netherlands", "Amsterdam")]
LANDING_PAGES = ["/", "/pricing", "/search", "/blog/guide", "/partners", "/signup"]
# country domains: a visitor should only land on their own country's domain
COUNTRY_DOMAIN = {"Canada": "example.ca", "Brazil": "example.com.br", "Mexico": "example.com.mx",
                  "United Kingdom": "example.co.uk", "Germany": "example.de"}
SURGE_START, SURGE_END = date(2026, 10, 5), date(2026, 10, 25)
SURGE_CITIES = ["Hanoi", "Ho Chi Minh City", "Da Nang", "Hai Phong"]


def pick_browser():
    r, acc = random.random(), 0.0
    for name, share, versions in BROWSERS:
        acc += share
        if r <= acc:
            return name, random.choice(list(versions))
    return "Chrome", 131


def main():
    out = Path(__file__).parent / "web_sessions.csv.gz"
    human_pool = [f"u{n:06d}" for n in range(1, 40001)]
    bot_pool = [f"u9{n:05d}" for n in range(1, 61)]
    # each bot keeps one fixed fingerprint (location + language); separate RNG
    # so the human traffic stays identical to earlier versions of the dataset
    bot_rng = random.Random(7)
    extra_rng = random.Random(11)   # hostname + interaction events (keeps the main sequence)
    surge_rng = random.Random(23)   # out-of-market surge
    surge_n = 0
    bot_fp = {b: (bot_rng.choice(DATACENTER_CITIES), bot_rng.choice(["en-us", "zh-cn", "(not set)"]))
              for b in bot_pool}
    # about half of the bots land on a country domain that isn't theirs
    bot_host = {b: (bot_rng.choice(list(COUNTRY_DOMAIN.values())) if bot_rng.random() < 0.5
                    else "example.com") for b in bot_pool}
    rows, sid = [], 0
    d = START
    while d <= END:
        last_week = d >= LAST_WEEK_START
        weekday_factor = 0.85 if d.weekday() >= 5 else 1.0
        for region, countries in GEO.items():
            for channel, (base, cvr) in CHANNELS.items():
                n = base * REGION_WEIGHT[region] * weekday_factor * random.uniform(0.9, 1.1)
                if last_week and region == "LATAM" and channel == "Paid Social":
                    n *= 0.55  # planted media drop
                for _ in range(int(n)):
                    sid += 1
                    country = random.choice(list(countries))
                    browser, version = pick_browser()
                    conv_rate = cvr
                    if last_week and browser == "Safari":
                        conv_rate *= 0.35  # planted tracking break
                    engaged = int(random.expovariate(1 / 95))
                    rows.append({
                        "event_date": d.isoformat(), "user_pseudo_id": random.choice(human_pool),
                        "session_id": f"s{sid:08d}", "region": region, "country": country,
                        "city": random.choice(countries[country]), "language": LANG[country],
                        "browser": browser, "browser_version": version,
                        "device_category": random.choice(["desktop", "mobile", "mobile", "tablet"]),
                        "channel_group": channel, "landing_page": random.choice(LANDING_PAGES),
                        "engaged_seconds": engaged, "pageviews": max(1, int(engaged / 40) + 1),
                        "conversions": 1 if random.random() < conv_rate else 0,
                    })
                    r = rows[-1]
                    r["hostname"] = (COUNTRY_DOMAIN[country] if country in COUNTRY_DOMAIN
                                     and extra_rng.random() < 0.4 else "example.com")
                    # events beyond session_start / page_view (scroll, click, engagement, purchase)
                    r["interaction_events"] = (extra_rng.randint(1, 8)
                                               if engaged >= 10 or r["conversions"] else 0)
        # planted bots: ~180 sessions a day, attributed to Direct / Referral / Organic
        for _ in range(random.randint(150, 210)):
            sid += 1
            random.choice(range(3))  # keeps the main random sequence unchanged
            bot = random.choice(bot_pool)
            (region, country, city), language = bot_fp[bot]
            random.choice(["en-us", "zh-cn", "(not set)"])  # same reason
            rows.append({
                "event_date": d.isoformat(), "user_pseudo_id": bot,
                "session_id": f"s{sid:08d}", "region": region, "country": country, "city": city,
                "language": language,
                "browser": "Chrome", "browser_version": 109, "device_category": "desktop",
                "channel_group": random.choice(["Direct", "Referral", "Organic Search"]),
                "landing_page": random.choice(["/", "/pricing"]),
                "engaged_seconds": random.choice([0, 0, 0, 1]), "pageviews": 1, "conversions": 0,
                "hostname": bot_host[bot], "interaction_events": 0,
            })
        # out-of-market surge (one-page Direct visits) + a few real visitors from there
        if SURGE_START <= d <= SURGE_END:
            for _ in range(surge_rng.randint(300, 420)):
                surge_n += 1
                rows.append({
                    "event_date": d.isoformat(), "user_pseudo_id": f"c{surge_n:07d}",
                    "session_id": f"c{surge_n:08d}", "region": "Other", "country": "Vietnam",
                    "city": surge_rng.choice(SURGE_CITIES), "language": "vi-vn",
                    "browser": surge_rng.choice(["Chrome", "Chrome", "Safari"]),
                    "browser_version": None, "device_category": surge_rng.choice(["desktop", "mobile"]),
                    "channel_group": "Direct", "landing_page": "/", "engaged_seconds": 0,
                    "pageviews": 1, "conversions": 0, "hostname": "example.com",
                    "interaction_events": 0,
                })
                r = rows[-1]
                r["browser_version"] = 131 if r["browser"] == "Chrome" else 18  # current versions
            for _ in range(surge_rng.randint(2, 5)):
                surge_n += 1
                engaged = int(surge_rng.expovariate(1 / 120)) + 15
                rows.append({
                    "event_date": d.isoformat(), "user_pseudo_id": f"c{surge_n:07d}",
                    "session_id": f"c{surge_n:08d}", "region": "Other", "country": "Vietnam",
                    "city": surge_rng.choice(SURGE_CITIES), "language": "vi-vn",
                    "browser": "Safari", "browser_version": 18, "device_category": "mobile",
                    "channel_group": surge_rng.choice(["Organic Search", "Direct"]),
                    "landing_page": surge_rng.choice(["/search", "/pricing"]),
                    "engaged_seconds": engaged, "pageviews": engaged // 40 + 2,
                    "conversions": 1 if surge_rng.random() < 0.04 else 0,
                    "hostname": "example.com", "interaction_events": surge_rng.randint(2, 8),
                })
        d += timedelta(days=1)

    with gzip.open(out, "wt", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0]))
        w.writeheader()
        w.writerows(rows)
    print(f"wrote {len(rows):,} sessions to {out}")


if __name__ == "__main__":
    main()
