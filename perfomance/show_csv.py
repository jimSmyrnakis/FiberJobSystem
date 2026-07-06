#!/usr/bin/env python3
import glob
import os
import pandas as pd
import matplotlib.pyplot as plt


def find_csv_files(root='.'): 
    patterns = ['**/*.csv']
    files = []
    for pattern in patterns:
        files.extend(glob.glob(os.path.join(root, pattern), recursive=True))
    return sorted(files)


def plot_csv(file_path):
    try:
        df = pd.read_csv(file_path)
    except Exception as e:
        print(f"Failed to read {file_path}: {e}")
        return

    if df.empty:
        print(f"No data in {file_path}")
        return

    fig, ax = plt.subplots()
    title = os.path.basename(file_path)
    ax.set_title(title)

    if 'iterations' in df.columns and 'ns_per_switch' in df.columns:
        ax.plot(df['iterations'], df['ns_per_switch'], marker='o', label='ns_per_switch')
        ax.set_xlabel('iterations')
        ax.set_ylabel('ns_per_switch')
        ax.set_xscale('log')
        ax.set_yscale('log')
        ax.legend()
    else:
        for col in df.columns:
            if col != 'test_name':
                try:
                    ax.plot(df.index, df[col], marker='o', label=col)
                except Exception:
                    continue
        ax.set_xlabel('row')
        ax.set_ylabel('value')
        ax.legend()

    fig.canvas.manager.set_window_title(title)
    plt.show()


def main():
    files = find_csv_files('.')
    if not files:
        print('No CSV files found.')
        return

    print('Found CSV files:')
    for file_path in files:
        print(' -', file_path)

    for file_path in files:
        plot_csv(file_path)


if __name__ == '__main__':
    main()
