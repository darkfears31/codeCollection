#include <iostream>
using namespace std;
class BST {
private:
  struct Node {
    int data;
    Node *left;
    Node *right;
    Node(int val) {
      data = val;
      left = right = nullptr;
    }
  };
  Node *root;

public:
  BST() { root = nullptr; }
  ~BST() { clear(root); }
  bool isEmpty() { return root == nullptr; }
  void insert_it(int val) {
    Node *curr = root;
    Node *parent = nullptr;
    if (isEmpty()) {
      root = new Node(val);
      return;
    }
    while (curr != nullptr) {
      parent = curr;
      if (curr->data == val)
        break;
      if (val > curr->data)
        curr = curr->right;
      else
        curr = curr->left;
    }
    if (val > parent->data) {
      parent->right = new Node(val);
    }
    else {
      parent->left = new Node(val);
    }
  }

  bool search_it(int val) {
    Node *it = root;
    while (it != nullptr) {
      if (it->data == val)
        return true;
      if (it->data < val)
        it = it->right;
      else
        it = it->left;
    }
    return false;
  }

  void inOrderTraversal(Node *start) { // Sorted view
    // LVR
    if (start != nullptr) {
      inOrderTraversal(start->left);
      cout << start->data << ' ';
      inOrderTraversal(start->right);
    }
  }
  void postOrderTraversal(Node *start) { // useful for deleting tree
    // LRV
    if (start != nullptr) {
      inOrderTraversal(start->left);
      inOrderTraversal(start->right);
      cout << start->data << ' ';
    }
  }
  void preOrderTraversal(Node *start) { // useful for coying tree
    // VLR
    if (start != nullptr) {
      cout << start->data << ' ';
      inOrderTraversal(start->left);
      inOrderTraversal(start->right);
    }
  }

  void clear(Node *start) {
    if (isEmpty())
      return;
    clear(start->left);
    clear(start->right);
    delete start;
  }

  Node *findMin(Node *start) {
    Node *it = root;
    while (it->left != nullptr) {
      it = it->left;
    }
    return it;
  }

  Node *findMax(Node *start) {
    Node *it = root;
    while (it->right != nullptr) {
      it = it->right;
    }
    return it;
  }

  Node *search_Node(int val) {
    Node *it = root;
    while (it != nullptr) {
      if (it->data == val)
        return it;
      if (it->data < val)
        it = it->right;
      else
        it = it->left;
    }
    return nullptr;
  }

  void deleteNode(int val) {
    Node *parent = nullptr;
    Node *found = root;
    while (found != nullptr && found->data != val) {
      parent = found;
      found = (val < found->data) ? found->left : found->right;
    }
    if (found == nullptr) {
      cout << "There is no number like that in tree.\n";
      return;
    }
    if (found->left != nullptr && found->right != nullptr) {
      // Has both childs
      parent = found;
      Node *succ = found->right;
      // Find right childs subtree's min number.
      while (succ->left != nullptr) {
        parent = succ;
        succ = succ->left;
      }
      // Swap right subtree's min val to found's val.
      found->data = succ->data;
      found = succ;
    }
    Node *child = (found->left != nullptr) ? found->left : found->right;
    if (parent == nullptr) root = child;
    else if (parent->left == found) parent->left = child;
    else parent->right = child;
    delete found;
  }
  void display(){
    inOrderTraversal(root);
  }
};

int main() {
  BST b;
  int values[] = {25, 15, 50, 13, 20, 40, 60, 45};
  for (int v : values)
      b.insert_it(v);

  cout << "Starting tree:\n";
  b.display();

  int toDelete[] = {99, 13, 15, 40, 50, 25, 45, 60, 20, 20};
  for (int v : toDelete) {
      cout << "\n--- Deleting " << v << " ---\n";
      b.deleteNode(v);
      b.display();
  }

  return 0;
}
