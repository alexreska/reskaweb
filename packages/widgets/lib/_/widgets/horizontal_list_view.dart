import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class HorizontalListView<T> extends StatelessWidget {
  final List<T>? items;
  final bool isLoading;
  final String? errorMessage;
  final String emptyMessage;
  final Widget Function(BuildContext, T) itemBuilder;
  final double height;
  final EdgeInsetsGeometry padding;
  final ScrollPhysics? physics;
  final bool useAnimations;

  const HorizontalListView({
    super.key,
    required this.items,
    required this.isLoading,
    this.errorMessage,
    this.emptyMessage = 'No items found',
    required this.itemBuilder,
    required this.height,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    this.physics,
    this.useAnimations = true,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return SizedBox(
        height: height,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (errorMessage != null) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text(
            'Error: $errorMessage',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      );
    }

    if (items == null || items!.isEmpty) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text(
            emptyMessage,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          ),
        ),
      );
    }

    // Use animations if enabled
    if (useAnimations) {
      return SizedBox(
        height: height,
        child: AnimationLimiter(
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: padding,
            physics: physics ?? const BouncingScrollPhysics(),
            itemCount: items!.length,
            itemBuilder: (context, index) {
              return AnimationConfiguration.staggeredList(
                position: index,
                duration: const Duration(milliseconds: 375),
                child: SlideAnimation(
                  horizontalOffset: 50.0,
                  child: FadeInAnimation(
                    child: itemBuilder(context, items![index]),
                  ),
                ),
              );
            },
          ),
        ),
      );
    }

    // Fallback to standard list without animations
    return SizedBox(
      height: height,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: padding,
        physics: physics,
        itemCount: items!.length,
        itemBuilder: (context, index) => itemBuilder(context, items![index]),
      ),
    );
  }
}
