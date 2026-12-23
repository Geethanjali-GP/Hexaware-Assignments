# Day 6 – Set 3: Telecom Usage and Billing Reporting
## Expected Results

Numeric results depend on subscriber, call, usage and invoice records.

| Query | Expected output |
|---|---|
| 1. Call minutes per plan | PlanID, PlanName, TotalCallMinutes; one row per plan. |
| 2. Subscribers over data limit | SubscriberID, SubscriberName, PlanName, DataLimitGB, TotalDataUsedGB; only usage above limit. |
| 3. Month-wise revenue | RevenueMonth (YYYY-MM), MonthlyRevenue. |
| 4. Invoices overdue over 15 days | InvoiceID, InvoiceNumber, SubscriberID, DueDate, DaysOverdue, OutstandingAmount; unpaid invoices more than 15 days overdue. |
| 5. Subscribers with no usage | SubscriberID, SubscriberName; subscribers without a usage row. |
| 6. ARPU by circle | CircleID, ARPU; invoice revenue divided by distinct subscribers in each circle. |
| 7. Plan popularity | PlanID, PlanName, SubscriberCount; subscriber count per plan. |
| 8. Top ten data consumers | SubscriberID, SubscriberName, TotalDataUsedGB; maximum ten rows, highest usage first. |

## Formatted invoice output
FormattedInvoiceNumber is uppercase and padded with leading zeroes. MaskedSubscriberName displays the first name character followed by asterisks. InvoiceDateDisplay and DueDateDisplay use day-month-year text. DaysUntilDue is the date difference. DueDateStatus is Paid, Overdue, Due today or Not yet due.

## NULL behaviour
A LEFT JOIN retains subscribers with no usage record, producing NULL usage columns. COUNT(*) counts the joined subscriber rows. COUNT(DataUsedGB) counts only non-NULL values. SUM and AVG ignore NULL values. For values 2.0 GB, NULL and 4.0 GB, SUM is 6.0 GB and AVG is 3.0 GB.

## MongoDB aggregation results
- Hourly usage: one document per hour with year, month, day, hour, totalDataUsedGB and eventCount, sorted chronologically.
- Average session length: one summary document with averageSessionMinutes and totalSessions.
- Busiest cell tower: one document for the tower with the greatest eventCount, including cellTowerId, eventCount and totalDataUsedGB.
