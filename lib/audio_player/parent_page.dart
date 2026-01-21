import 'package:flutter/material.dart';

class ParentWidget extends StatefulWidget {
  @override
  _ParentWidgetState createState() => _ParentWidgetState();
}

class _ParentWidgetState extends State<ParentWidget> {
  int count = 0;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Column(
          children: [
            ElevatedButton(
              onPressed: () {
                setState(() {
                  count = count + 1;
                  print('count: $count');
                });
              },
              child: Text("Increase Count"),
            ),
            AnimatedChild(count: count),
          ],
        ),
      ),
    );
  }
}

class AnimatedChild extends StatefulWidget {
  final int count;

  const AnimatedChild({Key? key, required this.count}) : super(key: key);

  @override
  _AnimatedChildState createState() => _AnimatedChildState();
}

class _AnimatedChildState extends State<AnimatedChild>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 1),
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant AnimatedChild oldWidget) {
    super.didUpdateWidget(oldWidget);
    print('didUpdateWidget');

    // 🔥 Detect change in widget property
    if (oldWidget.count != widget.count) {
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text("Count: ${widget.count}", style: TextStyle(fontSize: 24));
  }
}
