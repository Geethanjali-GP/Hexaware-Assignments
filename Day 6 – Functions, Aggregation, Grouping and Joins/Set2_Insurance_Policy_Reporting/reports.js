// DAY 6 – SET 2: INSURANCE POLICY REPORTING
// Collection: claims_notes.
// Fields: policyId, claimStatus, settlementDays, damageCategory.

const claimsPerStatus = [
 {$group:{_id:"$claimStatus",claimCount:{$sum:1}}},
 {$project:{_id:0,claimStatus:"$_id",claimCount:1}},
 {$sort:{claimCount:-1,claimStatus:1}}
];

const averageSettlementTime = [
 {$match:{settlementDays:{$type:"number"}}},
 {$group:{_id:null,averageSettlementDays:{$avg:"$settlementDays"},settledClaimCount:{$sum:1}}},
 {$project:{_id:0,averageSettlementDays:{$round:["$averageSettlementDays",2]},settledClaimCount:1}}
];

const topThreeDamageCategories = [
 {$group:{_id:"$damageCategory",claimCount:{$sum:1}}},
 {$sort:{claimCount:-1,_id:1}},{$limit:3},
 {$project:{_id:0,damageCategory:"$_id",claimCount:1}}
];

// db.claims_notes.aggregate(claimsPerStatus)
// db.claims_notes.aggregate(averageSettlementTime)
// db.claims_notes.aggregate(topThreeDamageCategories)
