import java.security.Key
import java.security.KeyStore
import java.security.KeyStoreException

internal fun getKey(): Key = try {
    val keyStore: KeyStore = getKeyStore()
    keyStore.getKey("alias", "password".toCharArray())
} catch (e: Exception) {
    if (e is KeyStoreException) throw e
    throw KeyStoreException("Failed to retrieve key from the configured key store", e)
}

private fun getKeyStore(): KeyStore {
    val ks = KeyStore.getInstance("PKCS12")
    ks.load(null, null)
    return ks
}

fun main() {
    val result = try {
        getKey()
    } catch (e: Throwable) {
        println("caught: ${e::class.java.name}")
        return
    }
    println("result=$result")
}
