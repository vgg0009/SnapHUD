Edition Naming Guide

SnapHUD uses the following naming format

SnapHUD [Processor Type] [GPU Type] [RAM Amount] [(Version)]

Each hardware field is optional.

Processor Type identifies the CPU family or generation the edition targets.

GPU Type identifies the graphics hardware the edition targets.

RAM Amount identifies the memory capacity the edition is tuned for.

Version identifies the release. When omitted, it defaults to v1.

Examples
Name-Meaning

SnapHUD=Adaptive edition, v1

SnapHUD (v2)=Adaptive edition, v2

SnapHUD Intel Iris Xe 16GB=Intel Iris Xe edition tuned for 16 GB RAM, v1

SnapHUD Intel 13th Gen Iris Xe 16GB=Intel 13th Gen CPU and Iris Xe graphics, tuned for 16 GB RAM, v1

SnapHUD Intel GeForce (v1.2)=intel CPU and NVIDIA GeForce GPU edition, v1.2

SnapHUD Intel Radeon=Intel CPU and AMD Radeon GPU edition, v1

When no processor, GPU or RAM fields are specified, the edition is called Adaptive. It detects supported hardware automatically.
A hardware-specific edition can omit any fields that do not apply to its specialization.
