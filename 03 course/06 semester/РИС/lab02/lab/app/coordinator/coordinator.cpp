#define _WINSOCK_DEPRECATED_NO_WARNINGS
#include <winsock2.h>
#include <windows.h>
#include <iostream>
#include <string>
#include <cstring>

#pragma comment(lib, "ws2_32.lib")

struct WaitingClient
{
    sockaddr_in addr;
};

struct Section
{
    bool exists = false;
    bool busy = false;
    sockaddr_in ownerAddr{};
    WaitingClient queue[100];
    int qStart = 0;
    int qEnd = 0;
};

bool static sameClient(const sockaddr_in& a, const sockaddr_in& b)
{
    return a.sin_addr.s_addr == b.sin_addr.s_addr && a.sin_port == b.sin_port;
}

std::string static clientToString(const sockaddr_in& addr)
{
    char ip[32];
    strcpy_s(ip, inet_ntoa(addr.sin_addr));
    return std::string(ip) + ":" + std::to_string(ntohs(addr.sin_port));
}

void static sendMsg(SOCKET s, const sockaddr_in& addr, const std::string& msg)
{
    sendto(s, msg.c_str(), (int)msg.size(), 0, (sockaddr*)&addr, sizeof(addr));
}

int main()
{
    SetConsoleOutputCP(65001);
    SetConsoleCP(65001);

    WSADATA wsa;
    if (WSAStartup(MAKEWORD(2, 2), &wsa) != 0)
    {
        std::cout << "WSAStartup error\n";
        return 1;
    }

    SOCKET server = socket(AF_INET, SOCK_DGRAM, 0);
    if (server == INVALID_SOCKET)
    {
        std::cout << "Socket creation error\n";
        WSACleanup();
        return 1;
    }

    sockaddr_in serverAddr{};
    serverAddr.sin_family = AF_INET;
    serverAddr.sin_port = htons(5000);
    serverAddr.sin_addr.s_addr = INADDR_ANY;

    if (bind(server, (sockaddr*)&serverAddr, sizeof(serverAddr)) == SOCKET_ERROR)
    {
        std::cout << "Bind error\n";
        closesocket(server);
        WSACleanup();
        return 1;
    }

    std::cout << "UDP-координатор запущен на порту 5000\n";

    char resourceNames[10][20]{};
    Section sections[10];
    int sectionCount = 0;

    char buffer[1024];

    while (true)
    {
        sockaddr_in clientAddr{};
        int clientSize = sizeof(clientAddr);
        int len = recvfrom(server, buffer, sizeof(buffer) - 1, 0, (sockaddr*)&clientAddr, &clientSize);
        if (len <= 0) continue;

        buffer[len] = '\0';

        char command[20]{};
        char resource[20]{};

        sscanf_s(buffer, "%19s %19s", command, (unsigned)_countof(command), resource, (unsigned)_countof(resource));

        int idx = -1;
        for (int i = 0; i < sectionCount; i++)
        {
            if (strcmp(resourceNames[i], resource) == 0)
            {
                idx = i;
                break;
            }
        }

        if (strcmp(command, "INIT") == 0)
        {
            if (idx == -1)
            {
                if (sectionCount >= 10)
                {
                    sendMsg(server, clientAddr, "ERROR");
                    continue;
                }

                idx = sectionCount++;
                strcpy_s(resourceNames[idx], resource);
                sections[idx].exists = true;
                sections[idx].busy = false;
                sections[idx].qStart = 0;
                sections[idx].qEnd = 0;

                std::cout << "[INIT] Критическая секция '" << resource << "' инициализирована\n";
            }

            sendMsg(server, clientAddr, "OK");
        }
        else if (strcmp(command, "ENTER") == 0)
        {
            if (idx == -1 || !sections[idx].exists)
            {
                sendMsg(server, clientAddr, "ERROR");
                continue;
            }

            if (!sections[idx].busy)
            {
                sections[idx].busy = true;
                sections[idx].ownerAddr = clientAddr;

                std::cout << "[ENTER] Клиент " << clientToString(clientAddr) << " вошёл в секцию '" << resource << "'\n";

                sendMsg(server, clientAddr, "GRANTED");
            }
            else
            {
                if (sections[idx].qEnd < 100)
                {
                    sections[idx].queue[sections[idx].qEnd].addr = clientAddr;
                    sections[idx].qEnd++;

                    std::cout << "[WAIT] Клиент " << clientToString(clientAddr) << " ожидает входа в секцию '" << resource << "'\n";

                    sendMsg(server, clientAddr, "WAIT");
                }
                else
                {
                    sendMsg(server, clientAddr, "ERROR");
                }
            }
        }
        else if (strcmp(command, "LEAVE") == 0)
        {
            if (idx == -1 || !sections[idx].exists)
            {
                sendMsg(server, clientAddr, "ERROR");
                continue;
            }

            if (!sections[idx].busy || !sameClient(sections[idx].ownerAddr, clientAddr))
            {
                sendMsg(server, clientAddr, "ERROR");
                continue;
            }

            std::cout << "[LEAVE] Клиент " << clientToString(clientAddr)
                << " вышел из секции '" << resource << "'\n";

            sendMsg(server, clientAddr, "OK");

            if (sections[idx].qStart < sections[idx].qEnd)
            {
                sockaddr_in nextAddr = sections[idx].queue[sections[idx].qStart].addr;
                sections[idx].qStart++;

                sections[idx].busy = true;
                sections[idx].ownerAddr = nextAddr;

                std::cout << "[ENTER] Клиент " << clientToString(nextAddr)
                    << " вошёл в секцию '" << resource << "'\n";

                sendMsg(server, nextAddr, "GRANTED");
            }
            else
            {
                sections[idx].busy = false;
                memset(&sections[idx].ownerAddr, 0, sizeof(sockaddr_in));
            }
        }
        else if (strcmp(command, "CLOSE") == 0)
        {
            if (idx == -1 || !sections[idx].exists)
            {
                sendMsg(server, clientAddr, "ERROR");
                continue;
            }

            if (sections[idx].busy)
            {
                sendMsg(server, clientAddr, "BUSY");
                continue;
            }

            sections[idx].exists = false;
            sections[idx].qStart = 0;
            sections[idx].qEnd = 0;
            resourceNames[idx][0] = '\0';

            std::cout << "[CLOSE] Критическая секция '" << resource
                << "' удалена\n";

            sendMsg(server, clientAddr, "OK");
        }
        else
        {
            sendMsg(server, clientAddr, "ERROR");
        }
    }

    closesocket(server);
    WSACleanup();
    return 0;
}