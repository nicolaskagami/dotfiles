/* Minimal client for Noctalia's local Unix-socket message protocol. */
#define _POSIX_C_SOURCE 200809L

#include <errno.h>
#include <limits.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/time.h>
#include <sys/un.h>
#include <unistd.h>

static int send_all(int fd, const char *data, size_t size) {
    size_t sent = 0;

    while (sent < size) {
        ssize_t written = send(fd, data + sent, size - sent, MSG_NOSIGNAL);
        if (written < 0) {
            if (errno == EINTR) {
                continue;
            }
            return -1;
        }
        sent += (size_t)written;
    }
    return 0;
}

static int send_text(int fd, const char *text) {
    return send_all(fd, text, strlen(text));
}

int main(int argc, char **argv) {
    const char *runtime_dir;
    const char *wayland_display;
    struct sockaddr_un address = {0};
    struct timeval timeout = {.tv_sec = 2, .tv_usec = 0};
    char socket_path[sizeof(address.sun_path)];
    char cwd[PATH_MAX];
    char response[4096];
    char response_prefix[6] = {0};
    size_t prefix_size = 0;
    bool response_is_error;
    int fd;
    int path_size;

    if (argc < 2) {
        fputs("error: msg requires a command (try: noctalia msg --help)\n", stderr);
        return 1;
    }

    runtime_dir = getenv("XDG_RUNTIME_DIR");
    if (runtime_dir == NULL || runtime_dir[0] == '\0') {
        runtime_dir = "/tmp";
    }
    wayland_display = getenv("WAYLAND_DISPLAY");
    if (wayland_display == NULL || wayland_display[0] == '\0') {
        wayland_display = "wayland-0";
    }

    path_size = snprintf(
        socket_path,
        sizeof(socket_path),
        "%s/noctalia-%s.sock",
        runtime_dir,
        wayland_display
    );
    if (path_size < 0 || (size_t)path_size >= sizeof(socket_path)) {
        fputs("error: Noctalia socket path is too long\n", stderr);
        return 1;
    }

    fd = socket(AF_UNIX, SOCK_STREAM | SOCK_CLOEXEC, 0);
    if (fd < 0) {
        fprintf(stderr, "error: socket() failed: %s\n", strerror(errno));
        return 1;
    }
    setsockopt(fd, SOL_SOCKET, SO_SNDTIMEO, &timeout, sizeof(timeout));
    setsockopt(fd, SOL_SOCKET, SO_RCVTIMEO, &timeout, sizeof(timeout));

    address.sun_family = AF_UNIX;
    memcpy(address.sun_path, socket_path, (size_t)path_size + 1);
    if (connect(fd, (const struct sockaddr *)&address, sizeof(address)) < 0) {
        fputs("error: noctalia is not running\n", stderr);
        close(fd);
        return 1;
    }

    if (getcwd(cwd, sizeof(cwd)) != NULL && cwd[0] == '/') {
        static const char separator = '\x1e';
        if (send_text(fd, cwd) < 0 || send_all(fd, &separator, 1) < 0) {
            fprintf(stderr, "error: write() failed: %s\n", strerror(errno));
            close(fd);
            return 1;
        }
    }

    for (int argument = 1; argument < argc; ++argument) {
        if ((argument > 1 && send_all(fd, " ", 1) < 0) || send_text(fd, argv[argument]) < 0) {
            fprintf(stderr, "error: write() failed: %s\n", strerror(errno));
            close(fd);
            return 1;
        }
    }
    if (shutdown(fd, SHUT_WR) < 0) {
        fprintf(stderr, "error: shutdown() failed: %s\n", strerror(errno));
        close(fd);
        return 1;
    }

    for (;;) {
        ssize_t received = read(fd, response, sizeof(response));
        if (received == 0) {
            break;
        }
        if (received < 0) {
            if (errno == EINTR) {
                continue;
            }
            fprintf(stderr, "error: read() failed: %s\n", strerror(errno));
            close(fd);
            return 1;
        }

        if (prefix_size < sizeof(response_prefix)) {
            size_t remaining = sizeof(response_prefix) - prefix_size;
            size_t copy_size = (size_t)received < remaining ? (size_t)received : remaining;
            memcpy(response_prefix + prefix_size, response, copy_size);
            prefix_size += copy_size;
        }
        if (fwrite(response, 1, (size_t)received, stdout) != (size_t)received) {
            close(fd);
            return 1;
        }
    }

    close(fd);
    response_is_error = prefix_size == sizeof(response_prefix)
        && memcmp(response_prefix, "error:", sizeof(response_prefix)) == 0;
    return response_is_error ? 1 : 0;
}
