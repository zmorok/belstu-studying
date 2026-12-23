# Восстановление локальной истории Git (`lab04`–`lab09`)

В каталоге [jenkins/git-history/](jenkins/git-history/) хранятся отдельные `.bundle`-архивы локальных Git-репозиториев лабораторных работ `lab04`–`lab09` и текстовый лог коммитов [git_log.txt](jenkins/git-history/git_log.txt).

Такой формат выбран специально, чтобы:

- **отделить локальную историю Git лабораторных работ от общего репозитория `belstu-studing`** (без вложенных `.git`-каталогов и конфликтов с подмодулями);
- **сохранить 100% истории** (все коммиты, ветки и диффы) даже после удаления исходных репозиториев `zmorok/lab04-ipprpo` … `lab09-ipprpo` с GitHub.

## 1. Доступные бандлы

| Архив | Лабораторная | Коммитов | Исходный GitHub-репозиторий (SCM) |
| :--- | :--- | :---: | :--- |
| `jenkins/git-history/lab04.bundle` | `lab04` | 10 | `https://github.com/zmorok/lab04-ipprpo.git` |
| `jenkins/git-history/lab05.bundle` | `lab05` | 22 | `https://github.com/zmorok/lab05-ipprpo.git` |
| `jenkins/git-history/lab06.bundle` | `lab06` | 29 | `https://github.com/zmorok/lab06-ipprpo.git` |
| `jenkins/git-history/lab07.bundle` | `lab07` | 36 | `https://github.com/zmorok/lab07-ipprpo.git` |
| `jenkins/git-history/lab08.bundle` | `lab08` | 48 | `https://github.com/zmorok/lab08-ipprpo.git` |
| `jenkins/git-history/lab09.bundle` | `lab09` | 58 | `https://github.com/zmorok/lab09-ipprpo.git` |

Быстро просмотреть список всех коммитов без распаковки можно в [jenkins/git-history/git_log.txt](jenkins/git-history/git_log.txt).

## 2. Восстановление одного репозитория

Выполняйте команду из корня папки `ИППРПО`, указывая целевой каталог **вне** `belstu-studing` (чтобы снова не создать вложенный `.git`):

```bash
git clone jenkins/git-history/lab09.bundle D:/restored-ipprpo/lab09
```

Восстановленный репозиторий содержит полную историю и готов к подключению в настройках Jenkins Pipeline SCM как локальный источник вместо удалённого GitHub.

## 3. Восстановление всех 6 репозиториев сразу (PowerShell)

```powershell
$target = "D:\restored-ipprpo"
New-Item -ItemType Directory -Path $target -Force | Out-Null
foreach ($n in 4..9) {
    git clone "jenkins\git-history\lab0$n.bundle" "$target\lab0$n"
}
```

## 4. Проверка целостности и просмотр веток бандла

```bash
git bundle verify jenkins/git-history/lab09.bundle
git bundle list-heads jenkins/git-history/lab09.bundle
```
