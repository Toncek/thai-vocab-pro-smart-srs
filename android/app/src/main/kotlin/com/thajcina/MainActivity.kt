package com.thajcina

import android.accounts.AccountManager
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.thajcina/cloud_backup"
    private val PREFS_NAME = "cloud_backup_saf_prefs"

    private val REQUEST_PICK_ACCOUNT = 1001
    private val REQUEST_CREATE_DOC = 1002
    private val REQUEST_OPEN_DOC = 1003

    private var pendingAccountResult: MethodChannel.Result? = null

    private var pendingSaveResult: MethodChannel.Result? = null
    private var pendingSaveEmail: String? = null
    private var pendingSaveContent: String? = null

    private var pendingReadResult: MethodChannel.Result? = null
    private var pendingReadEmail: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "pickGoogleAccount" -> {
                    pendingAccountResult = result
                    try {
                        val intent = AccountManager.newChooseAccountIntent(
                            null, null, arrayOf("com.google"), null, null, null, null
                        )
                        startActivityForResult(intent, REQUEST_PICK_ACCOUNT)
                    } catch (e: Exception) {
                        pendingAccountResult = null
                        result.error("PICK_ACCOUNT_FAILED", e.message, null)
                    }
                }
                "saveCloudBackup" -> {
                    val email = call.argument<String>("email")
                    val fileName = call.argument<String>("fileName") ?: "thai_vocab_pro_backup.json"
                    val content = call.argument<String>("content")

                    if (email.isNullOrBlank() || content == null) {
                        result.error("INVALID_ARGUMENTS", "Email and content must not be null", null)
                        return@setMethodCallHandler
                    }

                    val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                    val savedUriStr = prefs.getString("cloud_backup_uri_$email", null)

                    if (!savedUriStr.isNullOrBlank()) {
                        try {
                            val uri = Uri.parse(savedUriStr)
                            contentResolver.openOutputStream(uri, "wt")?.use { out ->
                                out.write(content.toByteArray(Charsets.UTF_8))
                                out.flush()
                            } ?: error("Failed to open output stream")
                            result.success(true)
                            return@setMethodCallHandler
                        } catch (e: Exception) {
                            // Persisted URI is no longer valid, fallback to prompt
                        }
                    }

                    pendingSaveResult = result
                    pendingSaveEmail = email
                    pendingSaveContent = content

                    try {
                        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "application/json"
                            putExtra(Intent.EXTRA_TITLE, fileName)
                        }
                        startActivityForResult(intent, REQUEST_CREATE_DOC)
                    } catch (e: Exception) {
                        pendingSaveResult = null
                        pendingSaveEmail = null
                        pendingSaveContent = null
                        result.error("CREATE_DOC_FAILED", e.message, null)
                    }
                }
                "readCloudBackup" -> {
                    val email = call.argument<String>("email")
                    if (email.isNullOrBlank()) {
                        result.error("INVALID_ARGUMENTS", "Email must not be null", null)
                        return@setMethodCallHandler
                    }

                    val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                    val savedUriStr = prefs.getString("cloud_backup_uri_$email", null)

                    if (!savedUriStr.isNullOrBlank()) {
                        try {
                            val uri = Uri.parse(savedUriStr)
                            val fileContent = contentResolver.openInputStream(uri)?.use { input ->
                                input.bufferedReader(Charsets.UTF_8).readText()
                            } ?: error("Failed to open input stream")
                            result.success(fileContent)
                            return@setMethodCallHandler
                        } catch (e: Exception) {
                            // Persisted URI is no longer valid, fallback to prompt
                        }
                    }

                    pendingReadResult = result
                    pendingReadEmail = email

                    try {
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "*/*"
                            putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("application/json", "text/*"))
                        }
                        startActivityForResult(intent, REQUEST_OPEN_DOC)
                    } catch (e: Exception) {
                        pendingReadResult = null
                        pendingReadEmail = null
                        result.error("OPEN_DOC_FAILED", e.message, null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)

        when (requestCode) {
            REQUEST_PICK_ACCOUNT -> {
                val pending = pendingAccountResult
                pendingAccountResult = null
                if (resultCode == Activity.RESULT_OK && data != null) {
                    val email = data.getStringExtra(AccountManager.KEY_ACCOUNT_NAME)
                    pending?.success(email)
                } else {
                    pending?.success(null)
                }
            }
            REQUEST_CREATE_DOC -> {
                val pending = pendingSaveResult
                val email = pendingSaveEmail
                val content = pendingSaveContent
                pendingSaveResult = null
                pendingSaveEmail = null
                pendingSaveContent = null

                if (resultCode == Activity.RESULT_OK && data?.data != null && content != null && email != null) {
                    try {
                        val uri = data.data!!
                        runCatching {
                            contentResolver.takePersistableUriPermission(
                                uri,
                                Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
                            )
                        }
                        contentResolver.openOutputStream(uri, "wt")?.use { out ->
                            out.write(content.toByteArray(Charsets.UTF_8))
                            out.flush()
                        } ?: error("Failed to open output stream")

                        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                        prefs.edit().putString("cloud_backup_uri_$email", uri.toString()).apply()
                        pending?.success(true)
                    } catch (e: Exception) {
                        pending?.error("SAVE_FAILED", e.message, null)
                    }
                } else {
                    pending?.success(false)
                }
            }
            REQUEST_OPEN_DOC -> {
                val pending = pendingReadResult
                val email = pendingReadEmail
                pendingReadResult = null
                pendingReadEmail = null

                if (resultCode == Activity.RESULT_OK && data?.data != null && email != null) {
                    try {
                        val uri = data.data!!
                        runCatching {
                            contentResolver.takePersistableUriPermission(
                                uri,
                                Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
                            )
                        }
                        val fileContent = contentResolver.openInputStream(uri)?.use { input ->
                            input.bufferedReader(Charsets.UTF_8).readText()
                        } ?: error("Failed to open input stream")

                        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                        prefs.edit().putString("cloud_backup_uri_$email", uri.toString()).apply()
                        pending?.success(fileContent)
                    } catch (e: Exception) {
                        pending?.error("READ_FAILED", e.message, null)
                    }
                } else {
                    pending?.success(null)
                }
            }
        }
    }
}
