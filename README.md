# Buffon's Needle Pi Estimation

A MATLAB GUI tool to estimate π using Buffon's needle problem.

![MATLAB](https://img.shields.io/badge/MATLAB-R2018b+-orange.svg)
![License](https://img.shields.io/badge/license-MIT-blue.svg)

## Features

- **Monte Carlo Simulation** - Virtual needle throwing with convergence visualization
- **Image Analysis** - Import photos of real experiments
- **Manual Entry** - Enter experimental data directly
- **Statistics** - Track results and export data

## Installation

1. Download `buffon_needle_gui.m`
2. Add to MATLAB path
3. Run:
```matlab
buffon_needle_gui
```

## Usage

### Simulation
Set number of needles (N), line spacing (d), and needle length (l). Click "Run Simulation".

### Real Experiment
1. Draw parallel lines on paper
2. Scatter toothpicks randomly
3. Count total needles (N) and crossings (K)
4. Enter values in "Manual Entry" tab
5. Get π estimate

## Formula

```
π = (2 × l × N) / (d × K)
```

| Variable | Description |
|----------|-------------|
| N | Total needles thrown |
| K | Needles crossing a line |
| d | Line spacing |
| l | Needle length (l ≤ d) |

## Screenshots

The GUI includes tabs for:
- Simulation with animated needle throws
- Image analysis for photos
- Manual data entry
- Results history and statistics

## Requirements

- MATLAB R2018b or later
- Image Processing Toolbox (for image analysis only)

## License

MIT License
