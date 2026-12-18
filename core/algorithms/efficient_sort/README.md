# Efficient Sort — Swift

Implementación de la especificación [08_Efficient_Sort](https://yorche3.github.io/programming_languages/core/algorithms/08_Efficient_Sort/) en **Swift**, como librería de **Swift Package Manager** con pruebas unitarias **XCTest**.

**ES:** El módulo implementa desde cero cuatro ordenamientos —Quick Sort (Hoare, pivote central), Merge Sort (división y fusión manual), Heap Sort (max-heap plano) y árbol rojo-negro LLRB 2-3 con contador de duplicados— sobre `[Int]` y sin llamar a `sorted()`, `sort()` ni a ninguna otra ayuda de ordenamiento de la biblioteca estándar.

**EN:** The module implements four sorts from scratch —Quick Sort (Hoare, middle pivot), Merge Sort (manual split and merge), Heap Sort (flat max-heap) and a counted LLRB 2-3 red-black tree— over `[Int]`, without calling `sorted()`, `sort()` or any other standard-library sorting aid.

---

## 📂 Archivos y estructura / Files & Structure

| Archivo / Directory | Propósito / Purpose |
|---|---|
| [`Package.swift`](Package.swift) | Manifiesto SwiftPM: producto de librería `efficient_sort` y target de pruebas / SwiftPM manifest: `efficient_sort` library product and test target |
| [`Sources/efficient_sort/efficient_sort.swift`](Sources/efficient_sort/efficient_sort.swift) | Las cuatro operaciones públicas, sus helpers privados, los helpers internos de inspección, `RedBlackColor` y `RedBlackNode` / The four public operations, their private helpers, the internal inspection helpers, `RedBlackColor` and `RedBlackNode` |
| [`Tests/efficient_sortTests/EfficientSortTests.swift`](Tests/efficient_sortTests/EfficientSortTests.swift) | Suite XCTest: casos de la especificación, propiedad de heap e invariantes del LLRB / XCTest suite: specification cases, heap property and LLRB invariants |
| [`.gitignore`](.gitignore) | Archivos generados excluidos (`.build/`, `.swiftpm/`, `DerivedData/`) / Ignored generated files (`.build/`, `.swiftpm/`, `DerivedData/`) |
| `README.md` | Este documento / This document |

**Estructura de directorios / Directory structure:**

```text
efficient_sort/
├── Package.swift
├── Sources/
│   └── efficient_sort/
│       └── efficient_sort.swift
├── Tests/
│   └── efficient_sortTests/
│       └── EfficientSortTests.swift
├── .gitignore
└── README.md
```

**ES — Nota de desviación de ubicación:** la especificación propone `src/efficient_sort.ext`, `test/efficient_sort_test.ext` y un `test/run_tests.ext`. El layout real es el que impone Swift Package Manager (`Sources/` y `Tests/` con nombres de target obligatorios) y el runner es `swift test`, que descubre la suite automáticamente; no se crea un `run_tests` propio. El detalle está en _Adaptaciones idiomáticas_.

**EN — Location deviation note:** the specification proposes `src/efficient_sort.ext`, `test/efficient_sort_test.ext` and `test/run_tests.ext`. The actual layout is the one Swift Package Manager enforces (`Sources/` and `Tests/` with mandatory target names) and the runner is `swift test`, which discovers the suite automatically; no custom `run_tests` is created. Details are under _Idiomatic adaptations_.

---

## 🛠️ Enfoque y construcción / Approach & Build

**ES:** El paquete se creó con la herramienta de inicialización de SwiftPM y se completó a mano: un único archivo de fuentes con un `public enum EfficientSort` como espacio de nombres estático (sin estado) que expone las cuatro operaciones del contrato. Toda la maquinaria algorítmica es manual: la partición de Hoare, la fusión estable, el `sift_down` iterativo y las rotaciones/cambios de color del LLRB están escritos en el módulo, no delegados en la biblioteca estándar. El nodo del árbol (`RedBlackNode`) es propio del módulo: no se importa de los módulos 06/07. Las pruebas usan `@testable import`, de modo que la suite puede ejercitar los pasos internos sin ampliar la API pública.

**EN:** The package was created with SwiftPM's initialisation tool and completed by hand: one source file with a stateless `public enum EfficientSort` namespace exposing the four contract operations. All algorithmic machinery is manual: Hoare partitioning, stable merging, iterative `sift_down`, and the LLRB rotations and colour flips are written in the module rather than delegated to the standard library. The tree node (`RedBlackNode`) belongs to this module: nothing is imported from modules 06/07. Tests use `@testable import`, so the suite can drive internal steps without widening the public API.

### Inicialización / Initialization

```bash
swift package init --type library --name efficient_sort
```

---

## 📄 Configuración clave / Key Configuration

### `Package.swift`

```swift
// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "efficient_sort",
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "efficient_sort",
            targets: ["efficient_sort"]
        ),
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "efficient_sort"
        ),
        .testTarget(
            name: "efficient_sortTests",
            dependencies: ["efficient_sort"]
        ),
    ],
    swiftLanguageModes: [.v6]
)
```

**ES:** `swift-tools-version: 6.3` y `swiftLanguageModes: [.v6]` fijan el modo de lenguaje Swift 6 (comprobación estricta de concurrencia). El paquete no declara dependencias externas: solo el producto de librería y el target de pruebas que depende de él.

**EN:** `swift-tools-version: 6.3` and `swiftLanguageModes: [.v6]` pin Swift 6 language mode (strict concurrency checking). The package declares no external dependencies: only the library product and the test target that depends on it.

---

## 🚀 Compilación y ejecución / Build & Run

```bash
swift build -Xswiftc -warnings-as-errors
swift test
```

**Salida real / Actual output:**

```text
$ swift build -Xswiftc -warnings-as-errors
[0/1] Planning build
Building for debugging...
[0/1] Write swift-version--609B5802F6F1D829.txt
[2/3] Emitting module efficient_sort
[3/3] Compiling efficient_sort efficient_sort.swift
Build complete! (0.27s)
```

```text
$ swift test
[0/1] Planning build
Building for debugging...
[0/3] Write swift-version--609B5802F6F1D829.txt
Build complete! (0.09s)
Test Suite 'All tests' started at 2026-12-17 18:37:38.271
Test Suite 'debug.xctest' started at 2026-12-17 18:37:38.272
Test Suite 'EfficientSortTests' started at 2026-12-17 18:37:38.272
Test Case 'EfficientSortTests.testHeapInvariants' started at 2026-12-17 18:37:38.272
Test Case 'EfficientSortTests.testHeapInvariants' passed (0.001 seconds)
Test Case 'EfficientSortTests.testHeapSort' started at 2026-12-17 18:37:38.273
Test Case 'EfficientSortTests.testHeapSort' passed (0.1 seconds)
Test Case 'EfficientSortTests.testMergeSort' started at 2026-12-17 18:37:38.373
Test Case 'EfficientSortTests.testMergeSort' passed (0.0 seconds)
Test Case 'EfficientSortTests.testQuickSort' started at 2026-12-17 18:37:38.373
Test Case 'EfficientSortTests.testQuickSort' passed (0.0 seconds)
Test Case 'EfficientSortTests.testRedBlackInvariants' started at 2026-12-17 18:37:38.373
Test Case 'EfficientSortTests.testRedBlackInvariants' passed (0.0 seconds)
Test Case 'EfficientSortTests.testRedBlackShapes' started at 2026-12-17 18:37:38.374
Test Case 'EfficientSortTests.testRedBlackShapes' passed (0.0 seconds)
Test Case 'EfficientSortTests.testRedBlackTreeSort' started at 2026-12-17 18:37:38.374
Test Case 'EfficientSortTests.testRedBlackTreeSort' passed (0.0 seconds)
Test Suite 'EfficientSortTests' passed at 2026-12-17 18:37:38.374
	 Executed 7 tests, with 0 failures (0 unexpected) in 0.102 (0.102) seconds
Test Suite 'debug.xctest' passed at 2026-12-17 18:37:38.374
	 Executed 7 tests, with 0 failures (0 unexpected) in 0.102 (0.102) seconds
Test Suite 'All tests' passed at 2026-12-17 18:37:38.374
	 Executed 7 tests, with 0 failures (0 unexpected) in 0.102 (0.102) seconds
◇ Test run started.
↳ Testing Library Version: 6.3.3 (48d727cc1cf4eda)
↳ Target Platform: x86_64-unknown-linux-gnu
✔ Test run with 0 tests in 0 suites passed after 0.001 seconds.
```

**ES:** Los comandos se ejecutaron desde el directorio del módulo. El acta de evidencia del sprint está en [`docs/evidence/algorithms/efficient_sort/swift.md`](../../../../docs/evidence/algorithms/efficient_sort/swift.md).

**EN:** The commands were run from the module directory. The sprint evidence record is at [`docs/evidence/algorithms/efficient_sort/swift.md`](../../../../docs/evidence/algorithms/efficient_sort/swift.md).

---

## 🧠 Algoritmos y operaciones / Algorithms & Operations

| Operación / Operation | Entrada → salida / Input → output | Complejidad / Complexity | Notas / Notes |
|---|---|---|---|
| `EfficientSort.quickSort(&arr)` | `inout [Int]? → [Int]?` | $O(n \log n)$ promedio, $O(n^2)$ peor / average, worst | Hoare con pivote central; recursión solo sobre la partición menor, la mayor se itera; in-place (V1): devuelve el mismo contenedor ya ordenado y la pila queda $O(\log n)$ / middle-pivot Hoare; recursion only on the smaller partition, the larger one is iterated; in-place (V1): returns the same container now sorted and the stack stays $O(\log n)$ |
| `EfficientSort.mergeSort(arr)` | `[Int]? → [Int]?` | $O(n \log n)$ en todos los casos / in all cases | Top-down estable; devuelve array nuevo y no toca la entrada; $O(n)$ auxiliar / stable top-down; returns a new array, input untouched; $O(n)$ auxiliary |
| `EfficientSort.heapSort(&arr)` | `inout [Int]? → [Int]?` | $O(n \log n)$ peor / worst | Max-heap plano in-place (V1); `sift_down` iterativo y $O(1)$ auxiliar / flat in-place max-heap (V1); iterative `sift_down`, $O(1)$ auxiliary |
| `EfficientSort.redBlackTreeSort(arr)` | `[Int]? → [Int]?` | $O(n \log n)$ peor / worst | LLRB 2-3 con contador por clave; devuelve array nuevo; $O(n)$ árbol y salida / counted LLRB 2-3; returns a new array; $O(n)$ tree and output |
| `heapBuild(&arr)` — interno / internal | `inout [Int] → ()` | $O(n)$ | Superficie de prueba (Vía A): construcción bottom-up verificable / Test surface (Path A): verifiable bottom-up build |
| `siftDown(&arr, n, root)` — interno / internal | `inout [Int], Int, Int → ()` | $O(\log n)$ | Superficie de prueba: restaura el heap; no muta si los índices son inválidos / Test surface: restores the heap; does not mutate on invalid indices |
| `llrbInsert(node, value)` — interno / internal | `RedBlackNode?, Int → RedBlackNode?` | $O(\log d)$ | Superficie de prueba: una inserción completa salvo ennegrecer la raíz / Test surface: one full insertion except blackening the root |
| `appendInOrder(node, &out)` — interno / internal | `RedBlackNode?, inout [Int] → ()` | $\Theta(n)$ | Superficie de prueba: emisión in-order con repeticiones / Test surface: in-order emission with repetitions |

### Quick Sort — idea, pasos e invariante

**ES:** Quick Sort reparte el trabajo alrededor de un **pivote**: elige un valor del rango, mueve a la izquierda lo que no es mayor y a la derecha lo que no es menor, y repite en cada lado. La implementación usa el esquema de **Hoare** con el pivote en el índice central, de modo que `partition` devuelve una frontera `p` con `low <= p < high` y **no** la posición final del pivote; el pivote se lee una vez (`arr[low + (high - low) / 2]`) y no se mueve de forma especial, lo que evita el intercambio trivial y hace que rangos con muchos duplicados no degeneren en el caso cuadrático clásico de Lomuto. El invariante de la partición es que todo elemento a la izquierda de `i` es `<= pivot` y todo elemento a la derecha de `j` es `>= pivot`; cuando los índices se cruzan (`i >= j`) la frontera `j` deja ambos lados separados. La recursión se lanza **solo sobre la partición menor** y la mayor se continúa con el bucle: así la pila queda acotada por $O(\log n)$ llamadas activas aunque el reparto sea muy desigual; la recursión sobre la mitad menor puede ser una llamada de cola que Swift no garantiza optimizar, de modo que la cota cuenta llamadas, no bytes de pila. Termina porque cada llamada reduce estrictamente el rango (`p < high` y `p + 1 > low`). El coste promedio $O(n \log n)$ supone una distribución razonable de las entradas; con pivote central determinista el peor caso sigue siendo $O(n^2)$, y esta implementación no promete evitarlo.

**EN:** Quick Sort splits the work around a **pivot**: it picks a value of the range, moves everything not greater to the left and everything not smaller to the right, then repeats on each side. This implementation uses **Hoare** partitioning with a middle pivot, so `partition` returns a boundary `p` with `low <= p < high`, **not** the pivot's final position; the pivot is read once (`arr[low + (high - low) / 2]`) and is never specially relocated, which avoids the trivial self-swap and stops ranges with many duplicates from degenerating into Lomuto's classic quadratic case. The partition invariant is that every element left of `i` is `<= pivot` and every element right of `j` is `>= pivot`; once the indices cross (`i >= j`) the boundary `j` separates both sides. Recursion is launched **only on the smaller partition** while the larger one is continued by the loop, bounding the stack at $O(\log n)$ active calls even for very uneven splits; the smaller-half call can be a tail call that Swift does not guarantee to optimise, so the bound counts calls, not stack bytes. It terminates because every call strictly shrinks the range (`p < high` and `p + 1 > low`). The $O(n \log n)$ average assumes a reasonable input distribution; with a deterministic middle pivot the worst case remains $O(n^2)$, and this implementation does not claim otherwise.

**Ejemplo razonado / Worked example** — `[12, 11, 13, 5, 6, 7]` con `low = 0`, `high = 5` y pivote `arr[2] = 13`: `i` avanza por `12` y `11` y se detiene en `13`, mientras que `j` no se mueve porque `7 < 13`. Como todavía no se cruzaron, `12` y `7` se intercambian y el array queda `[12, 11, 7, 5, 6, 13]`; en la vuelta siguiente `i` llega a `high` y `j` se detiene en `4`, así que la frontera es `4`: a la izquierda queda `[12, 11, 7, 5, 6]`, todo `<= 13`, y a la derecha solo `13`. El lado derecho (tamaño 0) se atiende por recursión y el izquierdo continúa en el bucle. Con `low = 0`, `high = 4` y pivote `7`, los intercambios dejan `[6, 5, 7, 11, 12]` con la frontera en `2`: el pivote queda en su posición definitiva y cada lado se resuelve por separado (`[11, 12]` ya está ordenado y `[6, 5]` se arregla con un intercambio). Resultado `[5, 6, 7, 11, 12, 13]` en la misma variable del llamador.

**Worked example** — `[12, 11, 13, 5, 6, 7]` with `low = 0`, `high = 5` and pivot `arr[2] = 13`: `i` advances over `12` and `11` and stops at `13`, while `j` does not move because `7 < 13`. Since they have not crossed yet, `12` and `7` swap, leaving `[12, 11, 7, 5, 6, 13]`; on the next round `i` reaches `high` and `j` stops at `4`, so the boundary is `4`: the left side is `[12, 11, 7, 5, 6]`, all `<= 13`, and the right side is only `13`. The right side (size 0) is handled by recursion and the left one continues in the loop. With `low = 0`, `high = 4` and pivot `7`, the swaps leave `[6, 5, 7, 11, 12]` with the boundary at `2`: the pivot lands in its final position and each side is solved independently (`[11, 12]` is already ordered and `[6, 5]` is fixed with one swap). Result `[5, 6, 7, 11, 12, 13]` in the caller's own variable.

### Merge Sort — idea, pasos e invariante

**ES:** Merge Sort no compara y mueve dentro de un rango, sino que **divide hasta lo trivial y reconstruye fusionando**: un array de 0 o 1 elemento ya está ordenado, y dos sub-secuencias ordenadas se combinan tomando siempre el menor de sus frentes. La implementación es top-down, corta por `mid = count / 2` y fusiona con dos índices `i`, `j` en un array nuevo reservado con `reserveCapacity`. El invariante de `merge` es que el prefijo de `result` ya emitido es la fusión ordenada de `left[0..<i]` y `right[0..<j]`, y que el resto está por emitir; al agotarse una de las dos entradas se copia el resto de la otra, que ya está ordenado. En caso de empate gana la izquierda (`left[i] <= right[j]`), lo que hace la fusión **estable**. Termina porque cada llamada reduce la longitud a la mitad hasta 0/1. El coste es $O(n \log n)$ en todos los casos (siempre se recorre el nivel completo), con $O(n)$ de memoria auxiliar para el búfer de fusión; el array de entrada nunca se modifica, porque los arrays de Swift tienen semántica de valor.

**EN:** Merge Sort does not compare-and-move within a range; it **splits down to the trivial case and rebuilds by merging**: an array of 0 or 1 elements is already sorted, and two sorted sub-sequences combine by always taking the smaller front. This is a top-down implementation, splitting at `mid = count / 2` and merging with two indices `i`, `j` into a new array reserved via `reserveCapacity`. The `merge` invariant is that the emitted prefix of `result` is the ordered merge of `left[0..<i]` and `right[0..<j]` while the remainder is still pending; once one side is exhausted the rest of the other is copied, already sorted. Ties go to the left (`left[i] <= right[j]`), which makes the merge **stable**. It terminates because each call halves the length down to 0/1. The cost is $O(n \log n)$ in all cases (every level is fully traversed), with $O(n)$ auxiliary memory for the merge buffer; the input array is never modified, because Swift arrays have value semantics.

**Ejemplo razonado / Worked example** — `[4, 2, 1, 3]`: se divide en `[4, 2]` y `[1, 3]`; cada mitad se divide en sus elementos y se fusiona: `[4] + [2]` con `2 <= 4` da `[2, 4]`, `[1] + [3]` da `[1, 3]`. La fusión final compara `2` con `1` (gana `1`), `2` con `3` (gana `2`), `4` con `3` (gana `3`) y copia el resto `[4]`, produciendo `[1, 2, 3, 4]`. El array de entrada `[4, 2, 1, 3]` sigue intacto.

### Heap Sort — idea, pasos e invariante

**ES:** Heap Sort usa un **max-heap** —un árbol binario completo con la propiedad de que cada padre es mayor o igual que sus hijos— representado de forma **plana** sobre el propio array: el padre de `i` está en `(i-1)/2` y sus hijos en `2i+1` y `2i+2`. La fase de construcción (`heapBuild`) recorre de atrás hacia delante desde el último nodo interno (`n/2 - 1`) aplicando `siftDown`, lo que cuesta $O(n)$ porque la mayoría de los nodos están cerca de las hojas. La fase de extracción intercambia la raíz (el máximo) con el último elemento activo y reduce el prefijo activo en uno, restaurando el heap con `siftDown` desde la raíz. El invariante del bucle es doble: el prefijo `arr[0..<active]` es un max-heap válido y el sufijo `arr[active...]` está ordenado y contiene solo valores `>=` los del prefijo. Termina porque `active` decrece de `n` a `1`. El coste es $O(n \log n)$ en el peor caso, con $O(1)$ de memoria auxiliar porque `siftDown` es iterativo y no usa pila; al ser in-place (V1), el llamador ve el array ordenado y **no** se garantiza estabilidad.

**EN:** Heap Sort uses a **max-heap** —a complete binary tree where every parent is greater than or equal to its children— stored **flat** on the array itself: the parent of `i` is `(i-1)/2` and its children are `2i+1` and `2i+2`. The build phase (`heapBuild`) walks backwards from the last internal node (`n/2 - 1`) applying `siftDown`, costing $O(n)$ because most nodes sit near the leaves. The extraction phase swaps the root (the maximum) with the last active element, shrinks the active prefix by one, and restores the heap with `siftDown` from the root. The loop invariant is twofold: the prefix `arr[0..<active]` is a valid max-heap and the suffix `arr[active...]` is sorted and holds only values `>=` those of the prefix. It terminates because `active` decreases from `n` to `1`. The worst-case cost is $O(n \log n)$ with $O(1)$ auxiliary memory since `siftDown` is iterative and stackless; being in-place (V1), the caller sees the sorted array and stability is **not** guaranteed.

**Ejemplo razonado / Worked example** — `[2, 1, 3]`: como `n = 3`, `heapBuild` empieza en `i = 0` y compara la raíz `2` con sus hijos `1` y `3`; `3` es mayor y sube, quedando `[3, 1, 2]`. La extracción intercambia `3` con el último (`2`), deja `[2, 1 | 3]` con `active = 2` y `siftDown` compara `2` con `1` sin cambios, dejando `[2, 1 | 3]`. La siguiente extracción intercambia `2` con `1` y deja `[1 | 2, 3]`, ya ordenado.

### Árbol rojo-negro LLRB — idea, pasos e invariante

**ES:** El árbol LLRB (left-leaning red-black) representa un **árbol 2-3** con enlaces de dos colores: un enlace **rojo** une dos claves dentro del mismo nodo 2-3 y un enlace **negro** separa nodos. El módulo guarda además un **contador por clave**: insertar un duplicado no crea nodo, solo incrementa `count`, y el recorrido in-order emite la clave tantas veces como aparece. Cada inserción desciende por comparación (`<` a la izquierda, `>` a la derecha, igualdad incrementa) y a la vuelta repara en este orden: si hay un enlace rojo derecho, **rotación izquierda**; si hay dos rojos izquierdos consecutivos, **rotación derecha**; si ambos hijos son rojos, **cambio de colores**. Las rotaciones transfieren el color del enlace y devuelven la nueva raíz del subárbol; ennegrecer la raíz al final de cada inserción completa es lo que mantiene la altura negra. Los invariantes tras **cada** inserción son: orden ABB con límites de ancestros, raíz negra, ausencia de rojo-rojo, ausencia de enlace rojo derecho (LLRB), igual altura negra en todos los caminos y contadores positivos cuya suma coincide con las inserciones. Termina porque la recursión baja un nivel por comparación y la reparación es $O(1)$ por nivel: con árbol balanceado la altura es $O(\log d)$ y construir cuesta $O(n \log(d+1))$ con `d` claves distintas, que en el peor caso es $O(n \log n)$; emitir es $\Theta(n)$. El árbol y la salida ocupan $O(n)$, y la entrada no se toca.

**EN:** An LLRB (left-leaning red-black) tree represents a **2-3 tree** with two-colour links: a **red** link joins two keys inside the same 2-3 node and a **black** link separates nodes. The module also keeps a **per-key count**: inserting a duplicate creates no node, it only increments `count`, and the in-order traversal emits the key as many times as it occurs. Each insertion descends by comparison (`<` left, `>` right, equality increments) and repairs on the way back in this order: a red right link triggers a **left rotation**; two consecutive left reds trigger a **right rotation**; two red children trigger a **colour flip**. Rotations transfer the link colour and return the new subtree root; blackening the root after each complete insertion is what preserves black height. The invariants after **every** insertion are: BST order with ancestor bounds, black root, no red-red pair, no right red link (LLRB), equal black height on all paths, and positive counts whose sum matches the insertions. It terminates because recursion descends one level per comparison and repair is $O(1)$ per level: with a balanced tree the height is $O(\log d)$ and building costs $O(n \log(d+1))$ with `d` distinct keys, which in the worst case is $O(n \log n)$; emitting is $\Theta(n)$. The tree and the output take $O(n)$, and the input is untouched.

**Ejemplo razonado / Worked example** — con `[1, 2]` se inserta `1` como raíz negra; al insertar `2` queda como hijo derecho rojo, lo que dispara una rotación izquierda: raíz `2` negra con hijo izquierdo `1` rojo. Con `[3, 2, 1]`, insertar `3` y luego `2` deja un rojo izquierdo; insertar `1` produce dos rojos izquierdos consecutivos, la rotación derecha sube `2` y el cambio de colores ennegrece ambos hijos. Con `[2, 2, 1, 3, 2]` las tres apariciones de `2` viven en un solo nodo cuyo `count` es `3`, y la emisión in-order da `[1, 2, 2, 2, 3]`.

---

## 🧩 Decisiones de diseño / Design decisions

| Decisión / Decision | Alternativa considerada / Alternative | Razón / Reason |
|---|---|---|
| `public enum EfficientSort` como espacio de nombres estático / `public enum EfficientSort` as a static namespace | Una `struct` instanciable o funciones globales sueltas / An instantiable `struct` or free global functions | Las cuatro operaciones no tienen estado ni configuración: el `enum` sin casos impide instanciarlo y deja la superficie pública plana y descubrible, sin objetos vacíos que el lector tenga que construir. / The four operations hold no state or configuration: a case-less `enum` cannot be instantiated and keeps the public surface flat and discoverable, without empty objects for the reader to construct. |
| `quickSort` y `heapSort` reciben `inout [Int]?` y devuelven el mismo array / `quickSort` and `heapSort` take `inout [Int]?` and return the same array | Recibir `[Int]?` y devolver una copia ordenada / Take `[Int]?` and return a sorted copy | La especificación pide V1 in-place para quick y heap: `inout` es la forma en que Swift expresa «el llamador ve la mutación» sin punteros, y devolver el array además del efecto permite usar el resultado en una expresión. / The specification requires V1 in-place for quick and heap: `inout` is how Swift expresses "the caller sees the mutation" without pointers, and returning the array as well as mutating lets the result be used in an expression. |
| `mergeSort` y `redBlackTreeSort` no son `inout` / `mergeSort` and `redBlackTreeSort` are not `inout` | Aceptar `inout` y sobrescribir la entrada / Accept `inout` and overwrite the input | La especificación exige que preserven la entrada: un parámetro no-`inout` hace que el compilador garantice esa propiedad, en lugar de confiar en la disciplina del código. / The specification requires preserving the input: a non-`inout` parameter makes the compiler guarantee that property instead of trusting code discipline. |
| `RedBlackNode` como `final class` propia, sin enlace al padre / `RedBlackNode` as its own `final class`, without a parent link | Un `indirect enum` inmutable o reutilizar el nodo del módulo 07 / An immutable `indirect enum` or reusing module 07's node | Las rotaciones reasignan `left`/`right` en $O(1)$ y el LLRB no necesita subir por el árbol: el padre sobra. Una clase final evita copias y `indirect enum` obligaría a reconstruir el camino en cada reparación. / Rotations reassign `left`/`right` in $O(1)$ and LLRB never walks upward: the parent link is unnecessary. A final class avoids copying, whereas an `indirect enum` would rebuild the path on every repair. |
| Superficie de prueba **Vía A**: `heapBuild`, `siftDown`, `llrbInsert` y `appendInOrder` son `static` internos / **Path A** test surface: `heapBuild`, `siftDown`, `llrbInsert` and `appendInOrder` are internal statics | Exponerlos como `public` u obligar a la suite a inferir invariantes desde la salida / Make them `public` or force the suite to infer invariants from the output | La especificación autoriza helpers de paso/inspección para verificar invariantes internas: `internal` + `@testable import` los deja accesibles a `Tests/` sin ampliar la API pública de dominio. / The specification authorises step/inspection helpers to verify internal invariants: `internal` + `@testable import` keeps them reachable from `Tests/` without widening the public domain API. |
| Una sola suite `EfficientSortTests` con funciones por unidad / A single `EfficientSortTests` suite with per-unit functions | Cuatro archivos de prueba, uno por algoritmo / Four test files, one per algorithm | El runner XCTest descubre y agrega todas las funciones de la suite e informa un fallo a nivel de proceso; cuatro operaciones del mismo contrato comparten los casos de ordenamiento (`runInPlace`/`runCopying`) y solo heap y árbol necesitan grupos propios de invariantes. / The XCTest runner discovers and aggregates every function in the suite and reports failures at process level; the four operations of the same contract share the ordering cases (`runInPlace`/`runCopying`) and only heap and tree need their own invariant groups. |

---

## 🔀 Adaptaciones idiomáticas / Idiomatic adaptations

| Especificación / Specification | Adaptación / Adaptation | Justificación / Justification |
|---|---|---|
| `src/efficient_sort.ext` | `Sources/efficient_sort/efficient_sort.swift` | Layout obligatorio de Swift Package Manager: `swift build` solo descubre fuentes bajo `Sources/<target>/`. |
| `test/efficient_sort_test.ext` y `test/run_tests.ext` | `Tests/efficient_sortTests/EfficientSortTests.swift`, ejecutado con `swift test` | SwiftPM enlaza un target `efficient_sortTests` con el runner XCTest y descubre la suite automáticamente; un `run_tests` propio duplicaría el runner y no propagaría mejor los fallos. |
| `quick_sort(arr)` devuelve la secuencia / returns the sequence | `quickSort(_ arr: inout [Int]?) -> [Int]?` | El contrato V1 pide ordenar in-place y que el llamador lo vea; `inout` es la construcción del lenguaje para eso. Se devuelve también el array para poder usar el resultado directamente. |
| `heap_sort(arr)` devuelve la secuencia / returns the sequence | `heapSort(_ arr: inout [Int]?) -> [Int]?` | Misma razón que quick: V1 in-place, mutación visible para el llamador y valor de retorno utilizable. |
| `merge_sort(arr)` / `red_black_tree_sort(arr)` devuelven secuencia nueva / return a new sequence | `mergeSort(_ arr: [Int]?) -> [Int]?` y `redBlackTreeSort(_ arr: [Int]?) -> [Int]?` | Parámetro no-`inout`: la semántica de valor de `Array` hace que la entrada quede intacta por construcción, sin copias defensivas manuales. |
| `absent` como entrada y salida / `absent` as input and output | `[Int]?` con `nil` para ausencia / `[Int]?` with `nil` for absence | Swift distingue un array presente vacío (`[]`) de la ausencia únicamente con `Optional`; sin él, `nil` y `[]` colapsarían. La comprobación con `guard let` ocurre antes de leer tamaño o contenido. Es la excepción por restricción de lenguaje que la especificación permite. |
| Nombres `quick_sort`, `merge_sort`, `heap_sort`, `red_black_tree_sort`, `sift_down`, `is_red`, `flip_colors` | `quickSort`, `mergeSort`, `heapSort`, `redBlackTreeSort`, `siftDown`, `isRed`, `flipColors` | Swift API Design Guidelines fija `camelCase` para funciones y miembros; la correspondencia con el pseudocódigo es uno a uno. |
| `count`, `color`, `left`, `right` en el nodo | `RedBlackNode` con `key`, `count`, `color`, `left`, `right` (`let`/`var`) | El pseudocódigo describe la misma ficha; en Swift los campos se declaran con mutabilidad explícita (`key` es `let` porque no cambia tras crear el nodo). |
| Comprobación de punteros nulos antes de rotar (`is_red(nil)` es falso) | `isRed(_ node: RedBlackNode?) -> Bool` devuelve `false` para `nil`; las rotaciones devuelven el nodo sin cambios si el hijo no existe | Evita `!` y desempaquetados forzados: las mismas precondiciones con seguridad de tipos. Ningún enlace se lee sin comprobarlo. |
| Invalidación de índices en `sift_down` | `siftDown` retorna **sin mutar** si `n > count`, `root < 0` o `root >= n` | El pseudocódigo asume índices válidos; en Swift la precondición se declara en el código y la suite comprueba que una llamada inválida no altera el array. |

---

## 🚨 Indicadores de fallo / Failure indicators

| Operación / Operation | Situación de fallo / Failure situation | Indicador / Indicator | Ejemplo / Example |
|---|---|---|---|
| `quickSort` | Entrada ausente / Absent input | `nil` | `EfficientSort.quickSort(&absent) == nil` |
| `mergeSort` | Entrada ausente / Absent input | `nil` | `EfficientSort.mergeSort(nil) == nil` |
| `heapSort` | Entrada ausente / Absent input | `nil` | `EfficientSort.heapSort(&absent) == nil` |
| `redBlackTreeSort` | Entrada ausente / Absent input | `nil` | `EfficientSort.redBlackTreeSort(nil) == nil` |
| Entrada ausente (`absent`) frente a vacía presente / Absent input versus present empty | Distinguir ausencia de `[]`, `[0]` y `[-1]` / Distinguish absence from `[]`, `[0]` and `[-1]` | `nil` frente a `[]` (no `nil`) | `EfficientSort.mergeSort(nil) == nil` pero `EfficientSort.mergeSort([]) == []` |
| `siftDown` (interno / internal) | Índices fuera de rango (`n > count`, `root < 0`, `root >= n`) | Sin mutación / No mutation | `siftDown(&values, values.count + 1, 0)` deja `values` igual / leaves `values` unchanged |

**ES:** El único fallo del contrato es la entrada ausente, y se representa con `nil`, que nunca colisiona con un resultado válido porque un array presente —incluido el vacío— es `.some`. Se comprueba la ausencia **antes** de leer el tamaño, tal como exige la especificación; no se usa `false`, `-1` ni ningún centinela numérico.

**EN:** The contract's only failure is the absent input, represented by `nil`, which never collides with a valid result because any present array —including the empty one— is `.some`. Absence is checked **before** reading the size, as the specification requires; `false`, `-1` and any numeric sentinel are never used.

---

## ✅ Cobertura de pruebas / Test coverage

**ES — Agrupación:** `unidad/variante` = las cuatro operaciones del contrato (quick y heap in-place; merge y rojo-negro con copia) más dos grupos de invariantes; `casos aplicables` = todos los casos de ordenamiento para las cuatro operaciones, y los casos de heap/tree solo para su unidad; `grupo lógico` = `runInPlace`/`runCopying` (orden, propiedad y frecuencias) y las funciones de invariantes; `archivo/suite` = `Tests/efficient_sortTests/EfficientSortTests.swift`; `runner` = `swift test` (XCTest descubre las 7 funciones y propaga cualquier fallo). Los casos de la especificación se comparten entre las cuatro operaciones porque pertenecen al mismo contrato de ordenamiento; heap y árbol añaden sus propios escenarios de invariantes.

**EN — Grouping:** `unit/variant` = the four contract operations (in-place quick and heap; copying merge and red-black) plus two invariant groups; `applicable cases` = all sorting cases for the four operations, with heap/tree cases only for their own unit; `logical group` = `runInPlace`/`runCopying` (order, ownership and frequencies) and the invariant functions; `file/suite` = `Tests/efficient_sortTests/EfficientSortTests.swift`; `runner` = `swift test` (XCTest discovers all 7 functions and propagates any failure). Specification cases are shared by the four operations because they belong to the same sorting contract; heap and tree add their own invariant scenarios.

| Caso de la especificación / Specification case | Cubierto / Covered | Prueba / Test | Notas / Notes |
|---|---|:--:|---|
| Secuencia desordenada / Unordered sequence `[12, 11, 13, 5, 6, 7]` | Sí / Yes | `testQuickSort`, `testMergeSort`, `testHeapSort`, `testRedBlackTreeSort` | `runInPlace` comprueba retorno, contenedor mutado y frecuencias; `runCopying` añade que la entrada no cambia / checks return, mutated container and frequencies; `runCopying` adds that the input is unchanged |
| Secuencia con duplicados / Sequence with duplicates `[4, 10, 3, 5, 1, 4]` | Sí / Yes | idem / same | También usada por `testHeapInvariants` como tamaño par con duplicados / Also used by `testHeapInvariants` as an even size with duplicates |
| Todos iguales / All equal `[5, 5, 5]` | Sí / Yes | idem / same | Las frecuencias confirman que se conservan las tres repeticiones / frequencies confirm all three repetitions are kept |
| Ascendente / Ascending `[1, 2, 3, 4, 5]` | Sí / Yes | idem / same | Entrada ya ordenada, sin rama especial / already sorted input, no special branch |
| Secuencia ordenada inversamente / Reverse-ordered `[9, 8, 7, 6, 5, 4]` | Sí / Yes | idem / same | Caso adverso para el pivote central / adverse case for the middle pivot |
| Tamaño impar y par / Odd and even sized `[3, 1, 2]`, `[4, 2, 1, 3]` | Sí / Yes | idem / same | `[4, 2, 1, 3]` reaparece como «four elements» en `testHeapInvariants` / reappears as "four elements" in `testHeapInvariants` |
| Secuencia con negativos / Sequence with negatives `[0, -5, 7, -2, 3]` | Sí / Yes | idem / same | También cubre el tamaño impar del heap / also covers the heap's odd size |
| Dos elementos / Two elements `[2, 1]`, `[1, 2]`, `[1, 1]` | Sí / Yes | idem / same | Igualdad y ambos órdenes de partida / equality and both starting orders |
| Negativos repetidos / Repeated negatives `[-1, 0, -1]` | Sí / Yes | idem / same | Distingue `-1` presente de la ausencia / distinguishes present `-1` from absence |
| Un solo elemento y vacía / Single element and empty `[1]`, `[]` | Sí / Yes | idem / same | El vacío se comprueba además como presente distinto de `nil` / emptiness is also checked as present and distinct from `nil` |
| Entrada ausente / Absent input | Sí / Yes | `testQuickSort`, `testMergeSort`, `testHeapSort`, `testRedBlackTreeSort` | `runInPlace` comprueba que devuelve `nil` y deja el `inout` en `nil`; `runCopying` que devuelve `nil` con entrada `nil` / `runInPlace` checks it returns `nil` and leaves the `inout` as `nil`; `runCopying` checks it returns `nil` for a `nil` input |
| Heap: propiedad tras construir y tras cada extracción / property after build and after each extraction | Sí / Yes | `testHeapInvariants` (`EfficientSortTests.swift:183`) | `checkHeapState` verifica padre ≥ hijos, sufijo ordenado y prefijo ≤ sufijo; tamaños par e impar cubren un nodo con solo hijo izquierdo / verifies parent ≥ children, sorted suffix and prefix ≤ suffix; even and odd sizes cover a node with only a left child |
| Árbol: `[1, 2]` (rotación izquierda) / left rotation | Sí / Yes | `testRedBlackInvariants`, `testRedBlackShapes` (`:207`, `:225`) | `buildChecked` inspecciona tras **cada** inserción; la forma exige raíz `2` con hijo izquierdo rojo `1` / `buildChecked` inspects after **every** insertion; the shape requires root `2` with red left child `1` |
| Árbol: `[3, 2, 1]` (rotación derecha y colores) / right rotation and colours | Sí / Yes | `testRedBlackInvariants`, `testRedBlackShapes` | Tras la inserción final los dos hijos quedan negros / after the final insertion both children are black |
| Árbol: `[3, 1, 2]` (rotaciones combinadas) / combined rotations | Sí / Yes | `testRedBlackInvariants` | Se verifican orden ABB, raíz negra, sin rojo-rojo, sin rojo derecho, altura negra y contadores / BST order, black root, no red-red, no right-red, black height and counts are verified |
| Árbol: `[1, 2, 3, 4, 5, 6, 7]` y su inversa (propagación) / propagation and its reverse | Sí / Yes | `testRedBlackInvariants` | Dos entradas separadas: propagación y propagación inversa / two separate inputs: propagation and reverse propagation |
| Árbol: `[2, 2, 1, 3, 2]` (contadores) / counts | Sí / Yes | `testRedBlackInvariants`, `testRedBlackShapes` | La forma exige `count == 3` para la clave `2` / the shape requires `count == 3` for key `2` |

**ES:** Se distingue caso de la especificación, función de prueba (7 en total) y aserción: `runInPlace`/`runCopying` ejecutan las 10 entradas de ordenamiento más las comprobaciones de ausencia para cada una de las cuatro operaciones, mientras que `testHeapInvariants` (4 entradas) y `testRedBlackInvariants` (6 entradas) añaden sus propios escenarios. El total de pruebas lo declara la salida real de la sección anterior: 7 tests, 0 fallos. Además de la suite, una comprobación fuera del repositorio contrastó las cuatro operaciones contra una referencia independiente sobre 46514 entradas (todas las permutaciones de tamaño 0 a 8, duplicados y negativos hasta tamaño 6, y ausencia frente a vacío), sin divergencias; no forma parte del paquete ni de esta suite.

**EN:** Specification cases, test functions (7 in total) and assertions are distinct: `runInPlace`/`runCopying` run the 10 sorting inputs plus the absence checks for each of the four operations, while `testHeapInvariants` (4 inputs) and `testRedBlackInvariants` (6 inputs) add their own scenarios. The test total is declared by the real output in the previous section: 7 tests, 0 failures. Beyond the suite, an out-of-repository check compared all four operations against an independent reference over 46514 inputs (all permutations of size 0 to 8, duplicates and negatives up to size 6, and absence versus empty), with no mismatch; it is not part of the package or of this suite.

---

## ⚠️ Limitaciones conocidas / Known limitations

| Limitación / Limitation | Impacto / Impact | Alternativa o plan / Workaround or plan |
|---|---|---|
| Dominio fijado a `Int` / Domain fixed to `Int` | No se ordenan otros tipos `Comparable` / other `Comparable` types cannot be sorted | Es el dominio exacto del contrato (enteros con negativos, cero y duplicados); una versión genérica queda fuera de esta fase / it is the contract's exact domain (integers with negatives, zero and duplicates); a generic version is outside this phase |
| Quick Sort conserva el peor caso $O(n^2)$ / Quick Sort keeps the $O(n^2)$ worst case | Entradas patológicas pueden degradar el tiempo (no la corrección) / pathological inputs can degrade time, not correctness | La especificación fija pivote central determinista; la pila sigue en $O(\log n)$ por recursión sobre la partición menor / the specification fixes a deterministic middle pivot; the stack stays $O(\log n)$ thanks to recursing on the smaller partition |
| Recursión sin garantía de TCO / Recursion without TCO guarantee | `mergeSort` y la reparación LLRB consumen pila proporcional a la altura / `mergeSort` and LLRB repair consume stack proportional to height | Ambas recursiones son $O(\log n)$ de profundidad, y `siftDown` es iterativo; la suite ejercita los caminos recursivos / both recursions are $O(\log n)$ deep and `siftDown` is iterative; the suite exercises the recursive paths |

---

## 📝 Notas de implementación / Implementation Notes

- **ES:** Quick y heap reciben `inout [Int]?`: el `guard var values = arr` desenvuelve la ausencia **antes** de leer el tamaño y al final `arr = values` deja el resultado en la variable del llamador, que es lo que la suite comprueba con `XCTAssertEqual(working, result)`.
- **EN:** Quick and heap take `inout [Int]?`: `guard var values = arr` unwraps absence **before** reading the size and `arr = values` at the end leaves the result in the caller's variable, which the suite checks with `XCTAssertEqual(working, result)`.
- **ES:** Merge y rojo-negro no son `inout`: reciben el array por valor. Los arrays de Swift tienen semántica de valor con *copy-on-write*, así que la entrada queda intacta por construcción, incluso para `[]` y `[1]`, sin que el código haga copias defensivas.
- **EN:** Merge and red-black are not `inout`: they take the array by value. Swift arrays have value semantics with copy-on-write, so the input stays intact by construction, even for `[]` and `[1]`, without defensive copies in the code.
- **ES:** `RedBlackNode` es una `final class`: las rotaciones y los cambios de color reasignan `left`/`right` en $O(1)$ y el nodo no necesita enlace al padre. `RedBlackColor` es un `enum` de dos casos y `isRed(nil)` es `false`, de modo que ningún enlace se lee sin comprobarlo.
- **EN:** `RedBlackNode` is a `final class`: rotations and colour flips reassign `left`/`right` in $O(1)$ and the node needs no parent link. `RedBlackColor` is a two-case `enum` and `isRed(nil)` is `false`, so no link is read without a check.
- **ES:** La gestión de memoria es ARC para los nodos del árbol; al terminar `redBlackTreeSort` la raíz y sus descendientes se liberan cuando dejan de estar referenciados. El array de salida es independiente del árbol y de la entrada.
- **EN:** Memory management is ARC for tree nodes; when `redBlackTreeSort` returns, the root and its descendants are released once unreferenced. The output array is independent of the tree and of the input.
- **ES:** Swift no garantiza optimización de llamada en cola (TCO). Las recursiones del módulo —`quickSortHelp`, `mergeSortSlice`, `llrbInsert` y `appendInOrder`— tienen profundidad $O(\log n)$ salvo la de `appendInOrder`, que es $O(\text{altura})$; `siftDown` y `heapBuild` son iterativos para no consumir pila en la fase de heap. La suite cubre los caminos recursivos con los casos de la especificación y las invariantes.
- **EN:** Swift does not guarantee tail-call optimisation (TCO). The module's recursions —`quickSortHelp`, `mergeSortSlice`, `llrbInsert` and `appendInOrder`— are $O(\log n)$ deep except `appendInOrder`, which is $O(\text{height})$; `siftDown` and `heapBuild` are iterative so the heap phase uses no stack. The suite covers the recursive paths with the specification cases and the invariants.
- **ES:** Superficie de prueba (Vía A): `heapBuild`, `siftDown`, `llrbInsert` y `appendInOrder` son `static` **internos** (sin `public`). La suite los alcanza con `@testable import efficient_sort` y así verifica la propiedad del heap y las invariantes del LLRB (orden con límites, raíz negra, sin rojo-rojo, sin rojo derecho, altura negra y contadores) en lugar de deducirlas de la salida. No forman parte de la API pública de dominio.
- **EN:** Test surface (Path A): `heapBuild`, `siftDown`, `llrbInsert` and `appendInOrder` are **internal** statics (no `public`). The suite reaches them via `@testable import efficient_sort` to verify the heap property and the LLRB invariants (bounded BST order, black root, no red-red, no right-red, black height and counts) instead of inferring them from the output. They are not part of the public domain API.
- **ES:** El código de `Sources/` nunca llama a `sorted()` ni a `sort()`; solo la suite los usa como **oráculo** en `EfficientSortTests.swift:121`, `:203` y `:221` para comparar el resultado con una referencia independiente. El algoritmo bajo prueba es siempre el del módulo.
- **EN:** The code in `Sources/` never calls `sorted()` or `sort()`; only the suite uses them as an **oracle** at `EfficientSortTests.swift:121`, `:203` and `:221` to compare the result against an independent reference. The algorithm under test is always the module's own.
- **ES:** Organización de las pruebas: una sola suite XCTest con siete funciones; `runInPlace` y `runCopying` agrupan los casos de ordenamiento según la propiedad (mutable o con copia) y los helpers `isHeap`, `checkHeapState`, `inspect` y `buildChecked` verifican las invariantes internas. `swift test` descubre todas las funciones y propaga cualquier fallo al proceso.
- **EN:** Test organisation: a single XCTest suite with seven functions; `runInPlace` and `runCopying` group the sorting cases by ownership (mutable or copying) and the `isHeap`, `checkHeapState`, `inspect` and `buildChecked` helpers verify the internal invariants. `swift test` discovers every function and propagates any failure to the process.
- **ES:** Este proyecto también está implementado en otros lenguajes. Explora el repositorio principal para consultar las demás versiones.
- **EN:** This project is also implemented in other languages. Explore the main repository to see the other versions.

---

## 🔍 Checklist de validación / Validation checklist

- [x] **ES:** La suite nativa se ejecutó y su salida real está copiada en este README. / **EN:** The native suite ran and its real output is copied in this README.
- [x] **ES:** _Algoritmos y operaciones_ incluye explicación teórica (idea, invariantes, terminación, coste) y ejemplo razonado para cada uno de los cuatro algoritmos. / **EN:** _Algorithms & Operations_ includes theoretical explanation (idea, invariants, termination, cost) and a worked example for each of the four algorithms.
- [x] **ES:** Cada caso de la especificación tiene su fila en _Cobertura de pruebas_ (o `Omitido` con razón). / **EN:** Every specification case has its row in _Test coverage_ (or `Omitted` with a reason).
- [x] **ES:** Cada desviación del pseudocódigo, representación (incluyendo `Optional` por restricción para `absent`) o ubicación esperada está en _Adaptaciones idiomáticas_. / **EN:** Every deviation from pseudocode, representation (including `Optional` by restriction for `absent`), or expected location is in _Idiomatic adaptations_.
- [x] **ES:** Cada operación con fallo posible y coste real/mutabilidad está en _Indicadores de fallo_ y _Algoritmos y operaciones_. / **EN:** Every fallible operation and actual cost/mutability is in _Failure indicators_ and _Algorithms & Operations_.
- [x] **ES:** No hay rutas absolutas del autor, credenciales ni salidas inventadas. / **EN:** No author absolute paths, credentials, or invented outputs.
- [x] **ES:** Los enlaces relativos resuelven dentro del repositorio y el documento es bilingüe. / **EN:** Relative links resolve inside the repository and the document is bilingual.
- [x] **ES:** Ninguna sección repite en bloque lo que ya dice la especificación. / **EN:** No section copies the specification verbatim.

---

## 📚 Referencias / References

| Tipo / Kind | Referencia / Reference |
|---|---|
| Especificación / Specification | [08_Efficient_Sort](https://yorche3.github.io/programming_languages/core/algorithms/08_Efficient_Sort/) |
| Guía por familias / Family guide | [`08_Efficient_Sort.md`](../../../../docs/implementations/08_Efficient_Sort.md) |
| Primera base del lenguaje / First language reference | `data_structures_basics` — [`../data_structures_basics/README.md`](../data_structures_basics/README.md) |
| Segunda base del lenguaje / Second language reference | `numbers` — [`../../foundations/numbers/README.md`](../../foundations/numbers/README.md) |
| Guía de inicialización / Initialisation guide | [`core/00_Project_Initialization_Guide.md`](../../../../docs/core/00_Project_Initialization_Guide.md) |
| Adaptaciones idiomáticas / Idiomatic adaptations | [`AGENT_Template.md`](../../../../docs/AGENT_Template.md) |
| Validación de la documentación / Documentation validation | [`WORKFLOW.md`](../../../../docs/WORKFLOW.md) |
| Acta de evidencia del sprint / Sprint evidence record | [`docs/evidence/algorithms/efficient_sort/swift.md`](../../../../docs/evidence/algorithms/efficient_sort/swift.md) |
| Documentación oficial del lenguaje / Language official docs | [Swift Documentation](https://www.swift.org/documentation/) |

**ES:** La primera base aporta el layout SwiftPM, el manifiesto, el tono bilingüe y la tabla de archivos; la segunda aporta el patrón de indicadores de fallo y de dominio numérico. Ninguna se copia: el contrato y el agrupamiento son los de esta especificación.

**EN:** The first reference supplies the SwiftPM layout, manifest, bilingual tone and file table; the second supplies the failure-indicator and numeric-domain pattern. Neither is copied: the contract and grouping are this specification's own.

---

*🌐 [github.com/yorche3/programming_languages](https://github.com/yorche3/programming_languages) · [GitHub Pages](https://yorche3.github.io/programming_languages/)*
