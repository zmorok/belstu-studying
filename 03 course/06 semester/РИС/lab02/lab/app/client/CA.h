#pragma once
#define _WINSOCK_DEPRECATED_NO_WARNINGS

#include <winsock2.h>
#include <windows.h>

#pragma comment(lib, "ws2_32.lib")

struct CA
{
    char ipaddr[15];     // IP координатора
    char resource[20];   // имя ресурса

    enum STATUS
    {
        NOINIT,
        INIT,
        ENTER,
        LEAVE,
        WAIT
    } status;

    SOCKET sock;
    sockaddr_in coordAddr;
};

CA InitCA(char ipaddr[15], char resource[20]);
bool EnterCA(CA& ca);
bool LeaveCA(CA& ca);
bool CloseCA(CA& ca);