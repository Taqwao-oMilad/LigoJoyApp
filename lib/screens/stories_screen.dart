import 'package:flutter/material.dart';
import '../models/story.dart';
import '../widget/story_card.dart';

const _stories = [
  Story(
    title: 'The Tortoise & The Hare',
    description: 'A classic fable about patience and steadiness.',
    imagePath: 'assets/images/tortoise.jpg',
    audioPath: 'audio/tortoise.mp3',
  ),

  Story(
    title: 'Goldilocks & The 3 Bears',
    description: 'A curious girl and three porridge bowls.',
    imagePath: 'assets/images/goldilocks.jpg',
    audioPath: 'audio/goldilocks.mp3',
  ),

  Story(
    title: 'The Lion & The Mouse',
    description: 'A mighty lion saved by a tiny helper.',
    imagePath: 'assets/images/lion.jpg',
    audioPath: 'audio/lion.mp3',
  ),
];

class StoriesScreen extends StatelessWidget {
  const StoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_rounded,
            color: Colors.black,
          ),
          onPressed: () => Navigator.pop(context),
        ),

        centerTitle: true,

        title: const Text(
          'Stories',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w900,
            fontSize: 24,
            letterSpacing: 0.5,
          ),
        ),
      ),

      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF3E8FF),
              Color(0xFFFCE7F3),
            ],
          ),
        ),

        child: SafeArea(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              20,
              16,
              20,
              32,
            ),

            itemCount: _stories.length,

            separatorBuilder: (_, __) =>
                const SizedBox(height: 20),

            itemBuilder: (_, i) =>
                StoryCard(story: _stories[i]),
          ),
        ),
      ),
    );
  }
}

