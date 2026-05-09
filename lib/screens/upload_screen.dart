import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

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

  Future<void> _pickFile() async {
    final bool isCode = _viewMode == UploadViewMode.uploadCode;
    
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: isCode 
        ? ['py', 'java', 'cpp', 'js', 'dart', 'txt'] 
        : ['pdf', 'docx', 'pptx', 'txt'],
    );

    if (result != null) {
      setState(() {
        _selectedFileName = result.files.single.name;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: _buildCurrentView(),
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
                    gradient: [const Color(0xFF6366F1), const Color(0xFF818CF8)],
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
                    subtitle: 'Supports: PDF, DOCX, PPTX',
                    gradient: [const Color(0xFF10B981), const Color(0xFF34D399)],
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
                onPressed: () => setState(() => _viewMode = UploadViewMode.selection),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white70, size: 20),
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
                    ? (isCode ? const Color(0xFF6366F1) : const Color(0xFF10B981))
                    : Colors.white10,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    _selectedFileName != null ? Icons.check_circle_rounded : Icons.cloud_upload_outlined,
                    color: isCode ? const Color(0xFF6366F1) : const Color(0xFF10B981),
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
                      : (isCode ? 'Select a code file from your device' : 'Select a PDF or DOCX file'),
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
                onPressed: () => setState(() => _viewMode = UploadViewMode.selection),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white70, size: 20),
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
                        Icon(isCode ? Icons.code_rounded : Icons.description_outlined, color: Colors.blue.shade400, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          isCode ? 'Code Editor' : 'Text Editor',
                          style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Icon(Icons.copy_rounded, color: Colors.white.withOpacity(0.3), size: 18),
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
                    style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.5, fontFamily: 'monospace'),
                    decoration: InputDecoration(
                      hintText: isCode ? 'Paste your code here to detect plagiarism...' : 'Paste your text here to detect plagiarism...',
                      hintStyle: TextStyle(color: Colors.white.withOpacity(0.2)),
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
        color: enabled ? Colors.blue.withOpacity(0.2) : Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: enabled ? Colors.blue.withOpacity(0.5) : Colors.white10),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? () {} : null,
          borderRadius: BorderRadius.circular(20),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.check_circle_outline_rounded, 
                  color: enabled ? Colors.blue.shade400 : Colors.white.withOpacity(0.2), 
                  size: 20
                ),
                const SizedBox(width: 12),
                Text(
                  'Detect Plagiarism',
                  style: TextStyle(
                    color: enabled ? Colors.white : Colors.white.withOpacity(0.2),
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
              style: const TextStyle(
                color: Colors.white38,
                fontSize: 13,
              ),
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
