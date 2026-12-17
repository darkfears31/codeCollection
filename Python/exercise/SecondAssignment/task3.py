from abc import ABC, abstractmethod

class StaffMember(ABC):
    income_tax=0.20
    def __init__(self, emp_id, base_pay):
        self._emp_id=emp_id
        self.__base_pay=base_pay

    @abstractmethod
    def calculate_net(self):
        pass

    @abstractmethod
    def net_from_gross(gross):
        pass

    @property
    def _base_pay(self):
        return self.__base_pay

class SoftwareEngineer(StaffMember):
    overtime_rate=35.0
    def __init__(self, emp_id, base_pay):
        super().__init__(emp_id, base_pay)
        self._overtime_hours=0
        self.__overtime_logs=[]

    def _gross(self):
        return super()._base_pay()``

class TechLead(SoftwareEngineer):
    def __init__(self, emp_id, base_pay, team_size):
        super().__init__(emp_id, base_pay)
        self.__team_size=team_size



