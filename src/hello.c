#include <stdio.h>
#include <unistd.h>
#include <signal.h>
#include <stdbool.h>

static volatile bool running = true;

void handle_signal(int sig) {
    (void)sig;
    running = false;
}

int main(void) {
    // Disable stdout buffering so printf() appears immediately in journalctl
    setvbuf(stdout, NULL, _IONBF, 0);

    // Handle systemd stop/restart signals cleanly
    signal(SIGTERM, handle_signal);
    signal(SIGINT, handle_signal);

    printf("Hello from i.MX93 Telematics Device! Daemon started.\n");

    while (running) {
        // Place your telematics tasks (CAN, GNSS, Modem, etc.) here
        sleep(5);
    }

    printf("hello-telematics daemon shutting down cleanly.\n");
    return 0;
}