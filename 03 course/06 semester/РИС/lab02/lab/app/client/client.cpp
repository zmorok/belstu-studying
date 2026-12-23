#define _CRT_SECURE_NO_WARNINGS
#include "CA.h"
#include <iostream>
#include <fstream>
#include <windows.h>
#include <ctime>

void write5Lines(const char* clientName, const char* resourceName, const char* filePath)
{
    std::ofstream s(filePath, std::ios::app);
    if (!s.is_open())
    {
        std::cout << "Cannot open file: " << filePath << "\n";
        return;
    }

    s << "+++++ " << clientName << " is working... (" << resourceName << ") +++++" << "\n";
    s.close();

    for (int i = 0; i < 5; i++)
    {
        std::ofstream file(filePath, std::ios::app);
        if (!file.is_open())
        {
            std::cout << "Cannot open file: " << filePath << "\n";
            return;
        }

        time_t now = time(nullptr);
        tm localTime{};
        localtime_s(&localTime, &now);

        char timeStr[64];
        strftime(timeStr, sizeof(timeStr), "%Y-%m-%d %H:%M:%S", &localTime);

        file << clientName << " : " << timeStr << "\n";
        file.close();

        std::cout << clientName << " wrote line " << (i + 1) << "\n";
        Sleep(5000);
    }

    std::ofstream e(filePath, std::ios::app);
    if (!e.is_open())
    {
        std::cout << "Cannot open file: " << filePath << "\n";
        return;
    }

    e << "----- " << clientName << " end work with (" << resourceName << ") -----" << "\n\n";
    e.close();
}

int main(int argc, char* argv[])
{
    SetConsoleOutputCP(65001);
    SetConsoleCP(65001);

    if (argc < 2)
    {
        std::cout << "Usage: client.exe <A|B>\n";
        return 1;
    }

    const char* clientName = argv[1];

    if (strlen(clientName) == 0)
    {
        std::cout << "Client name is empty\n";
        return 1;
    }

    char ip[15] = "127.0.0.1";
    char resource[20] = "file_cs";

    const char* sharedFile = ".\\file.txt";

    CA ca = InitCA(ip, resource);
    if (ca.status == CA::NOINIT)
    {
        std::cout << clientName << ": InitCA failed\n";
        return 1;
    }

    std::cout << clientName << ": trying to enter critical section...\n";

    if (!EnterCA(ca))
    {
        std::cout << clientName << ": EnterCA failed\n";
        CloseCA(ca);
        return 1;
    }

    std::cout << clientName << ": entered critical section\n";

    write5Lines(clientName, resource, sharedFile);

    if (!LeaveCA(ca))
    {
        std::cout << clientName << ": LeaveCA failed\n";
        CloseCA(ca);
        return 1;
    }

    std::cout << clientName << ": left critical section\n";

    closesocket(ca.sock);
    return 0;
}