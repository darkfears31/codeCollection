#include "TicketPriorityQueue.h"

bool TicketPriorityQueue::beats(int i, int j) const{
  // Based on comaprison rule.
  // If scores are equal more prioritized will be ticket which was inserted earlier.
  int scoreI=heap[i].ticket->priority();
  int scoreJ=heap[j].ticket->priority();
  if(scoreI!=scoreJ) return scoreI>scoreJ;
  return heap[i].entryNumber<heap[j].entryNumber;
}

// Moves newly entered ticket up.
void TicketPriorityQueue::siftUp(int i){
  // Moves up.
  while(i>0){
    int parent=(i-1)/2;
    if(beats(i,parent)){
      Entry tmp=heap[i];
      heap[i]=heap[parent];
      heap[parent]=tmp;
      i=parent;
    }
    else {break;}
  }
}

void TicketPriorityQueue::siftDown(int i){
  while(true){
    int leftChild=2*i+1;
    int rightChild=2*i+2;
    int parentIndex=i;

    if(leftChild<heap.size() && beats(leftChild,parentIndex)) parentIndex=leftChild;
    if(rightChild<heap.size() && beats(rightChild,parentIndex)) parentIndex=rightChild;

    if (parentIndex==i) break; // Doesn't need moving anymore.
    Entry tmp=heap[i];
    heap[i]=heap[parentIndex];
    heap[parentIndex]=tmp;
    i=parentIndex;
  }
}

void TicketPriorityQueue::push(Ticket* ticket){
  heap.push_back(Entry{ticket, nextEntryNumber});
  nextEntryNumber+=1;
  siftUp(heap.size()-1); // Take newly entered ticket to its place.
}

Ticket* TicketPriorityQueue::peek(){ 
    if(isEmpty()) return nullptr;
    return heap[0].ticket;
}

Ticket* TicketPriorityQueue::pop(){
  if(isEmpty()) return nullptr;
  Entry top=heap[0];
  heap[0]=heap[heap.size()-1];
  heap.pop_back();
  if(!isEmpty()) siftDown(0); // Take moved entry to its place
  return top.ticket;
}

bool TicketPriorityQueue::changeUrgency(string id, int newUrgency){
  if(newUrgency>5 || newUrgency<0) return false;
  int i=0;
  for(;i<heap.size();i++){
    if(heap[i].ticket->getId()==id) break;
  }
  if(i==heap.size()) return false;
  heap[i].ticket->setUrgency(newUrgency);
  if(i>0 && beats(i, (i-1)/2)){ // If ticket with new urgency is more prioritized than parent we have to move it up.
    siftUp(i);
  }
  else {siftDown(i);}
  return true;
}
bool TicketPriorityQueue::isEmpty(){ return heap.size()==0;}
int TicketPriorityQueue::size(){ return heap.size();}
void TicketPriorityQueue::printHeap(ostream& o){
  for(int i=0;i<heap.size();i++){
    o<<i<<": "<<"ID: "<<heap[i].ticket->getId()<<" Priority: "<<heap[i].ticket->priority()<<endl;
  }
}
