# Why Customer Activity Logs Are Better Suited to MongoDB Than SQL Server

Customer activity logs are event-based records. Each event can contain different details depending on the action, such as login device, IP address, location, browser, or transaction reference.

MongoDB is a good fit because:

1. **Flexible document structure:** Different event types can store different fields without changing a fixed table structure.
2. **High-volume inserts:** Activity logs are commonly generated continuously; MongoDB supports inserting many event documents efficiently.
3. **Capped collection:** A capped collection keeps a fixed storage size and automatically removes the oldest records when the limit is reached. This is useful when only recent activity needs to be retained.
4. **Simple event retrieval:** Logs can be filtered by customer and event type, then sorted by time to retrieve the latest login events.
5. **Horizontal scalability:** MongoDB can be scaled across servers when activity volume grows.

SQL Server is still appropriate for core banking data such as customers, accounts, balances and transactions, where relationships, constraints and strong relational integrity are important. MongoDB complements SQL Server by storing flexible, high-volume activity events.
