package cc.turtl

import java.math.BigInteger

fun main() {
    fun factorial(x: Int): BigInteger {
        var result = BigInteger.ONE
        for (i in 1..x) {
            result *= BigInteger.valueOf(i.toLong())
        }
        return result
    }

    fun fib(x: Int): Long =
        when (x) {
            0 -> 0
            1 -> 1
            else -> fib(x - 1) + fib(x - 2)
        }

    tailrec fun fastFib(
        x: Int,
        a: BigInteger = BigInteger.ZERO,
        b: BigInteger = BigInteger.ONE,
    ): BigInteger =
        when (x) {
            0 -> a
            else -> fastFib(x - 1, b, a + b)
        }

    fun <T> timedRun(lambda: () -> T) {
        val start = System.currentTimeMillis()
        val result = lambda()
        val end = System.currentTimeMillis()
        println(result)
        println("Took ${end - start} ms.")
    }

    timedRun { fastFib(1000000) }
}
