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
    // Workaround for Isar < 4.0 with AGP 8.0+
    afterEvaluate {
        if (project.name == "isar_flutter_libs") {
            project.extensions.configure<com.android.build.gradle.LibraryExtension>("android") {
                namespace = "dev.isar.isar_flutter_libs"
                compileSdk = 34
            }
        }
        if (project.name == "device_apps") {
            project.extensions.configure<com.android.build.gradle.LibraryExtension>("android") {
                namespace = "fr.g123k.deviceapps"
                compileSdk = 34
            }
        }
    }

    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
