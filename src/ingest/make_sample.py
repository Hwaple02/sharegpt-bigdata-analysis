# -*- coding: utf-8 -*-

import sys
import os
import json
import codecs
import random

def sample_json_array(src, dst, n, seed=42):
    if not os.path.exists(os.path.dirname(dst)):
        os.makedirs(os.path.dirname(dst))

    random.seed(seed)

    decoder = json.JSONDecoder()
    buffer = u""
    reservoir = []
    seen = 0

    with codecs.open(src, "r", "utf-8") as f:
        while True:
            ch = f.read(1)
            if not ch:
                break
            if ch == u"[":
                break

        while True:
            chunk = f.read(1024 * 1024)
            if not chunk:
                break

            buffer += chunk

            while True:
                buffer = buffer.lstrip()

                if buffer.startswith(u","):
                    buffer = buffer[1:].lstrip()

                if buffer.startswith(u"]"):
                    break

                try:
                    obj, idx = decoder.raw_decode(buffer)
                except ValueError:
                    break

                seen += 1

                if len(reservoir) < n:
                    reservoir.append(obj)
                else:
                    j = random.randint(0, seen - 1)
                    if j < n:
                        reservoir[j] = obj

                buffer = buffer[idx:]

    with open(dst, "wb") as out:
        out.write(json.dumps(reservoir, ensure_ascii=False).encode("utf-8"))

    print("total seen:", seen)
    print("sample rows:", len(reservoir))
    print("sample size:", os.path.getsize(dst))
    print("seed:", seed)

if __name__ == "__main__":
    if len(sys.argv) >= 4:
        src_file = sys.argv[1]
        dst_file = sys.argv[2]
        sample_n = int(sys.argv[3])
    else:
        src_file = "data/raw/sg_90k_part1.json"
        dst_file = "data/sample/sharegpt_sample_7000.json"
        sample_n = 7000

    seed = 42
    if len(sys.argv) == 5:
        seed = int(sys.argv[4])

    sample_json_array(src_file, dst_file, sample_n, seed)
