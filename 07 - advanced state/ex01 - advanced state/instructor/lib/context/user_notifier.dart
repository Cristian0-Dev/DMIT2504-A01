// For 3rd version (producer-consumer model, using `provider` library):
// I should just be deleting this outright, because it's replaced by that library's functionality.
// I'm leaving this in, so that it's still easily visible in the final product and you can compare against what the library does.

// We're still going to keep that event-driven re-rendering based on state change,
// *but* create a shared state provider (React: "context (provider)") that components can access
// data from at will.
//
// The ChangeNotifier().notifyListeners() approach solves a) separation of concerns (state mgmt vs. rendering UI),
// and b) event-driven (automated) re-rendering instead of manually having to declare setState in stateful widgets.
// It *doesn't* solve that I still need to lift state to a common ancestor in the element tree and pass it down,
// which would become horrible if e.g. I need to pass it down through 8 layers that won't be using that input param at all.

import 'package:flutter/material.dart'; // InheritedNotifer (context + event-driven state change notification) is technically a widget

import '../models/user.dart';

class UserNotifier extends InheritedNotifier<User> {
  // like State<SomeWidget>, InheritedNotifier has to be specific to a ChangeNotifier instance (e.g. our User)

  const UserNotifier({
    super.key,             // InheritedNotifier is a type of widget, so it has a key
    required User user,    // our User datamodel, which also fires notifiers
    required Widget child, // widget/component that should be nested inside this context
  }) : super(notifier: user, child: child);
  // const SomeClass({ SomeClassAttr: value }) : super(ParentAttr: value) -> forwarding params to the parent class's constructor 

  // this will start to look super goofy because we're back to C# levels of 'method bureaucracy'
  // we'll write something that starts to behave like Flutter context you're already familiar with
  // e.g. Theme.of(context) -> goes upwards in the element tree until it finds the theme
  static UserNotifier? maybeOf(BuildContext context) {
    // try to return a UserNotifier instance from context
    // NOTE: I don't actually need a maybeOf method, and I could replace calling it in of() with
    //       this line I'm returning here. I'm just choosing to show how stuff usually works in 
    //       how flutter prebuilts are usually designed - one "maybeOf" method where you might get a thing,
    //       and one of() method where you *must* get a thing or we'll have a compiler-level crash.
    return context.dependOnInheritedWidgetOfExactType<UserNotifier>();
  }

  static User of(BuildContext context) {
    // 1. try to find an existing UserNotifier instance to work with
    final UserNotifier? userNotifier = maybeOf(context);
    // 2. throw an error if we don't find one
    if (userNotifier == null || userNotifier.notifier == null) {
      throw StateError('UserNotifier: No inherited UserNotifier found in context.');
    }
    // 3. if we do, return the user (scroll back up to constructor if you're not sure where .notifier comes from)
    return userNotifier.notifier!; 
    // I tell the compiler 'trust me bro! this won't be null', because I'm throwing prior to this if it is null 
  }

}

/*

  `InheritedNotifier` gives us shared state available via the widget tree's `context`.
  Any widget living below it in the tree can just call UserNotifier.of(context) to get the User. boom done

  This is the same pattern we've seen in how routing works - `Navigator.of(context)` - and theme - `Theme.of(context)`.
  Now we get to write our own stuff that works like this, accessing context.

  In production code, I would probably only have the .of() method, so I 100% throw an error 
  if there's no UserNotifier I can find above me but my intent is that UserNotifier *must* exist.

  I'm implementing the maybeOf() just as a safety measure / potential future accommodation for cases where
  UserNotifier *might* not exist and/or I should just be checking first.

  WRAPUP:
    - we gain: no more prop drilling / lifting state manually. any widget in the tree can grab shared state from context.
    - we lose: having to write the UserNotifier class ourselves, awkwardly wrapping our entire app in it...
    -> what would happen if we needed a second piece of shared state? we'd need *another* InheritedNotifier<ForItSpecifically>

*/