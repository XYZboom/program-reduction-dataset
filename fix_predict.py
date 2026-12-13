#!/usr/bin/env python3
import os

replacements = {
    "clang-18556": {"defect": "clang-3.4.2", "badcc": ["clang-3.4.2"], "goodcc": ["clang-3.6.0"], "mode": "-m64", "clangfc": "clang-7.1.0"},
    "clang-18596": {"defect": "clang-3.4.2", "badcc": ["clang-3.4.2"], "goodcc": ["clang-3.6.0"], "mode": "-m32", "clangfc": "clang-7.1.0"},
    "clang-19595": {"defect": "clang-3.4.2", "badcc": ["clang-3.4.2"], "goodcc": ["clang-3.6.0"], "mode": "-m32", "clangfc": "clang-7.1.0"},
    "clang-20680": {"defect": "clang-3.4.2", "badcc": [], "goodcc": ["clang-3.6.0"], "mode": "-m32", "badcc2": ["clang-3.4.2"]},
    "clang-21467": {"defect": "clang-3.4.2", "badcc": ["clang-3.4.2"], "goodcc": ["clang-3.6.0"], "mode": "-m32", "clangfc": "clang-7.1.0"},
    "clang-21582": {"defect": "clang-3.4.2", "badcc": ["clang-3.4.2"], "goodcc": ["clang-3.6.0"], "mode": "-m32", "badcc3": ["clang-3.5.0"]},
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
