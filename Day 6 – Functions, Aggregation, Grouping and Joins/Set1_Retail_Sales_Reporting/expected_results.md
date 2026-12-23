# Day 6 – Set 1: Retail Sales Reporting
## Expected Results

The actual numeric values depend on the records in the retail database.

| Query | Expected output |
|---|---|
| 1. Top five products | Up to five rows: ProductID, ProductName, TotalRevenue, sorted by revenue descending. |
| 2. Month-wise sales | SalesMonth (YYYY-MM), MonthlySales; one row per month. |
| 3. Customers with over three orders | CustomerID, CustomerName, OrderCount; only counts greater than three. |
| 4. Average basket by city | City, AverageBasketValue; one row per city. |
| 5. Orders without payment | OrderID, CustomerID, OrderDate; only unmatched payment records. |
| 6. Customers with no orders | CustomerID, CustomerName; only customers without orders. |
| 7. Category revenue share | CategoryName, Revenue, RevenueSharePercent; percentages total approximately 100%. |
| 8. Highest-sales day | SalesDay, DailySales; the single day with maximum sales. |

## Formatted customer output
CustomerDisplayName is uppercase. OrderLabel combines the order number and formatted date. DaysSinceOrder is the elapsed number of days. OrderMonth displays month and year. FormattedOrderValue is rounded to two decimal places.

## NULL behaviour
For Amount values 100, NULL and 300, COUNT(*) returns 3, COUNT(Amount) returns 2 and AVG(Amount) returns 200. COUNT(*) includes every row. COUNT(column) excludes NULL values. AVG ignores NULL values when calculating the average.

## MongoDB aggregation results
- Month-wise sales: one document per month with month and monthlySales.
- Top products: up to five documents with productId, productName and revenue, ordered highest first.
- Average basket value: one document per city with city and averageBasketValue, ordered highest first.
