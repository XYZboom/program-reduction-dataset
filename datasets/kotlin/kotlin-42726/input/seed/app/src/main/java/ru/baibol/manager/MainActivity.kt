package ru.baibol.manager

import android.os.Bundle
import android.util.Log
import androidx.appcompat.app.AppCompatActivity
//import androidx.compose.foundation.Text
//import androidx.compose.material.MaterialTheme
//import androidx.compose.material.Surface
//import androidx.compose.runtime.Composable
//import androidx.compose.ui.platform.setContent
//import androidx.ui.tooling.preview.Preview
import kotlinx.serialization.Serializable
import kotlinx.serialization.decodeFromString
import kotlinx.serialization.json.Json

//import ru.baibol.manager.ui.ManagerTheme

@Serializable
data class Login(val name: String)

class MainActivity : AppCompatActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val login = Json.decodeFromString<Login>("""{"name":"Test"}""")
        Log.i("Test", login.name)

//        setContent {
//            ManagerTheme {
        // A surface container using the 'background' color from the theme
//                Surface(color = MaterialTheme.colors.background) {
//                    Greeting(login.name)
//                    Greeting("Hello")
//                }
//            }
//        }
//    }
    }
}

