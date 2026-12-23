import matplotlib.pyplot as plt
import numpy as np
import pandas as p
import sympy as sp

"""
найти частные производные на любом примере
"""
x = sp.Symbol("x")
y = sp.Symbol("y")
f_xy = (x**2) * y + y**3
df_dx = sp.diff(f_xy, x)
df_dy = sp.diff(f_xy, y)

print("Функция: ", f_xy)
print("Частная по x:", df_dx)
print("Частная по y:", df_dy)
print()

"""
как провести серию к определённому размеру после сложения, то есть
отрезать мусор при несостыковки размеров (NaN) после операции
"""
# из массива
ar = np.arange(0, 30, 5)
ar_series = p.Series(ar, ["a", "b", "c", "d", "e", "f"])
print("series из массива:")
print(ar_series)
print()

# из словаря
dict = {"a": 1, "b": 2, "c": 3, "d": 4}
dict_series = p.Series(dict)
print("series из словаря:")
print(dict_series)
print()

sum_series = ar_series + dict_series
print("сумма ar_series + dict_series:")
print(sum_series)
print()

clean_series = sum_series.dropna()
print("sum_series без мусора в виде NaN:")
print(clean_series)
print()


"""
подписи значений для каждой категории конкретно на границе
то есть над каждой категорией
"""

rg = np.random.default_rng(1)


def plot2():
  x = [int(x) for x in range(1, 8)]
  y = rg.integers(1, 10, 7)

  plt.figure(figsize=(8, 5))
  plt.scatter(x, y)

  for xi, yi in zip(x, y):
    plt.text(xi, yi + 0.2, str(yi))

  plt.ylim(0, max(y) * 1.15)
  plt.title("Точечная диаграмма")
  plt.xlabel("X")
  plt.ylabel("Y")
  plt.grid(True)
  plt.show()

def plot3():
  categories = ["a", "b", "c", "d", "e"]
  values = [10, 25, 15, 30, 20]

  plt.figure(figsize=(8, 5))

  bars = plt.bar(categories, values)
  plt.bar_label(bars, padding=3)

  plt.ylim(0, max(values) * 1.15)
  plt.title("Столбчатая диаграмма")
  plt.xlabel("Категории")
  plt.ylabel("Значения")
  plt.show()





plot2()
plot3()