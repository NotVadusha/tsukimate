# v2: plan mix (monthly vs annual), Czech non-recoverable VAT on Apple commission, ramp from zero.
APPLE, REFUND, CZ_VAT = 0.15, 0.03, 0.21
def net_month(price): return price*(1-APPLE)*(1-REFUND) - price*APPLE*CZ_VAT   # reverse-charge VAT on commission, not deductible
S = {  # llm, free burden, fixed, monthly churn (monthly plan), dl->paid, annual share, annual renewal
 "conservative": (3.0, 3.0, 120, 0.25, 0.02, 0.3, 0.25),
 "base":         (1.5, 1.5,  80, 0.15, 0.03, 0.3, 0.35),
 "optimistic":   (1.0, 0.6,  60, 0.10, 0.05, 0.3, 0.45),
}
for annual_price in (59.99, 79.99):
    print(f"\n== monthly $9.99, annual ${annual_price} ==")
    for k,(llm,free,fx,ch,cv,ash,ren) in S.items():
        cm = net_month(9.99)-llm-free
        ca = net_month(annual_price)/12-llm-free
        c = (1-ash)*cm + ash*ca                       # blended contribution per payer-month
        ach = 1-ren**(1/12)                           # annual plan churn spread per month
        bch = (1-ash)*ch + ash*ach
        n500 = (500+fx)/c if c>0 else float("inf")
        dl = n500*bch/cv
        # ramp: months until payers reach n500 with constant downloads dl from zero
        p, m = 0.0, 0
        while p < 0.95*n500 and m < 60: p = p*(1-bch) + dl*cv; m += 1
        print(f"{k:12s} contrib/payer ${c:5.2f} (monthly ${cm:.2f}, annual ${ca:.2f}) | $500 profit: {n500:5.0f} payers, {dl:6.0f} dl/mo, 95% of that after {m} months")
# self-check: VAT term reduces monthly net by ~0.31
assert abs((9.99*0.85*0.97 - net_month(9.99)) - 0.3147) < 0.01

print("\n== downloads/month needed to reach target profit by month 6 / month 12 (annual $79.99) ==")
for k,(llm,free,fx,ch,cv,ash,ren) in S.items():
    c = (1-ash)*(net_month(9.99)-llm-free) + ash*(net_month(79.99)/12-llm-free)
    bch = (1-ash)*ch + ash*(1-ren**(1/12))
    out=[]
    for target in (100,500,2000):
        n=(target+fx)/c
        d6 = n*bch/(cv*(1-(1-bch)**6)); d12 = n*bch/(cv*(1-(1-bch)**12))
        out.append(f"${target}: {n:.0f} payers, {d6:,.0f} dl/mo (6m) / {d12:,.0f} (12m)")
    print(f"{k:12s} " + " | ".join(out))
