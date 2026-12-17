#include <iostream>
#include <vector>
using namespace std;


class Chair;
class Sofa;
class Table;

class FurnitureFactory{
private:
public:
  virtual Chair createChair() = 0;
  virtual Sofa createSofa() = 0;
  virtual Table createTable() = 0;
};

class ArtDeciFurnitureFactory: public FurnitureFactory{
public:
  virtual Chair createChair() override;
  virtual Sofa createSofa() override;
  virtual Table createTable() override;

};
class VictorianFurnitureFactory: public FurnitureFactory{
public:
   Chair createChair() override;
   Sofa createSofa() override;
   Table createTable() override;

};
class ModernFurnitureFactory: public FurnitureFactory{
public:
   Chair createChair() override;
   Sofa createSofa() override;
   Table createTable() override;

};

class Chair(){
public:
  bool hasLegs();
  void sitOn();
}

class ArtDecoChair: public Chair{
  bool hasLegs() override{
    return true;
  }
  void sitOn() override(){
    cout<<"Sat on ArtDecoChair\n";
  }
};

class VitorianChair: public Chair{
  bool hasLegs() override{
    return true;
  }
  void sitOn() override(){
    cout<<"Sat on VitorianChair\n";
  }
};

class ModernChair: public Chair{
  bool hasLegs() override{
    return true;
  }
  void sitOn() override(){
    cout<<"Sat on ModernChair\n";
  }
};

class Client{
private:
  vector<Chair> chairVec;
  FurnitureFactory ff;
public:
  
}
int main(){

  

  return 0;
}
