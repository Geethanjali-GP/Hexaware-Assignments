// Day 5 Set 2: Customer activity logs in a MongoDB capped collection.
// Run in MongoDB Compass Playground or mongosh.

use('BankBranchDB');

// Create a capped collection. Drop it first so the script can be rerun.
db.activity_logs.drop();
db.createCollection('activity_logs', {
  capped: true,
  size: 102400,
  max: 1000
});

// Insert 20 activity log documents.
db.activity_logs.insertMany([
  { customerId: 'C001', event: 'login', device: 'Android', ip: '10.0.0.1', eventTime: ISODate('2026-12-15T08:00:00Z') },
  { customerId: 'C002', event: 'login', device: 'Web', ip: '10.0.0.2', eventTime: ISODate('2026-12-15T08:05:00Z') },
  { customerId: 'C001', event: 'view_balance', device: 'Android', ip: '10.0.0.1', eventTime: ISODate('2026-12-15T08:10:00Z') },
  { customerId: 'C003', event: 'login', device: 'iOS', ip: '10.0.0.3', eventTime: ISODate('2026-12-15T08:15:00Z') },
  { customerId: 'C001', event: 'logout', device: 'Android', ip: '10.0.0.1', eventTime: ISODate('2026-12-15T08:20:00Z') },
  { customerId: 'C004', event: 'login', device: 'Web', ip: '10.0.0.4', eventTime: ISODate('2026-12-15T08:25:00Z') },
  { customerId: 'C005', event: 'login', device: 'Android', ip: '10.0.0.5', eventTime: ISODate('2026-12-15T08:30:00Z') },
  { customerId: 'C001', event: 'login', device: 'Android', ip: '10.0.0.1', eventTime: ISODate('2026-12-16T08:00:00Z') },
  { customerId: 'C006', event: 'login', device: 'Web', ip: '10.0.0.6', eventTime: ISODate('2026-12-16T08:05:00Z') },
  { customerId: 'C001', event: 'password_change', device: 'Android', ip: '10.0.0.1', eventTime: ISODate('2026-12-16T08:10:00Z') },
  { customerId: 'C007', event: 'login', device: 'iOS', ip: '10.0.0.7', eventTime: ISODate('2026-12-16T08:15:00Z') },
  { customerId: 'C008', event: 'login', device: 'Web', ip: '10.0.0.8', eventTime: ISODate('2026-12-16T08:20:00Z') },
  { customerId: 'C001', event: 'login', device: 'Android', ip: '10.0.0.1', eventTime: ISODate('2026-12-17T08:00:00Z') },
  { customerId: 'C002', event: 'transfer', device: 'Web', ip: '10.0.0.2', eventTime: ISODate('2026-12-17T08:05:00Z') },
  { customerId: 'C003', event: 'login', device: 'iOS', ip: '10.0.0.3', eventTime: ISODate('2026-12-17T08:10:00Z') },
  { customerId: 'C001', event: 'login', device: 'Android', ip: '10.0.0.1', eventTime: ISODate('2026-12-18T08:00:00Z') },
  { customerId: 'C004', event: 'logout', device: 'Web', ip: '10.0.0.4', eventTime: ISODate('2026-12-18T08:05:00Z') },
  { customerId: 'C005', event: 'login', device: 'Android', ip: '10.0.0.5', eventTime: ISODate('2026-12-18T08:10:00Z') },
  { customerId: 'C001', event: 'login', device: 'Android', ip: '10.0.0.1', eventTime: ISODate('2026-12-19T08:00:00Z') },
  { customerId: 'C006', event: 'login', device: 'Web', ip: '10.0.0.6', eventTime: ISODate('2026-12-19T08:05:00Z') }
]);

// Verify that 20 documents were inserted.
db.activity_logs.countDocuments({});

// Query the last five LOGIN events for customer C001.
db.activity_logs.find(
  { customerId: 'C001', event: 'login' }
).sort({ eventTime: -1 }).limit(5);
