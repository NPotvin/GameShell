// ShipPart.h -- seeded into every mission bench, so the parts and the entry
// programs always share it.
//
// The mounting interface every ship part implements. str() returns the piece's
// ASCII-art signature. A new part includes this header, inherits ShipPart, and
// overrides str().
//
// It also carries ShipCanvas (namespace shipyard): the assembly helper the entry
// programs use to lay the parts onto the hull and print the finished vessel.
// Keeping it here means the entry programs get the canvas with no new file to
// seed and no build change. Nothing else has to change.
#ifndef SHIPYARD_SHIP_PART_H
#define SHIPYARD_SHIP_PART_H

#include <iostream>
#include <sstream>
#include <string>
#include <vector>

class ShipPart
{
public:
    virtual ~ShipPart() = default;
    virtual std::string str() const = 0;
};

namespace shipyard {

// Each rawart/*.txt piece is laid out on a canvas this tall; the width grows to
// the widest part (the parachute, at 24 columns).
static constexpr int kCanvasRows = 24;

// The hull is the base the entry program draws before laying the parts on top.
// It is a tube: two walls closed at the foot, with the parts sitting inside it.
static const char* const kHullArt =
    R"SHIP(
       |       |
       |       |
       |       |
       |       |
       |       |
       |       |
       |       |
       |       |
       |       |
       |       |
       |       |
       \_______/
)SHIP";

class ShipCanvas {
public:
    ShipCanvas() { Overlay(kHullArt, 6); }

    // Lay `art` onto the canvas at row `top`, column 0. Non-space characters
    // overwrite whatever is already there, so the hull drawn first stays the
    // base and later parts (fins, engine, chute) sit on top of it.
    void Overlay(const std::string& art, int top)
    {
        std::vector<std::string> rows;
        std::istringstream stream(art);
        std::string line;
        while (std::getline(stream, line))
            rows.push_back(line);

        // Drop any leading blank rows: the art's vertical position is given by
        // the caller's `top`, so the raw string can start on its own line.
        size_t first = 0;
        while (first < rows.size() && rows[first].empty())
            ++first;
        rows.erase(rows.begin(), rows.begin() + static_cast<ptrdiff_t>(first));

        // Grow the canvas wide enough for the widest row it has seen.
        size_t widest = 0;
        for (const auto& r : rows)
            widest = (r.size() > widest) ? r.size() : widest;
        if (widest > static_cast<size_t>(cols_)) {
            for (auto& r : rows_)
                r.resize(widest, ' ');
            cols_ = static_cast<int>(widest);
        }

        if (top < 0)
            top = 0;
        for (int i = 0; i < static_cast<int>(rows.size()); ++i) {
            int r = top + i;
            if (r < 0 || r >= kCanvasRows)
                continue;
            for (int c = 0; c < static_cast<int>(rows[i].size()); ++c)
                if (rows[i][c] != ' ')
                    rows_[r][c] = rows[i][c];
        }
    }

    // Print the assembled ship: banner, the vessel, footer, and the parts list.
    // The parts list keeps the spec-sheet's component labels present (a spec
    // sheet lists what it is made of) without redrawing each part as a block.
    void Print(const std::string& banner, const std::string& footer,
               const std::vector<std::string>& labels) const
    {
        const std::string indent = "          ";  // ten spaces, spec-sheet style
        std::cout << indent << banner << "\n\n";
        for (const auto& row : rows_)
            std::cout << indent << row << "\n";
        std::cout << "\n" << indent << footer << "\n";
        std::cout << indent << "Components:";
        for (size_t i = 0; i < labels.size(); ++i)
            std::cout << (i == 0 ? " " : ", ") << labels[i];
        std::cout << "\n";
    }

private:
    std::vector<std::string> rows_ =
        std::vector<std::string>(kCanvasRows, std::string());
    int cols_ = 0;
};

}  // namespace shipyard

#endif // SHIPYARD_SHIP_PART_H
