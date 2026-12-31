"""Summarize fixed-tick Central Quay recordings. Input is the fixture's sole.csv."""
import csv
import math
import statistics
import sys

for path in sys.argv[1:]:
    print(path)
    with open(path, encoding="utf8") as f:
        rows = list(csv.DictReader(f))
    for site in ("street", "roof"):
        for label, lo, hi in (("walk",18,84),("run",104,120),("sprint",136,160),("pivot",190,214)):
            rates, heights = [], []
            for foot in "LR":
                last = {}
                for row in rows:
                    if row["site"] != site or row["foot"] != foot or not lo <= int(row["frame"])%307 <= hi:
                        continue
                    for point in ("toe", "heel"):
                        xyz = [float(row[point+"_"+v]) for v in "xyz"]
                        heights.append(xyz[1])
                        if abs(xyz[1]) < .025:
                            if point in last:
                                rates.append(1000*math.dist(xyz[::2],last[point][::2]))
                            last[point] = xyz
                        else:
                            last.pop(point,None)
            print(site,label,len(rates),"median mm/tick",round(statistics.median(rates),2) if rates else None,
                  "min mm",round(min(heights)*1000,1))
