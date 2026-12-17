#ifndef TICKETPRIORITYQUEUE_H 
#define TICKETPRIORITYQUEUE_H

#include "Ticket.h"
#include <vector>

class TicketPriorityQueue{
private:
  // because of the "comaprison rule" written in .docx file 
  // I decided to use struct to make things easier.
  struct Entry{
    Ticket* ticket;
    int entryNumber;
  };
  vector<Entry> heap;
  int nextEntryNumber;

  bool beats(int i, int j) const;
  void siftUp(int i);
  void siftDown(int i);
public:
  // I like to write constructor and destructor here.
  TicketPriorityQueue(){
    nextEntryNumber=0;
  }
  ~TicketPriorityQueue()=default;
  void push(Ticket* ticket);
  Ticket* peek();
  Ticket* pop();
  bool changeUrgency(string id, int newUrgency);
  bool isEmpty();
  int size();
  void printHeap(ostream& o);
};

#endif

