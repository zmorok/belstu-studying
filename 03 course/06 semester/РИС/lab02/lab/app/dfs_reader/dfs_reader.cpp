#define _CRT_SECURE_NO_WARNINGS
#include "DFS.h"
#include <iostream>
#include <windows.h>

int main()
{
    SetConsoleOutputCP(65001);
    SetConsoleCP(65001);

    char ip[15] = "127.0.0.1";
    char resource[20] = "file_dfs";
    char filePath[260] = ".\\file_dfs.txt";

    DFS dfs = OpenDFS(ip, resource, filePath);
    if (!dfs.opened)
    {
        std::cout << "OpenDFS failed\n";
        return 1;
    }

    int lastLineCount = 0;

    std::cout << "Reader started. Watching for new lines...\n";
    std::cout << "Press Ctrl+C to stop.\n";

    while (true)
    {
        if (!ReadNewLinesDFS(dfs, lastLineCount))
        {
            std::cout << "ReadNewLinesDFS failed\n";
            CloseDFS(dfs);
            return 1;
        }

        Sleep(1000);
    }

    CloseDFS(dfs);
    return 0;
}