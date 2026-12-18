---
id: service-manifests
title: "Edit a service without starting it"
label: "Service manifests"
precis: "Translate a sample unit, repair its readiness test and see what survives a reload."
type: task
reader: both
status: draft
part: system
order: 80
covers:
  - file:lilac-os/lisp/unit-import.lisp
  - file:lilac-os/lisp/ctl.lisp
  - file:lilac-os/lisp/hostd-session.lisp
  - file:lilac-init/lisp/manifest.lisp
  - file:lilac-init/lisp/service.lisp
  - file:lilac-init/lisp/supervisor.lisp
requires: []
verified: "2026-12-18 generix@bb92f7f lilac-os@04f60be lilac-init@a2d78a9"
---

# Edit a service without starting it

Imagine a report viewer that comes up empty at login. Closing and reopening it a few seconds later works. Its index service has a PID the whole time. Does the service manager know when the index is ready to answer?

We'll translate a small systemd unit and change one promise in the result. The programs and paths here are imaginary. Keep them out of any real service directory. Our exercise runs the actual translator, validator and reload logic against a private set of definitions.

## Read what came across {#translate}

Here's the entire input for `report-index.service`.

```text
[Service]
Type=notify
ExecStart=/example/report-index --foreground
Restart=on-failure
RestartSec=2s
```

`ExecStart` becomes a list of two strings, one for the executable and one for its argument. The restart policy survives. The two seconds become the **base** of a backoff schedule, so consecutive retries can take longer. See [[pid1#budget|the retry calculation]].

Now look at `Type=notify`. The original service expects to announce when it's ready. In {file:lilac-os/lisp/unit-import.lisp}, `translate-systemd-unit` warns about `sd_notify` and emits `:readiness :immediate`. A successful launch can release a waiting dependent too early. The translator starts its output with autostart disabled by default. That's easy to lose when copying selected fields into a new definition.

Suppose this particular indexer also creates a socket only after building its index and reliably removes it when it stops. We can ask the supervisor to wait for that path. We've allowed eight seconds for this example.

```lisp
(:name :report-index
 :command ("/example/report-index" "--foreground")
 :autostart nil
 :restart-policy :on-failure
 :backoff-seconds 2
 :readiness (:path "/example/run/index.sock")
 :readiness-timeout 8)
```

Read the file in pairs. A word beginning with a colon names a property. Its next item is the value, which can itself be a list. The entire entry is one property list, often called a plist. There's no need to put a quote before it or to load it as a Lisp program.

Two predictions should follow from the edit. A path that appears after five seconds can satisfy readiness. If it never appears, the service faces a readiness timeout. An old socket left on disk can give a false positive. For a real edit establish what the program guarantees about that path first. A viewer launched independently can still race the service. Only a dependent managed through the appropriate startup relationship gets the benefit of the new gate.

## Watch a private reload {#fixture}

Use a Handbook checkout with trusted sibling checkouts of lilac-init and lilac-os and their Common Lisp dependencies installed. From the Handbook root run this in its own process.

```sh
sbcl --noinform --no-sysinit --no-userinit --script tests/definitions.lisp
```

The script accepts `LILAC_INIT_DIR` and `LILAC_OS_DIR` for other checkout locations. It writes only temporary example data under `build/` for the exercise. It never contacts a supervisor. Look for a line containing `immediate -> path, 8 seconds`. The same script also checks [[guests|the viewer's guest definition]].

The script loads the translated definition into a private registry, replaces the example file with the edited one and reloads it. Then it simulates a waiting service. Finally it removes the sample file. Predict the last line before reading it.

```text
First load          added             report-index
Edited, stopped     updated           path check, eight seconds
Waiting             skipped-active    same service object
File removed        total 1           still registered
```

### Try to fool the path check {#marker}

The script also creates two service objects in the starting state. Neither has a process. It redirects each path check to the same private temporary directory and passes simulated times to the supervisor's readiness check. At second four, both are still starting. In one case the path stays absent until second eight. The service records a readiness timeout and enters backoff.

In the other case the script creates an ordinary text file before the check at second five. The service moves to **running**. The supervisor calls `probe-file` and finds a path. It never tries to exchange a request with a server. This is how an apparently successful status can survive a bad readiness contract.

## Under the hood

### The service key guide {#keys}

These are the fields returned by `%validate-manifest-entry` in {file:lilac-init/lisp/manifest.lisp}. The offline script compares this list with the validator's output. Use the names exactly. The validator picks out the fields it knows. A misspelling like `:auto-start nil` passes through validation and leaves the real `:autostart` at its default of **true**.

**Identity and startup**

- `:name` is a required non-nil symbol. Use a keyword such as `:report-index` consistently in references.
- `:command` is a required nonempty list of strings. Keep each argument separate. Shell expansion would need an explicit shell.
- `:description` supplies display text, empty by default.
- `:autostart` defaults to true. Nil leaves it out of the initial target set. Dependencies can still bring it in.
- `:dependencies` lists required service names that must reach running first.
- `:wants` pulls in named services when registered without requiring readiness.
- `:after` orders names already in the startup set. All three relationship lists default to empty.

**Process context**

- `:user` and the next field accept a nonempty name or nonnegative numeric ID. Omission supplies no override.
- `:group` requests a group for the child. The account running the supervisor limits what it can set.
- `:env` takes a list of strings like `("REPORT_MODE=preview")`.
- `:clear-env` requests clearing the inherited environment first. Default nil.
- `:working-dir` supplies a directory string, omitted by default.
- `:stdio` defaults to `:pipe`. Other forms are `:null` and `(:tty "/example/tty")`.
- `:setsid` requests a new process session. Default nil. Terminal setup also requests one.
- `:cgroup` specifies the control group path. The default here is `/sys/fs/cgroup/cl-init/report-index`. A computed path alone doesn't establish that the supervisor could attach a process.

**Readiness and failure**

- `:readiness` defaults to `:immediate`. Alternatives are a path test as above, `:notify-fd` for a cooperating program or `:control-ack` for acknowledgement over the control channel.
- `:readiness-timeout` is positive seconds, default 15. Zero fails validation.
- `:restart-policy` takes `:on-failure` by default, `:always` or `:never`.
- `:max-restarts` defaults to five retries. Use a nonnegative integer.
- `:backoff-seconds` defaults to 0.5. Use a nonnegative duration. The validator supplies these last two defaults without thoroughly checking the numbers.
- `:generation-slot` names an optional managed slot. Its selected generation can supply the launch command in place of the manifest's command.
- `:generation-grace-seconds` is a positive override for how long a ready trial should remain stable. Without it the supervisor consults the slot and then its own default.

### Read, register, start {#layers}

The CLI exposes the translator through `import-unit`. In {file:lilac-os/lisp/ctl.lisp}, watch for separate options for autostart, writing a file and requesting a reload. Even a preview can read files named in an input unit's `EnvironmentFile` directive. Our trusted example omits that directive and turns off executable lookup.

The reader disables read-time evaluation. `%parse-manifest-stream` returns descriptions without changing the service registry. `load-service-manifest-stream` goes further and registers service objects. In {file:lilac-init/lisp/service.lisp}, the registry is keyed by service name. Two declarations with the same name don't merge their fields. In {file:lilac-init/lisp/supervisor.lisp}, `start-autostart-services` makes the separate decision to start targets and their dependencies.

## System design

### What would it take to undo the change? {#restore}

The system supervisor normally reads `/etc/lilac/services.lisp` and sorted `.lisp` files under `/etc/lilac/services.d/`. In {file:lilac-os/lisp/hostd-session.lisp}, the per-user supervisor receives paths under `~/.config/lilac/`. Establish [[lilac-ctl#scope|which supervisor owns the name]] before comparing any files.

On reload, the last valid declaration for a name wins among the files read. A malformed file can be logged and skipped while others take effect. Existing services are replaced only when stopped without a live process. Deleting a file doesn't unregister a service in that running supervisor. A successful reload summary can therefore coexist with old behavior.

Keep the original complete definition outside the scanned directory. To reason about recovery, compare the file you would restore, the definition currently registered and the process still running. If the last two differ from your intended state, record the reload counts and service status before deciding on any interruption.
