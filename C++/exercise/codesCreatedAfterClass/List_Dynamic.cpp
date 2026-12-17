#include <iostream>
using namespace std;

class List{
  int mySize;
  int myCapacity;
  int* myArray;
public:
  List(int maxSize = 1024){
    mySize=0;
    myCapacity=maxSize;
    myArray=new int[myCapacity];
  }
  ~List(){
    delete[] myArray;
    cout<<"Destructor called.\n";
  }
  List(const List & origList){
    myCapacity=origList.myCapacity;
    mySize=origList.mySize;
    myArray=new int[myCapacity];
    for(int i=0;i<origList.mySize;i++){
      myArray[i]=origList.myArray[i];
    }
  }
  const List & operator=(const List & rightHandSide){
    if(this!=&rightHandSide ){
      if(myCapacity<rightHandSide.myCapacity){
        delete[] myArray;
        myCapacity=rightHandSide.myCapacity;
        myArray=new int[myCapacity];
      }
      mySize=rightHandSide.mySize;
      for(int i=0;i<rightHandSide.mySize;i++){
        myArray[i]=rightHandSide.myArray[i];
      }
    }
    return *this;
  }
  bool empty() const{
    return mySize==0;
  }
  void insert(int item, int pos){
    if(!(mySize==myCapacity) && pos>=0 && pos<=mySize){
      for(int i=mySize-1;i>=pos;i--){
        myArray[i+1]=myArray[i];
      }
      mySize++;
      myArray[pos]=item;
    }
  }
  void erase(int pos){
    if(pos>=0 && pos<mySize){
      for(int i=pos;i<mySize;i++){
        myArray[i]=myArray[i+1];
      }
      mySize--;
    }
  }
  void display(ostream & out) const{
    for(int i=0;i<mySize;i++){
      out<<myArray[i]<<' ';
    }
    out<<endl;
  }
};
}
