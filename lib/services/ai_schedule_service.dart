import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/task_model.dart';
import '../models/schedule_analysis.dart';

class AiScheduleService extends ChangeNotifier {

  ScheduleAnalysis? _currentAnalysis;
  bool _isLoading = false;
  String? _errorMessage;

  final String _apiKey = ''; // Add your Google AI API key here

  ScheduleAnalysis? get currentAnalysis => _currentAnalysis;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> analyzeSchedule(List<TaskModel> tasks) async {
    print('AI Service: Starting analysis with ${tasks.length} tasks');
    if (_apiKey.isEmpty) {
      print('AI Service: API key is empty - using demo mode');
      // Demo mode for testing without API key
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await Future.delayed(const Duration(seconds: 2)); // Simulate API call

      _currentAnalysis = ScheduleAnalysis(
        conflicts: 'Demo: No scheduling conflicts detected in your current tasks.',
        rankedTasks: 'Demo: 1. High urgency tasks prioritized\n2. Study sessions balanced with rest periods\n3. Energy levels considered for task timing',
        recommendedSchedule: 'Demo Schedule:\n8:00 AM - 9:00 AM: Morning routine\n9:00 AM - 11:00 AM: Focused study session\n11:00 AM - 12:00 PM: Short break\n12:00 PM - 2:00 PM: Continue with scheduled tasks',
        explanation: 'Demo: Your schedule appears well-structured! The AI recommends maintaining regular breaks between study sessions and prioritizing high-urgency tasks early in the day.',
      );
      _isLoading = false;
      notifyListeners();
      return;
    }
    if (tasks.isEmpty) {
      print('AI Service: No tasks to analyze');
      _errorMessage = 'No tasks to analyze';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try{
      print('AI Service: Creating Gemini model');
      final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: _apiKey); // Changed to more stable model
      final taskJson = jsonEncode(tasks.map((t) => t.toJson()).toList());
      print('AI Service: Task JSON: $taskJson');

      final prompt = '''

      You are an Expert Student scheduling assistant. The user has provided the following tasks for their day in JSON format:
      $taskJson

      Your job is to analyze these task, identify any overlaps or conflicts in their start and end times, and suggest a better balanced schedule
      Consider their urgency, importance and required energy level.

      Please provide exactly 4 sections of markdown text:
      1. ### Detected Conflicts
      List any scheduling conflicts or state that there are none
      2. ### Ranked Tasks
      Rank which task need attention first based on urgency, importance and energy, provide a brief reason for each
      3. ### Recommended Schedule
      Provide a revised daily timeline view adjusting the task times to resolve conflicts and balance the student's workload, study time, and rest
      4. ### Explanation
      Explain why this recommendation was made in simple language that a student would easily understand

      Ensure the markdown is well-formatted and easy to read. Do not include extra text outside of these headers.

      ''';

      print('AI Service: Sending request to Gemini');
      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);
      print('AI Service: Received response');

      _currentAnalysis = _parseResponse(response.text ?? '');
      print('AI Service: Analysis completed successfully');

    }catch(e) {
      print('AI Service: Error occurred: $e');
      String errorMsg = 'Failed to analyze schedule';

      if (e.toString().contains('quota') || e.toString().contains('exhausted')) {
        errorMsg = 'API quota exceeded. Please check your Google AI billing/quota limits.';
      } else if (e.toString().contains('503') || e.toString().contains('UNAVAILABLE')) {
        errorMsg = 'AI service is temporarily unavailable. Please try again later.';
      } else if (e.toString().contains('API key')) {
        errorMsg = 'Invalid API key. Please check your Google AI API key.';
      }

      _errorMessage = errorMsg;
    }finally {
      _isLoading = false;
      notifyListeners();
    }

  }
  ScheduleAnalysis _parseResponse(String fullText) {
    String conflicts = "", rankedTasks = "", recommendedSchedule = "", explanation = "";

    final sections = fullText.split('###');
    for (var section in sections) {
      if (section.startsWith('Detected Conflicts')) {
        conflicts = section.replaceFirst('Detected Conflicts', '').trim();
      } else if (section.startsWith('Ranked Tasks')) {
        rankedTasks = section.replaceFirst('Ranked Tasks', '').trim();
      } else if (section.startsWith('Recommended Schedule')) {
        recommendedSchedule = section.replaceFirst('Recommended Schedule', '').trim();
      } else if (section.startsWith('Explanation')) {
        explanation = section.replaceFirst('Explanation', '').trim();
      }
    }
    return ScheduleAnalysis(
        conflicts: conflicts,
        rankedTasks: rankedTasks,
        recommendedSchedule: recommendedSchedule,
        explanation: explanation);
  }

}