# Day 6 – Set 2: Insurance Policy Reporting
## Expected Results

Numeric results depend on the policy and claim records.

| Query | Expected output |
|---|---|
| 1. Policies expiring within 30 days | PolicyID, PolicyNumber, EndDate, PolicyStatus; active policies expiring in the next 30 days. |
| 2. Premium per product | ProductID, ProductName, PremiumCollected; grouped by product, highest premium first. |
| 3. Customers with multiple active policies | CustomerID, CustomerName, ActivePolicyCount; count greater than one. |
| 4. Claim ratio per product | ProductID, ProductName, TotalClaims, TotalPremium, ClaimRatioPercent. |
| 5. Policies without claims | PolicyID, PolicyNumber, CustomerID, ProductID; only policies with no matching claim. |
| 6. Average premium by age band | AgeBand, AveragePremium; Under 25, 25-39, 40-59 and 60+. |
| 7. Monthly new policies | PolicyMonth (YYYY-MM), NewPolicyCount. |
| 8. Top five agents | AgentID, AgentName, TotalPremium; maximum five, sorted by premium descending. |

## Formatted policy output
MaskedPolicyNumber displays only the final four policy-number characters. ApproxPolicyAgeYears is calculated with DATEDIFF. PolicyAgeBand classifies policy duration. DateThirtyDaysAfterExpiry is calculated with DATEADD. ProductDisplayName is uppercase.

## WHERE and HAVING
WHERE filters individual records before GROUP BY. HAVING filters the grouped result after aggregation. In the active-policy query, WHERE selects active policies before COUNT is calculated; HAVING retains customers whose active-policy count is greater than one.

## MongoDB aggregation results
- Claims per status: claimStatus and claimCount for each status, ordered by count descending.
- Average settlement time: averageSettlementDays and settledClaimCount, excluding documents without numeric settlementDays.
- Top three damage categories: up to three damageCategory and claimCount results, ordered by count descending.
