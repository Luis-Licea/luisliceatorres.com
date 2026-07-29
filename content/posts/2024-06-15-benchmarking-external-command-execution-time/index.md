---
title: Benchmarking external command execution time
date: 2024-06-15
categories: Programming
tags: Benchmarkig
languages: [en]
---

Bash is a command interpreter used in system scripts for calling external commands, so I wanted to compare the speed of Bash to the speed of other interpreted languages by doing a simple test.

For the test, the scripts call the same external command one hundred times and then the times are compared to see which interpreter executed the commands in the shortest time.

The results show that Bash, in average, executed the commands in the shortest amount of time. It also shows that the slowest language, Python, was 34% slower than Bash. This is surprising considering that [Bash is exceptionally slow at recursion]({{< ref "/posts/2023-07-09-benchmarking-recursion-in-different-languages/" >}}) and [Bash is slow at arithmetic]({{< relref "/posts/2024-06-08-benchmarking-arithmetic-in-different-languages" >}}).

Python and JavaScript, despite being slower at this specific task, provide:

- Support for object-oriented code
- Package managers
- Rich standard libraries
- Development tools like linters

This means that you can write scripts that call external commands in your preferred language instead of in Bash if you find a performance loss of 34% acceptable. For example, I prefer to write Git hooks in JavaScript when working in JavaScript projects instead of writing the hooks in Bash.

Execution times for calling an external command one hundred times:

| Command       | Interpreter |        Mean s | Min s | Max s |    Relative |
| :------------ | :---------- | ------------: | ----: | ----: | ----------: |
| `./test.nu`   | nu 0.112.2  | 3.310 ± 0.046 | 3.231 | 3.380 |        1.00 |
| `./test.pl`   | perl 5.42.0 | 3.429 ± 0.057 | 3.341 | 3.515 | 1.04 ± 0.02 |
| `./test.bash` | bash 5.3.9  | 3.436 ± 0.081 | 3.281 | 3.564 | 1.04 ± 0.03 |
| `./test.py`   | 3.13.14     | 3.497 ± 0.064 | 3.413 | 3.616 | 1.06 ± 0.02 |
| `./test.mjs`  | node 26.5.0 | 3.924 ± 0.071 | 3.831 | 4.022 | 1.19 ± 0.03 |

## Implementations

<details>
<summary>Nushell</summary>

```nu {{% include "assets/test.nu" %}}

```

</details>

<details>
<summary>Perl</summary>

```pl {{% include "assets/test.pl" %}}

```

</details>

<details>
<summary>Bash</summary>

```bash {{% include "assets/test.bash" %}}

```

</details>

<details>
<summary>Python</summary>

```py {{% include "assets/test.py" %}}

```

</details>

<details>
<summary>JavaScript</summary>

```js {{% include "assets/test.mjs" %}}

```

</details>
