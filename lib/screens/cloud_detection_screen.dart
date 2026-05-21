import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import '../utils/server_config.dart';

class CloudDetectionScreen extends StatefulWidget {
  const CloudDetectionScreen({super.key});

  @override
  State<CloudDetectionScreen> createState() => _CloudDetectionScreenState();
}

class _CloudDetectionScreenState extends State<CloudDetectionScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _textController = TextEditingController();
  bool _isCodeMode = false;
  bool _isLoading = false;
  String _loadingMessage = '';
  
  String get _baseUrl => ServerConfig.baseUrl;

  // Selected file details
  String? _selectedFileName;
  PlatformFile? _selectedFile;

  // Cloud scan results
  bool _hasResult = false;
  double _plagiarismPercentage = 0.0;
  String _status = '';
  String? _matchedFileName;
  String _engine = '';

  late AnimationController _resultAnimationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _resultAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _resultAnimationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _resultAnimationController.dispose();
    super.dispose();
  }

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

  // Self-healing parallel backend prober
  Future<String?> _discoverActiveServer() async {
    return await ServerConfig.discoverActiveServer();
  }

  Future<void> _pickFile() async {

    FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: _isCodeMode
          ? ['py', 'java', 'cpp', 'js', 'dart', 'txt']
          : ['pdf', 'docx', 'txt'],
    );

    if (result != null) {
      setState(() {
        _selectedFile = result.files.single;
        _selectedFileName = result.files.single.name;
        _textController.text = ''; // Clear typed text if file is uploaded
      });
    }
  }

  Future<void> _executeCloudScan() async {
    String textToScan = _textController.text.trim();

    if (_selectedFile == null && textToScan.isEmpty) {
      _showErrorSnackBar('Please provide text or pick a document file to scan.');
      return;
    }

    setState(() {
      _isLoading = true;
      _loadingMessage = 'Locating active Semantix server...';
      _hasResult = false;
    });

    try {
      // 1. Resolve host IP dynamically
      final String? host = await _discoverActiveServer();
      if (host == null) {
        throw Exception(
          'Could not reach Semantix server.\n'
          'Please ensure Flask is running on your host computer (python backend/app.py).'
        );
      }

      // 2. Extract text if file is selected
      if (_selectedFile != null) {
        setState(() {
          _loadingMessage = 'Extracting content from selected file...';
        });

        var uploadRequest = http.MultipartRequest('POST', Uri.parse('$_baseUrl/upload'));
        if (_selectedFile!.path != null) {
          uploadRequest.files.add(await http.MultipartFile.fromPath('file', _selectedFile!.path!));
        } else if (_selectedFile!.bytes != null) {
          uploadRequest.files.add(http.MultipartFile.fromBytes(
            'file',
            _selectedFile!.bytes!,
            filename: _selectedFile!.name,
          ));
        }

        var streamedResponse = await uploadRequest.send();
        var uploadResponse = await http.Response.fromStream(streamedResponse);

        if (uploadResponse.statusCode != 200) {
          final errBody = json.decode(uploadResponse.body);
          throw Exception(errBody['error'] ?? 'Failed to extract text from file.');
        }

        final uploadData = json.decode(uploadResponse.body);
        textToScan = uploadData['extracted_text'] ?? '';
      }

      if (textToScan.isEmpty) {
        throw Exception('The analyzed document content is empty.');
      }

      setState(() {
        _loadingMessage = 'Uploading to Copyleaks Developer Cloud...';
      });

      // 3. Perform Cloud scanning request
      var scanResponse = await http.post(
        Uri.parse('$_baseUrl/detect/cloud'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'text': textToScan,
          'format': _isCodeMode ? 'code' : 'text',
        }),
      ).timeout(const Duration(seconds: 15));

      if (scanResponse.statusCode != 200) {
        final errBody = json.decode(scanResponse.body);
        throw Exception(errBody['error'] ?? 'Cloud scan submission failed.');
      }

      final scanResult = json.decode(scanResponse.body);
      
      setState(() {
        _plagiarismPercentage = (scanResult['plagiarism_percentage'] as num).toDouble();
        _status = scanResult['status'] ?? 'Completed';
        _matchedFileName = scanResult['matched_file_name'];
        _engine = scanResult['engine'] ?? 'Copyleaks Cloud Engine';
        _isLoading = false;
        _hasResult = true;
      });

      _resultAnimationController.reset();
      _resultAnimationController.forward();

    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorSnackBar(e.toString().replaceAll('Exception: ', ''));
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message, style: const TextStyle(color: Colors.white))),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(double score) {
    if (score < 20) return const Color(0xFF10B981); // Emerald (Low/Unique)
    if (score < 50) return const Color(0xFFF59E0B); // Amber (Moderate)
    return const Color(0xFFEF4444); // Rose (Plagiarism Detected)
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: const Color(0xFF0F172A),
      child: Stack(
        children: [
          // Background ambient flows
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF3B82F6).withOpacity(0.08),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 70, sigmaY: 70),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),
          
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Cloud Engine',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'AI generation & plagiarism cloud scans',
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
                  const SizedBox(height: 24),
                  _buildHeaderBanner(),
                  const SizedBox(height: 24),
                  _buildFormatToggle(),
                  const SizedBox(height: 20),
                  _buildUploadMechanism(),
                  const SizedBox(height: 20),
                  _buildInputTextArea(),
                  const SizedBox(height: 24),
                  _buildExecuteButton(),
                  const SizedBox(height: 32),
                  if (_isLoading) _buildLoaderPanel(),
                  if (_hasResult) _buildResultsPanel(),
                  const SizedBox(height: 120), // Bottom navbar safety gap
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF4F46E5)],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.cloud_done_rounded, color: Colors.white, size: 24),
              SizedBox(width: 8),
              Text(
                'Copyleaks Platform',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'GLOBAL CLOUD PLAGIARISM ENGINE',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.2,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'High-fidelity cognitive scans via enterprise developer clouds.',
            style: TextStyle(
              color: Colors.white60,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormatToggle() {
    return Container(
      width: double.infinity,
      height: 60,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _isCodeMode = false;
                  _selectedFile = null;
                  _selectedFileName = null;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  color: !_isCodeMode ? const Color(0xFF1E293B) : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.article_rounded,
                      color: !_isCodeMode ? Colors.white : Colors.white60,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Document Text',
                      style: TextStyle(
                        color: !_isCodeMode ? Colors.white : Colors.white60,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _isCodeMode = true;
                  _selectedFile = null;
                  _selectedFileName = null;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  color: _isCodeMode ? const Color(0xFF1E293B) : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.code_rounded,
                      color: _isCodeMode ? Colors.white : Colors.white60,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Source Code',
                      style: TextStyle(
                        color: _isCodeMode ? Colors.white : Colors.white60,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadMechanism() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Icon(
            _isCodeMode ? Icons.folder_zip_rounded : Icons.cloud_upload_rounded,
            color: const Color(0xFF3B82F6),
            size: 40,
          ),
          const SizedBox(height: 8),
          Text(
            _selectedFileName ?? 'No file selected',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _selectedFileName != null ? Colors.white : Colors.white38,
              fontSize: 14,
              fontWeight: _selectedFileName != null ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _isCodeMode 
              ? 'Supports: .py, .java, .cpp, .js, .dart'
              : 'Supports: .pdf, .docx, .txt',
            style: TextStyle(
              color: Colors.white.withOpacity(0.3),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _pickFile,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.06),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              elevation: 0,
              side: const BorderSide(color: Colors.white10),
            ),
            icon: const Icon(Icons.file_present_rounded, size: 18),
            label: const Text('Choose Reference File', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildInputTextArea() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.edit_note_rounded, color: Colors.white70, size: 20),
              const SizedBox(width: 8),
              Text(
                _isCodeMode ? 'Paste Code Block' : 'Paste Document Text',
                style: const TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _textController,
            maxLines: 6,
            style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.5),
            decoration: InputDecoration(
              hintText: _isCodeMode
                  ? 'Paste raw script segments here...'
                  : 'Paste paragraphs or article body context here...',
              hintStyle: const TextStyle(color: Colors.white24, fontSize: 13),
              border: InputBorder.none,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExecuteButton() {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3B82F6), Color(0xFF6366F1)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withOpacity(0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : _executeCloudScan,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.rocket_launch_rounded, color: Colors.white),
            SizedBox(width: 12),
            Text(
              'EXECUTE CLOUD PLAGIARISM CHECK',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoaderPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          const SizedBox(
            width: 44,
            height: 44,
            child: CircularProgressIndicator(
              strokeWidth: 4,
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3B82F6)),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _loadingMessage,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsPanel() {
    final statusColor = _getStatusColor(_plagiarismPercentage);
    final isDetected = _plagiarismPercentage >= 20.0;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.03),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.bar_chart_rounded, color: Colors.white60),
                SizedBox(width: 8),
                Text(
                  'COPILEAKS SCAN REPORT',
                  style: TextStyle(
                    color: Colors.white60,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Linear indicator representation for dynamic metrics
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 140,
                  height: 140,
                  child: CircularProgressIndicator(
                    value: _plagiarismPercentage / 100,
                    strokeWidth: 10,
                    backgroundColor: Colors.white.withOpacity(0.05),
                    valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                  ),
                ),
                Column(
                  children: [
                    Text(
                      '${_plagiarismPercentage.toStringAsFixed(1)}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -1.0,
                      ),
                    ),
                    const Text(
                      'Matched',
                      style: TextStyle(
                        color: Colors.white30,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Status Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: statusColor.withOpacity(0.2)),
              ),
              child: Text(
                _status.toUpperCase(),
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  letterSpacing: 1.0,
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            const Divider(color: Colors.white10),
            const SizedBox(height: 16),
            
            _buildResultRow(Icons.dns_rounded, 'Cloud Engine', _engine),
            const SizedBox(height: 12),
            _buildResultRow(
              Icons.find_in_page_rounded, 
              'Closest Match', 
              _matchedFileName ?? 'None Detected'
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.white30, size: 18),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(color: Colors.white30, fontSize: 12),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
