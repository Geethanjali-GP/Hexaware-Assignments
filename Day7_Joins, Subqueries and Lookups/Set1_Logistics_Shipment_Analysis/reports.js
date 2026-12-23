// DAY 7 – SET 1: LOGISTICS SHIPMENT ANALYSIS (MongoDB 8.0)
use("day7_logistics_db");

db.shipments.drop();
db.delivery_events.drop();
db.customers.drop();
db.carriers.drop();

db.shipments.insertMany([
 {shipment_id:1001,customer_id:1,customer_name:"Aarav Traders",carrier_id:1,carrier_name:"Swift Express",origin_hub:"Central Hub",destination_hub:"North Hub",shipping_cost:450,status:"Delivered"},
 {shipment_id:1002,customer_id:2,customer_name:"Meera Stores",carrier_id:2,carrier_name:"BlueLine Logistics",origin_hub:"North Hub",destination_hub:"West Hub",shipping_cost:300,status:"Delivered"},
 {shipment_id:1003,customer_id:3,customer_name:"Kavin Retail",carrier_id:1,carrier_name:"Swift Express",origin_hub:"West Hub",destination_hub:"South Hub",shipping_cost:550,status:"Delayed"},
 {shipment_id:1004,customer_id:4,customer_name:"Nila Textiles",carrier_id:3,carrier_name:"National Parcel",origin_hub:"South Hub",destination_hub:"Central Hub",shipping_cost:250,status:"Delivered"},
 {shipment_id:1005,customer_id:5,customer_name:"Riya Electronics",carrier_id:2,carrier_name:"BlueLine Logistics",origin_hub:"East Hub",destination_hub:"North Hub",shipping_cost:400,status:"Delayed"},
 {shipment_id:1006,customer_id:1,customer_name:"Aarav Traders",carrier_id:4,carrier_name:"SkyShip",origin_hub:"Central Hub",destination_hub:"West Hub",shipping_cost:650,status:"In Transit"},
 {shipment_id:1007,customer_id:6,customer_name:"Vetri Foods",carrier_id:3,carrier_name:"National Parcel",origin_hub:"Central Hub",destination_hub:"South Hub",shipping_cost:200,status:"Delivered"}
]);

db.delivery_events.insertMany([
 {event_id:1,shipment_id:1001,event_type:"Delivered",event_date:new Date("2026-11-03"),hub:"North Hub"},
 {event_id:2,shipment_id:1002,event_type:"Delivered",event_date:new Date("2026-11-06"),hub:"West Hub"},
 {event_id:3,shipment_id:1003,event_type:"Out for Delivery",event_date:new Date("2026-11-09"),hub:"South Hub"},
 {event_id:4,shipment_id:1004,event_type:"Delivered",event_date:new Date("2026-11-06"),hub:"Central Hub"},
 {event_id:5,shipment_id:1005,event_type:"Delayed",event_date:new Date("2026-11-11"),hub:"North Hub"},
 {event_id:6,shipment_id:1006,event_type:"In Transit",event_date:new Date("2026-11-08"),hub:"West Hub"}
]);

db.customers.insertMany([
 {_id:1,name:"Aarav Traders"},{_id:2,name:"Meera Stores"},{_id:3,name:"Kavin Retail"},
 {_id:4,name:"Nila Textiles"},{_id:5,name:"Riya Electronics"},{_id:6,name:"Vetri Foods"}
]);
db.carriers.insertMany([
 {_id:1,name:"Swift Express"},{_id:2,name:"BlueLine Logistics"},
 {_id:3,name:"National Parcel"},{_id:4,name:"SkyShip"}
]);

// Pipeline 1: Shipments with delivery-event details ($lookup).
print("\\n=== Pipeline 1: Shipment Delivery Events ===");
printjson(db.shipments.aggregate([
 {$lookup:{from:"delivery_events",localField:"shipment_id",foreignField:"shipment_id",as:"events"}},
 {$unwind:{path:"$events",preserveNullAndEmptyArrays:true}},
 {$project:{_id:0,shipment_id:1,customer_name:1,carrier_name:1,events.event_type:1,events.event_date:1,events.hub:1}},
 {$sort:{shipment_id:1}}
]).toArray());

// Pipeline 2: Customers with their shipments.
print("\\n=== Pipeline 2: Customers and Shipments ===");
printjson(db.customers.aggregate([
 {$lookup:{from:"shipments",localField:"_id",foreignField:"customer_id",as:"customer_shipments"}},
 {$project:{_id:0,customer_name:"$name",shipment_count:{$size:"$customer_shipments"},
   shipments:{$map:{input:"$customer_shipments",as:"s",in:{shipment_id:"$$s.shipment_id",destination:"$$s.destination_hub",cost:"$$s.shipping_cost"}}}}},
 {$sort:{customer_name:1}}
]).toArray());

// Pipeline 3: Carrier delivery statistics.
print("\\n=== Pipeline 3: Carrier Delivery Statistics ===");
printjson(db.carriers.aggregate([
 {$lookup:{from:"shipments",localField:"_id",foreignField:"carrier_id",as:"carrier_shipments"}},
 {$unwind:{path:"$carrier_shipments",preserveNullAndEmptyArrays:true}},
 {$group:{_id:"$name",shipment_count:{$sum:{$cond:[{$ne:["$carrier_shipments",null]},1,0]}},
   average_shipping_cost:{$avg:"$carrier_shipments.shipping_cost"},
   delayed_shipments:{$sum:{$cond:[{$eq:["$carrier_shipments.status","Delayed"]},1,0]}}}},
 {$project:{_id:0,carrier_name:"$_id",shipment_count:1,average_shipping_cost:{$round:["$average_shipping_cost",2]},delayed_shipments:1}},
 {$sort:{shipment_count:-1}}
]).toArray());
