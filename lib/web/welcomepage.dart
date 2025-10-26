//import 'dart:ui_web' as ui;

//import 'package:chewie/chewie.dart';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gif_view/gif_view.dart';
import 'package:http/http.dart' as http;
import 'package:ona/loginlogic.dart';
//import 'package:youtube_player_flutter/youtube_player_flutter.dart';
//import 'dart:html' as html;

import 'package:youtube_player_iframe/youtube_player_iframe.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({Key? key}) : super(key: key);

  @override
  _WelcomePageState createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  //late VideoPlayerController _controller;
  late int staffNum = 0;
  late int claimsNum = 0;
  late int manholesNum = 0;

  @override
  void initState() {
    fetchAnalytics();
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    // _controller.dispose();
  }

  Future<void> fetchAnalytics() async {
    final url = Uri.parse('https://ona.univ-annaba.dz/employees/');
    final urlclaims = Uri.parse('https://ona.univ-annaba.dz/claims/');
    final urlManholes = Uri.parse(
      'https://ona.univ-annaba.dz/analytics/manholes/',
    );
    final token = await getToken();

    if (token == null || token.isEmpty) {
      /*    _showErrorDialog('Authentication token is missing.');
      
      setState(() => isLoading = false); */
      return;
    }

    try {
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );
      final response1 = await http.get(
        urlclaims,
        headers: {'Authorization': 'Bearer $token'},
      );
      final response2 = await http.get(
        urlManholes,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200 &&
          response1.statusCode == 200 &&
          response2.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final jsonData1 = json.decode(response1.body);
        final jsonData2 = json.decode(response2.body);
        setState(() {
          staffNum = jsonData['count'];
          claimsNum = jsonData1['count'];
          manholesNum = jsonData2['total_manholes'].last;
        });
      } else {
        // _showErrorDialog('Failed to fetch claims: ${response.statusCode}');
      }
    } catch (e) {
      // _showErrorDialog('Error fetching claims:   ');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FB),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isLargeScreen = constraints.maxWidth > 820;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                GifView.network(
                  'https://upload.wikimedia.org/wikipedia/commons/4/42/Algeria_flag_animated.gif',
                  height: 50,
                  width: 80,
                ),
                const Text(
                  "People's Democratic Republic Of Algeria",
                  style: TextStyle(fontSize: 24, fontFamily: 'Inter'),
                  textAlign: TextAlign.center,
                ),
                const Text(
                  "ONA Digital Platform (Beta Version)",
                  style: TextStyle(fontSize: 24, fontFamily: 'Inter'),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 10),
                Center(
                  child:
                      isLargeScreen
                          ? Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Expanded(flex: 1, child: _videoyoutube()),
                              const SizedBox(width: 20),
                              Expanded(flex: 1, child: _buildStatisticsCards()),
                            ],
                          )
                          : Column(
                            children: [
                              _buildStatisticsCards(),
                              const SizedBox(height: 16),
                              _videoyoutube(),
                            ],
                          ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatisticsCards() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildStatisticCard(
              "+1000",
              "Interventons",
              Icons.task_alt_outlined,
              0XFF388cee,
            ),
            _buildStatisticCard(
              "$manholesNum",
              "Manholes",
              Icons.circle_rounded,
              0XFF273243,
            ),
          ],
        ),
        const SizedBox(height: 5),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildStatisticCard(
              "$staffNum",
              "Staff",
              Icons.person_outlined,
              0XFF11a56c,
            ),
            _buildStatisticCard(
              "$claimsNum",
              "Claims",
              Icons.sync_problem_outlined,
              0XFFeb3b80,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatisticCard(
    String number,
    String text,
    IconData ico,
    int col,
  ) {
    return Expanded(
      child: Card(
        elevation: 4,
        color: Color(col),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 30),
          child: Column(
            children: [
              Icon(ico, size: 60, color: Colors.white),
              const SizedBox(height: 8),
              Text(
                number,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /*  Widget _buildVideoPlayer() {
    return Card(
      elevation: 4,
      color: Colors.blue,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'Platform Demonstration Video',
              style: TextStyle(
                fontSize: 24,
                fontFamily: 'Inter',
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 10),
            _controller.value.isInitialized
                ? AspectRatio(
                  aspectRatio: _controller.value.aspectRatio,
                  child: Chewie(
                    controller: ChewieController(
                      aspectRatio: _controller.value.aspectRatio,
                      videoPlayerController: _controller,
                      autoPlay: false, // Set to true if you want auto play
                      looping: false, // Set to true if you want looping
                      // Add more Chewie configurations if needed
                    ),
                  ),
                )
                : const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
 */

  Widget _videoyoutube() {
    var controller = YoutubePlayerController(
      params: YoutubePlayerParams(
        mute: false,
        showControls: true,
        showFullscreenButton: true,
      ),
    );

    controller.cueVideoById(videoId: 'bocLlsgPNTA'); // Manual Play

    return Card(
      elevation: 4,
      color: Colors.blue,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'Platform Demonstration Video',
              style: TextStyle(
                fontSize: 24,
                fontFamily: 'Inter',
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 10),
            YoutubePlayer(controller: controller /* aspectRatio: 16 / 9 */),
          ],
        ),
      ),
    );
  }
}
