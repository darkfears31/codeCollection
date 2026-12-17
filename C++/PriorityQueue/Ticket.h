#ifndef TICKET_H 
#define TICKET_H
#include <iostream>
using namespace std;

class Ticket{
private:
  string id;
  string description;
  int urgency;
public:
  Ticket(string id, string description, int urgency){
    this->id=id;
    this->description=description;
    if(urgency>5){
      // If anything above 5 will be inserted it will be automatically saved as urgency level 5 
      this->urgency=5;
    }
    else if(urgency<0){
      // if anything below 0 will be inserted it will be automatically saved as urgency level 0
    }
    else this->urgency=urgency;
  }
  virtual ~Ticket()= default;
  virtual int priority() const =0;
  string getId() const{
    return id;
  }
  string getDescription() const {
    return description;
  }
  int getUrgency() const{
    return urgency;
  }
  void setUrgency(int newUrgency){
    urgency=newUrgency;
  }
};

class ClassroomTicket : public Ticket{
private:
  int classrooms;
public:
  ClassroomTicket(string id, string description, int urgency, int classrooms) : Ticket( id, description, urgency), classrooms(classrooms) {}
  ~ClassroomTicket() = default;
  int priority() const override{
    return (2*classrooms>10)? 10*Ticket::getUrgency()+10 : 10*Ticket::getUrgency()+2*classrooms;
  }
};

class PlatformTicket : public Ticket{
private:
  int students;
public:
  PlatformTicket(string id, string description, int urgency, int students) : Ticket( id, description, urgency), students(students) {}
  ~PlatformTicket() = default;
  int priority() const override{
    return (students/10>10)? 10*Ticket::getUrgency()+10 : 10*Ticket::getUrgency()+students/10;
  }
};

class DeviceTicket : public Ticket{
private:
  bool hasSpare;
public:
  DeviceTicket(string id, string description, int urgency, bool hasSpare) : Ticket( id, description, urgency), hasSpare(hasSpare) {}
  ~DeviceTicket() = default;
  int priority() const override{
    return (hasSpare==true)? 10*Ticket::getUrgency() : 10*Ticket::getUrgency()+6;
  }
};

#endif

