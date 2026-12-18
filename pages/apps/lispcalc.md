---
id: lispcalc
title: "How long is a frame?"
label: "LispCalc"
precis: "Keep a fraction exact, check the answer three ways and recover a failed division."
type: task
reader: both
status: draft
part: apps
order: 40
covers:
  - presentation:calc-button
  - sym:define-calc-button
  - cmd:open-workbench-shell
  - cmd:splice-calc-entry
  - presentation:calc-entry
  - cmd:inspect-calc-entry
  - app:lispcalc
  - cmd:open-lispcalc
  - sym:calc-submit
  - sym:calc-eval
  - sym:convert-unit
  - sym:rpn-step
  - file:generix/apps/lispcalc/engine.lisp
  - file:generix/apps/lispcalc/lispcalc.lisp
requires: []
verified: "2026-12-18 generix@2f70796"
---

# How long is a frame?

A display refreshes 60 times a second. You want the interval in milliseconds. If you round it to 17 and count 60 intervals, you end up at 1020 milliseconds. Where did the extra 20 come from?

## Keep the fraction {#period}

Launch a fresh {app:lispcalc} through {key:open-meta-run} with `>open-lispcalc`. Click the input beside **Back** and **CE**. Use only expressions you trust. This calculator can execute Common Lisp in the running desktop, including forms with side effects.

1. Type `1000/60` and press Return. **ANS** shows `50/3` and the line below starts with `16.666`. Look for the calculation on the **Paper tape**.
2. Click **Exact**. The button changes to **Float** and the decimal moves up. Click the tape row. The input still says `50/3`. Append `*60` and press Return. You get 1000 milliseconds back. Click **Float** to restore the exact display.
3. Click the first tape row again. Find **Angle** below the keypad. Click through **Data** to **Time**. The unit buttons should say **ms** and **us**. Click **us** once to get **Hz**. Click **Convert** with the fraction still in the input. Expect 60. The calculator used the period to find the frequency.

Right-click the `1000/60` tape row. That runs {cmd:inspect-calc-entry} on a {presentation:calc-entry}. Compare **Result**, **Float** and **Lisp type**. The value is a ratio even when the display leads with the decimal.

To calculate with it elsewhere, first clear or preserve the [[repl|Workbench REPL]] input. Middle-click that same row. The command {cmd:splice-calc-entry} uses {cmd:open-workbench-shell} and inserts the text `50/3` at the cursor. It leaves submission to you. Edit the line to read exactly `(* 60 50/3)` before pressing Return. The parentheses tell the REPL to read Lisp. Expect `1000`.

Now change the question to a 144 Hz display. Try `1000/144`. The answer is `125/18`, a little under seven milliseconds. That's how often the display refreshes. To find out where an application is spending its time, see [[activity-monitor]].

## Make a recoverable mistake {#stack}

Click **RPN** to try reverse Polish notation. Here the operator comes after its operands. You see up to four stack positions, with the most recent number at the bottom in **X**. Your earlier answer comes along. For this exercise use **Clear** beside **Roll** to empty the stack. The **Clear** above the paper tape removes the history instead.

1. Type `1000` and press Return. Type `60` and press Return. Check **Y** for 1000 and **X** for 60. Click **/**. The result in X should be `50/3`. Division takes Y divided by X.
2. Type `0` and click **/** without pressing Return first. Look at the error, the input and X. The zero is still editable. X is still `50/3`.
3. Press Escape to clear the input. Type `2` and click **/**. The half-frame interval is `25/3`. Compare the tape with the operations you attempted. Only successful calculations left rows.

In RPN, typing a slash normally applies division immediately. Press Tab first if you want to type a whole expression like `50/3` and submit it as one number. Turn **RPN** off to return to ordinary expressions. Copy out anything you want to keep before closing this calculator.

## Under the hood

### What does the tape remember? {#tape}

Imagine a decimal display that wrote its rounded text back into the answer. How would you detect that without counting decimal places? Open the Listener with {key:open-listener}, paste this line and click **Eval**.

```lisp
(let ((e (generix.lispcalc:make-calc-entry "1000/60" (generix.lispcalc:calc-eval "1000/60")))) (list (generix.lispcalc:calc-entry-exact e) (* 60 (generix.lispcalc:calc-entry-value e))))
```

Expect `("50/3" 1000)`. The entry keeps the number as well as printable text. In {file:generix/apps/lispcalc/lispcalc.lisp}, look at `append-entry`. Each row has an action that copies its exact text into the field. `toggle-float` rebuilds the display. Neither operation changes the number you computed.

Try the same calculation with the stack engine. Predict which position contains the divisor. The list starts with X.

```lisp
(generix.lispcalc:rpn-step '(60 1000) :/)
```

```lisp
(generix.lispcalc:convert-unit 50/3 :ms :hz)
```

The first returns `(50/3)`, a new stack. The second returns the number `60`. {sym:convert-unit} divides the period by 1000 to get seconds and then takes the reciprocal. The same path can convert microseconds for a sampler. At 8000 Hz a sample spans 125 microseconds.

### Why the zero survived

Follow `operate` in the application. It calls `operand-stack` to try a pending operand on a provisional stack. Only after {sym:rpn-step} succeeds does `finish-operation` install the stack, clear the field and add a tape row. An arithmetic error returns control to the input with the old stack intact. An error that erased a typed operand would point first to this sequence in the application.

## System design

### Which language is on the line? {#trust}

Type `(- 7 -3)` and `(-7 - 3)` separately in ordinary mode. The first gives 10. The second gives −10. {sym:expression-form} gives special treatment to a spaced leading plus or minus followed by numeric Lisp arguments. In the second example the infix parser treats the first minus as part of the calculation inside the parentheses.

{sym:calc-eval} disables evaluation by the Lisp reader, then deliberately evaluates a form. A numeric result check happens after evaluation. **Define key** uses that same route to install a function in the running image. Look at the label of a {presentation:calc-button}. It gives a name and an argument count. {sym:define-calc-button} puts the live function behind the label. Installing another key with the same name replaces it even if the capitalization differs. An old tape row keeps its computed value. Repeating the formula with the replacement function can produce a different one.

Even a rejected result can have changed something outside the calculator. The stack recovery above has no way to undo that.

A tool that accepts formulas from an untrusted document would need a restricted arithmetic language and limits on expensive calculations. Put that decision at the input boundary. Changing the precision of the screen or adding a confirmation to one button would leave other callers of the evaluator unchanged.

## See also

[[displays]] · [[activity-monitor]] · [[lispamp]]
