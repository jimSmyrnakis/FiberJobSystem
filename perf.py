#!/usr/bin/env python3

import sys
import json
import os

try:
    import matplotlib.pyplot as plt
    HAS_PLOT = True
except ImportError:
    HAS_PLOT = False


def load_json(path):

    if not os.path.exists(path):
        print(f"File not found: {path}")
        sys.exit(1)

    with open(path, "r") as f:
        return json.load(f)



def convert_time(value, unit):

    if unit == "ns":
        return value

    if unit == "us":
        return value * 1000

    if unit == "ms":
        return value * 1000000

    return value



def detect_type(bench):

    if "items_per_second" in bench:
        return "throughput"

    if "real_time" in bench or "cpu_time" in bench:
        return "latency"

    if "counters" in bench:
        return "counter"

    return "unknown"



def print_header(data):

    ctx = data.get("context", {})

    print("=" * 70)
    print("Performance Analyzer")
    print("=" * 70)

    print(
        f"CPU : {ctx.get('cpu_brand', 'unknown')}"
    )

    print(
        f"Cores : {ctx.get('num_cpus', 'unknown')}"
    )

    print(
        f"Host : {ctx.get('host_name', 'unknown')}"
    )

    print(
        f"Date: {ctx.get('date','unknown')}"
    )

    print()

def analyze(data):

    benchmarks = data.get("benchmarks", [])

    results = []

    for b in benchmarks:

        name = b.get("name","unknown")

        kind = detect_type(b)


        result = {
            "name": name,
            "type": kind
        }


        if kind == "latency":

            unit = b.get(
                "time_unit",
                "ns"
            )

            if "real_time" in b:

                result["latency"] = convert_time(
                    b["real_time"],
                    unit
                )


        if kind == "throughput":

            ops = b["items_per_second"]

            result["throughput"] = ops

            result["latency"] = (
                1.0 / ops
            ) * 1_000_000_000


        if "counters" in b:

            result["counters"] = \
                b["counters"]


        results.append(result)


    return results



def print_report(results):

    for r in results:

        print("-" * 70)

        print(
            f"Benchmark : {r['name']}"
        )

        print(
            f"Type      : {r['type']}"
        )


        if "throughput" in r:

            print(
                f"Rate      : {r['throughput']:.2f} ops/sec"
            )

        if "latency" in r:

            print(
                f"Latency   : {r['latency']:.2f} ns/op"
            )


        if "counters" in r:

            print("Counters:")

            for k,v in r["counters"].items():

                print(
                    f"  {k}: {v}"
                )


    print("-" * 70)



def create_plots(results, output):

    if not HAS_PLOT:

        print(
            "matplotlib not installed, skipping plots"
        )

        return


    names = []
    values = []


    for r in results:

        if "latency" in r:

            names.append(r["name"])
            values.append(r["latency"])



    if values:

        plt.figure(
            figsize=(10,5)
        )

        plt.bar(
            names,
            values
        )

        plt.ylabel(
            "nanoseconds"
        )

        plt.title(
            "Benchmark Latency"
        )

        plt.xticks(
            rotation=45,
            ha="right"
        )

        plt.tight_layout()


        file = output + "_latency.png"

        plt.savefig(file)

        print(
            f"Generated {file}"
        )

        plt.close()



    names=[]
    values=[]


    for r in results:

        if "throughput" in r:

            names.append(r["name"])
            values.append(r["throughput"])



    if values:

        plt.figure(
            figsize=(10,5)
        )

        plt.bar(
            names,
            values
        )

        plt.ylabel(
            "operations/sec"
        )

        plt.title(
            "Benchmark Throughput"
        )

        plt.xticks(
            rotation=45,
            ha="right"
        )

        plt.tight_layout()


        file = output + "_throughput.png"

        plt.savefig(file)

        print(
            f"Generated {file}"
        )

        plt.close()



def main():

    if len(sys.argv) < 2:

        print(
            "Usage:"
        )

        print(
            " python3 perf.py <json>"
        )

        sys.exit(1)


    json_file = sys.argv[1]


    data = load_json(
        json_file
    )


    print_header(
        data
    )


    results = analyze(
        data
    )


    print_report(
        results
    )


    output = os.path.splitext(
        json_file
    )[0]


    create_plots(
        results,
        output
    )



if __name__ == "__main__":
    main()