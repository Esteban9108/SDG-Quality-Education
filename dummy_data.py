import random
import mysql.connector #Connects to MySQL database
from faker import Faker #Library used to generate fake names

fake = Faker() #creates the Faker object
db = mysql.connector.connect(host="", user="XXXX", password="XXXX", database="education_data") #replace Xs with your information
# host would most likely be 127.0.0.1 or localhost.
cursor = db.cursor() #create a cursor to run the sql commands


#Turning off foreign key checks and clearing tables.
cursor.execute("SET FOREIGN_KEY_CHECKS = 0")

#Clearing all data from the tables
cursor.execute("TRUNCATE TABLE school_performance")
cursor.execute("TRUNCATE TABLE teachers")
cursor.execute("TRUNCATE TABLE schools")
cursor.execute("TRUNCATE TABLE regions")

#Turn foreign keys checks back on.
cursor.execute("SET FOREIGN_KEY_CHECKS = 1")


#Set list of regions, Faker doesn't generate random regions, but we chose these spots
#(Name, type)
#Removed unessary stuff
regions = [
    ("Northeast", "Urban"),
    ("Midwest", "Suburban"),
    ("Southern", "Rural"),  
    ("West Coast", "Urban"),
    ("Appalachian", "Rural"),
]

#Using this to store the region ID values.
region_ids = []

for name, rtype in regions:
    #Was random, but extra complexity showed little benefit since it is picking a random region anyway.
    cursor.execute("INSERT INTO regions (region_name, region_type) VALUES (%s, %s)", (name, rtype))
    region_ids.append(cursor.lastrowid) #Saving the new region ID for later use.

school_ids = []#Same as the region ID

#For the schools table, we are limiting it to 20 schools.
for i in range(20):
    rid = random.choice(region_ids) #Picking random region
    cursor.execute("INSERT INTO schools (school_name, region_id, student_teacher_ratio, turnover_rate) VALUES (%s, %s, %s, %s)",
                   (fake.company() + " High School", rid, round(random.uniform(11, 22), 1), round(random.uniform(8, 25), 1)))
    school_ids.append(cursor.lastrowid)

subjects = ["Mathematics", "Science", "English", "History"]
creds = ["Bachelor", "Master", "PhD"]
hw_options = ["Low", "Medium", "High"]

for sid in school_ids:
    for _ in range(random.randint(6, 15)):
        exp = random.randint(0, 30)
        cursor.execute(
            """INSERT INTO teachers 
               (full_name, school_id, subject_taught, years_experience, credentials, 
                salary, class_size, hours_per_week, homework_load) 
               VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)""",
            (fake.name(), sid, random.choice(subjects), exp, random.choice(creds),
             50000 + exp * 1000 + random.randint(-5000, 8000), #Salary with years of experience bonus
             random.randint(15, 32), random.randint(40, 60), random.choice(hw_options)) #Class size and hours per week.
             #Faker is used to generate a fake teacher name, and have python do random ration and turnover rate.
        )

for sid in school_ids:
    cursor.execute("SELECT student_teacher_ratio FROM schools WHERE school_id = %s", (sid,))
    ratio = float(cursor.fetchone()[0])

    #Here the starting score is 75. 
    #ratio: removes a point for every point student teacher ratio is higher (bigger class means lower the score)
    #random.uniform: adds a random amount between a negative and a positive number.
    #min and max: caps and floors the score for each so it can't go higher or lower.
    #round: to one decimal place

    #The reason we have ratio*0.? is because it would showcase a pattern that for each.
    #For example, schools with a higher student to teacher ratios tend to get lower scores do to having a 
    #higher chance of students getting lower test scores.

    test = round(max(50, min(95, 75 - ratio*0.6 + random.uniform(-5, 5))), 1)
    grad = round(max(60, min(98, 85 - ratio*0.4 + random.uniform(-4, 4))), 1)
    att = round(max(80, min(99, 92 - ratio*0.2 + random.uniform(-3, 3))), 1)
    cursor.execute("INSERT INTO school_performance (school_id, avg_test_score, graduation_rate, attendance_rate, year) VALUES (%s, %s, %s, %s, 2025)", (sid, test, grad, att))

db.commit()
print("Done")
cursor.close()
db.close()