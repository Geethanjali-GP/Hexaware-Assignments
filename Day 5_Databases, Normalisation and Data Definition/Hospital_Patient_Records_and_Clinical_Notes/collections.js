// Day 5 Set 3: Clinical Notes with variable document structures.
// Run in MongoDB Compass Playground or mongosh.

use('HospitalRecordsDB');

// Re-create collection with validation for two supported clinical-note shapes.
db.clinical_notes.drop();

db.createCollection('clinical_notes', {
  validator: {
    $jsonSchema: {
      bsonType: 'object',
      required: ['patientId', 'visitId', 'diagnosis', 'noteDate', 'noteType'],
      properties: {
        patientId: { bsonType: 'string' },
        visitId: { bsonType: 'int' },
        diagnosis: { bsonType: 'string' },
        noteDate: { bsonType: 'date' },
        noteType: { enum: ['prescription', 'observation'] }
      },
      oneOf: [
        {
          required: ['medications'],
          properties: {
            noteType: { enum: ['prescription'] },
            medications: {
              bsonType: 'array',
              items: {
                bsonType: 'object',
                required: ['name', 'dosage'],
                properties: {
                  name: { bsonType: 'string' },
                  dosage: { bsonType: 'string' },
                  duration: { bsonType: 'string' }
                }
              }
            }
          }
        },
        {
          required: ['observations'],
          properties: {
            noteType: { enum: ['observation'] },
            observations: {
              bsonType: 'object',
              required: ['symptoms', 'followUpRequired'],
              properties: {
                symptoms: { bsonType: 'array', items: { bsonType: 'string' } },
                followUpRequired: { bsonType: 'bool' },
                doctorComment: { bsonType: 'string' }
              }
            }
          }
        }
      ]
    }
  },
  validationLevel: 'strict',
  validationAction: 'error'
});

// Two prescription documents and two observation documents (two different shapes).
db.clinical_notes.insertMany([
  {
    patientId: 'P001',
    visitId: NumberInt(1),
    diagnosis: 'Hypertension',
    noteDate: ISODate('2026-12-02'),
    noteType: 'prescription',
    medications: [
      { name: 'Amlodipine', dosage: '5mg once daily', duration: '30 days' }
    ]
  },
  {
    patientId: 'P002',
    visitId: NumberInt(2),
    diagnosis: 'Chest pain',
    noteDate: ISODate('2026-12-04'),
    noteType: 'observation',
    observations: {
      symptoms: ['chest discomfort'],
      followUpRequired: true,
      doctorComment: 'ECG review recommended'
    }
  },
  {
    patientId: 'P003',
    visitId: NumberInt(3),
    diagnosis: 'Migraine',
    noteDate: ISODate('2026-11-10'),
    noteType: 'prescription',
    medications: [
      { name: 'Pain relief medicine', dosage: 'As prescribed', duration: '3 days' }
    ]
  },
  {
    patientId: 'P005',
    visitId: NumberInt(5),
    diagnosis: 'Fever',
    noteDate: ISODate('2026-12-08'),
    noteType: 'observation',
    observations: {
      symptoms: ['fever', 'tiredness'],
      followUpRequired: false,
      doctorComment: 'Rest and fluids advised'
    }
  }
]);

// Query clinical notes by diagnosis.
db.clinical_notes.find({ diagnosis: 'Migraine' });
