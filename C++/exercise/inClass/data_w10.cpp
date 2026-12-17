#include <iostream>
using namespace std;

void bubleSort(int arr[], int size);
void display(int arr[], int size);
void mod_bubleSort(int arr[], int size);
void selectionSort(int arr[], int size);
void insertionSort(int arr[], int size);
void heapify(int arr[], int size, int index){
    int max_ind = index;
    int left = 2 * index ;
    int right = 2 * index + 1;
    if(left < size && arr[left] > arr[max_ind])
    max_ind = left;
    if(right < size && arr[right] > arr[max_ind])
    max_ind = right;
    
   if(max_ind != index){
       swap(arr[index], arr[max_ind]);
       heapify(arr, size, max_ind);
   }
}
void heapSort(int arr[], int size);
void quickSort(int arr[], int from, int to);
int main()
{
   const int SIZE = 11;
    int arr[SIZE] = {10, 12 ,5 ,76, 8, 29, 70, 9, 23, 5, 2};
    display(arr,SIZE);
   // bubleSort(arr,SIZE);
   // mod_bubleSort(arr,SIZE);
   // selectionSort(arr,SIZE);
    //insertionSort(arr,SIZE);
    heapSort(arr,arr[0]);
    display(arr,SIZE);
    return 0;
}
void display(int arr[], int size){
    for( int i = 0; i<size; i++){
        cout<<arr[i]<<' ';
    }
    cout<<endl;
    
}
void bubleSort(int arr[], int size){
    for(int i = 0; i < size-1; i++){
        for( int j = 0; j < size - i - 1; j++){
            if(arr[j]> arr[j+1]) swap(arr[j],arr[j+1]);
        }
    }
    
}

void mod_bubleSort(int arr[], int size){
    for(int i = 0; i < size-1; i++){
        bool swaps = false;
        for( int j = 0; j < size - i - 1; j++){
            if(arr[j]> arr[j+1]) {
                swap(arr[j],arr[j+1]);
                swaps = true;
            }
        }
        if(!swaps) break;
    }
}
void selectionSort(int arr[], int size){
    for( int i = 0; i< size; i++){
        int min_index = i;
        for(int j = i+1; j < size; j++){
            if(arr[j] < arr[min_index])
            min_index = j;
        }
        if(min_index!=i) swap(arr[i],arr[min_index]);
    }
  
}
void insertionSort(int arr[], int size){
    for(int i = 1; i < size; i++){
        int key = arr[i];
        int j ;
        for(j = i; j > 0 ; j-- ){
            if(arr[j-1] > key) arr[j] = arr[j-1];
            else break;
        }
        arr[j] = key;
    }
}

void heapSort(int arr[], int size){
    for(int  i = size/2; i > 0 ; i--){
        heapify(arr, size,i);
    }
    for(int i = size-1; i > 0; i--){
        swap(arr[i],arr[1]);
        heapify(arr, i, 1);
    }
    
}

void quickSort(int arr[], int from, int to){
  if(from>to) return;
  int pivot=arr[to];
  int sticker=from;
  for(int i=from;i<to;i++){
    if(arr[i]<pivot){
      swap(arr[i], arr[sticker]);
      sticker++;
    }
  }
  swap(pivot, arr[sticker]);
  quicksort(arr,from,sticker-1);
  quicksort(arr,sticker+1,to);
}
