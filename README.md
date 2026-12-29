## Configuration files

#### This project contains the dot files for mac os

Ensure to backup configuration files , if the folder dot is present
Clone the project in folder
git clone https://github.com/deepakbhusari/dot-files.git dot-files

Note : Install homebrew to install stow

cd dot-files

./script-stow-config-files.sh

Resources :

Homebrew : https://brew.sh/

vim : https://www.vim.org/

nvim : https://neovim.io/

stow : https://www.gnu.org/software/stow/

zsh : https://zsh.sourceforge.io/

## C and C++ compilation

Compile a C++23 source file with warnings, debug symbols, and AddressSanitizer/UndefinedBehaviorSanitizer:

```sh
clang++ -std=c++23 -Wall -Wextra -Wpedantic -g -fsanitize=address,undefined -fno-omit-frame-pointer ./hello.cpp -o hello
```

Compile a C17 source file with the same warning, debugging, and sanitizer options:

```sh
clang -std=c17 -Wall -Wextra -Wpedantic -g -fsanitize=address,undefined -fno-omit-frame-pointer ./hello.c -o ./hello
```
