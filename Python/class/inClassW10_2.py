from inClassW10 import engine, Student
from random import randint as rt, uniform

stud_arr=[{
    'LName': f'stud_last_name{rt(1,3):03d}',
    'FName':f'stud_first_name{rt(1,3):03d}',
    'Semester':rt(1,8),
    'GPA':round(uniform(0,4),2)
    }
    for _ in range(10000)
]

for stud in stud_arr[:5]:
    print(stud)
