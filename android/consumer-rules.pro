# onyxsdk-pen 1.5.9 no longer ships consumer keep rules in the AAR (1.5.4 had proguard.txt).
# The native library accesses RawInputReader and friends via JNI; with R8 enabled the
# host must keep these classes and members, or renamed callbacks break native binding.
-keep public class com.onyx.android.sdk.pen.** { public *; }
-keep class com.onyx.android.sdk.pen.RawInputReader { *; }

# onyxsdk-device fastjson2 compatibility layer references fastjson 1.x classes;
# without these rules release builds fail under R8.
-dontwarn com.alibaba.fastjson.**
-keep class com.alibaba.fastjson2.** { *; }
