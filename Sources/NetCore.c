#include "NetCore.h"
#include <ifaddrs.h>
#include <net/if.h>
#include <arpa/inet.h>
#include <sys/sysctl.h>
#include <sys/time.h>
#include <mach/mach.h>
#include <string.h>
#include <math.h>

double run_c_cpu_stress(void) {
    struct timeval t1, t2;
    gettimeofday(&t1, NULL);

    volatile double acc = 1.0;
    for (int i = 1; i < 20000000; i++) {
        acc += sin((double)i * 0.001) * cos((double)i * 0.002);
    }

    gettimeofday(&t2, NULL);
    double ms = (t2.tv_sec - t1.tv_sec) * 1000.0 + (t2.tv_usec - t1.tv_usec) / 1000.0;
    return ms;
}

CSystemTelemetry collect_c_telemetry(void) {
    CSystemTelemetry info;
    memset(&info, 0, sizeof(info));
    strcpy(info.wifiIP, "Не подключено");
    strcpy(info.tunnelInterface, "Нет");
    strcpy(info.tunnelIP, "Не активен");

    size_t size = sizeof(info.cpuCores);
    sysctlbyname("hw.ncpu", &info.cpuCores, &size, NULL, 0);

    uint64_t totalMem = 0;
    size = sizeof(totalMem);
    sysctlbyname("hw.memsize", &totalMem, &size, NULL, 0);
    info.ramTotalMB = (double)totalMem / (1024.0 * 1024.0);

    vm_size_t pageSize;
    host_page_size(mach_host_self(), &pageSize);
    vm_statistics64_data_t vmStats;
    mach_msg_type_number_t count = HOST_VM_INFO64_COUNT;
    if (host_statistics64(mach_host_self(), HOST_VM_INFO64, (host_info64_t)&vmStats, &count) == KERN_SUCCESS) {
        double active = (double)(vmStats.active_count + vmStats.wire_count + vmStats.compressor_page_count) * pageSize;
        info.ramUsedMB = active / (1024.0 * 1024.0);
    }

    struct ifaddrs *addrs = NULL;
    if (getifaddrs(&addrs) == 0) {
        for (struct ifaddrs *cur = addrs; cur != NULL; cur = cur->ifa_next) {
            if (!cur->ifa_addr || cur->ifa_addr->sa_family != AF_INET) continue;
            if (!(cur->ifa_flags & IFF_UP)) continue;

            struct sockaddr_in *sa = (struct sockaddr_in *)cur->ifa_addr;
            char ipBuf[INET_ADDRSTRLEN];
            inet_ntop(AF_INET, &(sa->sin_addr), ipBuf, INET_ADDRSTRLEN);

            if (strcmp(cur->ifa_name, "en0") == 0) {
                info.wifiConnected = true;
                strncpy(info.wifiIP, ipBuf, sizeof(info.wifiIP) - 1);
            } else if (strncmp(cur->ifa_name, "utun", 4) == 0 || strncmp(cur->ifa_name, "ipsec", 5) == 0) {
                info.tunnelActive = true;
                strncpy(info.tunnelInterface, cur->ifa_name, sizeof(info.tunnelInterface) - 1);
                strncpy(info.tunnelIP, ipBuf, sizeof(info.tunnelIP) - 1);
            }
        }
        freeifaddrs(addrs);
    }

    return info;
}
