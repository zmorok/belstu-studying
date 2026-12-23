import pandas as pds
import matplotlib.pyplot as plt
import numpy as np

from pandas.plotting import scatter_matrix

from sklearn.model_selection import train_test_split
from sklearn.neighbors import KNeighborsClassifier
from sklearn.preprocessing import LabelEncoder

dataset_path = "../datasets/Seeds_classification/dataset.csv"

dataset = pds.read_csv(dataset_path)

print("Первые строки датасета:")
print(dataset.head())

print("\nРазмер датасета:")
print(dataset.shape)

print("\nНазвания столбцов:")
print(dataset.columns.tolist())



X = dataset.drop(columns=["Class"]) # признаки: 7 геометрических параметров зерна
y_text = dataset["Class"]           # сорт пшеницы (Kama, Rosa, Canadian)

# названия класса в числа
encoder = LabelEncoder()

y = encoder.fit_transform(y_text)

print("\nКлассы:")
for number, class_name in enumerate(encoder.classes_):
  print(number, "->", class_name)

X = X.to_numpy() # преобразование датафрейма к массиву, чтобы была схожесть с ирисным датасетом


print("\nФорма массива X:", X.shape)
print("Форма массива y:", y.shape)


X_train, X_test, y_train, y_test = train_test_split(X, y, random_state=0, test_size=0.25, stratify=y)

print("\nформа массива X_train: {}".format(X_train.shape))
print("форма массива y_train: {}".format(y_train.shape))
print("форма массива X_test: {}".format(X_test.shape))
print("форма массива y_test: {}".format(y_test.shape))

feature_names = dataset.drop(columns=["Class"]).columns
seeds_dataframe = pds.DataFrame(X_train, columns=feature_names)

selected_features = [
    "Area",
    "Compactness",
    "Asymmetry_coefficient",
    "Length_of_kernel_groove"
]

grr = scatter_matrix(
    seeds_dataframe[selected_features],
    c=y_train,
    figsize=(14, 14),
    marker='o',
    hist_kwds={'bins': 20},
    s=40,
    alpha=0.75,
    cmap="tab10"
)

plt.show()


knn = KNeighborsClassifier(n_neighbors=1)
knn.fit(X_train, y_train)

X_new = X_test[0].reshape(1, -1)
print("\nформа массива X_new: {}".format(X_new.shape))


prediction = knn.predict(X_new)
print("Прогноз:", prediction)

print("Спрогнозированная метка:", encoder.classes_[prediction[0]])
print("Фактическая метка:", encoder.classes_[y_test[0]])


y_pred = knn.predict(X_test)
print("\nПрогнозы для тестового набора:\n{}".format(y_pred))
print("\nКакие были по факту:\n{}".format(y_test))

print("\nПравильность на тестовом наборе: {:.2f}".format(np.mean(y_pred == y_test)))
print("Правильность на тестовом наборе: {:.2f}".format(knn.score(X_test, y_test)))