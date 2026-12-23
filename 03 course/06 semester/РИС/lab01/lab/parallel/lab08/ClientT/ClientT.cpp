#pragma once
#include <iostream>
#include <string>
#include <sstream>
#include "Winsock2.h"
#include <ws2tcpip.h> 
#include <ctime>
#pragma comment(lib, "WS2_32.lib")
using namespace std;

using namespace std;

int main() {
    WSADATA wsaData;
    if (WSAStartup(MAKEWORD(2, 2), &wsaData) != 0) {
        cerr << "WSAStartup failed\n";
        return 1;
    }

    SOCKET sock = socket(AF_INET, SOCK_STREAM, 0);
    if (sock == INVALID_SOCKET) {
        cerr << "Socket creation failed\n";
        WSACleanup();
        return 1;
    }

    sockaddr_in serverAddr{};
    serverAddr.sin_family = AF_INET;
    serverAddr.sin_port = htons(2000);
    serverAddr.sin_addr.s_addr = inet_addr("127.0.0.1");

    if (connect(sock, (sockaddr*)&serverAddr, sizeof(serverAddr)) == SOCKET_ERROR) {
        cerr << "Connect failed\n";
        closesocket(sock);
        WSACleanup();
        return 1;
    }

    cout << "Connected to server.\n";

    char buffer[256];
    while (true) {
        string msg;
        cout << "Enter message (or 'exit' to quit): ";
        getline(cin, msg);

        if (msg == "exit")
            break;

        int sent = send(sock, msg.c_str(), msg.size(), 0);
        if (sent == SOCKET_ERROR) {
            cerr << "Send failed\n";
            break;
        }

        int received = recv(sock, buffer, sizeof(buffer) - 1, 0);
        if (received == SOCKET_ERROR) {
            cerr << "Recv failed\n";
            break;
        }
        if (received == 0) {
            cout << "Server closed connection\n";
            break;
        }

        buffer[received] = '\0';
        cout << "Server replied: " << buffer << "\n";
    }

    closesocket(sock);
    WSACleanup();
    return 0;
}
