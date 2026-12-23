// DAY 6 – SET 1: RETAIL SALES REPORTING
// MongoDB collections: orders, order_items, products, customers.
// order_items: orderId, productId, quantity, unitPrice.
// orders: _id, customerId, orderDate.

const monthWiseSales = [
 {$lookup:{from:"order_items",localField:"_id",foreignField:"orderId",as:"items"}},
 {$unwind:"$items"},
 {$group:{_id:{year:{$year:"$orderDate"},month:{$month:"$orderDate"}},
   monthlySales:{$sum:{$multiply:["$items.quantity","$items.unitPrice"]}}}},
 {$project:{_id:0,month:{$dateToString:{format:"%Y-%m",date:{$dateFromParts:{year:"$_id.year",month:"$_id.month",day:1}}}},
   monthlySales:{$round:["$monthlySales",2]}}},
 {$sort:{month:1}}
];

const topProductsByRevenue = [
 {$group:{_id:"$productId",revenue:{$sum:{$multiply:["$quantity","$unitPrice"]}}}},
 {$lookup:{from:"products",localField:"_id",foreignField:"_id",as:"product"}},
 {$unwind:"$product"},
 {$project:{_id:0,productId:"$_id",productName:"$product.productName",revenue:{$round:["$revenue",2]}}},
 {$sort:{revenue:-1}},{$limit:5}
];

const averageBasketValueByCity = [
 {$lookup:{from:"orders",localField:"orderId",foreignField:"_id",as:"order"}},
 {$unwind:"$order"},
 {$lookup:{from:"customers",localField:"order.customerId",foreignField:"_id",as:"customer"}},
 {$unwind:"$customer"},
 {$group:{_id:{orderId:"$order._id",city:"$customer.city"},
   basketValue:{$sum:{$multiply:["$quantity","$unitPrice"]}}}},
 {$group:{_id:"$_id.city",averageBasketValue:{$avg:"$basketValue"}}},
 {$project:{_id:0,city:"$_id",averageBasketValue:{$round:["$averageBasketValue",2]}}},
 {$sort:{averageBasketValue:-1}}
];

// db.orders.aggregate(monthWiseSales)
// db.order_items.aggregate(topProductsByRevenue)
// db.order_items.aggregate(averageBasketValueByCity)
