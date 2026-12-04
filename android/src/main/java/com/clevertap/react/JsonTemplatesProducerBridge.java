package com.clevertap.react;

import android.annotation.SuppressLint;
import com.clevertap.android.sdk.CleverTapInstanceConfig;
import com.clevertap.android.sdk.inapp.customtemplates.CustomTemplate;
import com.clevertap.android.sdk.inapp.customtemplates.FunctionPresenter;
import com.clevertap.android.sdk.inapp.customtemplates.JsonTemplatesProducer;
import com.clevertap.android.sdk.inapp.customtemplates.TemplatePresenter;
import java.util.Set;

/**
 * Java bridge to the Android SDK's {@link JsonTemplatesProducer}.
 *
 * In SDK 9.0.0 the class is Kotlin {@code internal} (and {@code @RestrictTo}), so Kotlin code cannot
 * reference it. Java is not subject to Kotlin's {@code internal} check, and the class is public in
 * bytecode, so this thin bridge lets the wrapper keep registering one JSON definition with a
 * different presenter per {@link CleverTapInstanceConfig}.
 *
 * TODO: remove once the SDK exposes a public API for per-instance presenters.
 */
@SuppressLint("RestrictedApi")
final class JsonTemplatesProducerBridge {

    private JsonTemplatesProducerBridge() {
    }

    static Set<CustomTemplate> define(
            String jsonDefinitions,
            TemplatePresenter templatePresenter,
            FunctionPresenter functionPresenter,
            CleverTapInstanceConfig config
    ) {
        return new JsonTemplatesProducer(jsonDefinitions, templatePresenter, functionPresenter)
                .defineTemplates(config);
    }
}
