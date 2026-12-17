#include <iostream>
using namespace std;
const int CAP=10;
class Stack{
private:
  int size;
  int capacity;
  int* myStack;
public:
  Stack(){
    size=0;
    capacity=CAP;
    myStack= new int[capacity];
  }
  ~Stack(){
    delete[] myStack;
  }
  Stack(const Stack& origStack){
    if(this!=&origStack){
      capacity=origStack.capacity;
      size=origStack.size;
      myStack=new int[capacity];
      for(int i=0;i<size;i++){
        myStack[i]=origStack.myStack[i];
      }
    }
  }
  const Stack operator=(const Stack& origStack){
    if(this!=&origStack){
      if(capacity<origStack.capacity){
        delete[] myStack;
        capacity=origStack.capacity;
        myStack=new int[capacity];
      }
      size=origStack.size;
      for(int i=0;i<size;i++){
        myStack[i]=origStack.myStack[i];
      }
    }
    return *this;
  }
  void pop(){
    if(size!=0){
      size--;
    }
    else{throw runtime_error("Stack is empty.\n");}
  }
  void pushB(int val){
    if(size!=capacity){
      myStack[size]=val;
      size++;
    }
    else{
      resize();
      myStack[size]=val;
      size++;
    }
  }
  int top(){
    if(size!=0) return myStack[size-1];
    else{throw runtime_error("Stack is empty.\n");}
  }
  void resize(){
    capacity*=2;
    int* newStack=new int[capacity];
    for(int i=0;i<size;i++){
      newStack[i]=myStack[i];
    }
    delete myStack;
    myStack=newStack;
  }
  void display(ostream& o){
    for(int i=0;i<size;i++){
      o<<myStack[i]<<' ';
    }
    cout<<'\n';
  }
  int getSize(){return size;}
  int getCAP(){return capacity;}
};

ostream& operator<<(ostream& o, Stack& s){
  s.display(o);
  return o;
}

int main(){
    Stack s1;
  try{
    s1.pop();
    s1.pop();
  }
  catch (const runtime_error){
    cout<<"Error caught.\n";
  }
  s1.pushB(10);
  s1.pushB(20);
  s1.pushB(30);
  s1.pushB(40);
  s1.pushB(50);
  cout<<s1;
  cout<<s1.top()<<endl;
  s1.pop();
  s1.pop();
  s1.pop();
  cout<<"S1:\n"<<s1;
  s1.pushB(60);
  s1.pushB(70);
  s1.pushB(80);
  s1.pushB(90);
  s1.pushB(55);
  s1.pushB(62);
  s1.pushB(74);
  s1.pushB(84);
  s1.pushB(95);
  s1.pushB(59);
  cout<<"S1:\n"<<s1;
  cout<<s1.getSize()<<endl;
  cout<<s1.getCAP()<<endl;
  Stack s2=s1;
  cout<<"S2:\n"<<s2;
  Stack s3;
  s3.pushB(62);
  s3.pushB(73);
  s3.pushB(84);
  s3.pushB(95);
  s3.pushB(56);
  s3.pushB(67);
  s3.pushB(78);
  s3.pushB(89);
  s3.pushB(92);
  s3.pushB(51);
  cout<<"S3:\n"<<s3;
  s3=s2;
  cout<<"S3 after assignment operator:\n"<<s3;
}
