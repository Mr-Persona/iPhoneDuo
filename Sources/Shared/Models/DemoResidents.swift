import Foundation

enum DemoResidents {
    static var all: [Resident] {
        return [
            Resident(name: "小满", emoji: "👩🏻", colorIndex: 0), Resident(name: "阿树", emoji: "🧑🏻", colorIndex: 1),
            Resident(name: "橘子汽水", emoji: "👩🏼", colorIndex: 2), Resident(name: "林间", emoji: "🧔🏻", colorIndex: 3),
            Resident(name: "小周同学", emoji: "👨🏻", colorIndex: 4), Resident(name: "一颗栗子", emoji: "👩🏽", colorIndex: 5),
        ]
    }
}
