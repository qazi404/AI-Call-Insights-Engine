// ignore_for_file: prefer_const_constructors, prefer_final_fields, unused_element, avoid_print, no_leading_underscores_for_local_identifiers, prefer_const_literals_to_create_immutables, use_key_in_widget_constructors, library_private_types_in_public_api

import 'package:app_frontend_speech_analyzer/components/app_bar.dart';
import 'package:app_frontend_speech_analyzer/pages/analysis.dart';
import 'package:app_frontend_speech_analyzer/pages/file_upload.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class Testing extends StatelessWidget {
  const Testing({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: TestPage(),
        title: "ABL Muawin",
        routes: {
          '/fileupload': (context) => FileUploadPage(),
          // '/test': (context) => Testing(),
        },
        onGenerateRoute: (settings) {
          if (settings.name!.startsWith('/analysis')) {
            Uri uri = Uri.parse(settings.name!);
            final index = uri.queryParameters['index'];
            return MaterialPageRoute(
              builder: (context) => SpeechDetail(index: index),
            );
          }
          return null;
        });
  }
}

class TestPage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<TestPage> {
  bool _isLoading = true;
  List<dynamic> _data = [];
  List<dynamic> _filteredData = [];
  String _searchQuery = "";

  final Map<String, Color> groupingColor = {
    'credit card': Colors.green,
    'debit card': Colors.greenAccent,
    'myabl digital banking': Color(0xFF020466),
    'branchless banking': Colors.blueAccent,
    'branch/atm': Color(0xFFF46F22),
    'phone banking': Colors.orange,
    'chequebook': Colors.lightGreen,
    'asset management': Colors.deepPurple,
    'transactions': Colors.teal,
    'current account': Colors.indigo,
    'saving account': Colors.pinkAccent,
    'other': const Color.fromRGBO(255, 160, 0, 1)
  };
  final Map<String, Color> sentimentColor = {
    'neutral': const Color.fromARGB(255, 63, 83, 199),
    'negative': const Color.fromARGB(255, 215, 61, 50),
    'positive': Colors.green
  };
  final Map<String, Color> emotionColor = {
    'angry': Colors.red,
    'happy': Colors.green,
    'sad': Colors.orange,
    'frustrated': Colors.red,
    'satisfied': Colors.green,
    'neutral': const Color.fromARGB(255, 63, 83, 199),
    'disappointed': Colors.red,
    'disgusted': Colors.red,
    'bored': Colors.yellow,
    'excited': Colors.green,
    'confused': Colors.yellow,
    'relaxed': Colors.green,
    'curious': Colors.blue,
    'joyful': Colors.green,
    'grateful': Colors.green,
    'hopeful': Colors.green,
  };

  String filter_sentiment_selectedValue = "Neutral"; // Default selection
  final List<String> filter_sentiment_options = [
    "Neutral",
    "Negative",
    "Positive"
  ];
  String filter_sign_selectedValue = "==";
  final List<String> filter_sign_options = [">=", "<=", "=="];

  String _filterInputValue = "";

  String analysisFormat(var input) {
    String resultString = "";
    input = input.replaceAll("'", "\"");
    input = input.replaceAll("\n", "");
    input = input.replaceAll("json", "");
    input = input.replaceAll("```", "");
    var inputJson = jsonDecode(input);

    inputJson.forEach((key, value) {
      resultString += '$key: $value\n';
    });

    return resultString;
  }

  void showCustomToast(BuildContext context) {
    OverlayEntry overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: 50.0,
        right: 20.0,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 10.0,
                  offset: Offset(2, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 12.0),
                Text(
                  'File Deleted Successfully',
                  style: TextStyle(color: Colors.black),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    Overlay.of(context).insert(overlayEntry);

    Future.delayed(Duration(seconds: 2), () {
      overlayEntry.remove();
    });
  }

  // Fetching all Data
  Future<void> _fetchAllRecords() async {
    try {
      final response =
          await http.get(Uri.parse('http://localhost:8000/api/all-records'));

      if (response.statusCode == 200) {
        setState(() {
          final List<dynamic> jsonResponse =
              json.decode(utf8.decode(response.bodyBytes));
          _data = jsonResponse;
          _isLoading = false;
        });
      } else {
        setState(() {
          print("No data fetched");
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching data: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _deleteRecord(int id) async {
    try {
      print(id);
      final response = await http.delete(
          Uri.parse('http://localhost:8000/api/delete-record-by-id/$id'));
      _fetchAllRecords();

      // ignore: use_build_context_synchronously
      showCustomToast(context);

      if (response.statusCode == 200) {
        print('Record deleted successfully');
      } else {
        print('Failed to delete record');
      }
    } catch (e) {
      print('Error deleting record: $e');
    }
  }

  // Function to filter data based on Sentiment
  void filterDataResults(String value) {
    if (value.isEmpty) {
      setState(() {
        print("Value is empty");
        _filteredData = _data;
      });
      return;
    }

    int numericValue = int.parse(value);

    setState(() {
      _filteredData = _data.where((record) {
        try {
          String sentimentString = record['sentiment'];
          String jsonCompatible = sentimentString.replaceAll("'", "\"");
          Map<String, dynamic> sentimentMap = jsonDecode(jsonCompatible);
          Map<String, int> typedSentimentMap =
              Map<String, int>.from(sentimentMap);

          // Extract required sentiment value based on the selected filter
          int sentimentValue =
              typedSentimentMap[filter_sentiment_selectedValue.toLowerCase()] ??
                  0;

          // Apply filtering logic based on the selected comparison operator
          if (filter_sign_selectedValue == ">=") {
            return sentimentValue >= numericValue;
          } else if (filter_sign_selectedValue == "<=") {
            return sentimentValue <= numericValue;
          } else if (filter_sign_selectedValue == "==") {
            return sentimentValue == numericValue;
          }
          return false;
        } catch (e) {
          print('Error filtering data: $e'); // Helpful for debugging
          return false; // Skip records with parsing errors
        }
      }).toList();
    });
  }

  // Function to filter the data based on the search query
  void searchTableResults(String keyword) {
    if (keyword.isEmpty) {
      setState(() {
        _filteredData = _data;
      });
    } else {
      setState(() {
        _filteredData = _data.where((record) {
          return record['id']
                  .toString()
                  .toLowerCase()
                  .contains(keyword.toLowerCase()) ||
              record['filename']
                  .toString()
                  .toLowerCase()
                  .contains(keyword.toLowerCase()) ||
              record['sentiment']
                  .toString()
                  .toLowerCase()
                  .contains(keyword.toLowerCase()) ||
              record['representative_sentiment']
                  .toString()
                  .toLowerCase()
                  .contains(keyword.toLowerCase()) ||
              record['customer_sentiment']
                  .toString()
                  .toLowerCase()
                  .contains(keyword.toLowerCase()) ||
              record['grouping']
                  .toString()
                  .toLowerCase()
                  .contains(keyword.toLowerCase()) ||
              record['emotion']
                  .toString()
                  .toLowerCase()
                  .contains(keyword.toLowerCase()) ||
              record['file_duration']
                  .toString()
                  .toLowerCase()
                  .contains(keyword.toLowerCase());
        }).toList();
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchAllRecords();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _fetchAllRecords();
  }

  @override
  Widget build(BuildContext context) {
    return SelectionArea(
      child: Scaffold(
        appBar: PreferredSize(
            preferredSize: Size.fromHeight(70),
            child: CustomAppBar(
              title: "",
              userMsg: "Welcome!  to Speech Analyzer App",
              isFileupload: false,
            )),

        // ======Body========
        body: Container(
          color: const Color.fromARGB(255, 251, 253, 255),
          child: ListView(
            padding: EdgeInsets.only(bottom: 50),
            children: [
              SizedBox(height: 70),

              if (_isLoading && _data.isNotEmpty)
                Center(child: CircularProgressIndicator())
              else
                Align(
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.96,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Available Call Records",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          children: [
                            // FILTER BUTTON
                            // Container(
                            //   height: 34,
                            //   width: 140,
                            //   padding: EdgeInsets.symmetric(
                            //       horizontal: 12, vertical: 2),
                            //   decoration: BoxDecoration(
                            //     border: Border.all(color: Colors.grey[600]!),
                            //     borderRadius: BorderRadius.circular(10),
                            //   ),
                            //   child: DropdownButtonHideUnderline(
                            //     child: DropdownButton<String>(
                            //       dropdownColor: Colors.grey[50],
                            //       isExpanded: true,
                            //       value: filter_sentiment_selectedValue,
                            //       onChanged: (String? newValue) {
                            //         setState(() {
                            //           filter_sentiment_selectedValue = newValue!;
                            //           print(filter_sentiment_selectedValue);
                            //         });
                            //       },
                            //       items: filter_sentiment_options
                            //           .map<DropdownMenuItem<String>>(
                            //               (String value) {
                            //         return DropdownMenuItem<String>(
                            //           value: value,
                            //           child: Text(value),
                            //         );
                            //       }).toList(),
                            //     ),
                            //   ),
                            // ),
                            // ===================================================
                            // SizedBox(width: 4),
                            // Container(
                            //   height: 34,
                            //   width: 60,
                            //   padding: EdgeInsets.symmetric(
                            //       horizontal: 8, vertical: 2),
                            //   decoration: BoxDecoration(
                            //     border: Border.all(color: Colors.grey[600]!),
                            //     borderRadius: BorderRadius.circular(10),
                            //   ),
                            //   child: DropdownButtonHideUnderline(
                            //     child: DropdownButton<String>(
                            //       dropdownColor: Colors.grey[50],
                            //       isExpanded: true,
                            //       value: filter_sign_selectedValue,
                            //       onChanged: (String? newValue) {
                            //         setState(() {
                            //           filter_sign_selectedValue = newValue!;
                            //         });
                            //       },
                            //       items: filter_sign_options
                            //           .map<DropdownMenuItem<String>>(
                            //               (String value) {
                            //         return DropdownMenuItem<String>(
                            //           value: value,
                            //           child: Text(value),
                            //         );
                            //       }).toList(),
                            //     ),
                            //   ),
                            // ),
                            SizedBox(width: 4),
                            // SizedBox(
                            //   width: 80,
                            //   height: 32,
                            //   child: TextField(
                            //       keyboardType: TextInputType.number,
                            //       inputFormatters: [
                            //         FilteringTextInputFormatter.digitsOnly
                            //       ],
                            //       onChanged: (value) {
                            //         setState(() {
                            //           _filterInputValue = value;
                            //           print(_data[0]['sentiment']);
                            //           print(_data[0]['sentiment'].runtimeType);

                            //           // searchTableResults(
                            //           //     _searchQuery);
                            //           filterDataResults(_filterInputValue);
                            //         });
                            //       },
                            //       decoration: InputDecoration(
                            //         hintText: "  value",
                            //         hintStyle: TextStyle(
                            //             color: Colors.grey, fontSize: 13),
                            //         border: OutlineInputBorder(
                            //             borderRadius: BorderRadius.circular(6)),
                            //         contentPadding:
                            //             EdgeInsets.symmetric(vertical: 3),
                            //       )),
                            // ),

                            // Folder Upload Button.
                            // ElevatedButton(
                            //   onPressed: () {
                            //     Navigator.pushNamed(context, '/fileupload');
                            //   },
                            //   style: ElevatedButton.styleFrom(
                            //       padding: EdgeInsets.symmetric(horizontal: 13),
                            //       backgroundColor:
                            //           const Color.fromARGB(255, 4, 39, 91),
                            //       foregroundColor: Colors.white,
                            //       shape: RoundedRectangleBorder(
                            //           borderRadius: BorderRadius.circular(6))),
                            //   child: Row(
                            //     children: [
                            //       Icon(
                            //         Icons.add,
                            //         size: 16,
                            //         color: Colors.white,
                            //       ),
                            //       SizedBox(width: 2),
                            //       Text("Upload Folder"),
                            //     ],
                            //   ),
                            // ),
                            SizedBox(width: 36),

                            // ==== Search Bar ====
                            SizedBox(
                              width: 190,
                              height: 32,
                              child: TextField(
                                  onChanged: (value) {
                                    setState(() {
                                      _searchQuery = value;

                                      searchTableResults(
                                          _searchQuery); // Call the search function
                                    });
                                  },
                                  decoration: InputDecoration(
                                    hintText: " Search Record...",
                                    hintStyle: TextStyle(
                                        color: Colors.grey, fontSize: 13),
                                    prefixIcon: Icon(Icons.search),
                                    border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(6)),
                                    contentPadding:
                                        EdgeInsets.symmetric(vertical: 3),
                                  )),
                            ),
                            // ====================
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              SizedBox(height: 20),

              // Table to show records
              Align(
                alignment: Alignment.center,
                child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      color: const Color.fromARGB(255, 247, 247, 247),
                    ),
                    width: MediaQuery.of(context).size.width * 0.97,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(
                            const Color.fromARGB(255, 4, 39, 91)),
                        columnSpacing: 0, // Adjust the spacing between columns
                        // dataRowHeight: 60.0,

                        dataRowMaxHeight: 98.0, // Adjust the height of each row
                        columns: [
                          DataColumn(
                            label: Container(
                              // color: Colors.pink,
                              constraints: BoxConstraints(
                                  minWidth: MediaQuery.of(context).size.width *
                                      0.03), // Set max width for content
                              child: Text("File ID",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),
                          DataColumn(
                            label: Container(
                              // color: Colors.amber,
                              constraints: BoxConstraints(
                                  minWidth:
                                      MediaQuery.of(context).size.width * 0.10),
                              child: Text("File Name",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),
                          // DataColumn(
                          //   label: Container(
                          //     constraints: BoxConstraints(
                          //         minWidth:
                          //             MediaQuery.of(context).size.width * 0.10),
                          //     child: Text("Creation Time",
                          //         style: TextStyle(
                          //             color: Colors.white,
                          //             fontSize: 15,
                          //             fontWeight: FontWeight.bold)),
                          //   ),
                          // ),
                          DataColumn(
                            label: Container(
                              // color: Colors.green,
                              constraints: BoxConstraints(
                                  minWidth:
                                      MediaQuery.of(context).size.width * 0.07),
                              child: Text("Time Duration",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),
                          DataColumn(
                            label: Container(
                              // color: Colors.red,
                              constraints: BoxConstraints(
                                  minWidth:
                                      MediaQuery.of(context).size.width * 0.09),
                              child: Text("Sentiment Analysis",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),
                          DataColumn(
                            label: Container(
                              // color: Colors.blueGrey,
                              constraints: BoxConstraints(
                                  minWidth:
                                      MediaQuery.of(context).size.width * 0.09),
                              child: Text("Emotion Analysis",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),
                          DataColumn(
                            label: Container(
                              // color: Colors.blueGrey,
                              constraints: BoxConstraints(
                                  minWidth:
                                      MediaQuery.of(context).size.width * 0.09),
                              child: Text("Agent Sentiment",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),
                          DataColumn(
                            label: Container(
                              // color: Colors.blueGrey,
                              constraints: BoxConstraints(
                                  minWidth:
                                      MediaQuery.of(context).size.width * 0.09),
                              child: Text("Customer Sentiment",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),
                          DataColumn(
                            label: Container(
                              // color: const Color.fromARGB(255, 42, 65, 77),
                              constraints: BoxConstraints(
                                  minWidth: MediaQuery.of(context).size.width *
                                      0.105),
                              child: Text("Customer Satisfaction",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),
                          DataColumn(
                            label: Container(
                              // color: const Color.fromARGB(255, 4, 86, 127),
                              constraints: BoxConstraints(
                                  minWidth:
                                      MediaQuery.of(context).size.width * 0.10),
                              child: Text("Agent Actions",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),
                          DataColumn(
                            label: Container(
                              // color: const Color.fromARGB(255, 61, 177, 235),
                              constraints: BoxConstraints(
                                  minWidth:
                                      MediaQuery.of(context).size.width * 0.10),
                              child: Text("Category",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),
                          DataColumn(
                            label: Container(
                              // color: const Color.fromARGB(255, 62, 255, 175),
                              constraints: BoxConstraints(
                                  minWidth: MediaQuery.of(context).size.width *
                                      0.072),
                              child: Text("Show Analysis",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                        rows: (_searchQuery.isEmpty ? _data : _filteredData)
                            .map((record) {
                          return DataRow(
                            cells: [
                              DataCell(
                                Container(
                                  // color: Colors.amber,
                                  constraints: BoxConstraints(maxWidth: 50),
                                  child: Text(
                                    "${record['id'].toString().length == 1 ? 0 : ''}${record['id'].toString()}",
                                    style: TextStyle(fontSize: 13),
                                  ),
                                ),
                              ),
                              DataCell(
                                Container(
                                  // color: Colors.pink,
                                  padding: EdgeInsets.fromLTRB(0, 0, 20, 0),
                                  constraints: BoxConstraints(maxWidth: 150),
                                  child: Text(
                                    record['filename'],
                                    style: TextStyle(fontSize: 13),
                                  ),
                                ),
                              ),
                              // DataCell(
                              //   Container(
                              //     constraints: BoxConstraints(maxWidth: 100),
                              //     child: Text(
                              //       "${record['file_duration'].split(" ").length >= 2 ? record['file_duration'].split(" ")[1] : " "}\n${record['file_duration'].split(" ").length >= 3 ? record['file_duration'].split(" ")[2] : " "}",
                              //     ),
                              //   ),
                              // ),
                              DataCell(
                                Container(
                                  // color: Colors.orange,
                                  constraints: BoxConstraints(maxWidth: 100),
                                  child: Text(
                                    "${record['file_duration'].split(" ")[0]} mins",
                                    style: TextStyle(fontSize: 13),
                                  ),
                                ),
                              ),
                              DataCell(
                                Container(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 5, horizontal: 10),
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: sentimentColor[record['sentiment']
                                              .toString()
                                              .toLowerCase()
                                              .trim()] ??
                                          const Color.fromRGBO(255, 160, 0, 1)),
                                  // color: Colors.brown,
                                  constraints: BoxConstraints(maxWidth: 135),
                                  child: Text(
                                    '${record['sentiment'][0].toUpperCase()}${record['sentiment'].substring(1)}',
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 13.5),
                                  ),
                                ),
                              ),
                              DataCell(
                                Container(
                                  // color: Colors.brown,
                                  constraints: BoxConstraints(maxWidth: 135),
                                  child: Text(
                                      '${record['emotion'][0].toUpperCase()}${record['emotion'].substring(1)}',
                                      style: TextStyle(
                                          fontSize: 13.5,
                                          color: emotionColor[record['emotion']
                                                  .toString()
                                                  .toLowerCase()
                                                  .trim()] ??
                                              const Color.fromRGBO(
                                                  255, 160, 0, 1))),
                                ),
                              ),
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  // color: const Color.fromARGB(255, 233, 219, 214),
                                  constraints:
                                      const BoxConstraints(maxWidth: 135),
                                  child: Text(
                                      record['representative_sentiment']
                                          .toString()
                                          .trim(),
                                      // 'Frustrated and Disatisfied',
                                      style: TextStyle(fontSize: 13)),
                                ),
                              ),
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  // color: const Color.fromARGB(255, 233, 219, 214),
                                  constraints:
                                      const BoxConstraints(maxWidth: 140),
                                  child: Text(
                                    record['customer_sentiment']
                                        .toString()
                                        .trim(),
                                    style: TextStyle(fontSize: 13),
                                  ),
                                ),
                              ),
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 4, horizontal: 4),
                                  // color: const Color.fromARGB(255, 97, 216, 70),
                                  constraints:
                                      const BoxConstraints(maxWidth: 156),
                                  child: Text(
                                    record['customer_satisfaction']
                                        .toString()
                                        .trim(),
                                    textAlign: TextAlign.start,
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                              ),
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 4, horizontal: 4),
                                  // color: const Color.fromARGB(255, 171, 60, 19),
                                  constraints:
                                      const BoxConstraints(maxWidth: 150),
                                  child: Text(
                                    record['agent_lineof_action']
                                        .toString()
                                        .trim(),
                                    textAlign: TextAlign.start,
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                              ),
                              DataCell(
                                Container(
                                  // color: Color.fromARGB(255, 62, 191, 255),
                                  constraints: BoxConstraints(maxWidth: 158),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                        vertical: 5, horizontal: 10),
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        color: groupingColor[record['grouping']
                                                .toString()
                                                .toLowerCase()
                                                .trim()] ??
                                            const Color.fromARGB(
                                                255, 33, 2, 210)),
                                    child: Text(
                                      record['grouping'].toString().trim(),
                                      style: TextStyle(
                                          color: Colors.white, fontSize: 13.5),
                                    ),
                                  ),
                                ),
                              ),
                              DataCell(
                                GestureDetector(
                                  onTap: () {
                                    Navigator.pushNamed(context,
                                        '/analysis?index=${record['id']}');
                                  },
                                  child: MouseRegion(
                                    cursor: SystemMouseCursors.click,
                                    child: Container(
                                      // color: Color.fromARGB(255, 107, 149, 170),
                                      constraints: BoxConstraints(
                                        maxWidth: 140,
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        "Show Analysis",
                                        style: TextStyle(
                                            color: Colors.blue[800],
                                            fontSize: 13.5),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    )),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
