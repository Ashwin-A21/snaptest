import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_story/flutter_story.dart';

class StoryExamplePage extends StatefulWidget {
  const StoryExamplePage({super.key});

  @override
  State<StoryExamplePage> createState() => _StoryExamplePageState();
}

class _StoryExamplePageState extends State<StoryExamplePage> {
  StoryController storyController = StoryController();
  late List<StoryUserModel> storyUsers;

  @override
  void initState() {
    super.initState();
    storyUsers = getStoryUsers();
  }

  @override
  void dispose() {
    super.dispose();
    storyController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Scaffold(
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Story.builder(
                    controller: storyController,
                    itemCount: storyUsers.length,
                    itemBuilder: (context, index) {
                      StoryUserModel storyUser = storyUsers[index];
                      return StoryUser(
                        avatar: storyUser.avatar,
                        label: storyUser.label,
                        children: storyUser.slides == null
                            ? []
                            : storyUser.slides!
                            .map((slide) => StoryCard(
                          onVisited: (cardIndex) {
                            setState(() {
                              slide.visited = true;
                            });
                          },
                          footer: StoryCardFooter(
                            messageBox: StoryCardMessageBox(
                              child: _reactionBox(context),
                            ),
                            likeButton: StoryCardLikeButton(
                              onLike: (cardLike) {},
                            ),
                            forwardButton:
                            StoryCardForwardButton(
                              onForward: (cardIndex) {},
                            ),
                          ),
                          color: slide.color,
                          visited: slide.visited,
                          cardDuration: slide.duration,
                          childOverlay: slide.childOverlay,
                          child: slide.child,
                        ))
                            .toList(),
                      );
                    }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Reaction emoji box
  Widget _reactionBox(BuildContext context) {
    return Center(
      child: SizedBox(
        width: MediaQuery.of(context).size.width / 1.5,
        height: MediaQuery.of(context).size.width / 1.5,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: ["😂", "😮", "😍"]
                  .map((emoji) => MaterialButton(
                minWidth: 0,
                padding: EdgeInsets.zero,
                shape: const CircleBorder(),
                child: Text(emoji, style: const TextStyle(fontSize: 32)),
                onPressed: () {},
              ))
                  .toList(),
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: ["😢", "👏", "🔥"]
                  .map((emoji) => MaterialButton(
                minWidth: 0,
                padding: EdgeInsets.zero,
                shape: const CircleBorder(),
                child: Text(emoji, style: const TextStyle(fontSize: 32)),
                onPressed: () {},
              ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  /// Generate mock story users
  List<StoryUserModel> getStoryUsers() {
    List<StoryUserModel> storyList = [];
    for (int i = 1; i <= 10; i++) {
      storyList.add(StoryUserModel(
        id: i + 2,
        avatar: Image.asset("assets/images/frnd.jpg"),
        label: Text(
          userLabel(i),
          style: const TextStyle(color: Colors.black),
        ),
        slides: [
          buildSlideOne(i),
          buildSlideTwo(i),
        ],
      ));
    }
    return storyList;
  }

  /// Slide 1
  StorySlideModel buildSlideOne(int i) => StorySlideModel(
    color: Colors.purple,
    childOverlay: Container(
      margin: const EdgeInsets.all(50),
      child: const Center(
        child: Text(
          "Lorem Ipsum is simply dummy text of the printing "
              "and typesetting industry. Lorem Ipsum has been the industry's "
              "standard dummy text ever since the 1500s...",
          style: TextStyle(color: Colors.white, fontSize: 20, height: 1.5),
        ),
      ),
    ),
  );

  /// Slide 2
  StorySlideModel buildSlideTwo(int i) => StorySlideModel(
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
                style:
                const TextStyle(color: Colors.black, fontSize: 20),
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
              border: Border.all(color: Colors.white, width: 1),
            ),
            child: Center(
              child: Text(
                "This is a container widget",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  shadows: [
                    Shadow(
                      color: Colors.black,
                      blurRadius: 20,
                      offset: Offset(0, 0),
                    )
                  ],
                ),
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
                    offset: Offset(0, 0),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );

  /// User names
  String userLabel(int storyIndex) {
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
      default:
        return "";
    }
  }
}

/// New renamed Models
class StoryUserModel {
  StoryUserModel({
    this.id,
    this.avatar,
    this.label,
    this.slides,
  });

  int? id;
  Widget? avatar;
  Text? label;
  List<StorySlideModel>? slides;
}

class StorySlideModel {
  StorySlideModel({
    this.visited = false,
    this.duration = const Duration(seconds: 2),
    this.color = const Color(0xff333333),
    this.childOverlay,
    this.child,
  });

  bool visited;
  Duration duration;
  Color color;
  Widget? childOverlay;
  Widget? child;
}
