# Gemini API Examples

This directory contains examples of how to use the Gemini API with the
`google_cloud_ai_generativelanguage_v1beta` package.

## Running the `gemini_thought_signature.dart` Example

This example demonstrates a multi-turn conversation with the Gemini API,
including a function call and the use of a `thought_signature`.

### Prerequisites

- You have a Google Cloud project with the Gemini API enabled.
- You have an API key for the Gemini API.

### Instructions

1.  **Navigate to the `examples` directory:**

    ```bash
    cd examples
    ```

2.  **Run the example with your API key:**

    ```bash
    dart run bin/gemini_thought_signature.dart <your-api-key>
    ```

    Replace `<your-api-key>` with your actual Gemini API key.

The example will then execute, showing the multi-turn conversation with the
model, including the function call and the final response.
