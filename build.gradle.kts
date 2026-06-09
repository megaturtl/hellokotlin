plugins {
    kotlin("jvm") version "2.3.20"
    id("org.jlleitschuh.gradle.ktlint") version "14.2.0"
    application
}

group = "cc.turtl"
version = "0.1.0"

repositories {
    mavenCentral()
}

dependencies {
    testImplementation(kotlin("test"))
}

// Compiles to and against the JDK 25 standard library. The dev shell already
// provides JDK 25, so Gradle resolves this to the current JVM with no download.
kotlin {
    jvmToolchain(25)
}

tasks.test {
    useJUnitPlatform()
}

application {
    mainClass = "cc.turtl.MainKt"
}
