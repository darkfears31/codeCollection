#include <iostream>
using namespace std;


class dynamicCircular{
private:
  int size;
  int cap;
  int top;
  int tail;
  int* circle;
public:
  dynamicCircular(){
    cap=5;
    top=tail=-1;
    circle=new int[cap];
    size=0;
  }
  ~dynamicCircular(){
    delete[] circle;
  }
  dynamicCircular(const dynamicCircular& other){
    size=other.size;
    cap=other.cap;
    top=tail=0;
    circle=new int[cap];
    for(int i=0;i<size;i++){
      circle[i]=other.circle[i];
    }
  }
  const dynamicCircular& operator=(const dynamicCircular& other){
    if(circle!=other.circle){
      delete[] circle;
      size=other.size;
      cap=other.cap;
      top=tail=-1;
      circle=new int[cap];
      for(int i=0;i<size;i++){
        circle[i]=other.circle[(i+other.tail)%cap];
      }
    }
    return *this;
  }

  bool isEmpty(){
    return size==0;
  }
  void popTop(){
    if(!isEmpty()){
      top=(top+1)%cap;
      size--;
    }
  }
  void push(int val){
    if(isEmpty()){
      top=tail=0;
      circle[top]=val;
      cout<<"adding "<<val<<endl;
      tail=(tail+1)%cap;
      size++;
    }
    else if(size!=cap){
      circle[tail]=val;
      cout<<"adding "<<val<<endl;
      tail=(tail+1)%cap;
      size++;
    }
    else{
      cout << "Circle array full can't add anymore.\n";
      return;
    }
  }
  void display(ostream& o){
    for(int i=0;i!=size;i++){
      cout<<circle[(top+i)%cap]<<' ';
    }
    cout<<endl;
  }
};

ostream& operator<<(ostream& o, dynamicCircular& c){
  c.display(o);
  return o;
}

int main(){
  dynamicCircular c1;
  c1.push(5);
  c1.push(20);
  c1.push(30);
  c1.push(40);
  c1.push(50);
  c1.push(60);
  c1.push(70);
  cout<<c1;
  c1.popTop();
  c1.popTop();
  c1.popTop();
  cout<<c1;
  c1.push(65);
  c1.push(75);
  c1.push(85);
  c1.push(95);
  cout<<c1;
  return 0;
}
