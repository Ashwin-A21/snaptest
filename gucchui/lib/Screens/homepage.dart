import 'package:flutter/material.dart';
import 'package:flutter_new_app/Screens/FRIENDPROFILE.dart';
import 'package:flutter_new_app/Screens/profilesettingsscreen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_story/flutter_story.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../Models/CARDNOT.dart';
import '../Models/card.dart';

import 'flutterstories.dart';
import 'mainsettingscreen.dart';
import 'call_screen.dart';
import 'bitemoji.dart';
import 'ChatRealtime.dart';
import 'FaceAR.dart';
import 'package:fluttermoji/fluttermoji.dart';
import 'package:flutter_new_app/Screens/version_selection_screen.dart';


class HomePage extends StatefulWidget {


  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Color primaryColor = Colors.deepPurple;

  final Color accentColor = Colors.pinkAccent;

  final Color cardBackgroundColor = Colors.white;

  final Color textColorLight = Colors.white;

  final Color textColorDark = Colors.black87;

  final Color iconColorLight = Colors.white;

  final Color subtleBorderColor = Colors.grey[300]!;


  StoryController storyController = StoryController();
  late List<StoryModel> stories;

  @override
  void initState() {
    super.initState();
    stories = getStories();
    _loadNames();
    _loadIds();
  }

  @override
  void dispose() {
    super.dispose();
    storyController.dispose();
  }

  String userLabel(int storyIndex) {
    String label = "";
    switch (storyIndex) {
      case 1:
        return "Oliver";
      case 2:
        return "Liam";
      case 3:
        return "Benjamin";
      case 4:
        return "James";
      case 5:
        return "Alexander";
      case 6:
        return "John";
      case 7:
        return "Ava";
      case 8:
        return "Emma";
      case 9:
        return "Ava";
      case 10:
        return "Lili";
    }
    return label;
  }

  List<StoryModel> getStories() {
    List<StoryModel> storyList = [];
    for (int i = 1; i <= 10; i++) {
      storyList.add(StoryModel(
          id: i + 2,
          avatar: Image.asset("assets/images/marting.jpg"),
          label: Text(
            userLabel(i),
            style: const TextStyle(color: Colors.black),
          ),
          cards: [
            storyCard1(i),
            storyCard2(i),
          ]));
    }
    return storyList;
  }



  StoryCardModel storyCard2(int i) => StoryCardModel(
    child: Container(
      color: Colors.purple,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            color: Colors.white,
            padding: const EdgeInsets.all(10),
            child: Center(
              child: Text(
                "user $i",
                style: const TextStyle(color: Colors.black, fontSize: 20),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Image.asset("assets/images/snicker.jpg"),
          const SizedBox(height: 10),
          Container(
            width: 250,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Colors.red.withAlpha(150),
              borderRadius: const BorderRadius.all(Radius.circular(10)),
            ),
            child: const Center(
              child: Text(
                "This is a container widget",
                style: TextStyle(color: Colors.black, fontSize: 20),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: 350,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
                color: Colors.black.withAlpha(50),
                border: Border.all(color: Colors.white, width: 1)),
            child: Center(
              child: Text(
                "This is a container widget",
                style:
                TextStyle(color: Colors.white, fontSize: 20, shadows: [
                  Shadow(
                      color: Colors.black.withAlpha(150),
                      blurRadius: 20,
                      offset: const Offset(0, 0))
                ]),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              "Story $i",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                shadows: [
                  Shadow(
                      color: Colors.red,
                      blurRadius: 20,
                      offset: Offset(0, 0))
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );


  StoryCardModel storyCard1(int i) => StoryCardModel(
    color: Colors.purple,
    childOverlay: Container(
      margin: const EdgeInsets.all(50),
      child: const Center(
        child: Text(
          "Lorem Ipsum is simply dummy text of the printing "
              "and typesetting industry. Lorem Ipsum has been the industry's "
              "standard dummy text ever since the 1500s, when an unknown "
              "printer took a galley of type and scrambled it to "
              "make a type specimen book. It has survived not only five centuries,"
              " but also the leap into electronic typesetting, "
              "remaining essentially unchanged. It was popularised in the 1960s "
              "with the release of Letraset sheets containing "
              "Lorem Ipsum passages, and more recently with "
              "desktop publishing software like Aldus PageMaker "
              "including versions of Lorem Ipsum.",
          style: TextStyle(color: Colors.white, fontSize: 20, height: 1.5),
        ),
      ),
    ),
  );

  // --- Placeholder Widgets ---
  Widget _buildImagePlaceholder({
    double? width,
    double? height,
    IconData icon = Icons.image,
    Color iconColor = Colors.grey,
    Color backgroundColor = const Color(0xFFE0E0E0),
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: backgroundColor, shape: BoxShape.circle),
      child: Center(
        child: Icon(
          icon,
          color: iconColor,
          size: (width != null && height != null)
              ? (width < height ? width : height) * 0.5
              : 24.0,
        ),
      ),
    );
  }




  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final controller = TextEditingController();
          final id = await showDialog<String>(
            context: context,
            builder: (ctx) {
              return AlertDialog(
                title: const Text('Join Call'),
                content: TextField(
                  controller: controller,
                  decoration: const InputDecoration(hintText: 'Enter room ID'),
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                  TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Join')),
                ],
              );
            },
          );
          if (id != null && id.isNotEmpty) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => CallScreen(isVideo: true, isCaller: false, roomId: id)),
            );
          }
        },
        child: const Icon(Icons.video_call),
      ),
      body: GestureDetector(
        onHorizontalDragEnd: (details) {
          if (details.primaryVelocity != null && details.primaryVelocity! < -200) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const FaceARScreen()));
          }
        },
        child: SafeArea(
          child: Column(
            children: [
              _buildTopHeader(context),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    _buildNameAndTimeButtons(),
                    _buildProfileCircle(context),
                    _buildActionIcons(),
                    _buildChatBox(),
                    _buildBestiesSection(context),
                    _buildStatusSection(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- UI Building Helper Methods ---
  Widget _buildTopHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          InkWell(
          onTap: (){

            // Navigator.push(
            //   context,
            //   MaterialPageRoute(
            //       builder: (context) => const frndProfileScreen(),
            //   ),
            // );

          },
            child: CircleAvatar(
              radius: 20,
              backgroundColor: subtleBorderColor,
              backgroundImage:  AssetImage(
                "assets/images/frnd.jpg",
              ),
              onBackgroundImageError: (e, s) =>
                  print('Error loading header avatar: $e'),
              // child: _buildImagePlaceholder(
              //   width: 40,
              //   height: 40,
              //   icon: Icons.person,
              //   backgroundColor: Colors.transparent,
              // ),
            ),
          ),
          const SizedBox(width: 10),
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>   VersionSelectionScreen(),
                ),
              );
            },
            child: CircleAvatar(
              radius: 20,
              backgroundColor: subtleBorderColor,
              child: const Icon(Icons.settings),
            ),
          ),
          const SizedBox(width: 70),
          Row(
            children: [
              const Center(
                child: Text(
                  "Version 1",
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.purple, // replace with primaryColor
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 70),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProfileScreen(),
                    ),
                  );
                },
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: primaryColor.withOpacity(0.1),
                  child: Text(
                    "V1",
                    style: TextStyle(
                      color: Colors.purple,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>  VersionSelectionScreen(),
                    ),
                  );
                },
                customBorder: const CircleBorder(),
                child: Padding(
                  padding: const EdgeInsets.all(6.0),
                  child: Icon(
                    Icons.settings_outlined,
                    color: textColorDark.withOpacity(0.7),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }


  Widget storyies() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Story.builder(
          controller: storyController,
          itemCount: stories.length,
          itemBuilder: (context, index) {
            StoryModel s = stories[index];
            return StoryUser(
              avatar: s.avatar,
              label: s.label,
              children: s.cards == null
                  ? []
                  : s.cards!
                  .map((card) => StoryCard(
                onVisited: (cardIndex) {
                  setState(() {
                    card.visited = true;
                  });
                },
                footer: StoryCardFooter(
                  messageBox: StoryCardMessageBox(
                    child: Center(
                      child: SizedBox(
                        width: MediaQuery.of(context)
                            .size
                            .width /
                            1.5,
                        height: MediaQuery.of(context)
                            .size
                            .width /
                            1.5,
                        child: Column(
                          mainAxisAlignment:
                          MainAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment
                                  .spaceAround,
                              children: [
                                MaterialButton(
                                  minWidth: 0,
                                  padding: EdgeInsets.zero,
                                  shape:
                                  const CircleBorder(),
                                  child: const Text(
                                    "😂",
                                    style: TextStyle(
                                        fontSize: 32),
                                  ),
                                  onPressed: () {},
                                ),
                                MaterialButton(
                                  minWidth: 0,
                                  padding: EdgeInsets.zero,
                                  shape:
                                  const CircleBorder(),
                                  child: const Text(
                                    "😮",
                                    style: TextStyle(
                                        fontSize: 32),
                                  ),
                                  onPressed: () {},
                                ),
                                MaterialButton(
                                  minWidth: 0,
                                  padding: EdgeInsets.zero,
                                  shape:
                                  const CircleBorder(),
                                  child: const Text(
                                    "😍",
                                    style: TextStyle(
                                        fontSize: 32),
                                  ),
                                  onPressed: () {},
                                ),
                              ],
                            ),
                            const SizedBox(height: 30),
                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment
                                  .spaceAround,
                              children: [
                                MaterialButton(
                                  minWidth: 0,
                                  padding: EdgeInsets.zero,
                                  shape:
                                  const CircleBorder(),
                                  child: const Text(
                                    "😢",
                                    style: TextStyle(
                                        fontSize: 32),
                                  ),
                                  onPressed: () {},
                                ),
                                MaterialButton(
                                  minWidth: 0,
                                  padding: EdgeInsets.zero,
                                  shape:
                                  const CircleBorder(),
                                  child: const Text(
                                    "👏",
                                    style: TextStyle(
                                        fontSize: 32),
                                  ),
                                  onPressed: () {},
                                ),
                                MaterialButton(
                                  minWidth: 0,
                                  padding: EdgeInsets.zero,
                                  shape:
                                  const CircleBorder(),
                                  child: const Text(
                                    "🔥",
                                    style: TextStyle(
                                        fontSize: 32),
                                  ),
                                  onPressed: () {},
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  likeButton: StoryCardLikeButton(
                    onLike: (cardLike) {},
                  ),
                  forwardButton: StoryCardForwardButton(
                    onForward: (cardIndex) {},
                  ),
                ),
                color: card.color,
                visited: card.visited,
                cardDuration: card.duration,
                childOverlay: card.childOverlay,
                child: card.child,
              ))
                  .toList(),
            );
          }),
    );
  }

  Widget _buildNameAndTimeButtons() {
    return Consumer<RelationshipData>(
      builder:
          (
            BuildContext context,
            RelationshipData relationshipData,
            Widget? child,
          ) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _gradientfrndButton(context, "Akhil Frnd"), // pass context here
                _gradientButton(context, "12d ⏳"),
              ],
            );
          },
    );
  }

  void _showRelationshipCard(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors
          .transparent, // Make background transparent to show custom shape
      builder: (BuildContext sheetContext) {
        return Consumer<RelationshipData>(
          builder:
              (
                BuildContext context,
                RelationshipData relationshipData,
                Widget? child,
              ) {
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16.0),
                        padding: const EdgeInsets.all(24.0),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20.0),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10.0,
                              offset: const Offset(0, -5),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Image.asset(
                         "assets/images/cl.jpg",
                              width: 80.0,
                              height: 80.0,
                              fit: BoxFit.cover,
                            ),
                            const SizedBox(height: 20.0),
                            const Text(
                              'How long have you been friends\nin real life?',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 18.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 30.0),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: <Widget>[
                                SelectableDurationBox(
                                  value: 10,
                                  label: 'Days',
                                  isSelected:
                                      relationshipData.selectedDays == 10,
                                  onTap: (int value) =>
                                      relationshipData.setSelectedDays(value),
                                ),
                                SelectableDurationBox(
                                  value: 2,
                                  label: 'Months',
                                  isSelected:
                                      relationshipData.selectedMonths == 2,
                                  onTap: (int value) =>
                                      relationshipData.setSelectedMonths(value),
                                ),
                                SelectableDurationBox(
                                  value: 3,
                                  label: 'Years',
                                  isSelected:
                                      relationshipData.selectedYears == 3,
                                  onTap: (int value) =>
                                      relationshipData.setSelectedYears(value),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20.0),
                            Text(
                              "This can't be changed later. Make sure to "
                              "ask your friend before choosing the date.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.0,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 20.0),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {
                                  final int selectedDays =
                                      relationshipData.selectedDays;
                                  final int selectedMonths =
                                      relationshipData.selectedMonths;
                                  final int selectedYears =
                                      relationshipData.selectedYears;

                                  relationshipData.setRelationshipDuration(
                                    selectedDays,
                                    selectedMonths,
                                    selectedYears,
                                  );
                                  Navigator.pop(
                                    context,
                                  ); // Close the bottom sheet

                                  // Now show the Share UI
                                  showDialog<void>(
                                    context: context,
                                    builder: (BuildContext dialogContext) {
                                      return ShareFriendshipCard(
                                        years: selectedYears,
                                        months: selectedMonths,
                                        days: selectedDays,
                                      );
                                    },
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.deepPurple,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14.0,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12.0),
                                  ),
                                ),
                                child: const Text(
                                  'Set',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(
                        height: 16.0,
                      ), // Space between card and close button
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16.0),
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context); // Close the bottom sheet
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey.shade300,
                            padding: const EdgeInsets.symmetric(vertical: 14.0),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                          ),
                          child: const Text(
                            'close',
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 16.0,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(
                        height: 46.0,
                      ), // Padding below the close button
                    ],
                  ),
                );
              },
        );
      },
    ).whenComplete(() {
      Provider.of<RelationshipData>(context, listen: false).hideCard();
    });
  }

  Widget _buildProfileCircle(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ChatScreen(),
            ),
          );
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: 120, height: 120, child: FluttermojiCircleAvatar()),
            const SizedBox(height: 6),
            Text(_myName.isEmpty ? 'Me' : _myName, style: const TextStyle(fontWeight: FontWeight.w600))
          ],
        ),
      ),
    );
  }

  Widget _statusAvatar({required String label, required String asset}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 30,
            backgroundImage: AssetImage(asset),
            backgroundColor: subtleBorderColor,
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: 70,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(color: textColorDark, fontSize: 12),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildStatusRow({required List<Map<String, String>> items, bool reverse = false}) {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        reverse: reverse,
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        itemBuilder: (context, index) {
          final it = items[index];
          return _statusAvatar(label: it['label']!, asset: it['asset']!);
        },
      ),
    );
  }

  Widget _buildDaySection(String title) {
    final my = [
      {'label': _myName.isEmpty ? 'Me' : _myName, 'asset': 'assets/images/marting.jpg'},
      {'label': 'Photo', 'asset': 'assets/images/snicker.jpg'},
      {'label': 'Trip', 'asset': 'assets/images/frnd.jpg'},
    ];
    final friend = [
      {'label': _friendName.isEmpty ? 'Friend' : _friendName, 'asset': 'assets/images/frnd.jpg'},
      {'label': 'Coffee', 'asset': 'assets/images/marting.jpg'},
      {'label': 'Work', 'asset': 'assets/images/snicker.jpg'},
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Column(
        children: [
          Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: textColorDark)),
          const SizedBox(height: 8),
          _buildStatusRow(items: my),
          const SizedBox(height: 6),
          _buildStatusRow(items: friend, reverse: true),
        ],
      ),
    );
  }

  Widget _buildStatusSection() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('statuses')
          .where('userId', isEqualTo: _myId)
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, mySnap) {
        final myDocs = mySnap.hasData ? mySnap.data!.docs : [];
        return StreamBuilder<QuerySnapshot>(
          stream: _friendId == null
              ? const Stream.empty()
              : FirebaseFirestore.instance
                  .collection('statuses')
                  .where('userId', isEqualTo: _friendId)
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
          builder: (context, frSnap) {
            final frDocs = frSnap.hasData ? frSnap.data!.docs : [];
            final myItems = _mapToQueueItems(myDocs, own: true);
            final frItems = _mapToQueueItems(frDocs, own: false);
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 10.0),
              child: Column(
                children: [
                  _buildQueueRow(items: myItems, reverse: false),
                  const SizedBox(height: 8),
                  _buildQueueRow(items: frItems, reverse: true),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String? _myId;
  String? _friendId;
  @override
  void initState() {
    super.initState();
    stories = getStories();
    _loadNames();
    _loadIds();
  }

  Future<void> _loadIds() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _myId = prefs.getString('user_id');
      _friendId = prefs.getString('friend_id');
    });
  }

  List<_QueueItem> _mapToQueueItems(List<QueryDocumentSnapshot> docs, {required bool own}) {
    final now = DateTime.now();
    final today = <_QueueItem>[];
    int yCount = 0;
    int dbCount = 0;
    for (final d in docs) {
      final ts = d['createdAt'];
      final created = ts is Timestamp ? ts.toDate() : now;
      final diff = now.difference(DateTime(created.year, created.month, created.day)).inDays;
      if (diff == 0) {
        today.add(_QueueItem.id(d.id, own: own));
      } else if (diff == 1) {
        yCount++;
      } else {
        dbCount++;
      }
    }
    final items = <_QueueItem>[];
    items.addAll(today);
    if (yCount > 0) items.add(_QueueItem.group('Yesterday', yCount, own: own));
    if (dbCount > 0) items.add(_QueueItem.group('Day before', dbCount, own: own));
    return items;
  }

  Widget _buildQueueRow({required List<_QueueItem> items, required bool reverse}) {
    return SizedBox(
      height: 92,
      child: ListView.builder(
        reverse: reverse,
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        itemBuilder: (context, index) {
          final it = items[index];
          if (it.isGroup) {
            return _groupChip(it.title!, it.count!, own: it.own);
          }
          return _statusThumb(it.id!, own: it.own);
        },
      ),
    );
  }

  Widget _statusThumb(String id, {required bool own}) {
    return GestureDetector(
      onLongPress: own ? () => _deleteStatus(id) : null,
      onTap: () => _openStatus(id, own: own),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: CircleAvatar(radius: 30, backgroundColor: subtleBorderColor, child: Icon(Icons.image, color: primaryColor)),
      ),
    );
  }

  Widget _groupChip(String label, int count, {required bool own}) {
    return InkWell(
      onTap: () => _openGroup(label, own: own),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]),
        child: Row(children: [Text(label), const SizedBox(width: 6), CircleAvatar(radius: 12, child: Text('$count'))]),
      ),
    );
  }

  Future<void> _deleteStatus(String id) async {
    if (_myId == null) return;
    await FirebaseFirestore.instance.collection('statuses').doc(id).delete();
  }

  void _openStatus(String id, {required bool own}) {}
  void _openGroup(String bucket, {required bool own}) {}

  class _QueueItem {
    final String? id;
    final String? title;
    final int? count;
    final bool own;
    final bool isGroup;
    _QueueItem.id(this.id, {required this.own})
        : title = null,
          count = null,
          isGroup = false;
    _QueueItem.group(this.title, this.count, {required this.own})
        : id = null,
          isGroup = true;
  }

  String _myName = '';
  String _friendName = '';
  Future<void> _loadNames() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _myName = prefs.getString('name') ?? 'Me';
      _friendName = prefs.getString('friend_name') ?? 'Friend';
    });
  }

  Widget _buildActionIcons() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CallScreen(isVideo: false, isCaller: true)),
                  );
                },
                customBorder: const CircleBorder(),
                child: CircleAvatar(
                  radius: 26,
                  backgroundColor: primaryColor.withOpacity(0.1),
                  child: Icon(Icons.call_outlined, color: primaryColor, size: 24),
                ),
              ),
              const SizedBox(height: 5),
              Text("Call", style: TextStyle(fontSize: 11, color: textColorDark.withOpacity(0.8))),
            ],
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CallScreen(isVideo: true, isCaller: true)),
                  );
                },
                customBorder: const CircleBorder(),
                child: CircleAvatar(
                  radius: 26,
                  backgroundColor: primaryColor.withOpacity(0.1),
                  child: Icon(Icons.videocam_outlined, color: primaryColor, size: 24),
                ),
              ),
              const SizedBox(height: 5),
              Text("Video", style: TextStyle(fontSize: 11, color: textColorDark.withOpacity(0.8))),
            ],
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => StickerGridScreen()),
                  );
                },
                customBorder: const CircleBorder(),
                child: CircleAvatar(
                  radius: 26,
                  backgroundColor: primaryColor.withOpacity(0.1),
                  child: Icon(Icons.explore_outlined, color: primaryColor, size: 24),
                ),
              ),
              const SizedBox(height: 5),
              Text("Explore", style: TextStyle(fontSize: 11, color: textColorDark.withOpacity(0.8))),
            ],
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: () {
                  final theme = FluttermojiThemeData(
                    boxDecoration: BoxDecoration(color: Colors.white.withOpacity(0.8), borderRadius: BorderRadius.circular(16)),
                    selectedTileDecoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: Colors.purple.shade50),
                    labelTextStyle: const TextStyle(fontWeight: FontWeight.w600),
                    iconColor: primaryColor,
                  );
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.white.withOpacity(0.6),
                    barrierColor: Colors.black.withOpacity(0.2),
                    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                    builder: (_) {
                      return DraggableScrollableSheet(
                        initialChildSize: 0.6,
                        minChildSize: 0.4,
                        maxChildSize: 0.9,
                        builder: (ctx, scroll) => Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.7),
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12)],
                          ),
                          child: SingleChildScrollView(controller: scroll, child: Padding(padding: const EdgeInsets.all(12), child: FluttermojiCustomizer(theme: theme))),
                        ),
                      );
                    },
                  );
                },
                customBorder: const CircleBorder(),
                child: CircleAvatar(
                  radius: 26,
                  backgroundColor: primaryColor.withOpacity(0.1),
                  child: Icon(Icons.emoji_emotions_outlined, color: primaryColor, size: 24),
                ),
              ),
              const SizedBox(height: 5),
              Text("Avatar", style: TextStyle(fontSize: 11, color: textColorDark.withOpacity(0.8))),
            ],
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FaceARScreen()),
                  );
                },
                customBorder: const CircleBorder(),
                child: CircleAvatar(
                  radius: 26,
                  backgroundColor: primaryColor.withOpacity(0.1),
                  child: Icon(Icons.face_retouching_natural, color: primaryColor, size: 24),
                ),
              ),
              const SizedBox(height: 5),
              Text("AR", style: TextStyle(fontSize: 11, color: textColorDark.withOpacity(0.8))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChatBox() {
    const String chatUserAvatarUrl =
        "assets/images/ladki.jpg";
    return InkWell(
      onTap: (){
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatScreen(),
          ));
      },
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 25),
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [Colors.black87, primaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: Colors.white24,
                backgroundImage: AssetImage(chatUserAvatarUrl),
                onBackgroundImageError: (e, s) =>
                    print('Error loading chat avatar: $e'),
                // child: _buildImagePlaceholder(
                //   width: 36,
                //   height: 36,
                //   icon: Icons.person_outline,
                //   backgroundColor: Colors.transparent,
                // ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _friendName.isEmpty ? 'Friend' : _friendName,
                  style: TextStyle(
                    color: textColorLight,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
              Text(
                "10:23 PM",
                style: TextStyle(
                  color: textColorLight.withOpacity(0.8),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBestiesSection(BuildContext context) {
    const String bestiesImageUrl =
        "assets/images/frnd.jpg";
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              _showBeforeStickersBottomSheet(context);
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10.0),
                child: Image.asset(
                  bestiesImageUrl,
                  height: 150,
                  width: 150,
                  fit: BoxFit.cover,
                ),
              ),

            ),
          ),
          const SizedBox(height: 5),
          Text(
            "20 Besties",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: textColorDark,
            ),
          ),
        ],
      ),
    );
  }

  void _showBeforeStickersBottomSheet(BuildContext context) {
    const String imageUrl =
        "assets/images/frnd.jpg";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext ctx) {
        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.6, // 60% height
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Display the image
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    imageUrl,
                    height: 300,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 20),

                Text("20"),

                // Edit and Share buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context); // Close this bottom sheet
                        _showStickersBottomSheet(context); // Open sticker sheet
                      },
                      icon: const Icon(Icons.edit),
                      label: const Text("Edit"),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        // TODO: handle share action
                        print("Share button clicked");
                      },
                      icon: const Icon(Icons.share),
                      label: const Text("Share"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showStickersBottomSheet(BuildContext context) {
    final List<String> stickers = List.generate(
      15,
      (index) =>
          "assets/images/frnds.jpg",
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.8, // 80% of screen height
          minChildSize: 0.4, // min height
          maxChildSize: 0.9, // max height
          expand: false,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(12.0),
              child: GridView.builder(
                shrinkWrap: true,
                itemCount: stickers.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // 3 stickers per row
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemBuilder: (context, index) {
                  return InkWell(
                    onTap: () {
                      Navigator.pop(context); // Close sheet
                      // TODO: handle sticker selection action
                      print("Selected sticker: ${stickers[index]}");
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(stickers[index], fit: BoxFit.cover),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }



  // --- Reusable UI Component Helper Methods ---
  Widget _gradientButton(BuildContext context, String text) {
    return InkWell(
      onTap: () {
        _showRelationshipCard(context);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.black, primaryColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          text,
          style: TextStyle(
            color: textColorLight,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }


  // --- Reusable UI Component Helper Methods ---
  Widget _gradientfrndButton(BuildContext context, String text) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const frndProfileScreen()),
        );


      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.black, primaryColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          text,
          style: TextStyle(
            color: textColorLight,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _circleIcon(IconData icon, {required String label}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: () {},
          customBorder: CircleBorder(),
          child: CircleAvatar(
            radius: 26,
            backgroundColor: primaryColor.withOpacity(0.1),
            child: Icon(icon, color: primaryColor, size: 24),
          ),
        ),
        SizedBox(height: 5),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: textColorDark.withOpacity(0.8)),
        ),
      ],
    );
  }

  // INSTAGRAM-STYLE _storyItem
  Widget _storyItem(String networkPath, {String? label}) {
    final double storyRingBaseRadius = 33.0;
    final double gradientBorderThickness = 2.5;
    final double whiteGapThickness = 2.5;
    // Calculate the total diameter of the circular part of the story item
    final double circleDiameter =
        (storyRingBaseRadius + whiteGapThickness + gradientBorderThickness) * 2;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 5.0,
      ), // Spacing between items
      child: Column(
        mainAxisAlignment: MainAxisAlignment
            .center, // Center the content vertically if space allows
        mainAxisSize: MainAxisSize
            .min, // Crucial: Column should only take up necessary vertical space
        children: [
          Container(
            // This container draws the gradient border
            padding: EdgeInsets.all(gradientBorderThickness),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  Colors.yellow.shade600,
                  Colors.orange.shade500,
                  Colors.red.shade600,
                  accentColor, // Your accent color
                  primaryColor.withOpacity(0.85), // Your primary color
                ],
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
                stops: [
                  0.0,
                  0.25,
                  0.5,
                  0.75,
                  1.0,
                ], // Adjust stops for desired gradient flow
              ),
            ),
            child: Container(
              // This container creates the white gap
              padding: EdgeInsets.all(whiteGapThickness),
              decoration: BoxDecoration(
                color:
                    cardBackgroundColor, // Or Colors.white if cardBackgroundColor isn't white
                shape: BoxShape.circle,
              ),
              child: CircleAvatar(
                radius: storyRingBaseRadius,
                backgroundColor:
                    subtleBorderColor, // Fallback color if image fails
                backgroundImage: AssetImage(networkPath),
                onBackgroundImageError: (exception, stackTrace) {
                  // This will now print to the console if an image fails to load.
                  print('Error loading story image ($networkPath): $exception');
                  // You could optionally leave the child empty or use a different placeholder
                },
                // child: _buildImagePlaceholder(
                //   // Fallback content if image is loading or fails
                //   width: storyRingBaseRadius * 2,
                //   height: storyRingBaseRadius * 2,
                //   icon: Icons.person, // Default placeholder icon
                //   iconColor: Colors.grey.shade500,
                //   backgroundColor: Colors
                //       .transparent, // Transparent as CircleAvatar handles bg
                // ),
              ),
            ),
          ),
          if (label != null && label.isNotEmpty)
            SizedBox(height: 5), // Space between circle and label
          if (label != null && label.isNotEmpty)
            Container(
              // Constrain the width of the label's container.
              // Should ideally be similar to or slightly wider than the circleDiameter.
              width:
                  circleDiameter +
                  10, // e.g., circle diameter plus a little padding for text
              // color: Colors.green.withOpacity(0.2), // For debugging label container width
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines:
                    1, // Ensures it doesn't wrap to multiple lines and grow too tall
                overflow: TextOverflow.ellipsis, // Handles text that's too long
                style: TextStyle(
                  fontSize: 11.5,
                  color: textColorDark.withOpacity(0.9),
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
