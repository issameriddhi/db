Practical-6: Replication using MongoDB


Step 1 - Create Data Directories:

The following directories were created in C:\data:

primary (Created: 16-02-2026 13:27)

secondary1 (Created: 16-02-2026 13:28)

secondary2 (Created: 16-02-2026 13:28)


The specific paths are:

C:\data\primary

C:\data\secondary1

C:\data\secondary2


Start Node 1 (Port 27017):

Open a terminal (Windows PowerShell) and run:
mongod --port 27017 --dbpath "C:\data\primary" --replSet "test-replica-set"

Start Node 2 (Port 27018):

Open a second terminal and run:
mongod --port 27018 --dbpath "C:\data\secondary1" --replSet "test-replica-set"

Start Node 3 (Port 27019):

Open a third terminal and run:
mongod --port 27019 --dbpath "C:\data\secondary2" --replSet "test-replica-set"


---

Initiate the Set:

Open mongosh on port 27017:
mongosh --port 27017

Run the initiation command:

rs.initiate({
  _id: "test-replica-set",
  members: [
    { _id: 0, host: "localhost:27017" },
    { _id: 1, host: "localhost:27018" },
    { _id: 2, host: "localhost:27019" }
  ]
})

Result: { ok: 1 }


---

Step 2 - Check the status of the replica set

Run the command: rs.status()

Key Status Details:

set: 'test-replica-set'

myState: 1

Members:

_id 0: localhost:27017, stateStr: 'PRIMARY', health: 1

_id 1: localhost:27018, stateStr: 'SECONDARY', health: 1

_id 2: localhost:27019, stateStr: 'SECONDARY', health: 1




---

Step 3: Add a New Secondary Node

1. Create directory: secondary3 (Created: 16-02-2026 17:36).


2. Start the node:
mongod --port 27020 --dbpath "C:\data\secondary3" --replSet "test-replica-set"


3. Add to set:
rs.add("localhost:27020")
Result: { ok: 1 }



Checking rs.status() shows the new member:

_id 3: localhost:27020, stateStr: 'SECONDARY', health: 1



---

Step 4: Simulate a Failover Scenario

To simulate failover, force the primary to step down:
rs.stepDown(60)

After stepping down, running rs.status() shows the changes in roles:

_id 0 (27017): Now 'SECONDARY'

_id 1 (27018): Elected as 'PRIMARY'

_id 2 (27019): 'SECONDARY'

_id 3 (27020): 'SECONDARY'



---

Step 5: Check Replication and Read from Secondary

1. Connect to Primary (Port 27018):
mongosh --port 27018


2. Insert Data:
use companyDB
db.employees.insert({ name: "Anurag", role: "Admin" })


3. Connect to Secondary (Port 27019) to verify replication:
mongosh --port 27019


4. Set Read Preference:
db.getMongo().setReadPref("secondary")


5. Read Data:
use companyDB
db.employees.find()



Output on Secondary:

[
  {
    _id: ObjectId('6993259fb15b1094381e2621'),
    name: 'Anurag',
    role: 'Admin'
  }
]
