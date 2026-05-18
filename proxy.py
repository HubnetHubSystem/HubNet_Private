#!/usr/bin/env python3
import socket
import select
import sys
import threading

def handle(client):
    try:
        request = client.recv(4096)
        if not request:
            client.close()
            return
        first_line = request.split(b'\n')[0]
        parts = first_line.split()
        if not parts:
            client.close()
            return
        if parts[0] == b'CONNECT':
            host_port = parts[1].decode().split(':')
            host = host_port[0]
            port = int(host_port[1]) if len(host_port) > 1 else 443
            remote = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
            remote.connect((host, port))
            client.send(b'HTTP/1.1 200 Connection Established\r\n\r\n')
            sockets = [client, remote]
            while True:
                rlist, _, _ = select.select(sockets, [], [])
                for s in rlist:
                    data = s.recv(4096)
                    if not data:
                        return
                    other = remote if s is client else client
                    other.send(data)
        else:
            host_header = None
            for line in request.split(b'\r\n'):
                if line.lower().startswith(b'host:'):
                    host_header = line.split(b':')[1].strip().decode()
                    break
            if host_header:
                remote = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
                remote.connect((host_header, 80))
                remote.send(request)
                while True:
                    data = remote.recv(4096)
                    if not data:
                        break
                    client.send(data)
            client.close()
    except Exception:
        pass
    finally:
        client.close()

def main(port=8086):
    server = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    server.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    server.bind(('0.0.0.0', port))
    server.listen(5)
    print(f"Proxy running on port {port}")
    while True:
        client, addr = server.accept()
        t = threading.Thread(target=handle, args=(client,))
        t.daemon = True
        t.start()

if __name__ == '__main__':
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8086
    main(port)
