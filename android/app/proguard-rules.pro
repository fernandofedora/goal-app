# shared_preferences_android 2.5 llama a su código nativo por JNI usando los
# nombres reales de clases de Kotlin (kotlin.coroutines.Continuation,
# kotlin.Result, ...). R8 las renombraba o eliminaba y en release la app
# quedaba en blanco al arrancar con NoSuchMethodError / ClassNotFoundException
# desde SharedPreferences.getInstance(). Debug y tests no usan R8.
-keep class kotlin.** { *; }
-keep class kotlinx.coroutines.** { *; }
-keep class io.flutter.plugins.** { *; }
