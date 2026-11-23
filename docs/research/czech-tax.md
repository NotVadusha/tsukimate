# Czech tax and compliance: OSVČ selling iOS subscriptions (research 2026-11-23)

This is research, not tax advice. Have a Czech daňový poradce confirm items marked **[confirm]** before the first sale.
Law versions: ZDPH (235/2004 Sb.) shown as "Aktuální znění 01.01.2026 – 31.12.2026" on zakonyprolidi.cz.

## 0. Summary

| Topic | Result |
|---|---|
| VAT to consumers on App Store | Apple collects and pays it (EU: Apple Distribution International Ltd. (ADI) is commissionaire = deemed supplier. US/CA/AU/NZ/JP/LATAM: Apple is your **agent** and collects sales tax/GST). |
| Your VAT status | You stay **neplátce DPH**, but you become an **identifikovaná osoba** on the day of the first App Store supply to ADI (§ 6i), and also on the day you receive the first foreign B2B service (§ 6h). |
| Monthly duties as identifikovaná osoba | Souhrnné hlášení for each month with a supply to ADI. VAT return (přiznání) + 21 % self-assessed VAT only for months in which you received taxable services from foreign suppliers. Both by the 25th of the next month, electronic only. No kontrolní hlášení. |
| VAT payer threshold | Obrat v tuzemsku > CZK 2,000,000 in a calendar year → payer from 1 Jan of next year. > CZK 2,536,500 → payer from the next day. Supplies with place of supply abroad (sales to ADI, US consumers) do **not** count. |
| Income tax | Volná živnost, obor 56. Paušální výdaje 60 % (živnost) vs 40 % (copyright licence income, § 7(2)(a)) is a **grey zone [confirm]**. Paušální daň band I: CZK 9,162/month (2026, after July cut), CZK 9,662/month (2027). |
| Insurance minimums 2026 (hlavní činnost) | Social 5,005 CZK/month from 1 Jul 2026 (5,720 before), health 3,306 CZK/month. Vedlejší činnost: no social insurance if profit ≤ CZK 117,521 (2026). |
| US withholding | Apple says app sales of non-US developers are not subject to US withholding. You still must submit W-8BEN in App Store Connect. |
| Apple enrollment | OSVČ enrolls as **Individual**. No D-U-N-S. Seller name = your personal legal name. |
| DSA trader | OSVČ selling paid subscriptions is a trader. Apple publishes address (P.O. box allowed), phone, email on EU product pages. Apps without trader status were removed from EU storefronts on 18 Feb 2025. |

## 1. VAT (DPH)

### 1.1 Who is liable for VAT on App Store sales to consumers

- EU (and most "Section 2" countries): you appoint ADI (Ireland) as your **commissionaire** ("an agent who purports to act on his own behalf and concludes agreements in his own name"). Under Art. 28 VAT Directive (and Art. 9a of Implementing Regulation 282/2011 for electronic services via an app store) ADI is treated as having received the service from you and supplied it to the consumer. ADI accounts for EU consumer VAT (Apple deducts estimated VAT from the price before it calculates commission).
- US, Canada, Australia, NZ, Japan, Latin America ("Exhibit A, Section 1"): Apple Inc. / Apple Canada / Apple Pty / iTunes KK / Apple Services LATAM act as your **agent**. You are legally the seller to the end user. Apple collects and remits US sales tax and local GST where Exhibit B lists the country.
- Sources: Apple Schedule 2 + Exhibits (https://developer.apple.com/support/terms/ , Czech exhibits: https://developer.apple.com/support/downloads/terms/exhibits/Exhibits-to-Schedule-2-and-3-Czech.pdf ). Older public copy with the full text: SEC filing (Glu Mobile, Schedule 2 §1.1, §3.2, Exhibit A/B/D) https://www.sec.gov/Archives/edgar/data/1366246/000155837021002009/gluu-20201231xex10d23b.htm . Exhibit D §5: "any invoice issued by You to Apple Distribution International Ltd. will be limited to amounts actually due to You" → your supply to ADI = net proceeds (no separate commission service from ADI to you).

### 1.2 Your supply to ADI

- B2B service to an Irish taxable person → place of supply Ireland (§ 9 odst. 1 ZDPH = Art. 44 Directive). ADI self-assesses Irish VAT (reverse charge). ADI VAT ID IE9700053D (per Fakturoid).
- Not in Czech obrat (§ 4a: obrat counts only supplies "s místem plnění v tuzemsku").
- **§ 6i ZDPH**: a Czech taxable person who is not a payer "je identifikovanou osobou ode dne poskytnutí služby s místem plnění v jiném členském státě" (§ 9 odst. 1 services, except services exempt in that state). → The first payout-generating sale through ADI makes you an identifikovaná osoba.
- Duties from this: register within 15 days; souhrnné hlášení (VIES) for each month with a supply to ADI, by the 25th of the next month, electronic, code "3" (services). Practice (Fakturoid): issue a monthly invoice to ADI with no VAT rate and the note "daň odvede zákazník" / reverse charge (§ 29 odst. 2 písm. c) ZDPH). **[confirm]** the date of supply (Apple fiscal month end vs payment date) and the invoicing duty for an identifikovaná osoba with the accountant.
- Sources: § 4a, § 6h, § 6i ZDPH https://www.zakonyprolidi.cz/cs/2004-235 ; Fakturoid guide https://www.fakturoid.cz/almanach/dane/prodej-aplikace-app-store ; gov.cz VIES https://portal.gov.cz/sluzby-vs/podani-souhrnneho-hlaseni-vies-S20032

### 1.3 Services you buy (Anthropic, Cloudflare, RevenueCat, PostHog, Firebase, Midjourney, Kling, Higgsfield, Apple Inc. commission)

- B2B service from a foreign supplier to a Czech taxable person → place of supply CZ (§ 9 odst. 1). **§ 6h**: a non-payer "je identifikovanou osobou ode dne přijetí zdanitelného plnění" from a foreign person. You then self-assess **21 % Czech VAT** (reverse charge) and you have **no input deduction** (only payers deduct). This is a pure 21 % cost on every foreign SaaS invoice.
- File a VAT return (přiznání k DPH) only for months in which this obligation arose, by the 25th of the next month, and pay the VAT by the same day. No return for "empty" months. No kontrolní hlášení for an identifikovaná osoba.
- Give your CZ DIČ to suppliers. Then they must not charge their own VAT (for example Irish VAT from Google Ireland, or Czech VAT that US SaaS collects from consumers via OSS/non-Union scheme). Without a DIČ, many suppliers charge 21 % CZ VAT as if B2C. Legally the place of supply and liability still follow § 9(1) because you buy for the business **[confirm]** how your accountant handles supplier-charged VAT.
- **Apple commission on agency sales (US/CA/AU/JP/LATAM)**: under the agency model Apple Inc. (US) supplies a commission service to you. This looks like a § 6h reverse-charge service: 21 % CZ VAT on the 15 %/30 % commission withheld on US sales. Example: USD 4,000 US gross, 15 % Small Business Program commission = USD 600 → ~USD 126/month CZ VAT. This is an analytical conclusion, not stated by FS. **[confirm]** (Some advisers treat all Apple flows as netted. Exhibit D shows Apple itself charges VAT/GST on the commission in CA, AU, MX, CL, SG, MY, which supports "commission is a separate service".)
- Sources: § 6h ZDPH (above); FS/gov.cz VAT return service https://portal.gov.cz/sluzby-vs/danove-priznani-k-dani-z-pridane-hodnoty-S4205 ; epravo article "Identifikovaná osoba – i neplátce DPH musí na tuto daň myslet" https://www.epravo.cz/top/clanky/identifikovana-osoba-i-neplatce-dph-musi-na-tuto-dan-myslet-111770.html ; businessinfo (Google Ads etc.) https://www.businessinfo.cz/navody/identifikovana-osoba-a-platby-dph-povinnosti-pro-reklamy-google-adsense-preshranicni-sluzby-uber-aj/2/

### 1.4 Threshold for mandatory VAT payer registration (since 2025)

- § 6 odst. 1: obrat v tuzemsku over CZK 2,000,000 in the calendar year → payer from 1 January of the next year.
- § 6 odst. 2 písm. b): over CZK 2,536,500 in the calendar year → payer from the day after it is exceeded.
- Obrat = only supplies with place of supply in CZ (§ 4a). App Store sales (to ADI → IE, or agency sales to non-EU consumers → outside EU) do not count. At USD 100–4,000/month you are far below anyway.
- Future Stripe web checkout: sales to US consumers → place of supply outside EU, not in obrat. Sales to EU consumers: under EUR 10,000/yr total cross-border B2C e-services the place of supply stays CZ (counts to obrat, no VAT charged by a neplátce) — above it, consumer-country VAT applies and you would need OSS (OSS needs VAT registration). Simplest path: use a Merchant of Record (Paddle, Lemon Squeezy, Stripe Managed Payments) so the MoR is the seller, like Apple. **[confirm]**

### 1.5 If you are (or become) a plátce DPH

- Monthly (or quarterly) VAT return + kontrolní hlášení (KH) every month for legal persons; for natural persons KH per return period. Supplies to ADI go into the return (ř. 21, no CZ VAT) and the souhrnné hlášení. Foreign SaaS: reverse charge 21 % and the same amount as input deduction → net zero cash.
- Not allowed in paušální režim (§ 2a ZDP: entry condition = not a VAT payer). Identifikovaná osoba **is** allowed in paušální režim.

## 2. Income tax (DPFO) and insurance

### 2.1 Trade licence
- Volná živnost "Výroba, obchod a služby neuvedené v přílohách 1 až 3", obor **56 "Poskytování software, poradenství v oblasti informačních technologií, zpracování dat, hostingové a související činnosti a webové portály"**. Register via the jednotný registrační formulář (JRF) at any živnostenský úřad or online. The JRF also registers you with FÚ, ČSSZ and your health insurer. Fee CZK 1,000.
- Source: Fakturoid guide (above); živnostenský zákon 455/1991 Sb. příloha 4.

### 2.2 Paušální výdaje (if you file a normal tax return)
- § 7 odst. 7 ZDP: 80 % (crafts/agriculture, limit CZK 1.6M), **60 %** (other živnost, § 7(1)(b), limit CZK 1.2M of expenses on CZK 2M income), 40 % (other self-employment incl. § 7(2)(a) copyright and licence income, limit CZK 800k), 30 % (rent).
- Grey zone: an author who licenses his own software to a distributor. Koordinační výbor GFŘ/KDP 04/14 ("Příjmy autorů software", dílčí závěr 5): only payments from a distributor for granting exploitation rights are author income. Apple is a distributor. This points to § 7(2)(a) and **40 %**. Most practitioners (Fakturoid, rulecalc) treat app sales under a živnost as § 7(1)(b) and **60 %**. **[confirm]** 40 % is the safe choice. Real expenses (with daňová evidence) can beat both if SaaS costs are high (AI APIs often are).
- Sources: § 7 ZDP https://www.zakonyprolidi.cz/cs/1992-586 ; dauc.cz question citing KV 04/14 https://www.dauc.cz/detail-otazky/31059/zdaneni-prijmu-osvc-tvurce-pocitacovych-her

### 2.3 Paušální daň (paušální režim, § 2a and § 7a ZDP)
| Band | Income limit (prior year) | 2026 monthly | 2027 monthly |
|---|---|---|---|
| I | ≤ 1M any; ≤ 1.5M if ≥75 % income at 60/80 %; ≤ 2M if ≥75 % at 80 % | **9,162** (100 tax + 5,756 social + 3,306 health), cut from 9,984 from 1 Jul 2026, retroactive | **9,662** |
| II | ≤ 1.5M any; ≤ 2M if ≥75 % at 60/80 % | 16,745 | 16,745 |
| III | ≤ 2M | 27,139 | 27,139 |
- Due by the 20th of each month. Entry for 2027: notify FÚ by **11 January 2027** (10 Jan is Sunday). Conditions: not a VAT payer, no VAT registration duty, income ≤ CZK 2M. Identifikovaná osoba is allowed.
- With paušální daň you file no income tax return and no přehledy (ČSSZ/ZP).
- At USD 100–4,000/month (≈ CZK 28k–1.1M/yr) band I fits while income ≤ CZK 1M (≈ USD 3,600/month) — or ≤ 1.5M if the income counts as 60 % income (same grey zone as 2.2).
- Sources: FS https://financnisprava.gov.cz/cs/dane/dane/dan-z-prijmu/pausalni-dan/informace-k-institutu-pausalni-dane-pro-rok-2025 ; 2027 figures: https://www.banky.cz/clanky/pausalni-dan-2027-prvni-pasmo-9-662-kc-druhe-a-treti-beze-zmeny/ , https://www.e15.cz/pausalni-dan-2027

### 2.4 Social and health insurance 2026 (normal regime)
- Hlavní činnost: social minimum advance **5,720 CZK/month Jan–Jun 2026, 5,005 CZK/month from 1 Jul 2026** (novela cancelled the 40 % minimum base; ČSSZ: not retroactive for the advance amount). Health minimum **3,306 CZK/month**. Total ≈ CZK 8,311/month (≈ USD 360) **even at zero profit**.
- Vedlejší činnost (employee, student, parental leave, pensioner): social insurance only if profit > **CZK 117,521** (2026; 2027 ≈ 123,991). Min. advance 1,574 CZK if you exceed it. Health: no minimum, pay from real profit.
- Starting OSVČ: no advances in the first year. You pay after the first přehled. (Reduced minimum base 25 % for starters applies in the start year + 2 years under the consolidation package — **[confirm]** current wording.)
- Sources: ČSSZ https://www.cssz.gov.cz/web/cz/-/informace-pro-osvc-o-zmene-pojistneho-na-duchodove-pojisteni-od-1-7-2026 ; https://www.cssz.gov.cz/web/cz/-/prehled-nejdulezitejsich-udaju-pro-socialni-zabezpeceni-v-roce-2026 ; finance.cz https://www.finance.cz/aktuality/od-1-cervence-klesnou-osvc-minimalni-zalohy-na-socialni-pojisteni-o-kolik-si-snizit-trvaly-prikaz/

### 2.5 Apple and US tax (W-8BEN)
- App Store Connect → Business → Agreements → Tax Forms. Non-US individuals: W-8BEN (Apple's questionnaire picks the form). Sign the Paid Apps Agreement first. Valid 3 years. Cannot edit after submit.
- Apple's position (developer forums): app sales of non-US developers are sales/commission arrangements, not royalties → **no US withholding**. Czech-US treaty (1993) Art. 7 business profits would give 0 % anyway. Do not claim Art. 12 royalties.
- Other countries can withhold (Apple lists Brazil etc. — upload a Czech tax residency certificate (potvrzení o daňovém domicilu) from FÚ if Apple asks).
- **DAC7**: Apple (platform operator in Ireland) collects your data and reports seller income to Irish Revenue, which shares it with Czech FS. Your income will be visible to FS automatically.
- Sources: https://developer.apple.com/help/app-store-connect/manage-tax-information/provide-tax-information/ ; https://developer.apple.com/forums/thread/708842

### 2.6 Converting USD payouts
- § 38 odst. 1 ZDP (non-accounting taxpayer): use the ČNB rate on the day of the transaction, **or** the jednotný kurz (single annual rate) that GFŘ publishes for the year. Pick one method and use it consistently for the year.
- VAT (souhrnné hlášení, reverse charge): ČNB rate valid on the day the tax obligation arises (§ 4 odst. 5 / § 38 ZDPH) **[confirm]**.
- Agency vs commissionaire for income: under agency (US), legally your income = gross customer price (net of sales tax) and the Apple commission is an expense. Under commissionaire (EU), income = proceeds from ADI. With paušální výdaje or paušální daň the commission is not deductible, so gross vs net matters for the 40/60 % base. **[confirm]** which figure the accountant books (Apple's financial reports show both).

## 3. Apple Developer Program enrollment
- A sole proprietor / single-person business enrolls as an **Individual**. Apple: organizations must be a legal entity that can sign contracts. Apple does not accept DBAs, fictitious business names, trade names or branches. A D-U-N-S lookup that shows a sole proprietorship fails org enrollment.
- Individual: no D-U-N-S needed. **Seller name on the App Store = your personal legal name.** To show a brand as seller you need an s.r.o. (+ D-U-N-S, free via Dun & Bradstreet).
- Fee USD 99/year.
- Sources: https://developer.apple.com/help/account/membership/program-enrollment/ ; https://developer.apple.com/help/account/membership/D-U-N-S/ ; https://developer.apple.com/programs/enroll/

## 4. EU DSA trader status (Art. 30–31 DSA, Reg. (EU) 2022/2065)
- Every developer must declare trader / non-trader in App Store Connect (Business → Compliance). An OSVČ selling subscriptions is acting for business purposes → **trader**.
- Individual trader provides: address or P.O. Box (needs a document that links you to it, for example a receipt or bill), phone number, email, payment account details, and a document that verifies business name and address (for example výpis ze živnostenského rejstříku). Self-certification that products comply with EU law.
- Public display: "Once verified, Apple will publish this information on your App Store product page when your app is distributed in any of the 27 territories of the EU." So address, phone and email are public on EU storefronts. Use a P.O. box / virtual office address and a separate business phone and email for privacy.
- Non-trader: no contact info shown, but EU consumers are told that consumer-protection rights do not apply. An OSVČ who sells subscriptions should not declare non-trader (false declaration).
- No EU storefronts: Apple says if you distribute only outside the EU "you're not acting as a trader on the App Store". The page also says you must still declare a status. Practical path: declare status (trader) and untick the 27 EU storefronts in Pricing & Availability → nothing is displayed, since info is shown only on EU storefronts. Launch only in US/CA/UK/AU is possible. Czech tax duties do not change: your US/CA/AU sales go through Apple's agency entities, and any ADI-territory sales (UK and others are ADI commissionaire territories) still trigger § 6i.
- Enforcement: from 16 Oct 2024 updates required status. On 18 Feb 2025 Apple removed apps without trader status from EU storefronts until verification. Verification can take days (forum reports late 2026).
- Sources: https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements/ ; https://developer.apple.com/news/?id=einwn76m ; https://developer.apple.com/news/upcoming-requirements/?id=02172025a ; DSA text https://eur-lex.europa.eu/eli/reg/2022/2065/oj

## 5. Consumer protection and records

- App Store sales in the EU: ADI is the seller of record (commissionaire) and handles payment, refunds, the 14-day withdrawal rules for digital content and subscriptions UI. You still need a privacy policy, terms (EULA — Apple standard EULA is acceptable) and support contact.
- Web checkout (Stripe) later: **you** are the seller. Civil code (89/2012 Sb.) § 1811, § 1820 pre-contract information, § 1829/§ 1837 písm. l) withdrawal right and its waiver for digital content (express consent + acknowledgment), confirmation on a durable medium; ADR via ČOI (zákon 634/1992 Sb. § 14 and following); subscription cancellation rules. A Merchant of Record removes most of this plus VAT/OSS.
- Identification: § 435 občanského zákoníku — on business documents and your website/app page state name, IČO, místo podnikání (or address), and the note on registration in the živnostenský rejstřík.
- EET 2.0 (zákon 180/2026 Sb., from 1 Jan 2027): covers only "contact" payments (cash, card/QR in person or in a provozovna). Remote online and App Store payouts are not evidované tržby. No action needed. (Band I paušální payers who want "EET off" pay +CZK 1,400/month — not relevant if you have no contact payments **[confirm]**.)
- Records:
  - Paušální výdaje: records of income and receivables (§ 7b odst. 5 ZDP) + keep Apple financial reports, payout bank statements, invoices to ADI.
  - Real expenses: daňová evidence (§ 7b ZDP) — income, expenses, assets, liabilities. Keep foreign SaaS invoices.
  - Paušální režim: keep proof that income stays within the band limit.
  - VAT: keep invoices to ADI, foreign SaaS invoices, and the VAT/VIES filings for 10 years (ZDPH § 35).
- Datová schránka: every OSVČ has one (auto-created). VAT, VIES and paušální filings must be electronic (EPO / DS).

## 6. Step-by-step checklist

### Before the first sale
1. Decide hlavní vs vedlejší činnost (if you have an employment contract, vedlejší saves ≈ CZK 8,300/month at low profit).
2. Get živnostenské oprávnění, volná živnost obor 56, via JRF (also registers FÚ, ČSSZ, ZP). Receive IČO. Activate datová schránka.
3. Choose regime for the year: paušální daň (band I, register by 11 Jan 2027 for 2027 — or by 10 Jan in the start year / with the JRF within the start-up deadline) vs normal return with paušální výdaje (40/60 % **[confirm]**) vs real expenses.
4. Enroll Apple Developer Program as **Individual** (your legal name is the seller). Sign the Paid Apps Agreement. Submit W-8BEN. Add a CZK or USD bank account.
5. DSA: declare **trader**. Supply a P.O. box / virtual address, a business phone and email, and a výpis ze živnostenského rejstříku. Or untick EU storefronts if you do not want contact info public.
6. Register as **identifikovaná osoba** at the FÚ (form "Přihláška k registraci k DPH – identifikovaná osoba") within 15 days of the first foreign B2B service received or the first supply to ADI, whichever comes first. You get DIČ = CZ + rodné číslo. (Paying Apple's USD 99 fee or a foreign SaaS invoice as a business can already trigger § 6h **[confirm]**.)
7. Put the CZ DIČ in billing settings at Anthropic, Cloudflare, RevenueCat, PostHog, Google Cloud/Firebase, Midjourney, Kling, Higgsfield, etc.
8. Agree with an accountant on: date of supply to ADI, invoice template to ADI ("daň odvede zákazník"), treatment of Apple Inc. commission (US agency sales), exchange-rate method.
9. Publish privacy policy, terms/EULA, support email. Show name, IČO, address, registration note on the website.

### Monthly (by the 25th of the next month)
1. Download Apple's Financial Report / payment for the Apple fiscal month. Issue the invoice to ADI if your accountant requires it.
2. **Souhrnné hlášení** (VIES) for the month with any supply to ADI.
3. **Přiznání k DPH** as identifikovaná osoba for each month in which you received foreign B2B services: self-assess 21 % on Anthropic, Cloudflare, RevenueCat, etc. (and on the Apple agency commission **[confirm]**). Pay the VAT to the FÚ account by the 25th.
4. Pay advances by the deadline: paušální daň by the 20th, or social (by the 20th of the next month) + health (by the 8th of the next month) advances in the normal regime.
5. Book income (Apple payouts) and expenses. Convert USD at ČNB daily rate or the annual jednotný kurz.

### Yearly
1. Normal regime: přiznání k DPFO by 1 April (paper) / 4 May 2027 (electronic, 1 May 2027 is Saturday → next working day; check), then přehled for ČSSZ and the health insurer within 1 month after the return deadline (8 days after if filed by an adviser). Pay tax.
2. Paušální režim: no return. Check the band, change or leave by 10 January (11 Jan 2027).
3. Check the VAT threshold (obrat v tuzemsku, only CZ-place-of-supply supplies). Practically 0 from App Store.
4. Renew W-8BEN every 3 years. Re-verify DSA info if address changes. Renew Apple membership.
5. Keep records 10 years (VAT).

## 7. Estimated admin cost
- Accountant for OSVČ, neplátce + identifikovaná osoba, low volume: about **CZK 1,000–2,500/month** for monthly VIES + occasional reverse-charge returns, plus **CZK 2,500–6,000** for the annual DPFO return + přehledy. Paušální režim + identifikovaná osoba: about **CZK 500–1,500/month**. (Market estimate from typical Czech price lists, not a quoted source.)
- DIY with Fakturoid/iDoklad (≈ CZK 150–350/month) + EPO filings: about 1–2 h/month.
- Fixed costs that dominate at low revenue: minimum insurance ≈ CZK 8,311/month (hlavní, H2 2026) or paušální daň CZK 9,162 (2026) / 9,662 (2027). At USD 100/month revenue the insurance minimum is ≈ 3.5× the revenue. Vedlejší činnost removes most of this.
- Hidden VAT cost: 21 % on every foreign SaaS invoice (no deduction as neplátce) and possibly on the Apple US commission.
