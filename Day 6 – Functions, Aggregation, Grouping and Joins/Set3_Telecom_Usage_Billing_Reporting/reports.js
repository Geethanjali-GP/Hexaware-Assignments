// DAY 6 – SET 3: TELECOM USAGE AND BILLING REPORTING
// Collection: usage_events.
// Fields: subscriberId, eventTime, dataUsedGB, sessionMinutes, cellTowerId.

const hourlyUsage = [
 {$group:{_id:{year:{$year:"$eventTime"},month:{$month:"$eventTime"},
   day:{$dayOfMonth:"$eventTime"},hour:{$hour:"$eventTime"}},
   totalDataUsedGB:{$sum:"$dataUsedGB"},eventCount:{$sum:1}}},
 {$project:{_id:0,year:"$_id.year",month:"$_id.month",day:"$_id.day",hour:"$_id.hour",
   totalDataUsedGB:{$round:["$totalDataUsedGB",3]},eventCount:1}},
 {$sort:{year:1,month:1,day:1,hour:1}}
];

const averageSessionLength = [
 {$group:{_id:null,averageSessionMinutes:{$avg:"$sessionMinutes"},totalSessions:{$sum:1}}},
 {$project:{_id:0,averageSessionMinutes:{$round:["$averageSessionMinutes",2]},totalSessions:1}}
];

const busiestCellTower = [
 {$group:{_id:"$cellTowerId",eventCount:{$sum:1},totalDataUsedGB:{$sum:"$dataUsedGB"}}},
 {$sort:{eventCount:-1,_id:1}},{$limit:1},
 {$project:{_id:0,cellTowerId:"$_id",eventCount:1,totalDataUsedGB:{$round:["$totalDataUsedGB",3]}}}
];

// db.usage_events.aggregate(hourlyUsage)
// db.usage_events.aggregate(averageSessionLength)
// db.usage_events.aggregate(busiestCellTower)
