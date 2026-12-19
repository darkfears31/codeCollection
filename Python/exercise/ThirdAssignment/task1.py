import re
import json
from threading import Thread, Lock


class EmailValidatorThread(Thread):
    # linux knowledge coming in handy :D
    pattern = re.compile(r"^[\w.+-]+@[\w-]+\..+$")

    def __init__(self, lines, shared, lock):
        super().__init__()
        self._lines = lines
        self._shared = shared
        self._lock = lock

    def run(self):
        local = {}
        for line in self._lines:
            line = line.strip()
            if self.pattern.match(line) is None:
                continue
            # take second part of string
            domain = line.split("@")[1]
            local.setdefault(domain, set()).add(line)
        with self._lock:
            for domain, emails in local.items():
                self._shared.setdefault(domain, set()).update(emails)


with open("emails.txt", "r") as data:
    emails = data.readlines()
lock = Lock()
shared = {}
chunks = []
for i in range(6):
    begin = i*(len(emails)//6)
    end = begin + len(emails)//6 if i < 5 else len(emails)
    chunks.append(emails[begin:end])
threads = [EmailValidatorThread(chunks[i], shared, lock) for i in range(0, 5)]

for t in threads:
    t.start()
for t in threads:
    t.join()

finalStats = {}
for domain, adress in shared.items():
    finalStats[domain] = len(adress)

with open("domains.json", "w") as domains:
    json.dump(finalStats, domains, indent=2)
