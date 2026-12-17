#include <iostream>
#include <vector>
#include <fstream>
#include <string>
using namespace std;

int main(){

    ifstream file("tasks.txt"); //input stream for getline to work.
    if(file.is_open()){
    string tasks;
    vector<string> list;
    while (getline(file, tasks)){
        list.push_back(tasks); //reads one line from `tasks` and then stores it into `list` vector.
        }
    file.close();
    cout << "Total Tasks: "<< list.size()<<endl;
    for (size_t index{ }; index < list.size(); index++){        //For loop to count number of tasks and read tasks.
        cout<<"Task #"<<index +1 <<"--> "<<list[index]<<endl;
        }
    }
    else{
        cout<<"couldn't open file."<<endl;
    }

    return 0;
}   