"""Build the README charts from the CSVs in results/ (run scripts/run_queries.py first)."""
from pathlib import Path
import pandas as pd
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch

ROOT = Path(__file__).resolve().parents[1]
R, IMG = ROOT / "results", ROOT / "images"
IMG.mkdir(exist_ok=True)
BLUE, RED, GREEN, AMBER, GREY = "#2563eb", "#dc2626", "#16a34a", "#f59e0b", "#94a3b8"
plt.rcParams.update({"font.family": "DejaVu Sans", "font.size": 10, "axes.spines.top": False, "axes.spines.right": False,
                     "axes.titleweight": "bold", "axes.titlesize": 12, "axes.titlelocation": "left"})


def res(q):
    return pd.read_csv(next(R.glob(f"{q}_*.csv")))


def save(fig, name):
    fig.tight_layout()
    fig.savefig(IMG / name, dpi=160, bbox_inches="tight")
    plt.close(fig)


# 1. Monthly revenue with Black Friday callout
m = res("Q05")
fig, ax = plt.subplots(figsize=(10, 3.8))
ax.bar(m["month"], m["revenue_brl"] / 1e3, color=[RED if x == "2017-11" else BLUE for x in m["month"]])
ax.set_title("Monthly revenue (BRL thousand): +141% Jan–Aug 2018 vs 2017")
ax.annotate("Black Friday\nNov 2017: +52% MoM", ("2017-11", 988), xytext=(4.5, 900), arrowprops={"arrowstyle": "->"}, fontsize=9)
ax.tick_params(axis="x", rotation=60, labelsize=8)
save(fig, "01_monthly_revenue.png")

# 2. Late-delivery rate by month
d = res("Q11")
fig, ax = plt.subplots(figsize=(10, 3.4))
ax.plot(d["month"], d["late_pct"], marker="o", color=RED, lw=2)
ax.fill_between(d["month"], d["late_pct"], color=RED, alpha=.08)
ax.axhline(d["late_pct"].mean(), color=GREY, ls="--", lw=1)
ax.set_title("Late deliveries (% of orders): spikes after Black Friday and in Feb–Mar 2018")
ax.set_ylabel("% late")
for x, y in zip(d["month"], d["late_pct"]):
    if y > 12: ax.annotate(f"{y}%", (x, y), xytext=(0, 6), textcoords="offset points", ha="center", fontsize=9)
ax.tick_params(axis="x", rotation=60, labelsize=8)
save(fig, "02_late_deliveries_by_month.png")

# 3. Review score by delivery delay
r = res("Q13")
fig, ax = plt.subplots(figsize=(10, 3.6))
labels = r["delivery_bucket"].str[3:]
bars = ax.bar(labels, r["avg_score"], color=[GREEN, GREEN, AMBER, RED, RED])
for b, s, o in zip(bars, r["avg_score"], r["one_star_pct"]):
    ax.text(b.get_x() + b.get_width() / 2, s + .08, f"{s}★  ({o}% 1-star)", ha="center", fontsize=9)
ax.set_ylim(0, 5.2)
ax.set_title("Average review score by delivery vs promised date: late orders get 1-star reviews")
save(fig, "03_reviews_vs_delivery.png")

# 4. Pareto of categories
c = res("Q15")
fig, ax = plt.subplots(figsize=(10, 4))
ax.bar(c["category"], c["revenue_brl"] / 1e3, color=BLUE)
ax2 = ax.twinx(); ax2.plot(c["category"], c["cumulative_pct"], color=AMBER, marker="o", lw=2)
ax2.set_ylim(0, 100); ax2.set_ylabel("cumulative % of revenue"); ax2.spines["right"].set_visible(True)
ax.set_ylabel("revenue (BRL thousand)")
ax.set_title("Top 15 categories bring 76% of revenue")
ax.tick_params(axis="x", rotation=55, labelsize=8)
save(fig, "04_category_pareto.png")

# 5. Late % by state
s = res("Q12").sort_values("late_pct")
fig, ax = plt.subplots(figsize=(10, 4.2))
ax.barh(s["state"], s["late_pct"], color=[RED if v >= 12 else (AMBER if v >= 8 else GREEN) for v in s["late_pct"]])
for i, (v, n) in enumerate(zip(s["late_pct"], s["avg_days_to_deliver"])):
    ax.text(v + .3, i, f"{v}%  · {n} days avg", va="center", fontsize=8)
ax.set_xlim(0, 26)
ax.set_title("Late-delivery rate by customer state (min. 500 orders): Northeast and RJ worst, SP best")
save(fig, "05_late_by_state.png")

# 6. Installments by basket size
p = res("Q20")
fig, ax = plt.subplots(figsize=(10, 3.4))
ax.bar(p["payment_band_brl"].str[3:], p["six_plus_installments_pct"], color="#7c3aed")
for i, v in enumerate(p["six_plus_installments_pct"]): ax.text(i, v + 1.2, f"{v}%", ha="center", fontsize=9)
ax.set_ylim(0, 80)
ax.set_title("% of credit-card payments split into 6+ instalments, by payment value (BRL)")
save(fig, "06_installments_by_basket.png")

# 7. Schema diagram
fig, ax = plt.subplots(figsize=(10, 4.6)); ax.set_xlim(0, 12); ax.set_ylim(0, 6); ax.axis("off")
tables = {"customers": (1.5, 4.6), "orders": (4.8, 4.6), "order_reviews": (8.6, 5.2), "order_payments": (8.6, 3.9),
          "order_items": (4.8, 2.2), "products": (1.5, 1.0), "sellers": (8.6, 1.0), "category_translation": (1.5, 2.6)}
keys = {"customers": "customer_id · customer_unique_id", "orders": "order_id · customer_id", "order_reviews": "review_id · order_id",
        "order_payments": "order_id · payment_sequential", "order_items": "order_id · product_id · seller_id",
        "products": "product_id · category", "sellers": "seller_id · state", "category_translation": "category → English"}
for t, (x, y) in tables.items():
    ax.add_patch(FancyBboxPatch((x - 1.35, y - .45), 2.7, .9, boxstyle="round,pad=0.02,rounding_size=.12",
                                fc="#fef9c3" if t in ("orders", "order_items") else "#dbeafe", ec="#1e293b", lw=1.3))
    ax.text(x, y + .13, t, ha="center", fontsize=10, fontweight="bold"); ax.text(x, y - .2, keys[t], ha="center", fontsize=7.5)
for a, b in [("customers", "orders"), ("orders", "order_reviews"), ("orders", "order_payments"), ("orders", "order_items"),
             ("order_items", "products"), ("order_items", "sellers"), ("products", "category_translation")]:
    (x1, y1), (x2, y2) = tables[a], tables[b]
    def edge(x, y, dx, dy):          # point where the line leaves a 2.7 x 0.9 box
        t = min(1.35 / abs(dx) if dx else 9e9, .45 / abs(dy) if dy else 9e9)
        return x + dx * t, y + dy * t
    p1, p2 = edge(x1, y1, x2 - x1, y2 - y1), edge(x2, y2, x1 - x2, y1 - y2)
    ax.plot([p1[0], p2[0]], [p1[1], p2[1]], color="#475569", lw=1.3)
    ax.plot(*p2, "o", color="#475569", ms=4)
ax.set_title("Olist schema: 8 tables, joined through orders and order_items", loc="left")
save(fig, "00_schema.png")
print(sorted(p.name for p in IMG.glob("*.png")))
