import socket
import threading

HOST = "0.0.0.0"
PORT = 2323

MENU = [
    "Machine Status",
    "Batch Entry",
    "Reports",
    "Settings",
    "Exit"
]


def clear_screen(conn):
    conn.sendall(b"\x1b[2J\x1b[H")


def draw_menu(conn, selected):
    clear_screen(conn)

    screen = (
        "================================\r\n"
        "      EQUVERA TEST SERVER\r\n"
        "================================\r\n\r\n"
    )

    for i, item in enumerate(MENU):
        if i == selected:
            screen += f"> {item}\r\n"
        else:
            screen += f"  {item}\r\n"

    screen += "\r\nUse UP/DOWN arrows and ENTER\r\n"

    conn.sendall(screen.encode())


def get_batch_number(conn):
    clear_screen(conn)

    conn.sendall(
        b"================================\r\n"
        b"         BATCH ENTRY\r\n"
        b"================================\r\n\r\n"
        b"Enter Batch Number: "
    )

    batch = b""

    while True:
        data = conn.recv(1)

        if not data:
            return

        if data == b"\r":
            break

        batch += data
        conn.sendall(data)

    conn.sendall(
        b"\r\n\r\nBatch Saved Successfully!\r\n"
        b"Press any key to continue..."
    )

    conn.recv(1)


def machine_status(conn):
    clear_screen(conn)

    conn.sendall(
        b"================================\r\n"
        b"       MACHINE STATUS\r\n"
        b"================================\r\n\r\n"
        b"Machine : RUNNING\r\n"
        b"Batch   : B12345\r\n"
        b"Status  : OK\r\n\r\n"
        b"Press any key to return..."
    )

    conn.recv(1)


def reports(conn):
    clear_screen(conn)

    conn.sendall(
        b"================================\r\n"
        b"          REPORTS\r\n"
        b"================================\r\n\r\n"
        b"Today's Production : 1200\r\n"
        b"Rejected Units     : 5\r\n\r\n"
        b"Press any key to return..."
    )

    conn.recv(1)


def settings(conn):
    clear_screen(conn)

    conn.sendall(
        b"================================\r\n"
        b"          SETTINGS\r\n"
        b"================================\r\n\r\n"
        b"Version : 1.0\r\n"
        b"Mode    : Test\r\n\r\n"
        b"Press any key to return..."
    )

    conn.recv(1)


def handle_client(conn):
    try:
        selected = 0
        draw_menu(conn, selected)

        while True:
            data = conn.recv(3)

            if not data:
                break

            # UP Arrow
            if data == b"\x1b[A":
                selected = (selected - 1) % len(MENU)
                draw_menu(conn, selected)

            # DOWN Arrow
            elif data == b"\x1b[B":
                selected = (selected + 1) % len(MENU)
                draw_menu(conn, selected)

            # ENTER
            elif b"\r" in data:

                if MENU[selected] == "Machine Status":
                    machine_status(conn)

                elif MENU[selected] == "Batch Entry":
                    get_batch_number(conn)

                elif MENU[selected] == "Reports":
                    reports(conn)

                elif MENU[selected] == "Settings":
                    settings(conn)

                elif MENU[selected] == "Exit":
                    conn.sendall(b"\r\nGoodbye!\r\n")
                    break

                draw_menu(conn, selected)

    except Exception as e:
        print("Client error:", e)

    finally:
        conn.close()


def start_server():
    server = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    server.bind((HOST, PORT))
    server.listen(5)

    print(f"EQUVERA TEST SERVER running on {HOST}:{PORT}")

    while True:
        conn, addr = server.accept()
        print("Connected:", addr)

        thread = threading.Thread(
            target=handle_client,
            args=(conn,)
        )
        thread.start()


if __name__ == "__main__":
    start_server()