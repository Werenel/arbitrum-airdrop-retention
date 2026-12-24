"""Stage 4: daily ARB and ETH prices in USDT from Binance public market data (no key).

Price = volume-weighted average of the UTC day, which is less sensitive to the
extreme first minutes of ARB trading than open, high or close.
"""
import csv
import json
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "data/prices_daily.csv"
URL = "https://data-api.binance.vision/api/v3/klines?symbol={}&interval=1d&startTime={}&endTime={}&limit=1000"
ms = lambda y, m, d: int(datetime(y, m, d, tzinfo=timezone.utc).timestamp() * 1000)

rows = []
for symbol, name, start in [("ARBUSDT", "ARB", ms(2023, 3, 23)), ("ETHUSDT", "ETH", ms(2022, 9, 5))]:
    with urllib.request.urlopen(URL.format(symbol, start, ms(2023, 12, 31)), timeout=30) as r:
        for k in json.load(r):
            day = datetime.fromtimestamp(k[0] / 1000, timezone.utc).date()
            rows.append([day, name, round(float(k[7]) / float(k[5]), 6), float(k[2]), float(k[3]), float(k[4])])
with OUT.open("w", newline="\n", encoding="utf-8") as f:
    w = csv.writer(f, lineterminator="\n")
    w.writerow(["day", "asset", "vwap_usd", "high", "low", "close"])
    w.writerows(rows)
for a in ("ARB", "ETH"):
    v = [r for r in rows if r[1] == a]
    print(a, len(v), "days", v[0], v[-1])
