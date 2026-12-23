import sympy as sp

x = sp.Symbol('x')

# Производная функции
f = x**2 + 1
derivative = sp.diff(f, x)

print("Функция:", f)
print("Производная:", derivative)

# Интеграл функции
integral = sp.integrate(f, (x, 0, 1))

print("Интеграл на [0, 1]:", integral)

# Предел функции
g = 1 / x**2 + 1
limit_value = sp.limit(g, x, sp.oo)

print("Функция для предела:", g)
print("Предел при x → ∞:", limit_value)