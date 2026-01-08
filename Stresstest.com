import multiprocessing as mp
import math
import time

# CPU-Stress: absichtlich ineffiziente Primzahlprüfung
def cpu_stress():
    n = 10**7
    while True:
        is_prime = True
        for i in range(2, int(math.sqrt(n)) + 1):
            if n % i == 0:
                is_prime = False
                break
        n += 1

# RAM-Stress: kontinuierliche Speicherallokation
def ram_stress():
    memory = []
    try:
        while True:
            # ca. 100 MB pro Iteration
            memory.append(bytearray(100 * 1024 * 1024))
            time.sleep(0.1)
    except MemoryError:
        print("Maximaler RAM erreicht.")

if __name__ == "__main__":
    print("WARNUNG: Extrem hoher Ressourcenverbrauch!")
    print("Abbruch mit CTRL+C")

    processes = []

    # CPU-Kerne vollständig auslasten
    for _ in range(mp.cpu_count()):
        p = mp.Process(target=cpu_stress)
        p.start()
        processes.append(p)

    # RAM-Stress separat
    ram_process = mp.Process(target=ram_stress)
    ram_process.start()
    processes.append(ram_process)

    for p in processes:
        p.join()
