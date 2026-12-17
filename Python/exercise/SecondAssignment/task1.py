from random import randint as rt
from collections import defaultdict as dd
with open("data.txt", 'w') as data:
    for _ in range(60000):
        data.write(f"BR-{rt(1,80):02d},{rt(5,1500)}\n")

with open("data.txt", 'r') as data:
    text = data.readlines()

sales = dd(list)
for i in range(0,len(text)):
    branch, amount = text[i].strip().split(',')
    sales[branch].append(int(amount))

with open("branch_totals.txt", 'w') as totals:
    for branch, sale in sales.items():
        totals.write(f"{branch}: Times Sold: {len(sale)}, Total Sale: {sum(sale)}\n")
    totals.write(f' - *'*50)
    totals.write('\n')
    mostSales=max(sales, key=lambda b: sum(sales[b]))
    totals.write(f"Most sales: {mostSales}( Times Sold: {len(sales[mostSales])}, Total Sale: {sum(sales[mostSales])})\n")
    for branch, sale in sales.items():
        if branch == mostSales:
            continue
        if sum(sale)==sum(sales[mostSales]):
            totals.write(f"Also Most sales: {branch}( Times Sold: {len(sale)}, Total Sale: {sum(sale)})\n")


