#define _CRT_SECURE_NO_WARNINGS
#include "DFS.h"
#include <iostream>
#include <cstring>

int main(int argc, char* argv[])
{
    SetConsoleOutputCP(65001);
    SetConsoleCP(65001);

    if (argc < 2)
    {
        std::cout << "Usage: writer.exe <name>\n";
        return 1;
    }

    const char* clientName = argv[1];

    char ip[15] = "127.0.0.1";
    char resource[20] = "file_dfs";
    char filePath[260] = ".\\file_dfs.txt";

    DFS dfs = OpenDFS(ip, resource, filePath);
    if (!dfs.opened)
    {
        std::cout << "OpenDFS failed\n";
        return 1;
    }

    if (!AppendLinesDFS(dfs, clientName, 10, 1000))
    {
        std::cout << "AppendLinesDFS failed\n";
        CloseDFS(dfs);
        return 1;
    }

    std::cout << "Write complete\n";
    CloseDFS(dfs);
    return 0;
}