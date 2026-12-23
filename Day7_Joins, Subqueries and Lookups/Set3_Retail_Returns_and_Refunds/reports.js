// DAY 7 – SET 3: RETAIL RETURNS AND REFUNDS (MongoDB 8.0)
use("day7_retail_returns_db");

db.returns.drop();
db.refunds.drop();
db.products.drop();
db.customers.drop();
db.stores.drop();

db.returns.insertMany([
 {_id:1001,product_id:101,product_name:"Wireless Earbuds",customer_id:1,customer_name:"Asha",store_id:1,store_name:"Chennai Central",return_date:new Date("2026-10-05"),quantity:1,reason:"Defective"},
 {_id:1002,product_id:102,product_name:"USB Charger",customer_id:2,customer_name:"Bharat",store_id:2,store_name:"Coimbatore Mall",return_date:new Date("2026-10-08"),quantity:2,reason:"Wrong item"},
 {_id:1003,product_id:103,product_name:"Cotton Shirt",customer_id:3,customer_name:"Charu",store_id:3,store_name:"Bengaluru Plaza",return_date:new Date("2026-10-10"),quantity:1,reason:"Size issue"},
 {_id:1004,product_id:101,product_name:"Wireless Earbuds",customer_id:4,customer_name:"Dev",store_id:4,store_name:"Mumbai Market",return_date:new Date("2026-10-12"),quantity:1,reason:"Defective"},
 {_id:1005,product_id:104,product_name:"Running Shoes",customer_id:1,customer_name:"Asha",store_id:1,store_name:"Chennai Central",return_date:new Date("2026-10-15"),quantity:1,reason:"Comfort issue"},
 {_id:1006,product_id:105,product_name:"Coffee Maker",customer_id:5,customer_name:"Esha",store_id:5,store_name:"Delhi Square",return_date:new Date("2026-10-18"),quantity:1,reason:"Damaged"},
 {_id:1007,product_id:101,product_name:"Wireless Earbuds",customer_id:2,customer_name:"Bharat",store_id:2,store_name:"Coimbatore Mall",return_date:new Date("2026-10-20"),quantity:1,reason:"Defective"}
]);
db.refunds.insertMany([
 {_id:501,return_id:1001,refund_date:new Date("2026-10-06"),refund_amount:3500},
 {_id:502,return_id:1002,refund_date:new Date("2026-10-09"),refund_amount:1800},
 {_id:503,return_id:1004,refund_date:new Date("2026-10-13"),refund_amount:3500},
 {_id:504,return_id:1005,refund_date:new Date("2026-10-16"),refund_amount:3200},
 {_id:505,return_id:1006,refund_date:new Date("2026-10-19"),refund_amount:6000}
]);
db.products.insertMany([
 {_id:101,name:"Wireless Earbuds",category:"Electronics"},
 {_id:102,name:"USB Charger",category:"Electronics"},
 {_id:103,name:"Cotton Shirt",category:"Apparel"},
 {_id:104,name:"Running Shoes",category:"Footwear"},
 {_id:105,name:"Coffee Maker",category:"Appliances"}
]);
db.customers.insertMany([
 {_id:1,name:"Asha"},{_id:2,name:"Bharat"},{_id:3,name:"Charu"},{_id:4,name:"Dev"},{_id:5,name:"Esha"}
]);
db.stores.insertMany([
 {_id:1,name:"Chennai Central",region:"South"},{_id:2,name:"Coimbatore Mall",region:"South"},
 {_id:3,name:"Bengaluru Plaza",region:"South"},{_id:4,name:"Mumbai Market",region:"West"},
 {_id:5,name:"Delhi Square",region:"North"}
]);

// Pipeline 1: Returns with feedback/product details using $lookup.
print("\\n=== Pipeline 1: Returns with Product Details ===");
printjson(db.returns.aggregate([
 {$lookup:{from:"products",localField:"product_id",foreignField:"_id",as:"product"}},
 {$unwind:"$product"},
 {$project:{_id:0,return_id:"$_id",product_name:"$product.name",category:"$product.category",customer_name:1,store_name:1,reason:1,return_date:1}},
 {$sort:{return_id:1}}
]).toArray());

// Pipeline 2: Returns with refund information.
print("\\n=== Pipeline 2: Returns and Refund Feedback ===");
printjson(db.returns.aggregate([
 {$lookup:{from:"refunds",localField:"_id",foreignField:"return_id",as:"refund"}},
 {$unwind:{path:"$refund",preserveNullAndEmptyArrays:true}},
 {$project:{_id:0,return_id:"$_id",customer_name:1,product_name:1,reason:1,
   refund_status:{$cond:[{$ifNull:["$refund._id",false]},"Refunded","No Refund"]},
   refund_amount:{$ifNull:["$refund.refund_amount",0]}}},
 {$sort:{return_id:1}}
]).toArray());

// Pipeline 3: Store refund totals with store/region details.
print("\\n=== Pipeline 3: Store Refund Totals ===");
printjson(db.stores.aggregate([
 {$lookup:{from:"returns",localField:"_id",foreignField:"store_id",as:"store_returns"}},
 {$unwind:{path:"$store_returns",preserveNullAndEmptyArrays:true}},
 {$lookup:{from:"refunds",localField:"store_returns._id",foreignField:"return_id",as:"refund"}},
 {$unwind:{path:"$refund",preserveNullAndEmptyArrays:true}},
 {$group:{_id:{store:"$name",region:"$region"},
   return_count:{$sum:{$cond:[{$ne:["$store_returns",null]},1,0]}},
   refund_total:{$sum:{$ifNull:["$refund.refund_amount",0]}}}},
 {$project:{_id:0,store_name:"$_id.store",region:"$_id.region",return_count:1,refund_total:1}},
 {$sort:{refund_total:-1}}
]).toArray());
