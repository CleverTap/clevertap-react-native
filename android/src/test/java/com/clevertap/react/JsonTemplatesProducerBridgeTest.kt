package com.clevertap.react

import android.content.ContextWrapper
import com.clevertap.android.sdk.CleverTapInstanceConfig
import com.clevertap.android.sdk.inapp.customtemplates.CustomTemplateException
import com.clevertap.android.sdk.inapp.customtemplates.FunctionPresenter
import com.clevertap.android.sdk.inapp.customtemplates.TemplatePresenter
import com.clevertap.android.sdk.inapp.customtemplates.CustomTemplateContext.TemplateContext
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertSame
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * Guards [JsonTemplatesProducerBridge], which calls the Android SDK's JsonTemplatesProducer.
 * That class is Kotlin `internal` (and `@RestrictTo`) since SDK 9.0.0, so nothing in the SDK's
 * public API promises it stays the same. If a core bump renames or reshapes it, this test fails
 * the build instead of apps crashing at launch (registerCustomTemplates runs in
 * Application.onCreate, and the SDK calls the producer while it creates each instance).
 */
class JsonTemplatesProducerBridgeTest {

    private val templatePresenter = object : TemplatePresenter {
        override fun onPresent(context: TemplateContext) {}
        override fun onClose(context: TemplateContext) {}
    }

    private val functionPresenter = FunctionPresenter { }

    private val config: CleverTapInstanceConfig =
        requireNotNull(CleverTapInstanceConfig.createInstance(ContextWrapper(null), "TEST-ACCOUNT", "TEST-TOKEN"))

    private val definitions = """
        {
          "RN template": {
            "type": "template",
            "arguments": {
              "title": { "type": "string", "value": "Hello" },
              "enabled": { "type": "boolean", "value": true },
              "action": { "type": "action" }
            }
          },
          "RN function": {
            "type": "function",
            "isVisual": false,
            "arguments": {
              "count": { "type": "number", "value": 1 }
            }
          }
        }
    """.trimIndent()

    @Test
    fun definesEveryTemplateWithThePresenterItWasGiven() {
        val templates = JsonTemplatesProducerBridge.define(
            definitions, templatePresenter, functionPresenter, config
        ).associateBy { it.name }

        assertEquals(setOf("RN template", "RN function"), templates.keys)

        val template = templates.getValue("RN template")
        assertTrue(template.isVisual)
        // The bridge exists so that each account gets its own presenter: the producer must
        // wire the presenter passed in, not a shared one.
        assertSame(templatePresenter, template.presenter)

        val function = templates.getValue("RN function")
        assertFalse(function.isVisual)
        assertSame(functionPresenter, function.presenter)
    }

    @Test
    fun invalidJsonIsReportedAsCustomTemplateException() {
        assertThrows(CustomTemplateException::class.java) {
            JsonTemplatesProducerBridge.define("not json", templatePresenter, functionPresenter, config)
        }
    }
}
