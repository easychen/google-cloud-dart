// Copyright 2024 Google LLC
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     https://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

/// A simple end-to-end example of a multi-turn conversation with function
/// calling and a `thought_signature`.
library;

import 'dart:io';

import 'package:google_cloud_ai_generativelanguage_v1beta/generativelanguage.dart';
import 'package:google_cloud_rpc/rpc.dart';
import 'package:googleapis_auth/auth_io.dart' as auth;

// A simple function that returns the meaning of life.
Map<String, Object> findTheMeaningOfLife(Map<String, Object?> args) {
  return {'meaning': 42};
}

void main(List<String> args) async {
  if (args.isEmpty) {
    print('Usage: dart bin/gemini_thought_signature.dart <api-key>');
    exit(1);
  }

  final apiKey = args[0];
  final client = auth.clientViaApiKey(apiKey);
  final service = GenerativeService(client: client);

  // 1. Define the function that the model can call.
  final findMeaningOfLifeDeclaration = FunctionDeclaration(
    name: 'find_the_meaning_of_life',
    description: 'Finds the meaning of life.',
    parameters: Schema(
      type: Type.object,
      properties: {},
    ),
  );

  final tools = [
    Tool(functionDeclarations: [findMeaningOfLifeDeclaration])
  ];

  // 2. First turn: Ask the model a question that triggers the function call.
  final userPrompt = 'Do you know the meaning of life?';
  print('User: $userPrompt');

  final request1 = GenerateContentRequest(
    model: 'models/gemini-1.5-pro-latest',
    contents: [
      Content(parts: [
        Part(text: userPrompt)
      ])
    ],
    tools: tools,
  );

  try {
    final response1 = await service.generateContent(request1);
    final responseContent1 = response1.candidates.first.content;
    final functionCallPart =
        responseContent1!.parts.firstWhere((p) => p.functionCall != null);
    final functionCall = functionCallPart.functionCall!;

    print('Model: Function Call: ${functionCall.name}');

    // 3. Execute the function and get the result.
    final functionResult = findTheMeaningOfLife(functionCall.args!.toJson());
    final functionResponse = FunctionResponse(
      name: functionCall.name,
      response: Struct.fromJson(functionResult),
    );

    // 4. Second turn: Send the function response back to the model, including
    //    the original `Content` object with the `thought_signature`.
    final request2 = GenerateContentRequest(
      model: 'models/gemini-1.5-pro-latest',
      contents: [
        // Include the entire history.
        request1.contents.first,
        responseContent1, // This contains the `thought_signature`.
        Content(parts: [
          Part(functionResponse: functionResponse)
        ]),
      ],
      tools: tools,
    );

    final response2 = await service.generateContent(request2);
    final finalResponse = response2.candidates.first.content!.parts.first.text;

    print('Model: $finalResponse');
  } on ServiceException catch (e) {
    print('An API error occurred: ${e.message}');
  } finally {
    client.close();
  }
}
