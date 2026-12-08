import com.android.build.gradle.AppExtension

val android = project.extensions.getByType(AppExtension::class.java)

android.apply {
    flavorDimensions("flavor-type")

    productFlavors {
        create("dev") {
            dimension = "flavor-type"
            applicationId = "com.roseholding.divacourier.dev"
            resValue(type = "string", name = "app_name", value = "Diva Drivers Dev")
        }
        create("prod") {
            dimension = "flavor-type"
            applicationId = "com.roseholding.divacourier"
            resValue(type = "string", name = "app_name", value = "Diva Drivers")
        }
    }

    buildFeatures.resValues = true
}