#include <iostream>
#include <string>
#include <vector>
#include <cstdlib>
#include <ctime>
using namespace std;

struct SharedState {
  string species;
  string color;
  int petals;

  SharedState(string s, string c, int p) {
    species = s;
    color = c;
    petals = p;
  }

  bool Equals(const SharedState &other) const {
    return species == other.species && color == other.color && petals == other.petals;
  }

  void Print() const {
    cout << "[ " << species << " , " << color << " , " << petals << " petals ]";
  }
};

struct UniqueState {
  int x;
  int y;

  UniqueState(int px, int py) {
    x = px;
    y = py;
  }

  void Print() const {
    cout << "[ x " << x << " , y " << y << " ]";
  }
};

class Flyweight {
private:
  SharedState *shared_state;

public:
  Flyweight(const SharedState &ss) {
    shared_state = new SharedState(ss);
  }

  Flyweight(const Flyweight &) = delete;

  ~Flyweight() {
    delete shared_state;
  }

  const SharedState &GetState() const {
    return *shared_state;
  }

  void Operation(const UniqueState &us) const {
    cout << "Flower: shared ";
    shared_state->Print();
    cout << " unique ";
    us.Print();
    cout << "\n";
  }
};

class FlyweightFactory {
private:
  vector<Flyweight *> flyweights;

public:
  ~FlyweightFactory() {
    for (int i = 0; i < (int)flyweights.size(); i++)
      delete flyweights[i];
  }

  Flyweight *GetFlyweight(const SharedState &ss) {
    for (int i = 0; i < (int)flyweights.size(); i++) {
      if (flyweights[i]->GetState().Equals(ss)) {
        cout << "Factory: reusing flyweight\n";
        return flyweights[i];
      }
    }
    cout << "Factory: creating new flyweight\n";
    Flyweight *fw = new Flyweight(ss);
    flyweights.push_back(fw);
    return fw;
  }

  void ListFlyweights() const {
    cout << "\nFactory: I have " << flyweights.size() << " flyweights:\n";
    for (int i = 0; i < (int)flyweights.size(); i++) {
      flyweights[i]->GetState().Print();
      cout << "\n";
    }
  }
};

void PlantFlower(FlyweightFactory &ff, int x, int y,
                string species, string color, int petals) {
  Flyweight *fw = ff.GetFlyweight(SharedState(species, color, petals));
  fw->Operation(UniqueState(x, y));
}

int main() {
  srand(time(0));
  FlyweightFactory factory;

  for (int i = 0; i < 10; i++) {
    int x = rand() % 100;
    int y = rand() % 100;
    int type = rand() % 3;

    if (type == 0)
      PlantFlower(factory, x, y, "Yayacho", "red", 5);
    else if (type == 1)
      PlantFlower(factory, x, y, "Ia", "Purple", 6);
    else
      PlantFlower(factory, x, y, "Gvirila", "white", 20);
  }

  factory.ListFlyweights();
  return 0;
}
