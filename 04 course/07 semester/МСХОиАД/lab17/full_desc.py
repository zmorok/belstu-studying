from pathlib import Path
import numpy as np
from sklearn.datasets import load_iris

iris_dataset = load_iris()

desc_dir = Path(__file__).resolve().parent / "desc"
desc_dir.mkdir(exist_ok=True)

np.set_printoptions(threshold=np.inf)

for key in ("DESCR", "data", "target", "feature_names", "target_names"):
    output_path = desc_dir / f"{key}.txt"
    output_path.write_text(f"{iris_dataset[key]}\n", encoding="utf-8")
