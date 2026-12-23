#define _CRT_SECURE_NO_WARNINGS
#include "DFS.h"
#include <iostream>
#include <cstring>
#include <windows.h>
#include <ctime>
#include <string>

DFS OpenDFS(char ipaddr[15], char resource[20], char filePath[260])
{
    DFS dfs{};
    dfs.opened = false;

    dfs.ca = InitCA(ipaddr, resource);
    if (dfs.ca.status == CA::NOINIT)
    {
        std::cout << "OpenDFS: InitCA failed\n";
        return dfs;
    }

    strcpy(dfs.filePath, filePath);
    strcpy(dfs.resource, resource);
    dfs.opened = true;
    return dfs;
}

bool WriteLineDFS(DFS& dfs, const char* line)
{
    if (!dfs.opened) return false;

    if (!EnterCA(dfs.ca))
    {
        std::cout << "WriteLineDFS: EnterCA failed\n";
        return false;
    }

    std::ofstream file(dfs.filePath, std::ios::app);
    if (!file.is_open())
    {
        std::cout << "WriteLineDFS: cannot open file\n";
        LeaveCA(dfs.ca);
        return false;
    }

    file << line << "\n";
    file.close();

    if (!LeaveCA(dfs.ca))
    {
        std::cout << "WriteLineDFS: LeaveCA failed\n";
        return false;
    }

    return true;
}

bool ReadAllDFS(DFS& dfs)
{
    if (!dfs.opened) return false;

    if (!EnterCA(dfs.ca))
    {
        std::cout << "ReadAllDFS: EnterCA failed\n";
        return false;
    }

    std::ifstream file(dfs.filePath);
    if (!file.is_open())
    {
        std::cout << "ReadAllDFS: cannot open file\n";
        LeaveCA(dfs.ca);
        return false;
    }

    std::string line;
    std::cout << "----- FILE CONTENT BEGIN -----\n";
    while (std::getline(file, line))
    {
        std::cout << line << "\n";
    }
    std::cout << "------ FILE CONTENT END ------\n";

    file.close();

    if (!LeaveCA(dfs.ca))
    {
        std::cout << "ReadAllDFS: LeaveCA failed\n";
        return false;
    }

    return true;
}

bool ReadNewLinesDFS(DFS& dfs, int& lastLineCount)
{
    if (!dfs.opened) return false;

    if (!EnterCA(dfs.ca))
    {
        std::cout << "ReadNewLinesDFS: EnterCA failed\n";
        return false;
    }

    std::ifstream file(dfs.filePath);
    if (!file.is_open())
    {
        std::cout << "ReadNewLinesDFS: cannot open file\n";
        LeaveCA(dfs.ca);
        return false;
    }

    std::string line;
    int currentLine = 0;
    bool hasNew = false;

    while (std::getline(file, line))
    {
        currentLine++;

        if (currentLine > lastLineCount)
        {
            if (!hasNew)
            {
                std::cout << "----- NEW LINES BEGIN -----\n";
                hasNew = true;
            }

            std::cout << line << "\n";
        }
    }

    if (hasNew)
    {
        std::cout << "------ NEW LINES END ------\n";
    }

    lastLineCount = currentLine;

    file.close();

    if (!LeaveCA(dfs.ca))
    {
        std::cout << "ReadNewLinesDFS: LeaveCA failed\n";
        return false;
    }

    return true;
}

bool AppendLinesDFS(DFS& dfs, const char* clientName, int count, int intervalMs)
{
    if (!dfs.opened) return false;

    if (!EnterCA(dfs.ca))
    {
        std::cout << clientName << ": EnterCA failed\n";
        return false;
    }

    std::ofstream file(dfs.filePath, std::ios::app);
    if (!file.is_open())
    {
        std::cout << clientName << ": cannot open file\n";
        LeaveCA(dfs.ca);
        return false;
    }

    file << "+++++ Appending to resource '" << dfs.resource << "'\n";

    for (int i = 0; i < count; i++)
    {
        time_t now = time(nullptr);
        tm localTime{};
        localtime_s(&localTime, &now);

        char timeStr[64];
        strftime(timeStr, sizeof(timeStr), "%Y-%m-%d %H:%M:%S", &localTime);

        file << clientName << " : " << timeStr << "\n";
        file.flush();

        std::cout << clientName << " wrote line " << (i + 1) << "\n";
        Sleep(intervalMs);
    }

    file << "----- End of appending to resource '" << dfs.resource << "'\n";

    file.close();

    if (!LeaveCA(dfs.ca))
    {
        std::cout << clientName << ": LeaveCA failed\n";
        return false;
    }

    return true;
}

bool CloseDFS(DFS& dfs)
{
    if (!dfs.opened) return false;

    closesocket(dfs.ca.sock);
    dfs.ca.sock = INVALID_SOCKET;
    dfs.ca.status = CA::NOINIT;
    dfs.opened = false;

    return true;
}