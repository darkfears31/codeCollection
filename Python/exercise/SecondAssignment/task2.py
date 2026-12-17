from random import randint as rt
# patient_id should be integer such as 10 12 1 and so on
class CardioSession:
    tachycardia_limit = 100
    def __init__(self, patient_id, age, bpm_readings=None):
        self._patient_id=patient_id
        self.__age=age
        self.__bpm_readings=bpm_readings if bpm_readings is not None else []
        self.__stopped=False # for bpm_readings and stopping

    @staticmethod
    def max_safe_hr(age):
        return 220-age

    @property
    def anomaly_ratio(self):
        if len(self.__bpm_readings)!=0:
            count=0
            for beat in self.__bpm_readings:
                if beat>self.tachycardia_limit: count+=1
            return count/len(self.__bpm_readings)
        else: return 0

    def __iadd__(self, newBeat):
        if self.__stopped:
            raise ValueError("Session is stopped.")
        if len(self.__bpm_readings) >= 12:
            raise ValueError("Session is full (12 readings).")
        if newBeat > self.max_safe_hr(self.__age):
            self.__stopped = True
            raise ValueError("Critical heart rate, session stopped.")
        self.__bpm_readings.append(newBeat)
        return self

    def __add__(self, other):
        newBPM=(self.__bpm_readings + other.__bpm_readings)[:12] # couldn't really decide what bpm_readings should be while adding, same for others, just made things up
        newAge= self.__age if self.__age >=other.__age else other.__age 
        newCardioSession = CardioSession(patient_id=self._patient_id+other._patient_id, age=newAge, bpm_readings=newBPM)  
        return newCardioSession

    def __gt__(self, other):
        return self.anomaly_ratio > other.anomaly_ratio 

    def __ne__(self, other):
        return self.anomaly_ratio != other.anomaly_ratio 

    def __str__(self):
        return f"ID: {self._patient_id}, Age: {self.__age}, BPM Readings: {self.__bpm_readings}, Anomaly Ratio: {self.anomaly_ratio}"

def main():
    patientList = [CardioSession(patient_id=i, age=rt(30, 75)) for i in range(1, 25)]
    for patient in patientList:
        for _ in range(12):
            try:
                patient += rt(50, 200)
            except ValueError:
                break
    best = max(patientList, key=lambda p: p.anomaly_ratio)
    print(best)

if __name__=="__main__":
    main()
