# Keep all Stripe push provisioning classes
-keep class com.stripe.android.pushProvisioning.** { *; }
-dontwarn com.stripe.android.pushProvisioning.**

# Fix for R8 Missing class javax.xml.stream.XMLStreamException
-dontwarn javax.xml.stream.**
-keep class javax.xml.stream.** { *; }
-dontwarn org.apache.tika.**
-keep class org.apache.tika.** { *; }