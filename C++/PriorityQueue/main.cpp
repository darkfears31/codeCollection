#include "TicketPriorityQueue.h"
using namespace std;

ostream& operator<<(ostream& o, TicketPriorityQueue& q){
  q.printHeap(o);
  return o;
}

void showTicket(const Ticket* t){
  if(t == nullptr) cout << "nullptr\n";
  else cout << t->getId() << " (" << t->priority() << ")\n";
}

int main(){
  cout << boolalpha;

  // Tickets live in main, the queue only borrows their addresses.
  ClassroomTicket c01("C01", "Projector broken", 3, 3);
  PlatformTicket  p01("P01", "Cannot submit assignments", 3, 60);
  DeviceTicket    d01("D01", "Lab computer down", 2, false);  // no spare
  ClassroomTicket c02("C02", "Lecture hall mic dead", 4, 2);
  DeviceTicket    d02("D02", "Projector cable missing", 3, true);  // spare available
  PlatformTicket  p02("P02", "Grade page slow", 2, 100);

  TicketPriorityQueue q;
  q.push(&c01);
  q.push(&p01);
  q.push(&d01);
  q.push(&c02);
  q.push(&d02);
  q.push(&p02);

  // ---------- Step 1 ----------
  cout << "=== initial heap ===\n";
  cout << q;
  cout << "peek: ";
  showTicket(q.peek());                  // expect C02 (44)
  cout << "size: " << q.size() << "\n";  // expect 6

  // ---------- Step 2 ----------
  cout << "\n=== P02 urgency 2 -> 5 ===\n";
  cout << "changeUrgency: " << q.changeUrgency("P02", 5) << "\n";
  cout << q;
  cout << "peek: ";
  showTicket(q.peek());                  // expect P02 (60)

  cout << "\n=== P02 urgency back to 2 ===\n";
  cout << "changeUrgency: " << q.changeUrgency("P02", 2) << "\n";
  cout << q;
  cout << "peek: ";
  showTicket(q.peek());                  // expect C02 (44)

  // ---------- Step 3 ----------
  cout << "\n=== C01 urgency 3 -> 2 ===\n";
  cout << "changeUrgency: " << q.changeUrgency("C01", 2) << "\n";
  cout << q;

  cout << "\n=== C01 urgency back to 3 ===\n";
  cout << "changeUrgency: " << q.changeUrgency("C01", 3) << "\n";
  cout << q;

  cout << "\n=== invalid changes ===\n";
  cout << "unknown ID X99: " << q.changeUrgency("X99", 3) << "\n";   // expect false
  cout << "urgency 6 on C01: " << q.changeUrgency("C01", 6) << "\n"; // expect false
  cout << q;                             // must be unchanged

  cout << "\n=== pop everything ===\n";
  while(!q.isEmpty()){
    showTicket(q.pop());
  }
  // expect: C02 (44), C01 (36), P01 (36), D02 (30), P02 (30), D01 (26)

  // ---------- Empty queue ----------
  cout << "\n=== Empty queue ===\n";
  cout << "isEmpty: " << q.isEmpty() << "\n";  // expect true
  cout << "size: " << q.size() << "\n";        // expect 0
  cout << "peek: ";
  showTicket(q.peek());                        // expect nullptr
  cout << "pop: ";
  showTicket(q.pop());                         // expect nullptr

  // ---------- Own scenario ----------
  cout << "\n=== Own scenario ===\n";
  ClassroomTicket r101("R101", "Projector failing before 9:00 lecture", 4, 1);
  PlatformTicket  l01("L01", "Exam portal login failing", 3, 200);
  DeviceTicket    k01("K01", "Lab PC will not boot", 2, false);

  TicketPriorityQueue s;
  s.push(&r101);
  s.push(&l01);
  s.push(&k01);

  cout << "Before the update:\n";
  cout << s;
  cout << "Handle first: ";
  showTicket(s.peek());                        // expect R101 (42)

  cout << "\nThe lecture moves to another room, so R101 is less urgent.\n";
  s.changeUrgency("R101", 1);

  cout << "After the update:\n";
  cout << s;
  cout << "Handle first: ";
  showTicket(s.peek());                        // expect L01 (40)

  return 0;
}
