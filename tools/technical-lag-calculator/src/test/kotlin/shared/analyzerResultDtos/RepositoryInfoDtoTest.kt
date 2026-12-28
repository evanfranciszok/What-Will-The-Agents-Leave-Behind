package shared.analyzerResultDtos

import kotlinx.serialization.json.Json
import org.junit.jupiter.api.Test
import kotlin.test.assertEquals

class RepositoryInfoDtoTest {
    @Test
    fun missingCommitTimestampDefaultsToNull() {
        val repositoryInfo = Json.decodeFromString<RepositoryInfoDto>(
            """{"url":"repo","revision":"revision","projects":[]}"""
        )

        assertEquals(null, repositoryInfo.commitTimestamp)
    }
}
