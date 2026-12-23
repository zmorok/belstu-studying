#define _CRT_SECURE_NO_WARNINGS
#include "CA.h"
#include <iostream>
#include <cstring>

static bool g_wsaStarted = false;

static bool sendText(SOCKET sock, sockaddr_in& addr, const char* text)
{
    int res = sendto(sock, text, (int)strlen(text), 0, (sockaddr*)&addr, sizeof(addr));
    return res != SOCKET_ERROR;
}

static bool recvText(SOCKET sock, char* buffer, int size, sockaddr_in* from = nullptr)
{
    int fromLen = sizeof(sockaddr_in);
    sockaddr_in tmp{};

    int res = recvfrom(sock, buffer, size - 1, 0, (sockaddr*)(from ? from : &tmp), &fromLen);
    if (res == SOCKET_ERROR) return false;

    buffer[res] = '\0';
    return true;
}

CA InitCA(char ipaddr[15], char resource[20])
{
    CA ca{};
    ca.status = CA::NOINIT;
    ca.sock = INVALID_SOCKET;

    strcpy(ca.ipaddr, ipaddr);
    strcpy(ca.resource, resource);

    if (!g_wsaStarted)
    {
        WSADATA wsa{};
        if (WSAStartup(MAKEWORD(2, 2), &wsa) != 0)
        {
            std::cout << "WSAStartup error\n";
            return ca;
        }
        g_wsaStarted = true;
    }

    ca.sock = socket(AF_INET, SOCK_DGRAM, 0);
    if (ca.sock == INVALID_SOCKET)
    {
        std::cout << "Socket creation error\n";
        return ca;
    }

    // Привязываем клиент к своему локальному порту автоматически
    sockaddr_in localAddr{};
    localAddr.sin_family = AF_INET;
    localAddr.sin_addr.s_addr = INADDR_ANY;
    localAddr.sin_port = 0;

    if (bind(ca.sock, (sockaddr*)&localAddr, sizeof(localAddr)) == SOCKET_ERROR)
    {
        std::cout << "Bind client socket error\n";
        closesocket(ca.sock);
        ca.sock = INVALID_SOCKET;
        return ca;
    }

    /*int timeout = 5000;
    setsockopt(ca.sock, SOL_SOCKET, SO_RCVTIMEO, (const char*)&timeout, sizeof(timeout));*/

    ca.coordAddr.sin_family = AF_INET;
    ca.coordAddr.sin_port = htons(5000);
    ca.coordAddr.sin_addr.s_addr = inet_addr(ca.ipaddr);

    char msg[64];
    sprintf(msg, "INIT %s", ca.resource);

    if (!sendText(ca.sock, ca.coordAddr, msg))
    {
        std::cout << "INIT send error\n";
        closesocket(ca.sock);
        ca.sock = INVALID_SOCKET;
        return ca;
    }

    char reply[64];
    if (!recvText(ca.sock, reply, sizeof(reply)))
    {
        std::cout << "INIT recv error\n";
        closesocket(ca.sock);
        ca.sock = INVALID_SOCKET;
        return ca;
    }

    if (strcmp(reply, "OK") == 0)
    {
        ca.status = CA::INIT;
    }
    else
    {
        std::cout << "INIT failed: " << reply << "\n";
        closesocket(ca.sock);
        ca.sock = INVALID_SOCKET;
    }

    return ca;
}

bool EnterCA(CA& ca)
{
    if (ca.sock == INVALID_SOCKET) return false;
    if (ca.status == CA::NOINIT) return false;

    char msg[64];
    sprintf(msg, "ENTER %s", ca.resource);

    if (!sendText(ca.sock, ca.coordAddr, msg))
    {
        std::cout << "ENTER send error\n";
        return false;
    }

    char reply[64];
    if (!recvText(ca.sock, reply, sizeof(reply)))
    {
        std::cout << "ENTER recv error\n";
        return false;
    }

    if (strcmp(reply, "GRANTED") == 0)
    {
        ca.status = CA::ENTER;
        return true;
    }

    if (strcmp(reply, "WAIT") == 0)
    {
        ca.status = CA::WAIT;

        // Блокируемся, пока координатор не разрешит вход
        while (true)
        {
            if (!recvText(ca.sock, reply, sizeof(reply)))
            {
                std::cout << "WAIT recv error\n";
                return false;
            }

            if (strcmp(reply, "GRANTED") == 0)
            {
                ca.status = CA::ENTER;
                return true;
            }
        }
    }

    return false;
}

bool LeaveCA(CA& ca)
{
    if (ca.sock == INVALID_SOCKET) return false;
    if (ca.status != CA::ENTER) return false;

    char msg[64];
    sprintf(msg, "LEAVE %s", ca.resource);

    if (!sendText(ca.sock, ca.coordAddr, msg))
    {
        std::cout << "LEAVE send error\n";
        return false;
    }

    char reply[64];
    if (!recvText(ca.sock, reply, sizeof(reply)))
    {
        std::cout << "LEAVE recv error\n";
        return false;
    }

    if (strcmp(reply, "OK") == 0)
    {
        ca.status = CA::LEAVE;
        return true;
    }

    return false;
}

bool CloseCA(CA& ca)
{
    if (ca.sock == INVALID_SOCKET) return false;

    char msg[64];
    sprintf(msg, "CLOSE %s", ca.resource);

    if (!sendText(ca.sock, ca.coordAddr, msg))
    {
        closesocket(ca.sock);
        ca.sock = INVALID_SOCKET;
        ca.status = CA::NOINIT;
        return false;
    }

    char reply[64];
    bool ok = false;

    if (recvText(ca.sock, reply, sizeof(reply)))
    {
        if (strcmp(reply, "OK") == 0)
            ok = true;
    }

    closesocket(ca.sock);
    ca.sock = INVALID_SOCKET;
    ca.status = CA::NOINIT;

    return ok;
}