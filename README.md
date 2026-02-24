# Music-Recommendation-Engine-Functional
Developed under strict constraints: pure functional programming only (no imperative loops), complying with rigorous academic coding standards.

## Authors
- **Christian Giaconi** - [GitHub](https://github.com/dolphInformatic37)
- **Giacomo Rossi** - [GitHub](https://github.com/flyingEgg)

## Main features

- **Interactive menu**: CLI-based selection between the available options
- **Favourite genre managment**: The user declares the multiplier scoree to apply to their favourite genres.
- **Song loading**: The file containing the songs is loaded and read, in `.csv` or `.txt` format, provided by the user.
- **Ranking output**: A weighted score is calculated based by the user's choices for favourite genres and a new ranking is printed.
If no genre has been configurated, the ranking is printed in ascending order, based on each song's default score.

## Requirements

- **Glasgow Haskell Compiler (GHC)** for the Haskell version
- **GNU Prolog Compiler (GPLC) or SWI Prolog** for the Prolog version

## Installation Guide

1. **Clone the repository**:
    ```bash
    git clone https://github.com/flyingEgg/Music-Recommendation-Engine-Functional
    ```
2. **Navigate to the project directory**:
    ```bash
    cd Music-Recommendation-Engine-Functional
    ```
3. **Compilation and execution**:
    - Haskell
     ```bash
        ghc raccomandazioni.hs -o racchas && ./racchas
    ```
    - Prolog
    ```bash
        ghc raccomandazioni.pl -o raccpl && ./raccpl
    ```
