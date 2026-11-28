allprojects {
    repositories {
        maven { url = uri("$rootDir/local_maven") }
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
    project.evaluationDependsOn(":app")
}

subprojects {
    plugins.withId("com.android.library") {
        extensions.configure<com.android.build.api.variant.LibraryAndroidComponentsExtension> {
            finalizeDsl { libraryExtension ->
                if ((libraryExtension.compileSdk ?: 0) < 34) {
                    libraryExtension.compileSdk = 34
                }
                if (libraryExtension.namespace == null) {
                    libraryExtension.namespace = project.group.toString()
                }
            }
        }
    }
}

// The build runs in legacy KGP mode (android.builtInKotlin=false in
// gradle.properties) because most pub plugins still apply `kotlin-android`
// themselves. These two do the opposite: they rely on AGP's built-in Kotlin
// and never apply KGP, so apply KGP right after AGP so their `kotlin {}`
// blocks resolve. Remove entries once each plugin ships a version that applies
// KGP conditionally (like firebase_core / mobile_scanner) or explicitly.
val builtInOnlyKotlinPluginProjects = setOf(":speech_to_text", ":in_app_update")

subprojects {
    if (path in builtInOnlyKotlinPluginProjects) {
        plugins.withId("com.android.library") {
            pluginManager.apply("org.jetbrains.kotlin.android")
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
