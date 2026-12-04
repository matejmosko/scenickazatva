@file:Suppress("DEPRECATION")

buildscript {
    repositories {
        google()
        mavenCentral()
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    tasks.withType<JavaCompile>().configureEach {
        sourceCompatibility = "17"
        targetCompatibility = "17"
    }

    tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
        compilerOptions {
            jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
        }
    }

    afterEvaluate {
        if (plugins.hasPlugin("com.android.library") || plugins.hasPlugin("com.android.application")) {
            val androidExt = extensions.findByName("android")
            if (androidExt is com.android.build.api.dsl.CommonExtension) {
                if (androidExt.compileSdk == null) {
                    androidExt.compileSdk = 37
                }
                // AGP derives compileDebugJavaWithJavac from this extension, so a
                // plugin's own `compileOptions` (e.g. VERSION_11 in
                // flutter_web_auth_2) overrides the task-level JavaCompile rule
                // above, while the Kotlin rule still wins — leaving Java at 11 and
                // Kotlin at 17. Setting it here (after the plugin's build script,
                // before AGP wires the task) keeps both on the same target.
                androidExt.compileOptions.apply {
                    sourceCompatibility = JavaVersion.VERSION_17
                    targetCompatibility = JavaVersion.VERSION_17
                }
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

tasks.register("printAgpVersion") {
    doLast {
        println("AGP VERSION: ${com.android.Version.ANDROID_GRADLE_PLUGIN_VERSION}")
    }
}
