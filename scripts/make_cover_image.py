"""Fetch a Sentinel-2 true-colour crop of Nairobi for the technical-doc cover (A4 portrait aspect).

Usage: python scripts/make_cover_image.py  ->  docs/technical/figures/cover.jpg
Reads only the needed window of the TCI COG from Earth Search (free, no credentials).
"""

import numpy as np
import rasterio
from pystac_client import Client
from rasterio.warp import transform
from rasterio.windows import Window

LON, LAT = 36.82, -1.29  # Nairobi CBD
W, H = 1240, 1754  # 10 m pixels, A4 aspect (≈12.4 × 17.5 km)
OUT = "docs/technical/figures/cover.jpg"

items = Client.open("https://earth-search.aws.element84.com/v1").search(
    collections=["sentinel-2-l2a"],
    intersects={"type": "Point", "coordinates": [LON, LAT]},
    datetime="2024-01-01/2024-12-31",
    query={"eo:cloud_cover": {"lt": 2}},
    max_items=20,
).item_collection()
item = min(items, key=lambda i: i.properties["eo:cloud_cover"])
print("scene", item.id, item.properties["eo:cloud_cover"], "% cloud")

with rasterio.open(item.assets["visual"].href) as src:
    xs, ys = transform("EPSG:4326", src.crs, [LON], [LAT])
    row, col = src.index(xs[0], ys[0])
    rgb = src.read(window=Window(col - W // 2, row - H // 2, W, H))

assert rgb.shape == (3, H, W), rgb.shape  # crop must lie inside the tile
# Stretch to 2–98th percentile; TCI is dark and hazy at full range.
lo, hi = np.percentile(rgb, (2, 98))
rgb = np.clip((rgb.astype("float32") - lo) / (hi - lo) * 255, 0, 255).astype("uint8")

profile = dict(driver="JPEG", width=W, height=H, count=3, dtype="uint8", QUALITY=82)
with rasterio.open(OUT, "w", **profile) as dst:
    dst.write(rgb)
print("wrote", OUT, item.datetime.date())
