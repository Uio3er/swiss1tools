#ifndef NetCore_h
#define NetCore_h

#include <stdbool.h>
#include <stdint.h>

typedef struct {
    bool wifiConnected;
    char wifiIP[64];
    bool tunnelActive;
    char tunnelInterface[32];
    char tunnelIP[64];
    double ramUsedMB;
    double ramTotalMB;
    int cpuCores;
    double benchmarkMs;
} CSystemTelemetry;

CSystemTelemetry collect_c_telemetry(void);
double run_c_cpu_stress(void);

#endif
