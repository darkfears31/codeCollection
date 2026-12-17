from abc import ABC, abstractmethod
from functools import wraps
from random import randint as rt

def round_salary(func):
    def wrapper(self):
        return round(func(self), 2)
    return wrapper

class StaffMember(ABC):
    income_tax=0.20
    def __init__(self, emp_id, base_pay):
        self._emp_id=emp_id
        self.__base_pay=base_pay

    @abstractmethod
    def calculate_net(self):
        pass

    @staticmethod
    def net_from_gross(gross):
        return gross-gross*StaffMember.income_tax

    @property
    def _base_pay(self):
        return self.__base_pay

class SoftwareEngineer(StaffMember):
    overtime_rate=35.0
    def __init__(self, emp_id, base_pay):
        super().__init__(emp_id, base_pay)
        self.__overtime_logs=[]

    def _gross(self):
        return self._base_pay+sum(self.__overtime_logs)*self.overtime_rate

    @round_salary
    def calculate_net(self):
        return self.net_from_gross(self._gross())

    def __iadd__(self, hours):
        if sum(self.__overtime_logs)+hours<=40: self.__overtime_logs.append(hours)
        return self

    def __add__(self, other):
        return self.calculate_net()+other.calculate_net()

    def __ge__(self, other):
        return self.calculate_net()>=other.calculate_net()

    def __str__(self):
        return f"{type(self).__name__} ID: {self._emp_id}, Base Pay: {self._base_pay}, Overtime Hours: {sum(self.__overtime_logs)}, Net Pay: {self.calculate_net()}"

class TechLead(SoftwareEngineer):
    def __init__(self, emp_id, base_pay, team_size):
        super().__init__(emp_id, base_pay)
        self.__team_size=team_size

    def _gross(self):
        return super()._gross()+self._base_pay*0.05*self.__team_size

    @round_salary
    def calculate_net(self):
        return super().calculate_net()

    def __str__(self):
        return super().__str__()+f", Team Size: {self.__team_size}"

def main():
    employees=[]
    for i in range(1, 25):
        if i%3==0: employees.append(TechLead(i, rt(3000, 9000), rt(2, 10)))
        else: employees.append(SoftwareEngineer(i, rt(3000, 9000)))

    for emp in employees:
        for _ in range(10):
            emp+=rt(1, 15)

    best=employees[0]
    for emp in employees:
        if emp>=best: best=emp
    print(best)

main()
