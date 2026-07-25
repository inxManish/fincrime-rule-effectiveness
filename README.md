# Fincrime Rule Effectiveness Dashboard

AML transaction monitoring analysis identifying which fraud detection rules 
are actually efficient versus which generate excessive analyst noise.

## Business Problem

Financial institutions run multiple AML detection rules simultaneously, but 
rarely measure whether each rule is worth the analyst hours it consumes. 
This project answers: **which fraud detection rules should a compliance team 
actually trust, and which are wasting investigator capacity?**

## Data

- **Source:** [PaySim Synthetic Financial Dataset](https://www.kaggle.com/datasets/ealaxi/paysim1) (Kaggle)
- **Scale:** 6,362,620 transactions | 8,213 confirmed fraud cases
- **Note:** Synthetic dataset simulating mobile money transfers. Fraud is 
  present only in `TRANSFER` and `CASH_OUT` transaction types.

## Methodology

Three AML-style detection rules were simulated in PostgreSQL, each 
representing a common real-world monitoring pattern:

| Rule | Logic | Typology Represented |
|---|---|---|
| Rule 1: High Value | Amount > $200,000 | Standard threshold monitoring |
| Rule 2: Balance Zeroing | Origin balance drops to exactly $0 | Money mule / account draining |
| Rule 3: Destination Mismatch | Receiving account shows $0 balance before and after | Fabricated / mule receiving account |

Each rule was evaluated against ground-truth fraud labels to calculate:
- **False Positive Rate** — % of flagged transactions that were NOT fraud
- **Detection Rate (Recall)** — % of all fraud the rule successfully caught

## Key Finding

**Rule 3 (Destination Balance Mismatch) is by far the most efficient 
detection rule.** While Rules 1 and 2 catch more total fraud (66.6% and 
97.6% detection respectively), they do so at a false positive rate of 
~99%, flagging over 1.1 million transactions each. Rule 3 flags only 
5,776 transactions with a false positive rate of just 29.5% — a **70.5% 
precision rate**, generating roughly **200x fewer false alerts** than 
Rule 1 while still catching half of all fraud.

**Recommendation:** Reprioritize analyst review queues to weight Rule 3 
alerts higher, and reassess or retire Rule 1 in its current form — its 
volume-to-value ratio suggests it is consuming significant analyst 
capacity for minimal unique detection value.

| Rule | Total Flagged | Fraud Caught | False Positive Rate | Detection Rate |
|---|---|---|---|---|
| Rule 1: High Value | 1,197,669 | 5,471 | 99.5% | 66.6% |
| Rule 2: Balance Zeroing | 1,188,074 | 8,012 | 99.3% | 97.6% |
| Rule 3: Dest. Mismatch | 5,776 | 4,070 | 29.5% | 49.6% |

## Dashboard

![Dashboard Screenshot](dashboard_screenshot.png)

## Tools Used

- **PostgreSQL** — data loading, rule simulation logic, KPI calculation via SQL views
- **Power BI** — analyst-facing visualization connected live to PostgreSQL

## How to Reproduce

1. Download the PaySim dataset from Kaggle
2. Load into PostgreSQL using the schema and import steps (see `rule_analysis.sql`)
3. Run `rule_analysis.sql` to create the rule views and KPI summary view
4. Connect Power BI Desktop to the PostgreSQL database and load `rule_performance_summary`
5. Build visuals as shown in the dashboard screenshot

## Files

- `rule_analysis.sql` — full SQL logic for rule simulation and KPI calculation
- `dashboard_screenshot.png` — Power BI dashboard output
