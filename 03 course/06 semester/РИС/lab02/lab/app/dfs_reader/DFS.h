#pragma once
#include "CA.h"
#include <fstream>

struct DFS
{
    CA ca;
    char filePath[260];
    char resource[260];
    bool opened;
};

DFS OpenDFS(char ipaddr[15], char resource[20], char filePath[260]);
bool WriteLineDFS(DFS& dfs, const char* line);
bool ReadAllDFS(DFS& dfs);
bool ReadNewLinesDFS(DFS& dfs, int& lastLineCount);
bool AppendLinesDFS(DFS& dfs, const char* clientName, int count, int intervalMs);
bool CloseDFS(DFS& dfs);