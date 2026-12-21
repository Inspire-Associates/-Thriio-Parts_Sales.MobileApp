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
    project.evaluationDependsOn(":app")
}

// Some plugins (android_file_picker 2.4.x) pin
// Kotlin 1.8 in their own buildscript. Mixed with this app's Kotlin
// 2.4 that breaks compileDebugKotlin ("CompilerEnvironment" not found), so
// every plugin uses the Kotlin version declared in settings.gradle.kts.
subprojects {
    buildscript {
        configurations.named("classpath") {
            resolutionStrategy.eachDependency {
                if (requested.group == "org.jetbrains.kotlin") {
                    useVersion("2.4.0")
                }
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
