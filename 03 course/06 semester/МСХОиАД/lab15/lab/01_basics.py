print(f"Сложение: 2+2={2+2}")
print(f"Вычитание: 5-123={5-123}")
print(f"Умножение: 5*4={5*4}")
print(f"Возведение в степень: 5**4={5**4}")
print(f"Деление: 1931/23={1931/23}")
print(f"Остаток от деления: 1931%213={1931%213}")

print()
print('СПИСКИ КАК ИЗМЕНЯЕМАЯ ПОСЛЕДОВАТЕЛЬНОСТЬ')
arr = [1, 2, 3, 4, 5]
arr2 = list((6,7,8))

print(f"arr[1]={arr[1]}; arr2[2]={arr2[2]}")
print(f"arr before extend={arr}")
arr.extend(arr2)
print(f"arr after extend={arr}")

squares = [x ** 2 for x in range(15)]
print(f"generated squares: {squares}")

print()
print('КОРТЕЖ КАК НЕИЗМЕНЯЕМАЯ ПОСЛЕДОВАТЕЛЬНОСТЬ')
t1 = (1, 2, 3)
t2 = tuple([1, 2, 3])
t3 = (5,)
tc = t1 + t2 + t3
print(f"t1 + t2 + t3={tc}")

point = (10, 20)
x, y = point
print(f"point(x:{x};y:{y})")

t = (1, 2, 2, 3)
print(t.count(2))
print(t.index(3))

print()
print('СЛОВАРЬ КАК НАБОР КЛЮЧ-ЗНАЧЕНИЙ')
user = {"name": "Alex","age": 25}
print(user["name"])
print(user.get("email"))
print(user.get("email", "Нет email"))
print(user)
del user["age"]
print(user)

user = {"name": "Alex", "age": 25}

print(user.keys())
print(user.values())
print(user.items()) 

for key, value in user.items():
    print(key, value)

squares = {x: x ** 2 for x in range(5)}
print(squares)