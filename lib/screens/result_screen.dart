import 'dart:ui';
import 'package:flutter/material.dart';

class PlagiarismResultScreen extends StatefulWidget {
  final double plagiarismPercentage;
  final String? matchedFileName;
  final String analyzedText;
  final String sourceName; // e.g. "code_upload.py" or "pasted_text"

  const PlagiarismResultScreen({
    super.key,
    required this.plagiarismPercentage,
    this.matchedFileName,
    required this.analyzedText,
    required this.sourceName,
  });

  @override
  State<PlagiarismResultScreen> createState() => _PlagiarismResultScreenState();
}

class _PlagiarismResultScreenState extends State<PlagiarismResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _progressAnimation = Tween<double>(
      begin: 0,
      end: widget.plagiarismPercentage / 100,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Color _getSeverityColor(double score) {
    if (score < 20) return const Color(0xFF10B981); // Emerald (Low/Safe)
    if (score < 50) return const Color(0xFFF59E0B); // Amber (Moderate)
    return const Color(0xFFEF4444); // Rose/Red (High Plagiarism)
  }

  String _getSeverityLabel(double score) {
    if (score < 20) return "LOW SIMILARITY";
    if (score < 50) return "MODERATE MATCH";
    return "HIGH PLAGIARISM";
  }

  String _getSeverityDescription(double score) {
    if (score < 20) {
      return "The document shows little to no similarity with our reference database. Safe to proceed.";
    }
    if (score < 50) {
      return "Moderate match found. Please verify the cited sources or ensure proper referencing is used.";
    }
    return "Critical similarity levels detected. This document matches heavily with a reference record in the database.";
  }

  @override
  Widget build(BuildContext context) {
    final severityColor = _getSeverityColor(widget.plagiarismPercentage);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F172A), // Deep Navy
              Color(0xFF1E1B4B), // Deep Indigo
              Color(0xFF312E81), // Indigo
            ],
          ),
        ),
        child: Stack(
          children: [
            // Ambient blue background glow
            Positioned(
              top: -50,
              right: -50,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.blue.withOpacity(0.08),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
                  child: Container(color: Colors.transparent),
                ),
              ),
            ),
            Positioned(
              bottom: 100,
              left: -80,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: severityColor.withOpacity(0.05),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 70, sigmaY: 70),
                  child: Container(color: Colors.transparent),
                ),
              ),
            ),

            SafeArea(
              child: Column(
                children: [
                  _buildAppBar(),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 16),
                          _buildMatchScoreCard(severityColor),
                          const SizedBox(height: 24),
                          _buildMatchDetailsCard(severityColor),
                          const SizedBox(height: 24),
                          _buildDetectionMethodCard(),
                          const SizedBox(height: 24),
                          _buildAnalyzedTextCard(),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const Text(
            'DETECTION REPORT',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 2.0,
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.share_outlined,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchScoreCard(Color severityColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Text(
            _getSeverityLabel(widget.plagiarismPercentage),
            style: TextStyle(
              color: severityColor,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 24),
          AnimatedBuilder(
            animation: _progressAnimation,
            builder: (context, child) {
              final val = _progressAnimation.value;
              return Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 160,
                    height: 160,
                    child: CircularProgressIndicator(
                      value: val,
                      strokeWidth: 12,
                      backgroundColor: Colors.white.withOpacity(0.05),
                      valueColor: AlwaysStoppedAnimation<Color>(severityColor),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${(val * 100).toStringAsFixed(1)}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -1.0,
                        ),
                      ),
                      Text(
                        'similarity',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.4),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          Text(
            _getSeverityDescription(widget.plagiarismPercentage),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchDetailsCard(Color severityColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Source Details',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildDetailRow(
            icon: Icons.article_outlined,
            label: 'Analyzed Source',
            value: widget.sourceName,
          ),
          const Divider(color: Colors.white10, height: 24),
          _buildDetailRow(
            icon: Icons.find_in_page_outlined,
            label: 'Matched File',
            value: widget.matchedFileName ?? 'No Match Found',
            valueColor: widget.matchedFileName != null ? severityColor : Colors.white54,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    Color valueColor = Colors.white,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.white70, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.4),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: valueColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  bool get _isCode => 
      widget.sourceName.endsWith('.py') ||
      widget.sourceName.endsWith('.java') ||
      widget.sourceName.endsWith('.cpp') ||
      widget.sourceName.endsWith('.js') ||
      widget.sourceName.endsWith('.dart') ||
      widget.sourceName.toLowerCase().contains('code');

  Widget _buildDetectionMethodCard() {
    final bool codeMode = _isCode;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                codeMode ? Icons.terminal_rounded : Icons.psychology_outlined, 
                color: codeMode ? const Color(0xFF6366F1) : const Color(0xFF10B981),
                size: 22,
              ),
              const SizedBox(width: 10),
              Text(
                codeMode ? 'Code Analysis Engine' : 'NLP Text Analysis Engine',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            codeMode 
              ? 'Phase 4: Lexical Tokenization & Jaccard Set Overlap'
              : 'Phase 3: TF-IDF Weights & Angular Cosine Similarity',
            style: TextStyle(
              color: codeMode ? const Color(0xFF818CF8) : const Color(0xFF34D399),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            codeMode
              ? 'Identifiers are stripped of comments/literals, mapped to sequential VAR_N placeholders to mask renames, hashed into overlapping 3-gram sets, and matched via Jaccard intersection ratios.'
              : 'Common stop words are removed, punctuation normalized, text vectorized relative to corpus frequency weights, and similarity calculated via angular vector cosines.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyzedTextCard() {
    final bool codeMode = _isCode;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            codeMode ? 'Analyzed Source Code Preview' : 'Analyzed Content Preview',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.25),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (codeMode)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Row(
                      children: [
                        Container(width: 8, height: 8, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFEF4444))),
                        const SizedBox(width: 6),
                        Container(width: 8, height: 8, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFF59E0B))),
                        const SizedBox(width: 6),
                        Container(width: 8, height: 8, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF10B981))),
                        const SizedBox(width: 12),
                        Text(
                          widget.sourceName,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.3),
                            fontSize: 11,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                  ),
                if (codeMode)
                  const Divider(color: Colors.white10, height: 1),
                Container(
                  padding: const EdgeInsets.all(16),
                  height: 200,
                  width: double.infinity,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Text(
                      widget.analyzedText,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 13,
                        height: 1.6,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
