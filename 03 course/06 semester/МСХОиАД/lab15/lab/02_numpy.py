import numpy as np

# Одномерный массив из 20 целых случайных чисел
arr = np.random.randint(0, 10, size=20)

print("Одномерный массив:")
print(arr)

# Преобразовать в двумерный массив размером [4, 5]
matrix = arr.reshape(4, 5)

print("\nДвумерный массив 4x5:")
print(matrix)

# Разделить полученный массив на 2 массива
first_array, second_array = np.split(matrix, 2)

print("\nПервый массив:")
print(first_array)

print("\nВторой массив:")
print(second_array)

# Найти все значения в первом массиве, равные 6
target = 6
found_values = first_array[first_array == target]

print(f"\nНайденные значения, равные {target}:")
print(found_values)

# Подсчитать количество найденных элементов
count_found = found_values.size

print(f"Количество элементов, равных {target}:", count_found)

# Во втором массиве найти min, max и среднее
min_value = np.min(second_array)
max_value = np.max(second_array)
mean_value = np.mean(second_array)

print("\nСтатистика второго массива:")
print("Минимум:", min_value)
print("Максимум:", max_value)
print("Среднее:", mean_value)