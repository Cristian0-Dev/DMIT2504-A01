# Animations

Animating widgets in Flutter: manual transforms, an explicit animation controller, tween-driven animation, and a pre-built transition widget.

## Table of Contents

- [Step 0 -- Setup](#step-0----setup)
- [Step 1 -- Transform Widgets](#step-1----transform-widgets)
- [Step 2 -- Explicit Animation with AnimationController](#step-2----explicit-animation-with-animationcontroller)
- [Step 3 -- Tween-Driven Animation](#step-3----tween-driven-animation)
- [Step 4 -- Implicit Animation with RotationTransition](#step-4----implicit-animation-with-rotationtransition)
- [FAQ](#faq)

---

<a id="step-0----setup"></a>
<details>
<summary><strong>Step 0 -- Setup</strong></summary>

We build this app live in class, one step at a time, rather than copying finished files in. Start from the blank project in `.start/`, or create your own with:

```bash
flutter create week_09_animations
```

Everything here uses the Flutter SDK, so there are no extra packages to add. Run the app to confirm it starts, then work through the steps below.

The finished version is in `.complete/` so you have something to check against, since we are not saving a separate copy after each step.

</details>

---

<a id="step-1----transform-widgets"></a>
<details>
<summary><strong>Step 1 -- Transform Widgets</strong></summary>

The `Transform` widget applies visual transformations to its children. It has three factory constructors:

- `Transform.rotate(angle:)` -- rotates by an angle in radians
- `Transform.scale(scale:)` -- scales by a multiplier
- `Transform.translate(offset:)` -- moves by an x/y offset

Transforms can be nested. The innermost transform is applied first.

```dart
// Single rotation: 30 degrees
Transform.rotate(
  angle: 30 * (math.pi / 180),
  child: const Text('Rotate only'),
),

// Nested: scale 1.5x, translate 64px down, rotate -30 degrees
Transform.scale(
  scale: 1.5,
  child: Transform.translate(
    offset: const Offset(0.0, 64.0),
    child: Transform.rotate(
      angle: -30 * (math.pi / 180),
      child: const Text('Scale, translate, and rotate'),
    ),
  ),
),
```

Transforms change appearance but do not animate on their own. For animated changes over time, you need an animation controller.

</details>

---

<a id="step-2----explicit-animation-with-animationcontroller"></a>
<details>
<summary><strong>Step 2 -- Explicit Animation with AnimationController</strong></summary>

Explicit animations give you full control. You need:

1. **`SingleTickerProviderStateMixin`** on your State class -- supplies a `Ticker` that fires every frame
2. **`AnimationController`** -- drives the animation, with a `value` from 0.0 to 1.0 over the specified `duration`
3. **`AnimatedBuilder`** -- rebuilds its subtree every frame based on the controller's current value

```dart
class _AnimationsPageState extends State<AnimationsPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,  // synchronizes to screen refresh rate
    )..repeat();     // loops the animation endlessly
  }

  @override
  void dispose() {
    _controller.dispose();  // always dispose to avoid memory leaks
    super.dispose();
  }
```

In the `build` method, `AnimatedBuilder` wraps a `Transform.rotate` that uses the controller's value:

```dart
AnimatedBuilder(
  animation: _controller,
  child: const Text('Rotate Animation'),
  builder: (BuildContext context, Widget? child) {
    return Transform.rotate(
      angle: _controller.value * (2 * math.pi),
      child: child,
    );
  },
),
```

The `child` parameter is an optimization: since the `Text` widget never changes, Flutter caches it and only rebuilds the `Transform` wrapper each frame.

</details>

---

<a id="step-3----tween-driven-animation"></a>
<details>
<summary><strong>Step 3 -- Tween-Driven Animation</strong></summary>

A `Tween<T>` interpolates between a `begin` and `end` value. `TweenAnimationBuilder` manages its own animation lifecycle, so you do not need to create a controller manually.

Built-in tween types include `IntTween`, `ColorTween`, `SizeTween`, `AlignmentTween`, and many more.

In this example, a periodic `Timer` updates `_tweenValue` from 0 to 1000, and `TweenAnimationBuilder` with an `IntTween` smoothly interpolates between the old and new values:

```dart
int _tweenValue = 0;
late Timer _tweenTimer;

@override
void initState() {
  super.initState();
  // ...
  _tweenTimer = Timer.periodic(
    const Duration(milliseconds: 30),
    (timer) {
      setState(() {
        _tweenValue = _tweenValue == 1000 ? 1 : _tweenValue + 1;
      });
    },
  );
}
```

```dart
TweenAnimationBuilder(
  tween: IntTween(begin: 0, end: _tweenValue),
  duration: const Duration(milliseconds: 30),
  builder: (_, int? value, __) {
    double val = value! / 100.0;
    return Transform.rotate(
      angle: val * (2 * math.pi),
      child: const Text('Tween Builder Rotation'),
    );
  },
),
```

Remember to cancel timers in `dispose()`:

```dart
@override
void dispose() {
  _controller.dispose();
  _tweenTimer.cancel();
  super.dispose();
}
```

</details>

---

<a id="step-4----implicit-animation-with-rotationtransition"></a>
<details>
<summary><strong>Step 4 -- Implicit Animation with RotationTransition</strong></summary>

Flutter provides pre-built animated widgets that handle most of the boilerplate:

**Animated widgets** (you change a property and they animate the transition):
- `AnimatedPadding`, `AnimatedSize`, `AnimatedAlign`, `AnimatedOpacity`, `AnimatedContainer`, etc.

**Transition widgets** (you provide an animation and they apply it):
- `RotationTransition`, `SizeTransition`, `FadeTransition`, `SlideTransition`, `AlignTransition`, etc.

`RotationTransition` takes a `turns` animation. You can pass the controller directly for linear rotation, or wrap it in a `CurvedAnimation` to change the pacing:

```dart
RotationTransition(
  turns: CurvedAnimation(
    parent: _controller,
    curve: Curves.elasticInOut,
  ),
  child: const Text('RotationTransition'),
),
```

`Curves.elasticInOut` gives a bouncy, organic feel. Other common curves include `Curves.easeIn`, `Curves.easeOut`, `Curves.bounceOut`, and `Curves.linear`.

**When to use which approach:**

| Approach | Use when |
| --- | --- |
| `AnimationController` + `AnimatedBuilder` | You need full control over timing, sequencing, or complex custom behavior |
| `TweenAnimationBuilder` | You want interpolation between values without managing a controller |
| Implicit animated widgets | You just need a standard effect (fade, size change, padding) with minimal code |
| Transition widgets | You have an animation and want to apply a standard visual effect (rotate, slide, fade) |

</details>

---

<a id="faq"></a>
<details>
<summary><strong>FAQ</strong></summary>

**Q: My animation keeps running after I navigate away from the page.**
A: Make sure your `dispose()` method calls `_controller.dispose()` and cancels any timers (`_tweenTimer.cancel()`). The `dispose()` method runs when the widget is removed from the tree.

**Q: What is the difference between `AnimatedBuilder` and `TweenAnimationBuilder`?**
A: `AnimatedBuilder` requires you to create and manage an `AnimationController`. `TweenAnimationBuilder` manages its own animation internally -- you just supply the tween values and duration.

**Q: What does `vsync: this` do?**
A: It synchronizes the animation to the screen's refresh rate (typically 60fps). Without it, the animation might try to update faster or slower than the display, wasting resources or causing visual artifacts.

</details>
