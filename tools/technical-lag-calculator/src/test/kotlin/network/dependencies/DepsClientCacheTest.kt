package network.dependencies

import io.ktor.client.HttpClient
import io.ktor.client.engine.mock.MockEngine
import io.ktor.client.engine.mock.respond
import io.ktor.client.plugins.cache.HttpCache
import io.ktor.client.plugins.cache.storage.FileStorage
import io.ktor.client.plugins.contentnegotiation.ContentNegotiation
import io.ktor.http.ContentType
import io.ktor.http.HttpHeaders
import io.ktor.http.HttpStatusCode
import io.ktor.http.headersOf
import io.ktor.serialization.kotlinx.json.json
import io.ktor.utils.io.ByteReadChannel
import kotlinx.serialization.json.Json
import kotlinx.coroutines.test.runTest
import org.junit.jupiter.api.Test
import java.io.File
import java.nio.file.Files
import java.util.concurrent.atomic.AtomicInteger
import kotlin.test.assertEquals

class DepsClientCacheTest {
    @Test
    fun freshResponseIsReusedAcrossClientInstances() = runTest {
        val cacheDirectory = Files.createTempDirectory("deps-client-cache").toFile()
        val requestCount = AtomicInteger()
        try {
            val first = createClient(cacheDirectory, "public, max-age=3600", requestCount)
            val firstVersions = first.getVersionsForPackage("npm", name = "left-pad")
            first.close()

            val second = createClient(cacheDirectory, "public, max-age=3600", requestCount)
            val secondVersions = second.getVersionsForPackage("npm", name = "left-pad")
            second.close()

            assertEquals(
                firstVersions.map { it.versionNumber to it.releaseDate },
                secondVersions.map { it.versionNumber to it.releaseDate }
            )
            assertEquals(1, requestCount.get())
        } finally {
            deleteRecursively(cacheDirectory)
        }
    }

    @Test
    fun noStoreResponseIsFetchedAgain() = runTest {
        val cacheDirectory = Files.createTempDirectory("deps-client-no-store").toFile()
        val requestCount = AtomicInteger()
        try {
            val first = createClient(cacheDirectory, "no-store", requestCount)
            first.getVersionsForPackage("npm", name = "left-pad")
            first.close()

            val second = createClient(cacheDirectory, "no-store", requestCount)
            second.getVersionsForPackage("npm", name = "left-pad")
            second.close()

            assertEquals(2, requestCount.get())
        } finally {
            deleteRecursively(cacheDirectory)
        }
    }

    @Test
    fun notFoundResponseReturnsNoVersionsWithoutTryingToDeserializeBody() = runTest {
        val httpClient = HttpClient(MockEngine {
            respond(
                content = ByteReadChannel("package not found"),
                status = HttpStatusCode.NotFound,
                headers = headersOf(
                    HttpHeaders.ContentType to listOf("text/plain; charset=utf-8")
                )
            )
        }) {
            install(ContentNegotiation) {
                json(Json { ignoreUnknownKeys = true })
            }
        }
        val client = DepsClient(httpClient = httpClient)

        assertEquals(emptyList(), client.getVersionsForPackage("maven", "com.starrocks", "fe-spi"))
        client.close()
    }

    private fun createClient(
        cacheDirectory: File,
        cacheControl: String,
        requestCount: AtomicInteger
    ): DepsClient {
        val httpClient = HttpClient(MockEngine {
            requestCount.incrementAndGet()
            respond(
                content = ByteReadChannel(RESPONSE),
                status = HttpStatusCode.OK,
                headers = headersOf(
                    HttpHeaders.ContentType to listOf(ContentType.Application.Json.toString()),
                    HttpHeaders.CacheControl to listOf(cacheControl)
                )
            )
        }) {
            install(HttpCache) {
                publicStorage(FileStorage(File(cacheDirectory, "public")))
                privateStorage(FileStorage(File(cacheDirectory, "private")))
            }
            install(ContentNegotiation) {
                json(Json { ignoreUnknownKeys = true })
            }
        }

        return DepsClient(httpClient = httpClient)
    }

    private fun deleteRecursively(directory: File) {
        Files.walk(directory.toPath()).use { paths ->
            paths.sorted(Comparator.reverseOrder()).forEach { Files.deleteIfExists(it) }
        }
    }

    private companion object {
        const val RESPONSE = """
            {
              "packageKey": {"name": "left-pad", "system": "NPM"},
              "versions": [{
                "isDefault": true,
                "publishedAt": "2024-01-01T00:00:00Z",
                "versionKey": {"name": "left-pad", "system": "NPM", "version": "1.0.0"}
              }]
            }
        """
    }
}
