# price 9.99, Apple 15%, refunds 3%
net = 9.99*0.85*0.97
S = {  # name: (llm per payer, free-user burden per payer, fixed/mo, monthly churn, download->paid)
 "conservative": (3.0, 3.0, 120, 0.25, 0.02),
 "base":         (1.5, 1.5,  80, 0.15, 0.03),
 "optimistic":   (1.0, 0.6,  60, 0.10, 0.05),
}
for k,(llm,free,fx,ch,cv) in S.items():
    c = net-llm-free
    out=[]
    for p in (100,500,2000):
        n = (p+fx)/c
        out.append(f"${p}: {n:.0f} payers, {n*ch/cv:,.0f} dl/mo")
    ltv=c/ch
    print(f"{k}: contrib/payer ${c:.2f}, LTV ${ltv:.0f}, max CAC/payer ${ltv:.0f} -> max CPI ${ltv*cv:.2f} | "+"; ".join(out))
assert round(net,2)==8.24
