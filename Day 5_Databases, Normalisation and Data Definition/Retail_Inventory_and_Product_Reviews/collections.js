// Day 5 Set 1: MongoDB Product Reviews
// Run this script in MongoDB Compass Playground or mongosh.

use('RetailInventoryDB');

db.createCollection('reviews', {
  validator: {
    $jsonSchema: {
      bsonType: 'object',
      required: ['productSKU', 'customerName', 'rating', 'reviewText', 'reviewDate'],
      properties: {
        productSKU: { bsonType: 'string', description: 'Product SKU is required' },
        customerName: { bsonType: 'string', minLength: 1 },
        rating: { bsonType: 'int', minimum: 1, maximum: 5 },
        reviewText: { bsonType: 'string', minLength: 1 },
        reviewDate: { bsonType: 'date' }
      }
    }
  },
  validationLevel: 'strict',
  validationAction: 'error'
});

db.reviews.insertMany([
  { productSKU: 'SKU001', customerName: 'Arun', rating: NumberInt(5), reviewText: 'Works very well', reviewDate: ISODate('2026-01-01') },
  { productSKU: 'SKU002', customerName: 'Bala', rating: NumberInt(4), reviewText: 'Good sound quality', reviewDate: ISODate('2026-01-02') },
  { productSKU: 'SKU003', customerName: 'Charu', rating: NumberInt(4), reviewText: 'Heats quickly', reviewDate: ISODate('2026-01-03') },
  { productSKU: 'SKU004', customerName: 'Divya', rating: NumberInt(5), reviewText: 'Useful notebooks', reviewDate: ISODate('2026-01-04') },
  { productSKU: 'SKU005', customerName: 'Ezhil', rating: NumberInt(3), reviewText: 'Comfort is average', reviewDate: ISODate('2026-01-05') },
  { productSKU: 'SKU006', customerName: 'Farah', rating: NumberInt(4), reviewText: 'Nice fabric', reviewDate: ISODate('2026-01-06') },
  { productSKU: 'SKU007', customerName: 'Gokul', rating: NumberInt(5), reviewText: 'Comfortable shoes', reviewDate: ISODate('2026-01-07') },
  { productSKU: 'SKU008', customerName: 'Hema', rating: NumberInt(4), reviewText: 'Good quality set', reviewDate: ISODate('2026-01-08') },
  { productSKU: 'SKU009', customerName: 'Imran', rating: NumberInt(2), reviewText: 'Needs improvement', reviewDate: ISODate('2026-01-09') },
  { productSKU: 'SKU010', customerName: 'Jaya', rating: NumberInt(5), reviewText: 'Kids enjoyed it', reviewDate: ISODate('2026-01-10') }
]);

// Find all reviews for a product.
db.reviews.find({ productSKU: 'SKU001' });

// Update one review.
db.reviews.updateOne(
  { productSKU: 'SKU005', customerName: 'Ezhil' },
  { $set: { reviewText: 'Comfort is good after use', rating: NumberInt(4) } }
);

// Delete one review.
db.reviews.deleteOne({ productSKU: 'SKU009', customerName: 'Imran' });

// Display remaining reviews.
db.reviews.find({});
