import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import '../utils/server_config.dart';
import 'result_screen.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

enum UploadViewMode { selection, uploadCode, uploadText, pasteCode, pasteText }

class _UploadScreenState extends State<UploadScreen> {
  UploadViewMode _viewMode = UploadViewMode.selection;
  final TextEditingController _pasteController = TextEditingController();
  String? _selectedFileName;
  PlatformFile? _selectedFile;
  bool _isLoading = false;
  String _loadingMessage = '';
  
  String get _baseUrl => ServerConfig.baseUrl;

  void _showServerSettingsDialog() {
    final TextEditingController ipController = TextEditingController(
      text: ServerConfig.serverIp,
    );
    final TextEditingController portController = TextEditingController(
      text: ServerConfig.serverPort,
    );

    showDialog(
      context: context,
      builder: (context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: AlertDialog(
            backgroundColor: const Color(0xFF1E1B4B).withOpacity(0.95),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
              side: const BorderSide(color: Colors.white10),
            ),
            title: const Row(
              children: [
                Icon(Icons.dns_rounded, color: Color(0xFF6366F1)),
                SizedBox(width: 12),
                Text(
                  'Server IP Settings',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "If you are using a physical phone, you must enter your computer's local IP address (e.g. 192.168.1.15) to connect to your Flask backend.",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Host IP Address',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: TextField(
                    controller: ipController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'e.g. 192.168.1.50 or 10.0.2.2',
                      hintStyle: TextStyle(color: Colors.white24),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Port',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: TextField(
                    controller: portController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: '5000',
                      hintStyle: TextStyle(color: Colors.white24),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.white38),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: TextButton(
                  onPressed: () {
                    setState(() {
                      ServerConfig.serverIp = ipController.text.trim();
                      ServerConfig.serverPort = portController.text.trim();
                    });
                    Navigator.pop(context);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: const Color(0xFF10B981),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        content: Row(
                          children: [
                            const Icon(
                              Icons.check_circle_outline_rounded,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Backend URL updated to: ${ServerConfig.baseUrl}',
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'Save Settings',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<String?> _discoverActiveServer() async {
    return await ServerConfig.discoverActiveServer();
  }


  Future<void> _pickFile() async {
    final bool isCode = _viewMode == UploadViewMode.uploadCode;

    FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: isCode
          ? ['py', 'java', 'cpp', 'js', 'dart', 'txt']
          : ['pdf', 'docx', 'pptx', 'txt'],
    );

    if (result != null) {
      setState(() {
        _selectedFile = result.files.single;
        _selectedFileName = result.files.single.name;
      });
    }
  }

  Future<void> _startDetection() async {
    setState(() {
      _isLoading = true;
      _loadingMessage = 'Preparing analysis...';
    });

    try {
      setState(() {
        _loadingMessage = 'Locating active Semantix server...';
      });

      final String? activeBaseUrl = await _discoverActiveServer();
      if (activeBaseUrl == null) {
        throw Exception(
          'Could not connect to the Semantix backend.\n\n'
          'Please ensure:\n'
          '1. The Flask server is started by running "python backend/app.py" on your computer.\n'
          '2. If you are on a physical phone, verify both your phone and laptop are on the same Wi-Fi network.',
        );
      }

      String extractedText = '';
      String sourceName = '';

      if (_viewMode == UploadViewMode.uploadCode ||
          _viewMode == UploadViewMode.uploadText) {
        if (_selectedFile == null) {
          throw Exception('No file has been selected.');
        }

        sourceName = _selectedFile!.name;
        setState(() {
          _loadingMessage = 'Uploading and extracting text...';
        });

        // 1. Upload the file to extract text
        var request = http.MultipartRequest(
          'POST',
          Uri.parse('$_baseUrl/upload'),
        );

        if (_selectedFile!.path != null) {
          request.files.add(
            await http.MultipartFile.fromPath('file', _selectedFile!.path!),
          );
        } else if (_selectedFile!.bytes != null) {
          request.files.add(
            http.MultipartFile.fromBytes(
              'file',
              _selectedFile!.bytes!,
              filename: _selectedFile!.name,
            ),
          );
        } else {
          throw Exception('File data could not be read.');
        }

        var streamedResponse = await request.send();
        var response = await http.Response.fromStream(streamedResponse);

        if (response.statusCode != 200) {
          final errBody = json.decode(response.body);
          throw Exception(
            errBody['error'] ?? 'Failed to extract text from file.',
          );
        }

        final responseData = json.decode(response.body);
        extractedText = responseData['extracted_text'] ?? '';
      } else {
        sourceName = _viewMode == UploadViewMode.pasteCode
            ? 'Pasted Code'
            : 'Pasted Text';
        extractedText = _pasteController.text;
      }

      if (extractedText.trim().isEmpty) {
        throw Exception('The extracted or pasted content is empty.');
      }

      final bool isCode =
          _viewMode == UploadViewMode.uploadCode ||
          _viewMode == UploadViewMode.pasteCode;

      setState(() {
        _loadingMessage = isCode
            ? 'Running structural code Jaccard analysis...'
            : 'Comparing with local text dataset...';
      });

      // 2. Perform dynamic endpoint matching (detect/code or detect/text)
      var response = await http.post(
        Uri.parse(isCode ? '$_baseUrl/detect/code' : '$_baseUrl/detect/text'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'text': extractedText}),
      );

      if (response.statusCode != 200) {
        final errBody = json.decode(response.body);
        throw Exception(errBody['error'] ?? 'Comparison failed.');
      }

      final resultData = json.decode(response.body);
      final double plagiarismPercentage =
          (resultData['plagiarism_percentage'] as num).toDouble();
      final String? matchedFileName = resultData['matched_file_name'];

      setState(() {
        _isLoading = false;
      });

      // Navigate to PlagiarismResultScreen
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PlagiarismResultScreen(
              plagiarismPercentage: plagiarismPercentage,
              matchedFileName: matchedFileName,
              analyzedText: extractedText,
              sourceName: sourceName,
            ),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            content: Row(
              children: [
                const Icon(Icons.error_outline_rounded, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    e.toString().replaceAll('Exception:', '').trim(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _buildCurrentView(),
        ),
        if (_isLoading)
          Positioned.fill(
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  color: Colors.black.withOpacity(0.6),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 40,
                      ),
                      margin: const EdgeInsets.symmetric(horizontal: 40),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1B4B).withOpacity(0.8),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: Colors.white10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 30,
                            offset: const Offset(0, 15),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(
                            width: 60,
                            height: 60,
                            child: CircularProgressIndicator(
                              strokeWidth: 5,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFF6366F1),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'SEMANTIX ENGINE',
                            style: TextStyle(
                              color: Color(0xFF6366F1),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2.0,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _loadingMessage,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCurrentView() {
    switch (_viewMode) {
      case UploadViewMode.selection:
        return _buildSelectionView();
      case UploadViewMode.uploadCode:
      case UploadViewMode.uploadText:
        return _buildUploadOnlyView();
      case UploadViewMode.pasteCode:
      case UploadViewMode.pasteText:
        return _buildPasteOnlyView();
    }
  }

  Widget _buildSelectionView() {
    return SingleChildScrollView(
      key: const ValueKey('selection'),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 140),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'New Submission',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Upload or paste content for analysis',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(
                  Icons.dns_rounded,
                  color: Colors.blueAccent,
                  size: 24,
                ),
                onPressed: _showServerSettingsDialog,
                tooltip: 'Configure Backend IP',
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Upload Methods Grid
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() {
                    _viewMode = UploadViewMode.uploadCode;
                    _selectedFileName = null;
                  }),
                  child: _buildUploadCard(
                    title: 'CODE FILES',
                    icon: Icons.computer_rounded,
                    buttonText: 'Browse Code',
                    subtitle: 'Supports: Python, Java, C++',
                    gradient: [
                      const Color(0xFF6366F1),
                      const Color(0xFF818CF8),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() {
                    _viewMode = UploadViewMode.uploadText;
                    _selectedFileName = null;
                  }),
                  child: _buildUploadCard(
                    title: 'DOCUMENT FILES',
                    icon: Icons.layers_rounded,
                    buttonText: 'Browse Docs',
                    subtitle: 'Supports: PDF, DOCX',
                    gradient: [
                      const Color(0xFF10B981),
                      const Color(0xFF34D399),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 40),

          // Paste Section
          const Text(
            'Or Paste Directly',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() {
                    _viewMode = UploadViewMode.pasteCode;
                    _pasteController.clear();
                  }),
                  child: _buildPasteCard(
                    hint: 'Paste Code Here',
                    icon: Icons.code_rounded,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() {
                    _viewMode = UploadViewMode.pasteText;
                    _pasteController.clear();
                  }),
                  child: _buildPasteCard(
                    hint: 'Paste Text Here',
                    icon: Icons.edit_note_rounded,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 48),

          // Action Button
          _buildStartAnalysisButton(),
          const SizedBox(height: 16),
          Center(
            child: Text(
              'Ready for upload',
              style: TextStyle(
                color: Colors.white.withOpacity(0.3),
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadOnlyView() {
    final bool isCode = _viewMode == UploadViewMode.uploadCode;
    return SingleChildScrollView(
      key: ValueKey(isCode ? 'upload_code' : 'upload_text'),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 140),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () =>
                    setState(() => _viewMode = UploadViewMode.selection),
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white70,
                  size: 20,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                isCode ? 'Code Detection' : 'Text Detection',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Upload Document Button
          GestureDetector(
            onTap: _pickFile,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: _selectedFileName != null
                      ? (isCode
                            ? const Color(0xFF6366F1)
                            : const Color(0xFF10B981))
                      : Colors.white10,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    _selectedFileName != null
                        ? Icons.check_circle_rounded
                        : Icons.cloud_upload_outlined,
                    color: isCode
                        ? const Color(0xFF6366F1)
                        : const Color(0xFF10B981),
                    size: 48,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _selectedFileName ?? 'Upload Document',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _selectedFileName != null
                        ? 'File selected successfully'
                        : (isCode
                              ? 'Select a code file from your device'
                              : 'Select a PDF or DOCX file'),
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.3),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 40),
          _buildDetectButton(enabled: _selectedFileName != null),
        ],
      ),
    );
  }

  Widget _buildPasteOnlyView() {
    final bool isCode = _viewMode == UploadViewMode.pasteCode;
    return SingleChildScrollView(
      key: ValueKey(isCode ? 'paste_code' : 'paste_text'),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 140),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () =>
                    setState(() => _viewMode = UploadViewMode.selection),
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white70,
                  size: 20,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                isCode ? 'Paste Code' : 'Paste Text',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Paste Area
          Container(
            padding: const EdgeInsets.all(20),
            height: 400,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.03),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isCode
                              ? Icons.code_rounded
                              : Icons.description_outlined,
                          color: Colors.blue.shade400,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isCode ? 'Code Editor' : 'Text Editor',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.copy_rounded,
                        color: Colors.white.withOpacity(0.3),
                        size: 18,
                      ),
                      onPressed: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: TextField(
                    controller: _pasteController,
                    onChanged: (val) => setState(() {}),
                    maxLines: null,
                    expands: true,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.5,
                      fontFamily: 'monospace',
                    ),
                    decoration: InputDecoration(
                      hintText: isCode
                          ? 'Paste your code here to detect plagiarism...'
                          : 'Paste your text here to detect plagiarism...',
                      hintStyle: TextStyle(
                        color: Colors.white.withOpacity(0.2),
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),
          _buildDetectButton(enabled: _pasteController.text.isNotEmpty),
        ],
      ),
    );
  }

  Widget _buildDetectButton({bool enabled = false}) {
    return Container(
      width: double.infinity,
      height: 64,
      decoration: BoxDecoration(
        color: enabled
            ? Colors.blue.withOpacity(0.2)
            : Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: enabled ? Colors.blue.withOpacity(0.5) : Colors.white10,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? _startDetection : null,
          borderRadius: BorderRadius.circular(20),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.check_circle_outline_rounded,
                  color: enabled
                      ? Colors.blue.shade400
                      : Colors.white.withOpacity(0.2),
                  size: 20,
                ),
                const SizedBox(width: 12),
                Text(
                  'Detect Plagiarism',
                  style: TextStyle(
                    color: enabled
                        ? Colors.white
                        : Colors.white.withOpacity(0.2),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUploadCard({
    required String title,
    required IconData icon,
    required String buttonText,
    required String subtitle,
    required List<Color> gradient,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: gradient[0].withOpacity(0.8),
              fontSize: 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: gradient[0].withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: gradient[0], size: 40),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: gradient[0].withOpacity(0.5)),
            ),
            child: Center(
              child: Text(
                buttonText,
                style: TextStyle(
                  color: gradient[0],
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.3),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasteCard({required String hint, required IconData icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white38, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              hint,
              style: const TextStyle(color: Colors.white38, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStartAnalysisButton() {
    return Container(
      width: double.infinity,
      height: 64,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF3B82F6)],
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(32),
          child: const Center(
            child: Text(
              'Start Analysis',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
