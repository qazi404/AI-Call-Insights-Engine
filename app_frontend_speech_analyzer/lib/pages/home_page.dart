// ignore_for_file: use_key_in_widget_constructors, library_private_types_in_public_api, prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:app_frontend_speech_analyzer/components/app_bar.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

final Map<String, Color> groupingColor = {
  'credit card': Colors.green,
  'debit card': const Color.fromARGB(255, 56, 131, 95),
  'myabl digital banking': Color(0xFF020466),
  'branchless banking': const Color.fromARGB(255, 45, 109, 221),
  'branch/atm': Color(0xFFF46F22),
  'phone banking': Colors.orange,
  'chequebook': Colors.lightGreen,
  'asset management': const Color.fromARGB(255, 81, 46, 140),
  'transactions': Colors.teal,
  'current account': Colors.indigo,
  'saving account': Colors.pinkAccent,
  'other': const Color.fromARGB(255, 220, 140, 0)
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

class HomePage extends StatefulWidget {
  final String? username;
  const HomePage({Key? key, this.username}) : super(key: key);
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = true;
  List<dynamic> _data = [];
  List<dynamic> _filteredData = [];
  String _searchQuery = "";
  int _rowsPerPage = PaginatedDataTable.defaultRowsPerPage;
  String? errorMsg;

  // Function to filter the data based on the search query
  void searchInTable(String keyword) {
    if (keyword.isEmpty) {
      setState(() {
        _filteredData = _data;
      });
    } else {
      setState(() {
        _filteredData = _data
            .where((record) {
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
            })
            .toList()
            .reversed
            .toList();
      });
    }
  }

  // Fetching all Data
  Future<void> _fetchAllRecords() async {
    try {
      // final response = await http.get(Uri.parse('http://localhost:8000/api/all-records'));
      String url = dotenv.get("BACKEND_URL");
      if (_data.isEmpty) {
        final response = await http.get(Uri.parse('$url/api/all-records'));

        if (response.statusCode == 200) {
          setState(() {
            errorMsg = null;
            final List<dynamic> jsonResponse =
                json.decode(utf8.decode(response.bodyBytes));
            _data = jsonResponse.reversed.toList();
            _filteredData = _data;
            _isLoading = false;
          });
        } else {
          setState(() {
            errorMsg = "No data is fetched";
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      errorMsg = "Error fetching data (Server Error)";
      setState(() {
        _isLoading = false;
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
    // Removed: ModalRoute result-based refresh logic. Now handled via Navigator result in _navigateToFileUpload.
  }

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(0,
          duration: Duration(milliseconds: 700), curve: Curves.easeInOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenThreshold = 900;
    return Scaffold(
      appBar: PreferredSize(
          preferredSize: Size.fromHeight(70),
          child: CustomAppBar(
            title: "",
            userMsg:
                "Welcome! ${widget.username != null ? '${widget.username}' : ''}",
            isFileupload: false,
          )),
      body: SelectionArea(
        child: Container(
          color: const Color.fromARGB(255, 251, 253, 255),
          child: ListView(
            controller: _scrollController,
            padding: const EdgeInsets.only(bottom: 50),
            children: [
              const SizedBox(height: 45),
              if (_isLoading)
                SizedBox(
                  height: MediaQuery.of(context).size.height,
                  width: double.infinity,
                  child: const Center(child: CircularProgressIndicator()),
                )
              else
                Align(
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: screenWidth > screenThreshold
                        ? MediaQuery.of(context).size.width * 0.97
                        : MediaQuery.of(context).size.width * 0.96,

                    // ======== Data Table ========
                    child: DataTableTheme(
                      data: const DataTableThemeData(
                        dataRowColor: WidgetStatePropertyAll(
                            Color.fromARGB(255, 247, 247, 247)),
                      ),
                      child: PaginatedDataTable(
                        horizontalMargin: 12,
                        // ===== Heading + Search Query ================
                        header: Padding(
                          padding: EdgeInsets.zero,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Available Call Records",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Row(
                                children: [
                                  const SizedBox(width: 7),
                                  // ==== Search Bar ====
                                  SizedBox(
                                    width: 217,
                                    height: 32,
                                    child: TextField(
                                        onChanged: (value) {
                                          setState(() {
                                            _searchQuery = value;
                                            searchInTable(_searchQuery);
                                          });
                                        },
                                        decoration: InputDecoration(
                                          hintText: " Search Record...",
                                          hintStyle: const TextStyle(
                                              color: Colors.grey, fontSize: 13),
                                          prefixIcon: const Icon(Icons.search),
                                          border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(6)),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 3),
                                        )),
                                  ),
                                  // ====================
                                ],
                              ),
                            ],
                          ),
                        ),
                        // =================================

                        // data table
                        columns: [
                          DataColumn(
                            label: Container(
                              // color: Colors.pink,
                              constraints: BoxConstraints(
                                  minWidth: MediaQuery.of(context).size.width *
                                      0.035),
                              child: Text("ID #",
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
                          DataColumn(
                            label: Container(
                              // color: Colors.green,
                              constraints: BoxConstraints(
                                  minWidth: MediaQuery.of(context).size.width *
                                      0.076),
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
                                  minWidth: MediaQuery.of(context).size.width *
                                      0.085),
                              child: Text("Sentiment",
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
                                  minWidth: MediaQuery.of(context).size.width *
                                      0.078),
                              child: Text("Customer \nEmotion",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),
                          // DataColumn(
                          //   label: Container(
                          //     // color: Colors.blueGrey,
                          //     constraints: BoxConstraints(
                          //         minWidth: MediaQuery.of(context).size.width *
                          //             0.099),
                          //     child: Text(" Customer \n Behaviour",
                          //         style: TextStyle(
                          //             color: Colors.white,
                          //             fontSize: 14,
                          //             fontWeight: FontWeight.bold)),
                          //   ),
                          // ),
                          DataColumn(
                            label: Container(
                              // color: const Color.fromARGB(255, 42, 65, 77),
                              constraints: BoxConstraints(
                                  minWidth: MediaQuery.of(context).size.width *
                                      // 0.107),
                                      0.117),
                              child: Text(" Customer \n Satisfaction",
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
                                  minWidth: MediaQuery.of(context).size.width *
                                      0.095),
                              child: Text(" Agent \n Behaviour",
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
                                      MediaQuery.of(context).size.width * 0.12),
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
                                  minWidth: MediaQuery.of(context).size.width *
                                      0.087),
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
                        source: _DataTableSource(
                            _filteredData, context, widget.username),

                        rowsPerPage: _rowsPerPage,
                        onRowsPerPageChanged: (value) {
                          setState(() {
                            _rowsPerPage = value ?? 10;
                          });
                          _scrollToTop();
                        },
                        onPageChanged: (int rowIndex) {
                          _scrollToTop();
                        },
                        columnSpacing: 0,
                        dataRowHeight: 100,
                        showEmptyRows: false,
                        arrowHeadColor: Colors.blue[700],
                        headingRowColor: WidgetStateProperty.all(
                            const Color.fromARGB(255, 4, 39, 91)),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: null,
    );
  }

  // Add this method to handle result from FileUploadPage
  Future<void> _navigateToFileUpload(BuildContext context) async {
    final shouldRefresh = await Navigator.pushNamed(context, '/fileupload');
    if (shouldRefresh == true) {
      await _fetchAllRecords();
    }
  }
}

class _DataTableSource extends DataTableSource {
  final List<dynamic> _data;
  final BuildContext context;
  final String? username;

  _DataTableSource(this._data, this.context, this.username);

  @override
  DataRow getRow(int index) {
    final record = _data[index];

    // Make sure to handle potential null values for each field
    return DataRow(
      cells: [
        DataCell(
          Container(
            // color: Colors.amber,
            constraints: BoxConstraints(minWidth: 50),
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
            padding: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: sentimentColor[
                        record['sentiment'].toString().toLowerCase().trim()] ??
                    const Color.fromRGBO(255, 160, 0, 1)),
            // color: Colors.brown,
            constraints: BoxConstraints(maxWidth: 125),
            child: Text(
              '${record['sentiment'][0].toUpperCase()}${record['sentiment'].substring(1)}',
              style: TextStyle(color: Colors.white, fontSize: 13.5),
            ),
          ),
        ),
        DataCell(
          Container(
            // color: Colors.brown,
            constraints: BoxConstraints(maxWidth: 125),
            child: Text(
                '${record['emotion'][0].toUpperCase()}${record['emotion'].substring(1)}',
                style: TextStyle(
                    fontSize: 13.5,
                    color: sentimentColor[record['sentiment']
                            .toString()
                            .toLowerCase()
                            .trim()] ??
                        const Color.fromRGBO(255, 160, 0, 1))),
          ),
        ),
        // DataCell(
        //   Container(
        //     padding: const EdgeInsets.all(8),
        //     // color: const Color.fromARGB(255, 233, 219, 214),
        //     constraints: const BoxConstraints(maxWidth: 140),
        //     child: Text(
        //       record['customer_sentiment'].toString().trim(),
        //       style: TextStyle(fontSize: 13),
        //     ),
        //   ),
        // ),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
            // color: const Color.fromARGB(255, 97, 216, 70),
            constraints: const BoxConstraints(maxWidth: 158),
            child: Text(
              record['customer_satisfaction'].toString().trim(),
              textAlign: TextAlign.start,
              style: TextStyle(fontSize: 12),
            ),
          ),
        ),
        DataCell(
          Container(
            padding: const EdgeInsets.all(8),
            // color: const Color.fromARGB(255, 233, 219, 214),
            constraints: const BoxConstraints(maxWidth: 135),
            child: Text(record['representative_sentiment'].toString().trim(),
                // 'Frustrated and Disatisfied',
                style: TextStyle(fontSize: 13)),
          ),
        ),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
            // color: const Color.fromARGB(255, 171, 60, 19),
            constraints: const BoxConstraints(maxWidth: 150),
            child: Text(
              record['agent_lineof_action'].toString().trim(),
              textAlign: TextAlign.start,
              style: TextStyle(fontSize: 12),
            ),
          ),
        ),
        DataCell(
          Container(
            // color: Color.fromARGB(255, 62, 191, 255),
            constraints: BoxConstraints(maxWidth: 134),
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 5, horizontal: 8),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: groupingColor[
                          record['grouping'].toString().toLowerCase().trim()] ??
                      const Color.fromARGB(255, 33, 2, 210)),
              child: Text(
                record['grouping'].toString().trim(),
                style: TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
          ),
        ),
        DataCell(
          Container(
            constraints: BoxConstraints(maxWidth: 140),
            alignment: Alignment.center,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: InkWell(
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    '/analysis?index=${record['id']}&username=$username',
                  );
                },
                child: Text(
                  "Show Analysis",
                  style: TextStyle(
                    color: Colors.blue[800],
                    fontSize: 13.5,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => _data.length;

  @override
  int get selectedRowCount => 0;
}

// Helper function to format analysis results
String analysisFormat(var input) {
  if (input == null || input.isEmpty) {
    return "No data available"; // Handle null or empty input
  }

  String resultString = "";
  input = input.replaceAll("'", "\"");
  input = input.replaceAll("\n", "");
  input = input.replaceAll("json", "");
  input = input.replaceAll("```", "");

  try {
    var inputJson = jsonDecode(input);
    inputJson.forEach((key, value) {
      resultString += '$key: $value\n';
    });
  } catch (e) {
    resultString = "Error parsing data"; // Handle JSON parsing errors
  }

  return resultString;
}
