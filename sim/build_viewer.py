"""Build a recording viewer using this checkout's current template."""
import argparse
from pathlib import Path

from export import build_html


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("recording", help="saved simulation JSON")
    parser.add_argument("output", help="output HTML path")
    args = parser.parse_args()
    build_html(args.recording, args.output)
    print("wrote", args.output, round(Path(args.output).stat().st_size / 1e6, 2), "MB")


if __name__ == "__main__":
    main()
