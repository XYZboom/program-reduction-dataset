package org.jetbrains.plugins.verifier.service.service

import com.google.common.util.concurrent.ThreadFactoryBuilder
import com.jetbrains.pluginverifier.api.PluginDescriptor
import com.jetbrains.pluginverifier.api.VOptions
import com.jetbrains.pluginverifier.configurations.CheckRangeResults
import com.jetbrains.pluginverifier.format.UpdateInfo
import com.jetbrains.pluginverifier.persistence.GsonHolder
import okhttp3.MultipartBody
import okhttp3.OkHttpClient
import okhttp3.ResponseBody
import okhttp3.logging.HttpLoggingInterceptor
import org.jetbrains.plugins.verifier.service.api.Result
import org.jetbrains.plugins.verifier.service.api.TaskId
import org.jetbrains.plugins.verifier.service.core.TaskManager
import org.jetbrains.plugins.verifier.service.params.CheckRangeRunnerParams
import org.jetbrains.plugins.verifier.service.params.JdkVersion
import org.jetbrains.plugins.verifier.service.runners.CheckRangeRunner
import org.jetbrains.plugins.verifier.service.storage.IdeFilesManager
import org.jetbrains.plugins.verifier.service.util.MultipartUtil
import org.jetbrains.plugins.verifier.service.util.executeSuccessfully
import org.slf4j.Logger
import org.slf4j.LoggerFactory
import retrofit2.Call
import retrofit2.Retrofit
import retrofit2.converter.gson.GsonConverterFactory
import retrofit2.http.Multipart
import retrofit2.http.POST
import retrofit2.http.Part
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit

//5 minutes
private const val PERIOD: Long = 5

fun run() {
  Executors.newSingleThreadScheduledExecutor(
      ThreadFactoryBuilder()
          .setDaemon(true)
          .setNameFormat("service-%d")
          .build()
  ).scheduleAtFixedRate({ Service.tick() }, 0, PERIOD, TimeUnit.MINUTES)
}

private val LOG: Logger = LoggerFactory.getLogger(Service::class.java)

fun main(args: Array<String>) {
  run()
  println("Sleeping")
  Thread.sleep(100500)
//  println(Scheduler.verifier.getUpdatesToCheck(MultipartUtil.createJsonPart("availableIdeList", listOf<IdeVersion>())).executeSuccessfully().body())
}

private object Service {

  private val verifiableUpdates: Map<UpdateInfo, TaskId> = hashMapOf()

  //  private const val REPOSITORY_URL_BASE = "https://plugins.jetbrains.com/"
  private const val REPOSITORY_URL_BASE = "http://localhost:8080"

  private fun makeClient(): OkHttpClient = OkHttpClient.Builder()
      .connectTimeout(5, TimeUnit.MINUTES)
      .readTimeout(5, TimeUnit.MINUTES)
      .writeTimeout(5, TimeUnit.MINUTES)
      .addInterceptor(HttpLoggingInterceptor().setLevel(if (LOG.isDebugEnabled) HttpLoggingInterceptor.Level.BASIC else HttpLoggingInterceptor.Level.NONE))
//      .addInterceptor(HttpLoggingInterceptor().setLevel(HttpLoggingInterceptor.Level.BODY))
      .build()


  val verifier: VerificationApi = Retrofit.Builder()
      .baseUrl(REPOSITORY_URL_BASE)
      .addConverterFactory(GsonConverterFactory.create(GsonHolder.GSON))
      .client(makeClient())
      .build()
      .create(VerificationApi::class.java)

  private fun isServerTooBusy(): Boolean {
    val runningNumber = TaskManager.runningTasksNumber()
    if (runningNumber >= TaskManager.PARALLEL_LIMIT) {
      LOG.info("There are too many running tasks $runningNumber >= ${TaskManager.PARALLEL_LIMIT}; sleep")
      return true
    }
    return false
  }

  fun tick() {
    LOG.info("It's time to check more plugins!")
    if (isServerTooBusy()) {
      return
    }

    try {
      val ideList = IdeFilesManager.ideList()
      val updatesToCheck = verifier.getUpdatesToCheck(MultipartUtil.createJsonPart("availableIdeList", ideList)).executeSuccessfully().body()
      LOG.info("Repository connection success. Updates to check: $updatesToCheck")

      updatesToCheck.filterNot { it in verifiableUpdates }.forEach { schedule(it) }

    } catch (e: Exception) {
      LOG.error("Failed to schedule updates check", e)
    }
  }

  fun schedule(updateInfo: UpdateInfo) {
    val runner = CheckRangeRunner(PluginDescriptor.ByUpdateInfo(updateInfo), getRunnerParams())
    TaskManager.enqueue(runner, { onSuccess(it) }, { t, tid, task -> logError(t, tid, task as CheckRangeRunner) })
  }

  //TODO: clean verifiableUpdates
  //TODO: DownloadManager which is aware of memory.

  private fun getRunnerParams(): CheckRangeRunnerParams = CheckRangeRunnerParams(JdkVersion.JAVA_8_ORACLE, VOptions())

  private fun logError(throwable: Throwable, taskId: TaskId, task: CheckRangeRunner) {
    LOG.error("Unable to check update ${task.pluginToCheck}: taskId = #$taskId", throwable)
  }

  private fun onSuccess(result: Result<CheckRangeResults>) {
    val results = result.result!!
    LOG.info("Update ${results.plugin} is successfully checked with IDE-s. Result type = ${results.resultType}; " +
        "IDE-s = ${results.checkedIdeList?.joinToString { it.ideVersion.asString() }}; " +
        "bad plugin = ${results.badPlugin}; " +
        "in ${result.taskStatus.elapsedTime() / 1000} s")

    try {
      verifier.sendUpdateCheckResult(results).executeSuccessfully()

    } catch(e: Exception) {
      LOG.error("Unable to send check result of the plugin ${result.result!!.plugin}", e)
    }
  }


}


interface VerificationApi {

  @Multipart
  @POST("/verification/getUpdatesToCheck")
  fun getUpdatesToCheck(@Part availableIdeList: MultipartBody.Part): Call<List<UpdateInfo>>

  @Multipart
  @POST("/verification/receiveUpdateCheckResult")
  fun sendUpdateCheckResult(@Part("checkResults") checkResult: CheckRangeResults): Call<ResponseBody>

}