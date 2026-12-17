#include <iostream>
#include <cstring>
#include <dirent.h>
#include <sys/stat.h>
using namespace std;

void printFileTypeChar(const char* filePath){
  struct stat stFileType;
  if(lstat(filePath, &stFileType)!=0){
    cout<<"Error.\n";
    return;
  }

  if(S_ISDIR(stFileType.st_mode)) cout<<"\x1B[34md\033[0m";  
  else if(S_ISLNK(stFileType.st_mode)) cout<<"\x1B[36ml\033[0m";
  else if(S_ISFIFO(stFileType.st_mode)) cout<<"\x1b[33;40mp\x1b[0m";
  else{cout<<'-';}
}

void printOwnersRights(const char* filePath){
  struct stat stOwner;
  if(stat(filePath, &stOwner)!=0){
    cout<<"Error.\n";
    return;
  }
  if(stOwner.st_mode & S_IRUSR) cout<<"\x1B[33mr\033[0m";
  else{cout<<'-';}
  if(stOwner.st_mode & S_IWUSR) cout<<"\x1b[31mw\x1b[0m";
  else{cout<<'-';}
  if(stOwner.st_mode & S_IXUSR) cout<<"\x1B[32mx\033[0m";
  else{cout<<'-';}
}

void printGroupRights(const char* filePath){
  struct stat stOwner;
  if(stat(filePath, &stOwner)!=0){
    cout<<"Error.\n";
    return;
  }
  if(stOwner.st_mode & S_IRGRP) cout<<"\x1B[33mr\033[0m";
  else{cout<<'-';}
  if(stOwner.st_mode & S_IWGRP) cout<<"\x1b[31mw\x1b[0m";
  else{cout<<'-';}
  if(stOwner.st_mode & S_IXGRP) cout<<"\x1B[32mx\033[0m";
  else{cout<<'-';}
}

void printOthersRights(const char* filePath){
  struct stat stOwner;
  if(stat(filePath, &stOwner)!=0){
    cout<<"Error.\n";
    return;
  }
  if(stOwner.st_mode & S_IROTH) cout<<"\x1B[33mr\033[0m";
  else{cout<<'-';}
  if(stOwner.st_mode & S_IWOTH) cout<<"\x1b[31mw\x1b[0m";
  else{cout<<'-';}
  if(stOwner.st_mode & S_IXOTH) cout<<"\x1B[32mx\033[0m";
  else{cout<<'-';}
}

void printFileWithTypeColoring(const struct dirent* file, const char* path){
  const char* fileName=file->d_name;
  if(!strcmp(fileName,".") || !strcmp(fileName,"..")) return;
  // stat needs fullpath for files when listing other directories then current one.
  string filePath(path);
  filePath.append("/");
  filePath.append(fileName);
  struct stat st;
  printFileTypeChar(filePath.c_str());
  printOwnersRights(filePath.c_str());
  printGroupRights(filePath.c_str());
  printOthersRights(filePath.c_str());
  if(file->d_type==DT_DIR){
    printf("  \x1B[34m%s\033[0m\n",fileName);
  }
  else if(file->d_type==DT_LNK){
    printf("  \x1B[36m%s\033[0m\n", fileName);
  }
  // Should put executable file checking here
  // becaause DT_REG also matches executables.
  //stat(fileName, &st) == 0 --> means file inode data was read
  // if it wasn't read it returns -1.
  // for second part of if else statement bitwise and is used.
  // for this command read: `man 7 inode`, 'man 3 stat', and manual pages connected to that :D
  else if(stat(filePath.c_str(), &st) == 0 && st.st_mode & S_IXUSR){
    printf("  \x1B[32m%s\033[0m\n", fileName);
  }
  else if(file->d_type==DT_REG){
    printf("  \x1B[33m%s\033[0m\n", fileName);
  }
  else if(file->d_type==DT_FIFO){
    printf("  \x1b[33;40m%s\x1b[0m\n", fileName);
  }
  else{
    cout<<"  "<<fileName<<endl;
  }
}

void walk(const char* path){
  DIR* dir;
  struct dirent* dp;

  if((dir=opendir(path))!=nullptr){
    while((dp=readdir(dir))!=nullptr){
      printFileWithTypeColoring(dp, path);
    }
  }
  else{
    cout<<"Can't open directory.\n";
  }
  closedir(dir);
}

int main(int argc, char *argv[]){
  const char* path=".";
  if(argc>1) path=argv[1];
  walk(path);
}
