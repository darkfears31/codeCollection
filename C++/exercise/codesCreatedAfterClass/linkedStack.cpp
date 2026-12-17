#include <iostream>
using namespace std;

class myStackLL{
private:
  class Node{
  public:
    int val;
    Node* next;
    Node(int val, Node* next=nullptr){
      this->val=val;
      this->next=next;
    }
  };
  Node* top;
public:
  myStackLL(){
    top=nullptr;
  }
  ~myStackLL(){
    while(top!=nullptr){
      pop();
    }
  }
  myStackLL(const myStackLL& other){
    top=nullptr;
    if(this!=&other && other.top!=nullptr){
      Node* it=other.top;
      top=new Node(it->val);
      it=it->next;
      Node* it2=top;
      while(it!=nullptr){
        it2->next=new Node(it->val);
        it=it->next;
        it2=it2->next;
      }
    }
  }

  const myStackLL& operator=(const myStackLL& other){
    if(this!=&other){
      while(top!=nullptr){
        pop();
      }
      if(other.top!=nullptr){
        Node* it1=other.top;
        top=new Node(it1->val);
        it1=it1->next;
        Node* it2=top;
        while(it1!=nullptr){
          it2->next=new Node(it1->val);
          it1=it1->next;
          it2=it2->next;
        }
      }
    }
    return *this;
  }
  void pushT(int val){
    if(top==nullptr) top = new Node(val);
    else{ top=new Node(val, top);}
  }
  void pop(){
    if(top!=nullptr){
      Node* tmp=top;
      top=top->next;
      delete tmp;
    }
  }

  int getTop(){
    if(top!=nullptr) return top->val;
    return 0;
  }

  void display(ostream& o){
    Node* it = top;
    while(it!=nullptr){
      o<<it->val<<' ';
      it=it->next;
    }
  }
};

ostream& operator<<(ostream& o, myStackLL& s){
  s.display(o);
  return o;
}

int main(){
  myStackLL s1;
  s1.pop();
  s1.pushT(10);
  s1.pushT(20);
  s1.pushT(30);
  s1.pushT(40);
  s1.pushT(50);
  s1.pushT(60);
  s1.pushT(70);
  s1.pushT(80);
  cout<<s1<<endl;
  s1.pop();
  s1.pop();
  s1.pop();
  s1.pop();
  s1.pop();
  s1.pop();
  s1.pop();
  s1.pop();
  s1.pop();
  s1.pop();
  s1.pop();
  s1.pop();
  cout<<s1<<endl;
  cout<<s1.getTop()<<endl;
}


