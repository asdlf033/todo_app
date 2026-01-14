package com.todoapp.todo_app

import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // 스플래시 화면 제거를 위해 onCreate에서 설정
        super.onCreate(savedInstanceState)
    }
}
