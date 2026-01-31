// 1. ESTO ES CORRECTO (DEBE ESTAR AL INICIO)
import com.android.build.gradle.BaseExtension

// 2. ¡ASEGÚRATE DE QUE ESTE BLOQUE SIGUE AQUÍ!
buildscript {
    val kotlinVersion = "1.7.10" // O la versión que tuvieras

    repositories {
        google()
        mavenCentral()

    }

    project.plugins.withId("com.android.library") {
        project.extensions.configure<BaseExtension> {
            compileSdkVersion = "36"
        }
    }
    project.plugins.withId("com.android.application") {
        project.extensions.configure<BaseExtension> {
            compileSdkVersion = "36"
        }
    }
    dependencies {
        classpath("com.android.tools.build:gradle:7.4.2") // O la versión que tuvieras
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlinVersion")
        classpath("com.google.gms:google-services:4.4.0") // O la versión que tuvieras
    }
}

// 3. EL RESTO DEL ARCHIVO
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    // Esto venía de tu primer bloque
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)

    // Esto venía de tu segundo bloque
    project.evaluationDependsOn(":app")

}