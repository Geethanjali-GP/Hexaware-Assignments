# Day 7 – Set 1: Logistics Shipment Analysis
## Join and subquery selection

| Business question | SQL technique | Reason |
|---|---|---|
| Shipment with carrier and hub names | INNER JOIN | Only shipments with matching carrier and hub records are relevant. |
| Hubs with no outbound shipments | LEFT JOIN + IS NULL | Preserves every hub and identifies missing shipment matches. |
| Employees and supervisors | SELF JOIN | Employee and supervisor are rows in the same Employees table. |
| Shipment event history | INNER JOIN | Returns only matching shipment-event pairs. |
| All hubs, including empty hubs | LEFT JOIN | Keeps hubs even when no shipment originates there. |
| All customers, including customers without shipments | LEFT JOIN | Retains every customer. |
| Hubs and all shipment origins | FULL OUTER JOIN | Preserves unmatched rows from both sides. |
| Customers using multiple carriers | INNER JOIN + GROUP BY | Only customers with shipment records are counted. |
| Customer shipment activity | $lookup | Combines customer documents with related shipment documents. |
| Carrier delivery statistics | $lookup | Adds each carrier's shipment array before calculating statistics. |

## Subquery interpretation
- IN identifies customers with destination records covering the required hub set.
- EXISTS checks whether a related record is present.
- ANY compares a value against at least one value returned by a subquery.
- ALL compares a value against every value returned by a subquery.
- The nested MAX query finds the greatest shipping cost below the maximum for each hub, producing the second-highest distinct cost.

## Subquery-to-join rewrite
The query for hubs without outbound shipments can be written using either NOT EXISTS or LEFT JOIN with `IS NULL`. Both express an anti-match. NOT EXISTS states the absence condition directly; LEFT JOIN can be more immediately readable when the unmatched columns are also needed. The optimizer may produce similar execution plans.

## MongoDB embedding and lookup
Embedding delivery events inside a shipment is suitable when events are usually read with their shipment, the event list is bounded, and events are not shared by other shipments. `$lookup` is preferable when event records are independently queried, updated, or potentially large, and when the same related collection must serve multiple queries.
