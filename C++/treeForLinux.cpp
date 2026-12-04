#include <iostream>
#include <string>
#include <cstring>
#include <dirent.h>
#include <unistd.h>
#include <stdlib.h>
using namespace std;

// https://stackoverflow.com/questions/612097/how-can-i-get-the-list-of-files-in-a-directory-using-c-or-c
void walk(const char* path, string indentation="", string arrow="--"){

  //https://pubs.opengroup.org/onlinepubs/009695399/functions/opendir.html
  DIR* dir;
  struct dirent *dp;

  //https://pubs.opengroup.org/onlinepubs/009695399/functions/readdir.html
  if((dir=opendir(path))!=nullptr){
    while((dp=readdir(dir))!=nullptr){
      //https://stackoverflow.com/questions/1995053/const-char-concatenation
      const char* fileName=dp->d_name; 
      string filePath(path);
      filePath.append("/");
      filePath.append(fileName);
      // to avoid going back with directories `..`
      // this if checks and if matchs skips.
      if(!strcmp(fileName,".") || !strcmp(fileName,"..")) continue;

      // https://www.man7.org/linux/man-pages/man3/readdir.3.html
      // Specifically for linux.
      // Third page of readdir -> man 3 readdir
      // Directories.
      if(dp->d_type==DT_DIR){
        // prints directories with color blue.
        // ANSI codes.
        if(!indentation.empty())cout<<indentation<<'|'<<arrow;
        printf("\x1B[34mDirectory: %s \033[0m\n",fileName);

        //https://stackoverflow.com/questions/347949/how-to-convert-a-stdstring-to-const-char-or-char
        const char* pathToCharPtr = filePath.c_str();
        walk(pathToCharPtr, indentation+"|\t");
      }
      // Links.
      else if(dp->d_type==DT_LNK){
        if(!indentation.empty())cout<<indentation<<'|'<<arrow;
        printf("\x1B[36mLink: %s \033[0m\n", fileName);
      }

      // Manual page of access
      // This checks whether if file is executable or not for the user running the code.
      // Good if changed later.
      // Must say if file is executable in general not for specific users.
      // returns 0 if file is executable
      else if(!access(filePath.c_str(), X_OK)) {
        if(!indentation.empty())cout<<indentation<<'|'<<arrow;
        printf("\x1B[32mExecutable: %s \033[0m\n", fileName);
      }

      // Regular files.
      else if(dp->d_type==DT_REG){
        if(!indentation.empty())cout<<indentation<<'|'<<arrow;
        printf("\x1B[33mFile: %s \033[0m\n", fileName);
      }
    }
    closedir(dir);
  }
}

int main(int argc, char *argv[]){
  const char* path=".";
  if(argc>1) path=argv[1];
  walk(path);
}
