#!/usr/bin/env python3
import os

replacements = {
    "clang-22337": {"defect": "clang-3.6.0", "badcc": ["clang-3.6.0"], "goodcc": ["clang-3.5.0"], "mode": "-m32", "clangfc": "clang-7.1.0"},
    "clang-22704": {"defect": "clang-3.6.0", "badcc": ["clang-3.6.0"], "goodcc": ["gcc-7.1.0"], "mode": ["-m32", "-m64"], "clangfc": "clang-7.1.0"},
    "clang-23309": {"defect": "clang-3.6.0", "badcc": [], "goodcc": ["gcc-4.8.0"], "mode": "-m64", "badcc3": ["clang-3.6.0"]},
    "clang-23353": {"defect": "clang-3.6.0", "badcc": ["clang-3.6.0"], "goodcc": ["gcc-4.8.0"], "mode": "-m64", "clangfc": "clang-7.1.0"},
    "clang-25900": {"defect": "clang-3.6.0", "badcc": [], "goodcc": ["gcc-4.8.0"], "mode": "-m64", "badcc2": ["clang-3.6.0"]},
    "clang-26350": {"defect": "clang-3.6.0", "badcc": [], "goodcc": ["gcc-4.8.0"], "mode": "-m32", "badcc3": ["clang-3.6.0"]},
    "clang-26760": {"defect": "clang-3.6.0", "badcc": ["clang-3.6.0"], "goodcc": [], "mode": "-m64", "clangfc": "clang-7.1.0"},
    "clang-27137": {"defect": "clang-3.7.0", "badcc": [], "goodcc": ["gcc-4.8.0"], "mode": "-m32", "badcc3": ["clang-3.7.0"]},
    "clang-27747": {"defect": "clang-3.6.0", "badcc": ["clang-3.6.0"], "goodcc": ["clang-3.5.0"], "mode": ["-m32", "-m64"], "clangfc": "clang-7.1.0"},
    "clang-31259": {"defect": "clang-3.8.0", "badcc": [], "goodcc": ["gcc-4.8.0", "clang-7.1.0"], "mode": "-m32", "badcc3": ["clang-3.8.0"]},
}

for entry_id, config in replacements.items():
    path = f"datasets/clang/{entry_id}/predict.sh"
    with open(path, "r") as f:
        content = f.read()
    
    content = content.replace("clang-22382", entry_id)
    content = content.replace("clang-3.6.0", config["defect"])
    content = content.replace('clangfc = req.get("clangfc", "clang-7.1.0")', f'clangfc = "{config.get("clangfc", "clang-7.1.0")}"')
    content = content.replace('mode = req.get("mode", "-m64")', f'mode = "{config.get("mode", "-m64")}"')
    content = content.replace('goodcc_str = goodcc[0] if goodcc else ""', f'goodcc_str = "{config.get("goodcc", [""])[0] if config.get("goodcc") else ""}"')
    
    badcc_str = ", ".join(f'"{x}"' for x in config.get("badcc", []))
    badcc2_str = ", ".join(f'"{x}"' for x in config.get("badcc2", []))
    badcc3_str = ", ".join(f'"{x}"' for x in config.get("badcc3", []))
    goodcc_str = ", ".join(f'"{x}"' for x in config.get("goodcc", []))
    
    content = content.replace('BADCC1=("clang-3.6.0 -O3")', f'BADCC1=({badcc_str})')
    content = content.replace('BADCC2=()', f'BADCC2=({badcc2_str})')
    content = content.replace('BADCC3=()', f'BADCC3=({badcc3_str})')
    content = content.replace('GOODCC=("clang-7.1.0 -O0")', f'GOODCC=({goodcc_str})')
    
    content = content.replace(
        'for cc in ${BADCC1_L[@]+"${BADCC1_L[@]}"}; do',
        'for cc in ${BADCC1_L[@]+"${BADCC1_L[@]}"}; do'
    )
    
    with open(f"datasets/clang/{entry_id}/predict.sh", "w") as f:
        f.write(content)
    
    print(f"Fixed {entry_id}")
