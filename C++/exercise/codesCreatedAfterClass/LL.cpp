#include <iostream>
using namespace std;

class Node{
private:
  int value;
  Node* next=nullptr;
public:
  Node(int value, Node* next){
    this->value=value;
    this->next=next;
  } 
  int getValue() {return value;}
  Node* getNext() {return next;}
  Node* createNode(int value){
    Node* newNode= new Node(value, nullptr);
    next=newNode;
    return newNode;
  }
};

void displayLL(Node* head){
  Node* tmp=head;
  while(tmp!=nullptr){
    cout<<tmp->getValue()<<' ';
    tmp=tmp->getNext();
  }
}

int main(){
  
  Node* n1 = new Node(10, nullptr); //head
  Node* n2 = n1->createNode(20);
  Node* n3 = n2->createNode(30);
  Node* n4 = n3->createNode(40);
  displayLL(n1);

  return 0;
}
