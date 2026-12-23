# Day 7 – Set 3: Retail Returns and Refunds
## Join and subquery choices

| Business question | Join/subquery choice | Reason |
|---|---|---|
| Product return analysis | LEFT JOIN | Includes products with no return rows in the count. |
| Customers with returns but no refund | INNER JOIN Returns + LEFT JOIN Refunds | Requires a return and identifies the missing refund. |
| Store with highest refund value | INNER JOIN + aggregate subquery | Refund totals are calculated for stores with refund records and compared with the maximum total. |
| Employees and managers | SELF JOIN | Both employee and manager are stored in Employees. |
| Return details | INNER JOIN | Product, customer and store descriptions are required for each return. |
| All stores and refund totals | LEFT JOIN | Retains stores with no return/refund records. |
| Return refund status | LEFT JOIN | Shows returns whether or not a refund exists. |
| Product return counts | INNER JOIN | Only products with returns are selected. |
| Employees processing returns | LEFT JOIN from Employees | Retains employees even when they have processed no returns. |
| Customer return/refund totals | LEFT JOIN | Retains customers with no return records. |
| Returns with product information in MongoDB | $lookup | Enriches return documents with product details. |
| Returns with refund information in MongoDB | $lookup | Preserves return documents and optionally attaches a refund. |
| Store refund totals in MongoDB | $lookup | Combines stores, returns and refunds for grouped totals. |

## IN, NOT IN and NULL
IN tests membership in a returned set. NOT IN can produce UNKNOWN when its subquery contains NULL; consequently, rows may be excluded unexpectedly. The demonstration explicitly adds NULL to the subquery result. NOT EXISTS is the safer anti-join pattern because it checks for the absence of a matching row without the NOT IN NULL issue.

## ANY and ALL
ANY is true when the comparison is true for at least one value in the subquery result. ALL is true only when the comparison is true for every value. The queries compare store refund totals with other stores in the same region.

## Nested subqueries
The first nested query selects returns whose refund amount exceeds the overall average refund amount. The second calculates each product's return count and compares it with the average return count across products.

## MongoDB $lookup compared with SQL joins
SQL joins combine relational rows based on matching keys and are well suited to normalized data and complex multi-table constraints. MongoDB `$lookup` adds matching documents as an array in an aggregation pipeline. `$lookup` is useful when related collections remain independently managed; embedding is useful for small, bounded details that are almost always retrieved with the parent document.
