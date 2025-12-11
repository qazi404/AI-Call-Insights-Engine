// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';

class CustomAppBar extends StatefulWidget {
  final String title;
  final String userMsg;
  final bool isFileupload;
  const CustomAppBar(
      {super.key,
      required this.title,
      required this.userMsg,
      required this.isFileupload});

  @override
  State<CustomAppBar> createState() => _CustomAppBarState();
}

class _CustomAppBarState extends State<CustomAppBar> {
  @override
  Widget build(BuildContext context) {
    return AppBar(
        leading: ModalRoute.of(context)?.settings.name != '/'
            ? IconButton(
                icon: Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                ),
                onPressed: () {
                  if (widget.isFileupload) {
                    Navigator.of(context)
                        .pushNamedAndRemoveUntil('/', (route) => false);
                  } else {
                    Navigator.of(context).pop();
                  }
                },
              )
            : null,
        toolbarHeight: 70,
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 4, 39, 91),
        title: Padding(
          padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Logo
              MouseRegion(
                cursor: SystemMouseCursors
                    .click, // This should show the pointer cursor
                child: GestureDetector(
                  onTap: () {
                    if (widget.isFileupload) {
                      Navigator.of(context)
                          .pushNamedAndRemoveUntil('/', (route) => false);
                    } else {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    }
                  },
                  child: Row(
                    children: [
                      ClipOval(
                        child: Image.asset(
                          // 'assets/logo.png',
                          'assets/alliedlogo.png',
                          height: 60,
                          fit: BoxFit.fill,
                        ),
                      ),
                      const SizedBox(
                        width: 10,
                      ),
                      // Heading
                      const Text(
                        " ABL Speech Analyzer",
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 19),
                      )
                    ],
                  ),
                ),
              ),

              //  Right-Side Text
              Text(
                widget.userMsg,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold),
              )
            ],
          ),
        ));
  }
}
