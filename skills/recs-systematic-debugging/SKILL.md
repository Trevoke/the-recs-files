---
name: recs-systematic-debugging
description: Use when a check fails while a task's plan is carried out, before changing the reification — for systems that keep records as their source of truth.
---

# Systematic Debugging

## Overview

Find the cause of the failing check before changing the reification: a fix made before the cause is found hides it.

**Announce at start:** "I'm using the recs-systematic-debugging skill to find the cause."

## The iron law

No fix before the cause is found. A failing test is neither removed nor made to assert less while its cause is found.
