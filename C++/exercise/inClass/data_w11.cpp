#include <iostream>
using namespace std;

class BST {
  struct Node {
    int data;
    Node *left, *right;
    Node(int val) {
      data = val;
      left = right = nullptr;
    }
  };
  Node *root;
  // int size;
  // helper recursive functions
  void clear(Node *start) {
    // post-order traversal and delition
    if (start != nullptr) {
      clear(start->left);
      clear(start->right);
      delete start;
    }
  }
  bool search_rec(int val, Node *start) {
    if (start == nullptr)
      return false;
    if (start->data == val) {
      return true;
    }
    if (val < start->data)
      return search_rec(val, start->left);
    return search_rec(val, start->right);
  }
  Node *insert_rec(int val, Node *start) {
    if (start == nullptr)
      return new Node(val);
    if (val < start->data)
      start->left = insert_rec(val, start->left);
    if (val > start->data) {
      start->right = insert_rec(val, start->right);
    }
    return start;
  }
  void inOrderTrav(Node *start) {
    if (start != nullptr) {
      inOrderTrav(start->left);   // L
      cout << start->data << ' '; // V
      inOrderTrav(start->right);  // R
    }
  }
  // VLR
  void preOrderTrav(Node *start) {
    if (start != nullptr) {
      cout << start->data << ' '; // V
      preOrderTrav(start->left);  // L
      preOrderTrav(start->right); // R
    }
  }
  // LRV
  void postOrderTrav(Node *start) {
    if (start != nullptr) {
      postOrderTrav(start->left);  // L
      postOrderTrav(start->right); // R
      cout << start->data << ' ';  // V
    }
  }
  // find max node
  Node *findMax(Node *start) {
    while (start != nullptr && start->right != nullptr) {
      start = start->right;
    }
    return start;
  }
  // find the min node
  Node *findMin(Node *start) const {
    while (start != nullptr && start->left != nullptr) {
      start = start->left;
    }
    return start;
  }

  // recusrive delete
  Node *deleteRecursive(Node *start, int val) {
    if (start == nullptr) {
      return nullptr;
    }

    if (val < start->data) {
      start->left = deleteRecursive(start->left, val);
    } else if (val > start->data) {
      start->right = deleteRecursive(start->right, val);
    } else {
      // no childeren
      if (start->left == nullptr && start->right == nullptr) {
        delete start;
        return nullptr;
      }

      // one child - righ child
      if (start->left == nullptr) {
        Node *temp = start->right;
        delete start;
        return temp;
      }

      // one child - left child
      if (start->right == nullptr) {
        Node *temp = start->left;
        delete start;
        return temp;
      }

      // 2 children - rightsubtree leftmopst
      Node *successor = findMin(start->right);
      start->data = successor->data;
      start->right = deleteRecursive(start->right, successor->data);

      // 2 children - leftsubtree rightmost
      // Node* successor = findmax(start->left);
      // start->data = successor->data;
      // start->left = deleteRecursive(start->left, successor->data);
    }
    return start;
  }

public:
  BST();
  ~BST();
  bool isEmpty();
  bool search(int val);
  bool search_other(int val);
  void insert(int val);
  void insert_other(int val);
  void display(ostream &o);
  void del_rec(int val);
};

BST::BST() {
  root = nullptr;
  // size = 0;
}
BST::~BST() {
  clear(root);
  root = nullptr;
}
bool BST::isEmpty() { return root == nullptr; }
bool BST::search(int val) {
  Node *it = root;
  while (it != nullptr) {
    if (it->data == val)
      return true;
    if (val < it->data)
      it = it->left;
    else
      it = it->right;
  }
  return false;
}
bool BST::search_other(int val) { return search_rec(val, root); }
void BST::insert(int val) {
  bool found = false;
  Node *current = root;
  Node *parent = nullptr;
  while (current != nullptr && !found) {
    parent = current;
    if (current->data == val)
      found = true;
    else if (val < current->data)
      current = current->left;
    else
      current = current->right;
  }
  // no dublicates allowed
  if (found) {
    cout << "Sorry can't insert, the value is there already!" << endl;
  } else {
    if (parent != nullptr) {
      if (val < parent->data)
        parent->left = new Node(val);
      else
        parent->right = new Node(val);
    } else
      root = new Node(val);
  }
}
void BST::insert_other(int val) { root = insert_rec(val, root); }
void BST::display(ostream &o) { inOrderTrav(root); }
void BST::del_rec(int val) { root = deleteRecursive(root, val); }

ostream &operator<<(ostream &out, BST &b) {
  b.display(out);
  return out;
}

int main() {
  BST b;
  b.insert(25);
  b.insert(15);
  b.insert_other(50);
  b.insert(13);
  cout << b << endl;
  int val;
  cout << "Give value to serch :";
  cin >> val;
  if (b.search(val))
    cout << "The value is in the tree" << endl;
  else
    cout << "The value is not in the tree" << endl;
  b.del_rec(50);
  cout << b << endl;
  return 0;
}
