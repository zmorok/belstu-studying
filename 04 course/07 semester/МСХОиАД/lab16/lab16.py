import sympy as sp
import numpy as np
import pandas as p
import matplotlib.pyplot as plt

def h(str):
  print("=" * 20)
  print(str + "\n")

# SymPy
h("SymPy".upper())
x = sp.Symbol('x')
f = x**2 + 1
print("Производная f'(x):", sp.diff(f, x))
print("Интеграл на [0, 1]:", sp.integrate(f, (x, 0, 1)))

f1 = 1/x**2 + 1
print("Предел:", sp.limit(f1, x, sp.oo))
d_oo = sp.singularities(f1, x)
print("точки разрыва для 1/x**2 + 1 :", d_oo)


"""
найти частные производные на любом примере
"""



# NumPy
h("NumPy".upper())
rg = np.random.default_rng(1)
a = rg.integers(0, 100, 20)

print("- 20 произвольных элементов:\n",a)
a_resized = np.reshape(a, [4, 5])
print("- решейп на 4 строки и 5 стобцов:\n",a_resized)

print()
a1, a2 = np.split(a_resized, 2)
a1[0][0] = 3
print("первая половина a1:\n", a1)
print("вторая половина a2:\n", a2)

num_to_find = 3
res = a1[a1 == num_to_find]

r_c = np.where(a1 == num_to_find)
res_d = {(int(r), int(c)): num_to_find for r, c in zip(r_c[0], r_c[1])}

print("\nмассив значений, равный", num_to_find, " из первой половины: ",res )
print("точки в матрице:", tuple(res_d.keys()))
print("размер массива: ", res.size)

min_a2 = np.min(a2)
max_a2 = np.max(a2)
avg_a2 = np.average(a2)
print(f"\nзначения из a2:\n\tmin: {min_a2};\n\tmax: {max_a2};\n\tavg: {avg_a2}.")

# Pandas
h("Pandas".upper())
h("Series")
# series
# из массива
ar = np.arange(0, 25, 5)
ar_series = p.Series(ar, ["a", "b", "c", "d", "e"])
print("series из массива:")
print(ar_series)
print()
# из словаря
dict = {"a":1, "b":2, "c":3, "d":4}
dict_series = p.Series(dict)
print("series из словаря:")
print(dict_series)
print()

sum_series = ar_series + dict_series
print("сумма ar_series + dict_series:")
print(sum_series)
print()

mul_series = sum_series * 123
print("умноженное sum_series * 123:")
print(mul_series)
print()

min_s, max_s, avg_s = mul_series.min(), mul_series.max(), mul_series.mean()

print("значения из mul_series:\n")
print(f"минимальное: {min_s}")
print(f"максимальное: {max_s}")
print(f"среднее: {avg_s}\n")

"""
как провести серию к определённому размеру после сложения, то есть
отрезать мусор при несостыковки размеров (NaN), после операции
"""

h("Dataframe")
# dataframe
# simple
matrix = np.arange(1, 10).reshape(3, 3)
letter_indexs = ["a", "b", "x"]
df = p.DataFrame.from_records(matrix, columns=letter_indexs)
print("обычный датафрейм:")
print(df)
print()

# dict
dict_for = {
  "буквы": ["a", "b", "c"],
  "символы" : ["!", "@"],
  "числа" : [x for x in range(1, 11)]
}
df_d = p.DataFrame.from_dict(dict_for, orient="index").T
print("датафрейм из словаря:")
print(df_d)
print()

# series
dict_for_s = {
  "буквы": p.Series(["a", "b", "c"]),
  "символы" : p.Series(["!", "@"]),
  "числа" : p.Series([x for x in range(1, 11)])
}
df_s = p.DataFrame(dict_for_s)
print("датафрейм из series:")
print(df_s)
print()

h("Matplotlib".upper())
def plot1():
  x = np.linspace(-10, 10, 200)
  y = x**2 + 1

  plt.figure(figsize=(8, 5))
  plt.plot(x, y, label="f(x) = x^2 + 1")
  plt.xlabel("x")
  plt.ylabel("f(x)")
  plt.grid(True)
  plt.show()

def plot2():
  x = np.linspace(-5, 5, 100)
  y = np.linspace(-5, 5, 100)
  X, Y = np.meshgrid(x, y)
  Z = X**2 + 2 * Y**2 + 1

  fig = plt.figure(figsize=(8, 5))
  ax = fig.add_subplot(111, projection="3d")
  ax.plot_surface(X, Y, Z)

  ax.set_title("Поверхность f(x, y) = x^2 + 2y^2 + 1")
  ax.set_xlabel("x")
  ax.set_ylabel("y")
  ax.set_zlabel("f(x, y)")

  plt.show()

def plot3():
  # столбчатая
  categories = ["a", "b", "c", "d", "e"]
  values = [10, 25, 15, 30, 20]

  plt.figure(figsize=(8, 5))
  plt.bar(categories, values)
  plt.title("Столбчатая диаграмма")
  plt.xlabel("Категории")
  plt.ylabel("Значения")
  plt.show()

  """
  подписи значений для каждой категории конкретно на границе
  то есть над каждой категорией
  """

  # круговая
  labels = ["a", "b", "c", "d"]
  sizes = [40, 25, 20, 15]

  plt.figure(figsize=(8, 5))
  plt.pie(sizes, labels=labels, autopct="%1.1f%%")
  plt.title("Круговая диаграмма")
  plt.show()

  # точечная
  x = [int(x) for x in range(1, 8)]
  y = rg.integers(1, 10, 7)

  plt.figure(figsize=(8, 5))
  plt.scatter(x, y)
  plt.title("Точечная диаграмма")
  plt.xlabel("X")
  plt.ylabel("Y")
  plt.grid(True)
  plt.show()

  # гистограмма
  data = np.random.normal(50, 10, 1000)

  plt.figure(figsize=(8, 5))
  plt.hist(data, bins=20, edgecolor="black")
  plt.title("Гистограмма распределения")
  plt.xlabel("Значение")
  plt.ylabel("Количество")
  plt.show()

plot1()
plot2()
plot3()