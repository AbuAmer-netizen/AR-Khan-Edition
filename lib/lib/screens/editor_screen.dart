import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import '../services/video_editor_service.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final ImagePicker _picker = ImagePicker();
  final VideoEditorService _editorService = VideoEditorService();

  VideoPlayerController? _controller;
  File? _videoFile;
  String? _audioPath;
  String _overlayText = 'AR Khan Singer Studio';
  RangeValues _trimRange = const RangeValues(0, 15);
  double _durationSec = 15;
  bool _isExporting = false;
  String _statusMessage = 'গ্যালারি থেকে একটি ভিডিও সিলেক্ট করুন';

  Future<void> _pickVideo() async {
    final XFile? picked = await _picker.pickVideo(source: ImageSource.gallery);
    if (picked == null) return;

    final file = File(picked.path);
    final controller = VideoPlayerController.file(file);
    await controller.initialize();

    final totalSec = controller.value.duration.inSeconds.toDouble();
    final safeDuration = totalSec > 0 ? totalSec : 15.0;

    setState(() {
      _controller?.dispose();
      _controller = controller;
      _videoFile = file;
      _durationSec = safeDuration;
      _trimRange = RangeValues(0, safeDuration);
      _statusMessage = 'ভিডিও লোড হয়েছে (${safeDuration.toStringAsFixed(1)}s)';
    });

    await _controller?.play();
  }

  Future<void> _pickAudio() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);
    if (result == null || result.files.single.path == null) return;

    setState(() {
      _audioPath = result.files.single.path;
      _statusMessage = 'অডিও যুক্ত হয়েছে: ${result.files.single.name}';
    });
  }

  Future<void> _editOverlayText() async {
    final textController = TextEditingController(text: _overlayText);
    final updated = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('লিরিক্স / টাইটেল টেক্সট'),
        content: TextField(
          controller: textController,
          decoration: const InputDecoration(hintText: 'যেমন: Rasta Dhor - Abu Amer'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('বাতিল'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, textController.text.trim()),
            child: const Text('সেভ'),
          ),
        ],
      ),
    );

    if (updated != null && updated.isNotEmpty) {
      setState(() => _overlayText = updated);
    }
  }

  Future<void> _exportTestProject() async {
    if (_videoFile == null) return;
    setState(() {
      _isExporting = true;
      _statusMessage = 'টেস্ট প্রজেক্ট কনফিগ সেভ হচ্ছে...';
    });

    final summaryPath = await _editorService.saveProjectManifest(
      videoPath: _videoFile!.path,
      audioPath: _audioPath,
      startSec: _trimRange.start,
      endSec: _trimRange.end,
      overlayText: _overlayText,
    );

    setState(() {
      _isExporting = false;
      _statusMessage = 'টেস্ট ম্যানিফেস্ট সেভ হয়েছে:\n$summaryPath';
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isReady = _controller != null && _controller!.value.isInitialized;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AR Studio Editor (v0.1 Test)'),
        actions: [
          IconButton(
            onPressed: _videoFile == null || _isExporting ? null : _exportTestProject,
            icon: const Icon(Icons.save_alt),
            tooltip: 'Export Test Config',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              color: Colors.black,
              child: isReady
                  ? Stack(
                      alignment: Alignment.center,
                      children: [
                        AspectRatio(
                          aspectRatio: _controller!.value.aspectRatio,
                          child: VideoPlayer(_controller!),
                        ),
                        Positioned(
                          bottom: 24,
                          left: 16,
                          right: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            color: Colors.black54,
                            child: Text(
                              _overlayText,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          _statusMessage,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 15),
                        ),
                      ),
                    ),
            ),
          ),
          if (isReady) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Trim Start: ${_trimRange.start.toStringAsFixed(1)}s'),
                      Text('End: ${_trimRange.end.toStringAsFixed(1)}s'),
                    ],
                  ),
                  RangeSlider(
                    values: _trimRange,
                    min: 0,
                    max: _durationSec > 0 ? _durationSec : 15,
                    onChanged: (values) => setState(() => _trimRange = values),
                  ),
                ],
              ),
            ),
          ],
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            color: const Color(0xFF171A22),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _ToolButton(icon: Icons.video_library, label: 'ভিডিও', onTap: _pickVideo),
                _ToolButton(
                  icon: isReady && _controller!.value.isPlaying ? Icons.pause : Icons.play_arrow,
                  label: 'প্লে/পজ',
                  onTap: () {
                    if (!isReady) return;
                    setState(() {
                      _controller!.value.isPlaying
                          ? _controller!.pause()
                          : _controller!.play();
                    });
                  },
                ),
                _ToolButton(icon: Icons.audiotrack, label: 'অডিও', onTap: _pickAudio),
                _ToolButton(icon: Icons.text_fields, label: 'লিরিক্স', onTap: _editOverlayText),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ToolButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
