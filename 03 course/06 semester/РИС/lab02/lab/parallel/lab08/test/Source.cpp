#include <WinSock2.h>
#pragma comment(lib, "WS2_32.lib")

using namespace std;

int main() {
	WSADATA wsa;
	WSAStartup(MAKEWORD(2, 2), &wsa);

	SOCKET s = socket(AF_INET, SOCK_DGRAM, NULL);

	sockaddr_in sock_addr;
	sock_addr.sin_family = AF_INET;
	sock_addr.sin_port = htons(2000);
	sock_addr.sin_addr.s_addr = INADDR_ANY;

	bind(s, (LPSOCKADDR)&sock_addr, sizeof(sock_addr));

	int val = 1;
	setsockopt(s, SOL_SOCKET, SO_BROADCAST, (char*)val, sizeof(val));

	sock_addr.sin_addr.s_addr = INADDR_BROADCAST;
	bind(s, (LPSOCKADDR)&sock_addr, sizeof(sock_addr));

	ioctlsocket(s, FIONBIO, (u_long*)val);

	closesocket(s);

	WSACleanup();
	return 0;
}