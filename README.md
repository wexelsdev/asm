# asm

Учу ассемблер: маленькие программы под ARM64 (macOS) и x86-64 (Linux) без libc, только системные вызовы.

## Программы

### `ARMHW/hello.s` — ARM64, macOS

Спрашивает число N и печатает `Hello, World!` N раз с номером строки:

```
Enter number: 3
1: Hello, World!
2: Hello, World!
3: Hello, World!
```

Если ввести не число, пишет об ошибке. Свои `print`, `read` и `atoi`, ввод-вывод через `svc #0x80` (syscall `read` = 3, `write` = 4, `exit` = 1).

Сборка и запуск:

```sh
cd ARMHW
clang hello.s -o hello
./hello
```

Ограничение: номер строки печатается одним символом, так что после 9 вместо чисел пойдут `:`, `;` и т.д.

### `amd64server/server.asm` — x86-64, Linux (NASM)

Простейший HTTP-сервер на `127.0.0.1:8080`: на любой запрос отвечает `HTTP/1.0 200 OK` и `Hello, World!`, после чего закрывает соединение. Сокет поднимается голыми syscall'ами: `socket` → `bind` → `listen` → цикл `accept` / `write` / `close`.

Сборка и запуск (на Linux x86-64):

```sh
cd amd64server
nasm -f elf64 server.asm -o Server.o
ld Server.o -o server
./server
```

Проверка из другого терминала:

```sh
curl http://127.0.0.1:8080
```

## Лицензия

[MIT](LICENSE)
