# Day 7 – Set 2: Bank Loan Portfolio
## Join-selection note

| Business question | Join/subquery choice | Reason |
|---|---|---|
| Loans with borrower and branch | INNER JOIN | Only loans with valid borrower and branch matches are required. |
| Customers borrowing from multiple branches | INNER JOIN + GROUP BY | Counts distinct branches for each borrower. |
| Guarantors who are borrowers | SELF-relationship query | The Guarantor customer is checked against the Customers table and the Loans table. |
| Branches with no loans | LEFT JOIN + IS NULL | Retains branches that have no matching loan. |
| Branch loan totals | LEFT JOIN | Keeps branches with zero loans in the output. |
| Repayment history | INNER JOIN | Each repayment is linked to its loan and borrower. |
| Loans without repayments | LEFT JOIN + IS NULL | Finds loans with no matching repayment. |
| Customer exposure above branch average | Correlated subquery | The inner total-exposure query depends on the outer customer. |
| Exposure above average branch exposure | Uncorrelated subquery | The branch-average calculation is independent of the outer customer. |
| No repayment in the last 60 days | EXISTS + NOT EXISTS | Confirms a loan exists and no recent repayment exists. |
| Branch maximum above bank-wide average | Nested subquery | Compares each branch's maximum loan with the average of all branch maxima. |

## Correlated and uncorrelated subqueries
A correlated subquery references a value from the outer query and is evaluated in that row's context. An uncorrelated subquery is independent of the outer query and returns a value or set that can be used by the outer query.

## MongoDB $lookup
The customer-loan pipeline joins customer documents to their loan documents. The loan-customer pipeline enriches each loan with its borrower. The latest-repayment pipeline uses a pipeline form of `$lookup`, sorts repayment documents by payment date descending and limits the result to one document per loan.
