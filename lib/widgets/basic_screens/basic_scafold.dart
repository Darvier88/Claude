import 'package:flutter/material.dart';
import 'package:token_app/styles/text/teststyle.dart';

class BasicScafold extends StatelessWidget {
  final String? title;
  final List<Widget> children;
  final List<Widget> bottom;
  final List<Widget> actions;
  final bool canPop;
  final bool automaticallyImplyLeading;
  final bool resizeToAvoidBottomInset;
  const BasicScafold({
    super.key,
    required this.children,
    this.title,
    this.bottom = const [],
    this.actions = const [],
    this.canPop = true,
    this.automaticallyImplyLeading = true,
    this.resizeToAvoidBottomInset = true,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
        canPop: canPop,
        child: Scaffold(
          appBar: (title != null)
              ? AppBar(
                  title: Text(title!),
                  automaticallyImplyLeading: automaticallyImplyLeading,
                  actions: actions,
                )
              : null,
          resizeToAvoidBottomInset: resizeToAvoidBottomInset,
          body: SafeArea(
              child: Center(
            child: Padding(
                padding: EdgeInsets.all(
                  StyleConstants.screenPadding,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                        child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: children,
                    )),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: bottom,
                    )
                  ],
                )),
          )),
        ));
  }
}
