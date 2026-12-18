// efficient_sort — Quick, Merge, Heap y árbol rojo-negro LLRB 2-3.
//
// Especificación: docs/core/algorithms/08_Efficient_Sort.md
// Guía por familias: docs/implementations/08_Efficient_Sort.md
//
// Contrato: las cuatro funciones reciben `[Int]?` (con negativos, cero y
// duplicados) y devuelven los valores en orden ascendente conservando todas las
// repeticiones, o `nil` si la entrada es ausente. El array vacío `[]` es una
// salida presente, distinguible de `nil`. No hay excepciones de validación y no
// se llama a `sorted()` ni a `sort()` de la biblioteca estándar.
//
// Propiedad y mutación (V1 OO, familia F1):
//   `quickSort` y `heapSort` reciben el array `inout`, lo ordenan in-place y lo
//   devuelven (el llamador ve el array ordenado en su propia variable);
//   `mergeSort` y `redBlackTreeSort` devuelven un array NUEVO y no tocan la
//   entrada, ni siquiera con 0 o 1 elemento.
//
// Superficie de prueba (Vía A): `heapBuild`, `siftDown`, `llrbInsert` y
// `appendInOrder` son `static` internos (sin `public`) para que la suite, que
// usa `@testable import`, los ejercite sin ampliar la API pública de dominio.

public enum EfficientSort {

    // MARK: - Quick Sort

    /// Quick Sort in-place (Hoare, pivote en el índice central).
    ///
    /// `nil` -> `nil`; en cualquier otro caso ordena el array recibido, lo deja
    /// en la variable del llamador y lo devuelve. Recurre solo sobre la
    /// partición menor e itera la mayor: la pila queda en O(log n).
    public static func quickSort(_ arr: inout [Int]?) -> [Int]? {
        guard var values = arr else { return nil }
        if values.count > 1 {
            quickSortHelp(&values, 0, values.count - 1)
        }
        arr = values
        return values
    }

    private static func quickSortHelp(_ arr: inout [Int], _ low: Int, _ high: Int) {
        var low = low
        var high = high
        while low < high {
            let p = partition(&arr, low, high)
            if p - low < high - p - 1 {
                quickSortHelp(&arr, low, p)
                low = p + 1
            } else {
                quickSortHelp(&arr, p + 1, high)
                high = p
            }
        }
    }

    /// Hoare: devuelve una frontera `p` con `low <= p < high` (no la posición
    /// final del pivote). El pivote está en el índice central y no cambia
    /// durante la partición.
    private static func partition(_ arr: inout [Int], _ low: Int, _ high: Int) -> Int {
        let pivot = arr[low + (high - low) / 2]
        var i = low
        var j = high
        while true {
            while i < high && arr[i] < pivot { i += 1 }
            while j > low && arr[j] > pivot { j -= 1 }
            if i >= j { return j }
            arr.swapAt(i, j)
            i += 1
            j -= 1
        }
    }

    // MARK: - Merge Sort

    /// Merge Sort top-down y estable.
    ///
    /// `nil` -> `nil`; en cualquier otro caso devuelve un array nuevo sin tocar
    /// la entrada, también para 0 y 1 elemento. O(n log n) siempre y O(n) de
    /// memoria auxiliar.
    public static func mergeSort(_ arr: [Int]?) -> [Int]? {
        guard let values = arr else { return nil }
        return mergeSortSlice(values)
    }

    private static func mergeSortSlice(_ arr: [Int]) -> [Int] {
        if arr.count <= 1 { return arr }
        let mid = arr.count / 2
        let left = mergeSortSlice(Array(arr[0..<mid]))
        let right = mergeSortSlice(Array(arr[mid...]))
        return merge(left, right)
    }

    /// Fusión manual estable: en caso de empate gana la izquierda.
    private static func merge(_ left: [Int], _ right: [Int]) -> [Int] {
        var result: [Int] = []
        result.reserveCapacity(left.count + right.count)
        var i = 0
        var j = 0
        while i < left.count && j < right.count {
            if left[i] <= right[j] {
                result.append(left[i])
                i += 1
            } else {
                result.append(right[j])
                j += 1
            }
        }
        result.append(contentsOf: left[i...])
        result.append(contentsOf: right[j...])
        return result
    }

    // MARK: - Heap Sort

    /// Heap Sort con max-heap plano sobre el propio array.
    ///
    /// `nil` -> `nil`; en cualquier otro caso ordena el array recibido, lo deja
    /// en la variable del llamador y lo devuelve. O(n log n) peor y O(1) de
    /// memoria auxiliar.
    public static func heapSort(_ arr: inout [Int]?) -> [Int]? {
        guard var values = arr else { return nil }
        let n = values.count
        if n > 1 {
            heapBuild(&values)
            var last = n - 1
            while last > 0 {
                values.swapAt(0, last)
                siftDown(&values, last, 0)
                last -= 1
            }
        }
        arr = values
        return values
    }

    /// Construcción bottom-up del max-heap plano: O(n).
    static func heapBuild(_ arr: inout [Int]) {
        let n = arr.count
        var i = n / 2
        while i > 0 {
            i -= 1
            siftDown(&arr, n, i)
        }
    }

    /// Restaura el max-heap sobre el prefijo `arr[0, n)` descendiendo desde
    /// `root`. Precondición: `0 <= root < n <= arr.count`; si no se cumple no
    /// muta el array. Iterativo (sin pila) y O(log n).
    static func siftDown(_ arr: inout [Int], _ n: Int, _ root: Int) {
        guard n <= arr.count, root >= 0, root < n else { return }
        let half = n / 2
        var current = root
        while current < half {
            var largest = current
            let left = 2 * current + 1
            if arr[left] > arr[largest] { largest = left }
            let right = left + 1
            if right < n && arr[right] > arr[largest] { largest = right }
            if largest == current { break }
            arr.swapAt(current, largest)
            current = largest
        }
    }

    // MARK: - Árbol rojo-negro LLRB (2-3)

    /// Ordena insertando cada valor en un LLRB 2-3 con contador y emitiendo las
    /// claves in-order.
    ///
    /// `nil` -> `nil`; en cualquier otro caso devuelve un array nuevo. Construir
    /// cuesta O(n log(d + 1)) con `d` claves distintas y emitir, Θ(n).
    public static func redBlackTreeSort(_ arr: [Int]?) -> [Int]? {
        guard let values = arr else { return nil }
        var root: RedBlackNode? = nil
        for value in values {
            root = llrbInsert(root, value)
            root?.color = .black
        }
        var result: [Int] = []
        appendInOrder(root, &result)
        return result
    }

    /// Inserción LLRB de referencia, recursiva y sin enlaces al padre. Devuelve
    /// la raíz del subárbol; ennegrecer la raíz corresponde a la inserción
    /// completa (`redBlackTreeSort` o la suite).
    static func llrbInsert(_ node: RedBlackNode?, _ value: Int) -> RedBlackNode? {
        guard let node else { return RedBlackNode(value) }
        if value < node.key {
            node.left = llrbInsert(node.left, value)
        } else if value > node.key {
            node.right = llrbInsert(node.right, value)
        } else {
            node.count += 1
        }
        var root = node
        if isRed(root.right) && !isRed(root.left) {
            root = rotateLeft(root)
        }
        if isRed(root.left) && isRed(root.left?.left) {
            root = rotateRight(root)
        }
        if isRed(root.left) && isRed(root.right) {
            flipColors(root)
        }
        return root
    }

    /// `isRed(nil)` es `false` y nunca se leen campos de `nil`.
    private static func isRed(_ node: RedBlackNode?) -> Bool {
        node?.color == .red
    }

    private static func opposite(_ color: RedBlackColor) -> RedBlackColor {
        color == .red ? .black : .red
    }

    /// Rotación izquierda: el enlace rojo derecho sube y se convierte en el
    /// izquierdo; el color se transfiere entre enlaces.
    private static func rotateLeft(_ node: RedBlackNode) -> RedBlackNode {
        guard let child = node.right else { return node }
        node.right = child.left
        child.left = node
        child.color = node.color
        node.color = .red
        return child
    }

    /// Rotación derecha: el enlace rojo izquierdo sube y se convierte en el
    /// derecho.
    private static func rotateRight(_ node: RedBlackNode) -> RedBlackNode {
        guard let child = node.left else { return node }
        node.left = child.right
        child.right = node
        child.color = node.color
        node.color = .red
        return child
    }

    /// Cambio de colores: el nodo pasa a rojo y sus dos hijos rojos a negros.
    private static func flipColors(_ node: RedBlackNode) {
        node.color = opposite(node.color)
        if let left = node.left { left.color = opposite(left.color) }
        if let right = node.right { right.color = opposite(right.color) }
    }

    /// Emisión in-order: O(n), porque `append` es O(1) amortizado y cada clave
    /// se escribe `count` veces.
    static func appendInOrder(_ node: RedBlackNode?, _ result: inout [Int]) {
        guard let node else { return }
        appendInOrder(node.left, &result)
        for _ in 0..<node.count {
            result.append(node.key)
        }
        appendInOrder(node.right, &result)
    }
}

enum RedBlackColor {
    case red
    case black
}

/// Nodo propio del módulo: clave, multiplicidad positiva, color del enlace
/// entrante y los dos hijos. LLRB no necesita enlaces al padre y no se importa
/// ningún nodo de los módulos 06/07.
final class RedBlackNode {
    let key: Int
    var count: Int
    var color: RedBlackColor
    var left: RedBlackNode?
    var right: RedBlackNode?

    init(_ value: Int) {
        key = value
        count = 1
        color = .red
        left = nil
        right = nil
    }
}
