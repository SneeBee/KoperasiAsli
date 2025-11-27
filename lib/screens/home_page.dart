import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  late double _topPosition;
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _expanded = false;

  final double _topMin = 130;
  final double _bottomOffset = 300;
  final double _bottomBarHeight = 90;
  final double _kotakKecilTop = 140;
  final double _kotakKecilHeight = 50;
  final double _marginBelowKotakKecil = 16;

  @override
  void initState() {
    super.initState();
    _topPosition = _kotakKecilTop + _kotakKecilHeight + _marginBelowKotakKecil + 20;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  double _getMaxTop(double screenHeight) {
    return screenHeight - _bottomOffset - _bottomBarHeight;
  }

  void _animatePanel(double from, double to) {
    _animation = Tween<double>(begin: from, end: to).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    )..addListener(() {
        setState(() {
          _topPosition = _animation.value;
        });
      });
    _controller.forward(from: 0);
  }

  void _onDragUpdate(DragUpdateDetails details, double screenHeight) {
    setState(() {
      _topPosition += details.delta.dy;
      double maxTop = _getMaxTop(screenHeight);
      if (_topPosition < _topMin) _topPosition = _topMin;
      if (_topPosition > maxTop) _topPosition = maxTop;
    });
  }

  void _onDragEnd(double screenHeight) {
    double maxTop = _getMaxTop(screenHeight);
    double midpoint = (_topMin + maxTop) / 2;

    if (_topPosition < midpoint) {
      _animatePanel(_topPosition, _topMin);
      _expanded = true;
    } else {
      _animatePanel(_topPosition, maxTop);
      _expanded = false;
    }
  }

  void _togglePanel() {
    final screenHeight = MediaQuery.of(context).size.height;
    double maxTop = _getMaxTop(screenHeight);

    if (_expanded) {
      _animatePanel(_topPosition, maxTop);
      _expanded = false;
    } else {
      _animatePanel(_topPosition, _topMin);
      _expanded = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double maxTop = _getMaxTop(screenHeight);

    // progress animasi kotak kecil
    double progress = (_topPosition - _topMin) / (maxTop - _topMin);
    progress = progress.clamp(0.0, 1.0);
    double translateY = progress * 20;
    double scale = 1 + progress * 0.15;
    double opacity = 0.7 + progress * 0.3;
    double shadowBlur = 4 + progress * 6;

    return Stack(
      children: [
        Container(color: Colors.blue[800]),

        // Header saldo
        SafeArea(
          child: Container(
            height: 100,
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Rp 5.338.961",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Saldo dummy (belum connect)",
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Align(
                    alignment: Alignment.bottomRight,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Kotak kecil
        Positioned(
          top: _kotakKecilTop + translateY,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(4, (_) {
              return Transform.scale(
                scale: scale,
                child: Opacity(
                  opacity: opacity,
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: shadowBlur,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),

        // Panel putih draggable
        Positioned(
          top: _topPosition,
          left: 0,
          right: 0,
          height: screenHeight - _topPosition - _bottomBarHeight,
          child: GestureDetector(
            onVerticalDragUpdate: (details) => _onDragUpdate(details, screenHeight),
            onVerticalDragEnd: (_) => _onDragEnd(screenHeight),
            onTap: _togglePanel,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 100),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    Container(
                      width: 200,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 180,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: 5,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: EdgeInsets.only(left: index == 0 ? 0 : 16),
                            child: Container(
                              width: MediaQuery.of(context).size.width - 32,
                              decoration: BoxDecoration(
                                color: Colors.blue[100],
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Center(
                                child: Text(
                                  "Event ${index + 1}",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue[800],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildInputField("Masukkan..."),
                    const SizedBox(height: 10),
                    _buildInputField("Masukkan lagi..."),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInputField(String hint) {
    return TextField(
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.grey[200],
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
