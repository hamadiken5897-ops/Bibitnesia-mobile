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

subprojects {
    val setNdk = Action<Project> {
        if (hasProperty("android")) {
            val androidExt = extensions.findByName("android")
            try {
                val method = androidExt?.javaClass?.getMethod("setNdkVersion", String::class.java)
                method?.invoke(androidExt, "30.0.14904198")
            } catch (e: Exception) {
                // Ignore
            }
        }
    }
    
    if (state.executed) {
        setNdk.execute(this)
    } else {
        afterEvaluate(setNdk)
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
