// DAY 7 – SET 2: BANK LOAN PORTFOLIO (MongoDB 8.0)
use("day7_bank_loans_db");

db.loans.drop();
db.customers.drop();
db.repayments.drop();

db.customers.insertMany([
 {_id:1,name:"Ananya Rao",city:"Chennai"},{_id:2,name:"Bala Kumar",city:"Coimbatore"},
 {_id:3,name:"Charan Das",city:"Bengaluru"},{_id:4,name:"Divya Shah",city:"Mumbai"},
 {_id:5,name:"Eshan Mehta",city:"Delhi"},{_id:6,name:"Farah Khan",city:"Chennai"},
 {_id:7,name:"Gokul Raj",city:"Coimbatore"}
]);
db.loans.insertMany([
 {_id:201,customer_id:1,branch:"Chennai Main",amount:500000,status:"Active"},
 {_id:202,customer_id:2,branch:"Coimbatore Central",amount:300000,status:"Active"},
 {_id:203,customer_id:3,branch:"Bengaluru City",amount:800000,status:"Overdue"},
 {_id:204,customer_id:1,branch:"Coimbatore Central",amount:250000,status:"Active"},
 {_id:205,customer_id:4,branch:"Mumbai West",amount:900000,status:"Overdue"},
 {_id:206,customer_id:5,branch:"Delhi North",amount:400000,status:"Active"},
 {_id:207,customer_id:6,branch:"Chennai Main",amount:150000,status:"Active"},
 {_id:208,customer_id:7,branch:"Coimbatore Central",amount:600000,status:"Overdue"}
]);
db.repayments.insertMany([
 {_id:1,loan_id:201,payment_date:new Date("2026-10-01"),amount:15000},
 {_id:2,loan_id:201,payment_date:new Date("2026-11-01"),amount:15000},
 {_id:3,loan_id:202,payment_date:new Date("2026-11-10"),amount:10000},
 {_id:4,loan_id:203,payment_date:new Date("2026-08-01"),amount:20000},
 {_id:5,loan_id:204,payment_date:new Date("2026-11-15"),amount:9000},
 {_id:6,loan_id:205,payment_date:new Date("2026-07-01"),amount:25000}
]);

// Pipeline 1: Loan documents with customer details.
print("\\n=== Pipeline 1: Loans with Customer Details ===");
printjson(db.loans.aggregate([
 {$lookup:{from:"customers",localField:"customer_id",foreignField:"_id",as:"customer"}},
 {$unwind:"$customer"},
 {$project:{_id:0,loan_id:"$_id",customer_name:"$customer.name",customer_city:"$customer.city",branch:1,amount:1,status:1}},
 {$sort:{loan_id:1}}
]).toArray());

// Pipeline 2: Customers with their loan portfolio.
print("\\n=== Pipeline 2: Customers and Loan Portfolio ===");
printjson(db.customers.aggregate([
 {$lookup:{from:"loans",localField:"_id",foreignField:"customer_id",as:"customer_loans"}},
 {$project:{_id:0,customer_name:"$name",city:1,loan_count:{$size:"$customer_loans"},
   total_exposure:{$sum:"$customer_loans.amount"},loans:{$map:{input:"$customer_loans",as:"l",in:{loan_id:"$$l._id",branch:"$$l.branch",amount:"$$l.amount"}}}}},
 {$sort:{total_exposure:-1}}
]).toArray());

// Pipeline 3: Loans with their most recent repayment.
print("\\n=== Pipeline 3: Latest Repayment per Loan ===");
printjson(db.loans.aggregate([
 {$lookup:{from:"repayments",let:{loanKey:"$_id"},pipeline:[
   {$match:{$expr:{$eq:["$loan_id","$$loanKey"]}}},
   {$sort:{payment_date:-1}},{$limit:1}
 ],as:"latest_repayment"}},
 {$unwind:{path:"$latest_repayment",preserveNullAndEmptyArrays:true}},
 {$project:{_id:0,loan_id:"$_id",branch:1,amount:1,status:1,
   latest_payment_date:"$latest_repayment.payment_date",latest_payment_amount:"$latest_repayment.amount"}},
 {$sort:{loan_id:1}}
]).toArray());
