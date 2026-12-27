import SwiftUI

// MARK: - 16-Bit Hue-Shifted Color Palette (Stardew / GBA Botanical Craft)

private enum PixelGardenPalette {
    static func rgb(_ r: Int, _ g: Int, _ b: Int, opacity: Double = 1.0) -> Color {
        Color(
            red: Double(r) / 255.0,
            green: Double(g) / 255.0,
            blue: Double(b) / 255.0,
            opacity: opacity
        )
    }

    static let normal: [UInt8: Color] = [
        // Foliage greens: cool deep teal outline -> emerald -> warm sunlit lime -> dew glint
        UInt8(ascii: "a"): rgb(14, 36, 36),
        UInt8(ascii: "b"): rgb(23, 63, 55),
        UInt8(ascii: "c"): rgb(35, 101, 68),
        UInt8(ascii: "d"): rgb(56, 146, 76),
        UInt8(ascii: "e"): rgb(104, 195, 84),
        UInt8(ascii: "f"): rgb(174, 236, 110),
        UInt8(ascii: "F"): rgb(226, 252, 163),

        // Bark & earth: cool plum-umber shadow -> walnut -> cedar -> sunlit ochre rim
        UInt8(ascii: "k"): rgb(38, 21, 28),
        UInt8(ascii: "l"): rgb(71, 38, 35),
        UInt8(ascii: "m"): rgb(115, 66, 49),
        UInt8(ascii: "n"): rgb(163, 104, 68),
        UInt8(ascii: "N"): rgb(204, 160, 110),

        // White daisy petals & clouds: cool periwinkle shadow -> crisp ivory -> pure white
        UInt8(ascii: "g"): rgb(155, 176, 199),
        UInt8(ascii: "G"): rgb(206, 220, 235),
        UInt8(ascii: "w"): rgb(242, 246, 250),
        UInt8(ascii: "W"): rgb(255, 255, 255),

        // Sunflower marigold gold & warm sunlight
        UInt8(ascii: "x"): rgb(143, 61, 10),
        UInt8(ascii: "y"): rgb(217, 115, 11),
        UInt8(ascii: "Y"): rgb(251, 191, 36),
        UInt8(ascii: "z"): rgb(253, 224, 71),
        UInt8(ascii: "Z"): rgb(255, 248, 196),

        // Coral-crimson tulips & glossy ruby berries
        UInt8(ascii: "R"): rgb(107, 16, 46),
        UInt8(ascii: "r"): rgb(184, 24, 65),
        UInt8(ascii: "t"): rgb(236, 58, 94),
        UInt8(ascii: "T"): rgb(255, 133, 157),
        UInt8(ascii: "p"): rgb(255, 212, 223),

        // Fragrant lavender violet & glossy indigo blueberries
        UInt8(ascii: "V"): rgb(59, 23, 115),
        UInt8(ascii: "v"): rgb(110, 58, 199),
        UInt8(ascii: "u"): rgb(167, 131, 247),
        UInt8(ascii: "U"): rgb(221, 208, 255),
        UInt8(ascii: "B"): rgb(25, 43, 107),
        UInt8(ascii: "C"): rgb(47, 99, 216),
        UInt8(ascii: "D"): rgb(122, 184, 255),
        UInt8(ascii: "E"): rgb(220, 238, 255),

        // Sakura cherry blossoms: deep plum-rose underside -> sakura pink -> pastel blush -> cream
        UInt8(ascii: "h"): rgb(106, 34, 70),
        UInt8(ascii: "H"): rgb(163, 59, 107),
        UInt8(ascii: "i"): rgb(220, 104, 152),
        UInt8(ascii: "j"): rgb(247, 161, 196),
        UInt8(ascii: "o"): rgb(255, 214, 232),
        UInt8(ascii: "O"): rgb(255, 245, 250),

        // Carved granite lantern stone, storm clouds & incandescent lantern flame
        UInt8(ascii: "s"): rgb(35, 46, 61),
        UInt8(ascii: "S"): rgb(64, 81, 102),
        UInt8(ascii: "q"): rgb(104, 124, 148),
        UInt8(ascii: "Q"): rgb(150, 170, 191),
        UInt8(ascii: "M"): rgb(200, 215, 230),
        UInt8(ascii: "1"): rgb(217, 91, 6),
        UInt8(ascii: "2"): rgb(245, 158, 11),
        UInt8(ascii: "3"): rgb(253, 224, 71),
        UInt8(ascii: "4"): rgb(255, 253, 242)
    ]

    static let wilted: [UInt8: Color] = {
        var map = normal
        let overrides: [UInt8: Color] = [
            // Parched sepia-olive foliage
            UInt8(ascii: "a"): rgb(38, 35, 25),
            UInt8(ascii: "b"): rgb(61, 56, 36),
            UInt8(ascii: "c"): rgb(94, 86, 52),
            UInt8(ascii: "d"): rgb(130, 119, 71),
            UInt8(ascii: "e"): rgb(168, 156, 95),
            UInt8(ascii: "f"): rgb(200, 188, 124),
            UInt8(ascii: "F"): rgb(222, 213, 159),
            // Faded dusty mauve sakura
            UInt8(ascii: "h"): rgb(74, 53, 61),
            UInt8(ascii: "H"): rgb(110, 80, 91),
            UInt8(ascii: "i"): rgb(148, 111, 124),
            UInt8(ascii: "j"): rgb(181, 148, 160),
            UInt8(ascii: "o"): rgb(207, 192, 198),
            UInt8(ascii: "O"): rgb(227, 218, 223),
            // Dried rose-rust tulips & berries
            UInt8(ascii: "R"): rgb(79, 41, 49),
            UInt8(ascii: "r"): rgb(122, 66, 77),
            UInt8(ascii: "t"): rgb(158, 93, 104),
            UInt8(ascii: "T"): rgb(186, 133, 142),
            UInt8(ascii: "p"): rgb(217, 182, 188),
            // Muted dusty lavender & blueberries
            UInt8(ascii: "V"): rgb(53, 45, 71),
            UInt8(ascii: "v"): rgb(86, 75, 110),
            UInt8(ascii: "u"): rgb(124, 114, 148),
            UInt8(ascii: "U"): rgb(171, 164, 189),
            UInt8(ascii: "B"): rgb(42, 49, 74),
            UInt8(ascii: "C"): rgb(70, 82, 115),
            UInt8(ascii: "D"): rgb(110, 124, 153),
            UInt8(ascii: "E"): rgb(168, 178, 196),
            // Wilted muted mustard sunflower
            UInt8(ascii: "x"): rgb(94, 61, 30),
            UInt8(ascii: "y"): rgb(133, 90, 39),
            UInt8(ascii: "Y"): rgb(166, 124, 53),
            UInt8(ascii: "z"): rgb(191, 160, 84),
            UInt8(ascii: "Z"): rgb(217, 197, 139),
            // Dim dying lantern ember
            UInt8(ascii: "1"): rgb(92, 52, 25),
            UInt8(ascii: "2"): rgb(138, 82, 36),
            UInt8(ascii: "3"): rgb(179, 124, 58),
            UInt8(ascii: "4"): rgb(209, 167, 102)
        ]
        for (k, v) in overrides {
            map[k] = v
        }
        return map
    }()

    static func color(for key: UInt8, wilted: Bool) -> Color? {
        wilted ? self.wilted[key] : self.normal[key]
    }
}

// MARK: - Pre-Compiled Run-Length Pixel Sprite Representation

private struct PixelRun: Sendable {
    let x: Int
    let y: Int
    let length: Int
    let key: UInt8
}

private struct PixelSprite: Sendable {
    let width: Int
    let height: Int
    let runs: [PixelRun]

    init(_ rows: [String]) {
        self.height = rows.count
        self.width = rows.first?.utf8.count ?? 0
        var compiled: [PixelRun] = []
        compiled.reserveCapacity(width * height / 2)

        let transparent = UInt8(ascii: ".")
        for (y, row) in rows.enumerated() {
            let bytes = Array(row.utf8)
            var x = 0
            while x < bytes.count {
                let b = bytes[x]
                if b == transparent {
                    x += 1
                    continue
                }
                var end = x + 1
                while end < bytes.count && bytes[end] == b {
                    end += 1
                }
                compiled.append(PixelRun(x: x, y: y, length: end - x, key: b))
                x = end
            }
        }
        self.runs = compiled
    }
}

// MARK: - Hand-Crafted 16-Bit Botanical, Sanctuary & Sky Sprites (1:1 Native Pixel Grid)

private enum PixelGardenSprites {
    // Day 0: Tilled warm soil mound with tender emerging twin-leaf sprout (14 x 11)
    static let seedMound = PixelSprite([
        "..............",
        "...Ff.........",
        "..fedc...fe...",
        "...cbcd.fedc..",
        ".....dcbdcba..",
        "......cbba....",
        "......cb......",
        "....lmnNml....",
        "...lmmnnmml...",
        "..kllmmmmllk..",
        ".kkllllllllkk."
    ])

    // MARK: CH 01 — Clover & Daisy (Days 0 -> 7)
    static let daisyStage1 = PixelSprite([
        "..............",
        "......wW......",
        ".....gYwg.....",
        "...fe.cd......",
        "..fedcdcb.ef..",
        ".edcbcdcbcdcb.",
        ".dcbcdcbcdcba.",
        "..bcbbccbbba..",
        ".............."
    ])

    static let daisyStage2 = PixelSprite([
        "......WW........",
        ".....wZYw.......",
        "....GwYYwG..wW..",
        ".....gwwg..gYwg.",
        "..fe..cd....cd..",
        ".fedc.cb.fe.cb..",
        ".dcbcdcbcedcdcb.",
        "edcbcdcbcdcbcdba",
        "dcbcdcbbcdcbcbba",
        ".bbccbbabbccbaa.",
        "................"
    ])

    static let daisyMature = PixelSprite([
        ".......WW.........",
        "......wZZw........",
        ".....WwYZwW...WW..",
        "..wW..GyyG...wZYw.",
        ".wZYw..gg...GwYYwG",
        ".GyyG..cd....gwwg.",
        "..gg.fe.c.fe..cd..",
        ".fe.fedcdcedc.cb.f",
        "fedcdcbcdcbcdcbced",
        "dcbcdcbcdcbcdcbcdb",
        ".bcbcbbacbcbbacbba",
        "..aaaa...aaaa..aa."
    ])

    // MARK: CH 02 — Tulip & Lavender (Days 7 -> 21)
    static let tulipStage1 = PixelSprite([
        "................",
        ".....tT.........",
        "....trRt....u...",
        ".....RR....vuv..",
        ".....cd.....V...",
        "...f.cb.e..cd...",
        "..edccb.dc.cb...",
        "..dcbbc.cb.bc...",
        ".edcbbc.bcbbc...",
        "..cbba..aabba...",
        "................"
    ])

    static let tulipStage2 = PixelSprite([
        "..............U...",
        ".....T.t.....uuv..",
        "....Ttrrt....vVv..",
        "....trRRt...uuv...",
        "..t..rRR....vVv...",
        ".trr..cd.....cV...",
        ".rRr..cb..f..cd...",
        "..R..fcb.edc.cb...",
        "..c.edcb.dcb.bc...",
        ".ec.dcbb.cbb.cb...",
        ".dc.cbbb.bbbcbc...",
        "..c.bbba.abbbba...",
        "....aaa...aaaa....",
        ".................."
    ])

    static let tulipMature = PixelSprite([
        "...............U....",
        "......p.t.....uuv...",
        ".....Ttrrt....vVv...",
        ".p.t.trrrt...uuv.U..",
        "Ttrrt.rRRt.t.vVvuuv.",
        "trrrt..RR.Ttr.VvVv..",
        ".rRR...cd.trr..cV...",
        "..R..f.cb.rRr..cd...",
        "..cdedccb..R...cb...",
        ".fcbdcbbc.ecd..bc...",
        "edcb.cbbb.dcb.cbc...",
        "dcbb.bbba.cbb.cba...",
        ".cbb..aa..bbb.baa...",
        "..aa.......aa..aa...",
        "...................."
    ])

    // MARK: CH 03 — Wild Berry Bush (Days 21 -> 45)
    static let berryStage1 = PixelSprite([
        "................",
        ".....feef.......",
        "...fedddedc.....",
        "..eddWYWddcb....",
        ".edccdddccdbb...",
        ".dcccbcdWYWcb...",
        "..bcbcccdccba...",
        "...abbbbbbba....",
        ".....klmnk......",
        ".....klmlk......",
        "................"
    ])

    static let berryStage2 = PixelSprite([
        "......feef........",
        "....ffedddfe......",
        "...eddddddccde....",
        "..eddWYWddptdc....",
        ".edccdddccrRccb...",
        ".dcccdcccccdccba..",
        "fdccptcccdccWYWb..",
        "edccrRcbcccdccba..",
        ".dccbbcbcdccbbba..",
        "..abbbbccbbbbaa...",
        ".....aklmnka......",
        "......klmlk.......",
        ".................."
    ])

    static let berryMature = PixelSprite([
        "......Fffef.........",
        "....ffedddffe.......",
        "..ffedddddccfe......",
        ".feddptddccddfe.....",
        ".fedcrRddccEDdde....",
        "fedccddcccdCBccde...",
        "edccWYWbcccdccptdb..",
        "dcccdcbabccdcrRccb..",
        "dcccEDcbcccdcccdcb..",
        ".bccCBcbptccEDcbba..",
        ".bbccbccrRccCBcbaa..",
        "..aabbbbacbbbbbaa...",
        ".....aaklmnkaa......",
        ".......klmnk........",
        "......kllmlkk......."
    ])

    // MARK: CH 04 — Mammoth Sunflower (Days 45 -> 90)
    static let sunflowerStage1 = PixelSprite([
        "..............",
        "..............",
        "......fe......",
        ".....fedc.....",
        ".....dcba.....",
        "......cd......",
        "..fe..cd......",
        ".fedc.cb..fe..",
        ".dcedccb.fedc.",
        "..cbbccb.dcba.",
        "...a..cbcbba..",
        "......cbba....",
        "......cb......",
        "......cb......",
        ".....bcb......",
        ".....aba......"
    ])

    static let sunflowerStage2 = PixelSprite([
        "................",
        "......f.f.......",
        ".....fZYZf......",
        "....feYYYef.....",
        "....edccdde.....",
        ".....dcccb......",
        "......bcb.......",
        "......cd........",
        "......cd........",
        "...fe.cb........",
        "..fedccb...fe...",
        ".edceccb..fedc..",
        ".dcbcccb..dcedc.",
        "..bbbacb.dcbba..",
        "......cbcbba....",
        "......cbba......",
        "......cb........",
        "..fe..cb........",
        ".fedc.cb..fe....",
        ".dcbcccb.fedc...",
        "..abbbcb.dcba...",
        "......cbcbba....",
        "......cb........",
        ".....bcb........"
    ])

    static let sunflowerMature = PixelSprite([
        ".......Z.Z........",
        ".....ZZzYzZZ......",
        "....ZzYYYYzYz.....",
        "...ZzYylmnyYYy....",
        "..ZZYylnmlnyYYy...",
        "..zYYlmknkmlYYx...",
        ".ZZYYlknmnklYYyx..",
        ".zYYYlnmlnmlYYyx..",
        "..zYYlmnklmlYYx...",
        "..yYYylmknmyYyx...",
        "...yYYylmlyYYx....",
        "....xyYYYYYyx.....",
        ".....xyYyyxx......",
        "......fdedf.......",
        ".......bcb........",
        "...fe..cd.........",
        "..fedc.cd.........",
        ".edcedccb.........",
        ".dcbcccb...fe.....",
        "..cbbacb..fedc....",
        "...aa..cbedcedc...",
        ".......cb.dcbccb..",
        "..fe...cb.cbbba...",
        ".fedc..cbcbba.....",
        ".dcedccb.ba.......",
        "..cbbccb...fe.....",
        "...aa.cb..fedc....",
        "......cb..dcbba...",
        "......cbcbba......",
        ".....abcbba......."
    ])

    // MARK: CH 05 — Sakura Tree (Days 90 -> 180)
    static let sakuraStage1 = PixelSprite([
        "......OOoo........",
        "....OOoojji.......",
        "...OojjjjiiH......",
        "..Oojjiiijjji.....",
        "..ojjiiHHiiijH....",
        "...jiHH..Hiijh....",
        "....Hh.lm.HHh.....",
        ".......lmn........",
        ".......klm........",
        "........klm.......",
        "........klm.......",
        "........klm.......",
        ".......klmn.......",
        ".......klml.......",
        ".......klml.......",
        "......klmnl.......",
        "......klmml.......",
        ".....kllmmlk......",
        "....kkllmmllk.....",
        ".................."
    ])

    static let sakuraStage2 = PixelSprite([
        ".........OOOooj...........",
        "......OOOoojjjjii.........",
        "....OOoojjjjiijjji........",
        "...OojjjjiiHHijjjji.......",
        "..OojjjiiHHHiiijjjji......",
        ".OOojjiiHHiiOojjjjiiH.....",
        ".OojjiiHHiiijjjjjiiiH.....",
        ".ojjiiHHHiiijjjjiiiHHj....",
        "..jiiHHHiijjjjiiiiHHji....",
        "..iHHHh..HHiiiHHHhhii.....",
        "...hhh..klmn.hhhh.hh......",
        ".........klmnl..lm........",
        "..........klmnllmk........",
        "..........klmnmlk.........",
        "..........klmnlk..........",
        ".........klmnmlk..........",
        ".........klmmlk...........",
        ".........klmnlk...........",
        "........klmnmlk...........",
        "........klmnmlk...........",
        ".......klmnmmlk...........",
        ".......kllmnmllk..........",
        "......kllmnmmllk..........",
        ".....kklmnmmmllkk.........",
        "....j.kkllmllmmllk.o......",
        ".........................."
    ])

    static let sakuraMature = PixelSprite([
        ".............OOOOoojj.................",
        "..........OOOOoojjjjjii...............",
        "........OOOoojjjjjiiijjj..............",
        "......OOooojjjjjiiiHHijjjji...........",
        ".....OOojjjjjjiiiHHHHiiijjjjii........",
        "...OOooojjjjiiiHHiiOOoojjjjjiii.......",
        "..OOojjjjjiiiHHiiOojjjjjjiiiiHHj......",
        ".OOojjjjiiiHHHiiOojjjjjiiiiHHHjjj.....",
        ".OojjjjiiHHHiiiijjjjjiiiiHHHiiijjji...",
        "OojjjiiHHHiiiiijjjjiiiiHHHiiijjjjiiH..",
        "ojjjiiHHiiOOoojjjjiiiHHHiiiijjjjiiiHH.",
        "jjjiiHHiiOojjjjjiiiHHHiiiiijjjjiiiiHHh",
        "jjiiHHHiiijjjjiiiHHHiiiiiiijjjiiiiHHhh",
        ".jiiHHHiijjjjiiiHHHiiiiiijjjjiiiiHHhh.",
        ".iiHHHHiiijjiiiHHHhhiiiiiijjiiiiHHhh..",
        "..HHHHh..HHiiHHHHh..HHHiiijjiiiHHhh...",
        "...hhh....klm.hhh....HHHiiiiiHHHhh....",
        "..........klmnl....lm..HHHHHHHHh......",
        "...........kllmnnmlmnl...hhhhhh.......",
        ".............klmnnmnmlk...............",
        "..............klmnnmlk................",
        "..............klmnnmlk................",
        ".............klmnnmmlk................",
        ".............klmnnmmlk................",
        "............klmnnnmmlk................",
        "............klmnnmmllk................",
        "...........klmnnnmmllk................",
        "...........klmnnmmmllk................",
        "..........kllmnnmmmllkk...............",
        ".........kllmnnnmmmllkkk..............",
        ".......kkllmnnnmmmmlllkkk.............",
        "......kklmmllmnnmmmllllkkk............",
        ".....o..kkk..kllmlk..kkk..j...........",
        ".............klllk....................",
        "......................................",
        "......................................"
    ])

    // MARK: CH 06 — Ancient Oak (Days 180 -> 365)
    static let oakStage1 = PixelSprite([
        "......Ffee........",
        "....Ffeedddc......",
        "...feedddccdb.....",
        "..eeddccbbccde....",
        "..ddccbbabccdb....",
        "...cbbba.cbbba....",
        "....aaa.l.aaa.....",
        ".......klm........",
        ".......klm........",
        ".......klm........",
        ".......klm........",
        ".......klm........",
        ".......klm........",
        ".......klml.......",
        "......klmnl.......",
        "......klmml.......",
        ".....kllmmlk......",
        "....kkllmmllk.....",
        "....kk.kllk.k.....",
        ".................."
    ])

    static let oakStage2 = PixelSprite([
        "........Fffeedd...........",
        ".....Fffeedddddcc.........",
        "....feedddddcccdde........",
        "...eedddccbbccdddcc.......",
        "..feddccbbabccddcccb......",
        ".Ffeeddcbbabbcffeddcb.....",
        ".eeddccbbabbbceeddcccb....",
        ".ddccbbbaabbbbccddcccba...",
        ".ccbbbaaabbbbbccbbcccba...",
        "..bbaaa..abbbbccbbbbba....",
        "...aaa...klmnl.abbbba.....",
        ".........klmnml..aaa......",
        "..........klmnml..........",
        "..........klmnlk..........",
        ".........klmnmlk..........",
        ".........klmnmlk..........",
        ".........klmnmlk..........",
        "........klmnmmlk..........",
        "........klmnmmlk..........",
        ".......klmnnmmlk..........",
        ".......kllmnmmllk.........",
        "......kllmnmmmllkk........",
        ".....kklmmnnmmmllkk.......",
        "....kkllmllmmllllkkk......",
        "....kk..kkllllk...kk......",
        ".........................."
    ])

    static let oakMature = PixelSprite([
        ".............FFffeedd.................",
        "..........FFffeeddddddc...............",
        "........Fffeedddddccddffe.............",
        "......Ffeedddddccbbccddffee...........",
        ".....feeddddccbbbbccddddccde..........",
        "...Fffeeddccbbabbccdddddcccde.........",
        "..FfeedddccbbabbbccFfeeddcccde........",
        ".Ffeeddccbbbaabbccfeeddddccddcb.......",
        ".eedddccbbbaabbccdddddccbbccddcb......",
        "ffeddccbbbaabbccddccbbbaabccddccb.....",
        "eeddccbbbaabbccddccbbbaaabccddccba....",
        "eddccbbbaabbbccddccbbbaaabccdddccba...",
        "ddccbbbaaabbbcccbbbaaaabbbccddcccba...",
        "ccbbbaaaabbbbcccbbbaaaabbbccbbbccba...",
        ".cbbaaa.yY.aabbbbbaaaabbbbccbbbbba....",
        ".bbbaa.xyY..aaabbbbaaaabbbccbbbba.....",
        "..bbaa..aa...aaabbbbaa..aabbYybba.....",
        "...aaa.....klmnl.aaaa..lm.abxyYaa.....",
        "...........klmnml....klmnl..aaaa......",
        "............klmnml..klmnmlk...........",
        ".............klmnmllmnnmlk............",
        "..............klmnnnmnmlk.............",
        "..............klmnnknmmlk.............",
        "..............klmnnknmmlk.............",
        ".............klmnnnmmllk..............",
        ".............klmnnmmmllk..............",
        "............klmnnnmmmllk..............",
        "............klmnnnmmmllk..............",
        "...........kllmnnnmmmllkk.............",
        "..........kllmnnnnmmmllkkk............",
        "........kkllmnnnmmmmmmlkkkk...........",
        ".......kklmmllmnnnmmllllkkkk..........",
        "......kk.kkl..klmmlk..kll..kk.........",
        "..............kllmlk..................",
        "......................................",
        "......................................"
    ])

    // MARK: CH 07 — Japanese Stone Lantern (Days 365 -> 730)
    static let lanternStage1 = PixelSprite([
        "..............",
        "..............",
        "..............",
        "...edMQQqqS...",
        "..dcbQQqqqSS..",
        "...ssSqqqSSs..",
        ".....QqqSs....",
        ".....QqqSs....",
        "....MQqqqSs...",
        "...QQqqqSSss..",
        "..SQqqqqSSSss.",
        "..sssssssssss.",
        ".............."
    ])

    static let lanternStage2 = PixelSprite([
        "......MQ......",
        ".....QqqS.....",
        "....edMQqS....",
        "..fedcbQQqS...",
        ".edMQQQqqqSS..",
        "MQQQqqqqqSSSss",
        ".ssSqqqqSSsss.",
        "...sQ121qs....",
        "...sQ232qs....",
        "...sQ121qs....",
        "..MQQqqqSSS...",
        "...SSqqqSs....",
        ".....QqqSs....",
        ".....QqqSs....",
        "....MQqqqSs...",
        "...QQqqqSSss..",
        "..SQqqqqSSSss.",
        "..sssssssssss."
    ])

    static let lanternMatureA = PixelSprite([
        "......MQ......",
        ".....QqqS.....",
        "....edMQqS....",
        "..fedcbQQqS...",
        ".edMQQQqqqSS..",
        "MQQQqqqqqSSSss",
        ".ssSqqqqSSsss.",
        "...s23432s....",
        "...s24442s....",
        "...s12321s....",
        "..MQQqqqSSS...",
        "...SSqqqSs....",
        ".....QqqSs....",
        ".....QqqSs....",
        "....MQqqqSs...",
        "...QQqqqSSss..",
        "..SQqqqqSSSss.",
        "..sssssssssss."
    ])

    static let lanternMatureB = PixelSprite([
        "......MQ......",
        ".....QqqS.....",
        "....edMQqS....",
        "..fedcbQQqS...",
        ".edMQQQqqqSS..",
        "MQQQqqqqqSSSss",
        ".ssSqqqqSSsss.",
        "...s24432s....",
        "...s34443s....",
        "...s23332s....",
        "..MQQqqqSSS...",
        "...SSqqqSs....",
        ".....QqqSs....",
        ".....QqqSs....",
        "....MQqqqSs...",
        "...QQqqqSSss..",
        "..SQqqqqSSSss.",
        "..sssssssssss."
    ])

    // MARK: Celestial, Weather & Peripheral Scenery Sprites
    static let crescentMoon = PixelSprite([
        "...ZZZ...",
        ".ZZZZ4...",
        ".ZZZ.....",
        "ZZZ......",
        "ZZN......",
        "ZZZ......",
        ".ZZZ.....",
        ".ZZZZ4...",
        "...ZZZ..."
    ])

    static let morningSun = PixelSprite([
        "...zZz...",
        ".zzZZZzz.",
        ".zZZZZZz.",
        "zZZZWZZZz",
        "ZZZWWWZZZ",
        "zZZZWZZZz",
        ".zZZZZZz.",
        ".zzZZZzz.",
        "...zZz..."
    ])

    static let cloudLarge = PixelSprite([
        "......WWWWW............",
        "....WWWWWWWWW...WWW....",
        "...WWWWWWWWWWWWWWWWW...",
        ".WWWWwwwwwwwwwwwwwwww..",
        "wwwwwwwwwwwwwwwwwwwwww.",
        ".GGGGGGGGGGGGGGGGGGGG.."
    ])

    static let cloudSmall = PixelSprite([
        "....WWWW.......",
        "..WWWWWWWWWW...",
        ".WWwwwwwwwwww..",
        "wwwwwwwwwwwwww.",
        ".GGGGGGGGGGGG.."
    ])

    static let stormCloud = PixelSprite([
        ".......MMMMMM.............",
        "....MMMMMMQQQQQQ..MMM.....",
        "..MMQQQQQQqqqqqqqqqqQQ....",
        ".MQQqqqqqqqqqqqqqqqqqqq...",
        "qqqqqqqqqqqqqqqqqqqqqqqq..",
        ".SSSSSSSSSSSSSSSSSSSSSS...",
        "..ssssssssssssssssssss...."
    ])

    static let miniStormCloud = PixelSprite([
        "....MMMMMM......",
        "..MMQQQQqqqq....",
        ".MQqqqqqqqqqq...",
        "SSSSSSSSSSSSSS..",
        ".ssssssssssss..."
    ])

    static let mossyRock = PixelSprite([
        "...feMQq...",
        "..edcQQqqS.",
        ".bQQqqqqSSs",
        ".sSSSSSSsss"
    ])

    static let gardenSignpost = PixelSprite([
        "..NNNNNN..",
        ".Nmmmmmmn.",
        ".Nmmkkmmn.",
        "..kllllk..",
        "....lm....",
        "....lm....",
        "...klmk..."
    ])

    static func sprite(for key: GardenChapterID, progress: Double, flickerFrame: Bool) -> PixelSprite {
        switch key {
        case .daisy:
            if progress < 0.35 { return daisyStage1 }
            if progress < 0.72 { return daisyStage2 }
            return daisyMature
        case .tulip:
            if progress < 0.35 { return tulipStage1 }
            if progress < 0.72 { return tulipStage2 }
            return tulipMature
        case .berry:
            if progress < 0.35 { return berryStage1 }
            if progress < 0.72 { return berryStage2 }
            return berryMature
        case .sunflower:
            if progress < 0.35 { return sunflowerStage1 }
            if progress < 0.72 { return sunflowerStage2 }
            return sunflowerMature
        case .sakura:
            if progress < 0.35 { return sakuraStage1 }
            if progress < 0.72 { return sakuraStage2 }
            return sakuraMature
        case .oak:
            if progress < 0.35 { return oakStage1 }
            if progress < 0.72 { return oakStage2 }
            return oakMature
        case .lantern:
            if progress < 0.35 { return lanternStage1 }
            if progress < 0.72 { return lanternStage2 }
            return flickerFrame ? lanternMatureA : lanternMatureB
        }
    }
}

// MARK: - Crisp Integer-Aligned Sub-Pixel Seamless Drawing Surface

private struct PixelDrawSurface {
    let context: GraphicsContext
    let pxSize: CGFloat
    let logicalW: Int
    let logicalH: Int
    private let overlap: CGFloat = 0.4

    func fill(_ x: Int, _ y: Int, _ w: Int, _ h: Int, _ color: Color) {
        guard w > 0, h > 0 else { return }
        if x + w <= 0 || y + h <= 0 || x >= logicalW || y >= logicalH { return }
        let rect = CGRect(
            x: CGFloat(x) * pxSize,
            y: CGFloat(y) * pxSize,
            width: CGFloat(w) * pxSize + overlap,
            height: CGFloat(h) * pxSize + overlap
        )
        context.fill(Path(rect), with: .color(color))
    }

    /// Stepped pixel-rounded circular/elliptical disc using scanline runs (zero boxy alpha artifacts!).
    func fillDisc(cx: Int, cy: Int, radius: Double, color: Color, aspectY: Double = 1.0) {
        guard radius > 0 else { return }
        let r2 = radius * radius
        let yRad = Int(ceil(radius / max(0.2, aspectY)))
        for dy in -yRad...yRad {
            let yy = Double(dy) * aspectY
            let rem = r2 - yy * yy
            guard rem >= 0 else { continue }
            let dxMax = Int(floor(sqrt(rem)))
            fill(cx - dxMax, cy + dy, dxMax * 2 + 1, 1, color)
        }
    }

    func draw(_ sprite: PixelSprite, x: Int, y: Int, scale: Int = 1, wilted: Bool = false) {
        for run in sprite.runs {
            guard let color = PixelGardenPalette.color(for: run.key, wilted: wilted) else { continue }
            fill(x + run.x * scale, y + run.y * scale, run.length * scale, scale, color)
        }
    }

    func drawCentered(
        _ sprite: PixelSprite,
        cx: Int,
        baseY: Int,
        scale: Int = 1,
        wilted: Bool = false,
        shadowRadius: Double = 0
    ) {
        let droop = wilted ? 1 : 0
        if shadowRadius > 0 {
            fillDisc(
                cx: cx,
                cy: baseY - 1,
                radius: shadowRadius,
                color: Color(red: 0.04, green: 0.10, blue: 0.09).opacity(0.36),
                aspectY: 3.4
            )
        }
        let drawX = cx - (sprite.width * scale) / 2
        let drawY = baseY - sprite.height * scale + droop
        draw(sprite, x: drawX, y: drawY, scale: scale, wilted: wilted)
    }
}

// MARK: - Panoramic 16-Bit Living Garden Canvas (160x84 Adaptive Square-Pixel Vista)

struct GardenPanoramaCanvas: View {
    let effectiveDays: Double
    let activeChapterKey: GardenChapterID
    let isWilted: Bool
    let waterBurstTrigger: Int

    @Environment(\.colorScheme) private var scheme
    @State private var waterEndTime: Date = .distantPast

    init(
        effectiveDays: Double,
        activeChapterKey: GardenChapterID,
        isWilted: Bool,
        waterBurstTrigger: Int
    ) {
        self.effectiveDays = effectiveDays
        self.activeChapterKey = activeChapterKey
        self.isWilted = isWilted
        self.waterBurstTrigger = waterBurstTrigger
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 24.0)) { timeline in
            let now = timeline.date
            let t = now.timeIntervalSinceReferenceDate
            let isWatering = now < waterEndTime

            Canvas { context, size in
                guard size.width > 1, size.height > 1 else { return }
                let pxSize = max(0.5, min(size.width / 160.0, size.height / 84.0))
                let logicalW = max(160, Int(ceil(size.width / pxSize)))
                let logicalH = max(84, Int(ceil(size.height / pxSize)))
                let originX = (logicalW - 160) / 2
                let gY = logicalH - 22
                let dark = scheme == .dark

                let surface = PixelDrawSurface(
                    context: context,
                    pxSize: pxSize,
                    logicalW: logicalW,
                    logicalH: logicalH
                )

                drawSkyAndCelestials(surface, gY: gY, dark: dark, t: t)
                drawHillsAndFence(surface, originX: originX, gY: gY, dark: dark)
                drawMeadowPathAndSoil(surface, originX: originX, gY: gY, dark: dark)
                drawPeripheralWings(surface, originX: originX, gY: gY, dark: dark)
                drawLilyPond(surface, originX: originX, gY: gY, dark: dark, t: t)
                drawGardenChapters(surface, originX: originX, gY: gY, dark: dark, t: t)
                drawWildlifeAndAtmosphere(surface, originX: originX, gY: gY, dark: dark, t: t, isWatering: isWatering)
            }
        }
        .onChange(of: waterBurstTrigger) { _, _ in
            waterEndTime = Date().addingTimeInterval(1.8)
        }
    }

    private func chapterProgress(for key: GardenChapterID) -> Double {
        guard let chapter = GardenCatalog.chapters.first(where: { $0.key == key }) else {
            return 0
        }
        return GardenCatalog.progress(of: chapter, forEffectiveDays: effectiveDays)
    }

    private func activeChapterCenterX(originX: Int) -> Int {
        switch activeChapterKey {
        case .daisy: return originX + 15
        case .tulip: return originX + 46
        case .berry: return originX + 88
        case .sunflower: return originX + 29
        case .sakura: return originX + 122
        case .oak: return originX + 66
        case .lantern: return originX + 146
        }
    }

    // MARK: Layer 1 — Banded Sky with 1px Diagonal Bayer Dithering + Moon/Stars/Sun/Clouds

    private func drawSkyAndCelestials(_ s: PixelDrawSurface, gY: Int, dark: Bool, t: Double) {
        let sky: [Color] = dark
            ? [
                PixelGardenPalette.rgb(9, 13, 28),
                PixelGardenPalette.rgb(13, 20, 42),
                PixelGardenPalette.rgb(18, 28, 57),
                PixelGardenPalette.rgb(24, 38, 74),
                PixelGardenPalette.rgb(32, 49, 90),
                PixelGardenPalette.rgb(41, 62, 106)
            ]
            : [
                PixelGardenPalette.rgb(84, 164, 222),
                PixelGardenPalette.rgb(108, 182, 232),
                PixelGardenPalette.rgb(136, 200, 240),
                PixelGardenPalette.rgb(168, 218, 246),
                PixelGardenPalette.rgb(202, 234, 248),
                PixelGardenPalette.rgb(234, 246, 236)
            ]

        let bandH = max(8, Int(ceil(Double(gY) / Double(sky.count))))
        for (idx, col) in sky.enumerated() {
            s.fill(0, idx * bandH, s.logicalW, bandH + 2, col)
        }

        // Authentic 4-row alternating diagonal Bayer dithering along every sky seam
        for b in 1..<sky.count {
            let seam = b * bandH
            let upper = sky[b - 1]
            let lower = sky[b]
            for x in 0..<s.logicalW {
                let phase = x + b
                if phase % 4 == 0 {
                    s.fill(x, seam - 2, 1, 1, lower)
                }
                if phase % 2 == 1 {
                    s.fill(x, seam - 1, 1, 1, lower)
                    s.fill(x, seam, 1, 1, upper)
                }
                if phase % 4 == 2 {
                    s.fill(x, seam + 1, 1, 1, upper)
                }
            }
        }

        if dark {
            let mx = s.logicalW - 24
            let my = 6
            let moonGlow = PixelGardenPalette.rgb(254, 243, 199)
            s.fillDisc(cx: mx + 4, cy: my + 4, radius: 9.5, color: moonGlow.opacity(0.06))
            s.fillDisc(cx: mx + 4, cy: my + 4, radius: 6.5, color: moonGlow.opacity(0.11))
            s.draw(PixelGardenSprites.crescentMoon, x: mx, y: my)

            // Twinkling stars spanning the entire viewport width
            let starSeeds: [(Double, Int)] = [
                (0.06, 6), (0.14, 12), (0.22, 5), (0.31, 15), (0.40, 7),
                (0.49, 13), (0.58, 6), (0.67, 16), (0.75, 9), (0.81, 19),
                (0.11, 20), (0.28, 21), (0.45, 19), (0.62, 17), (0.91, 20), (0.19, 16)
            ]
            for (idx, seed) in starSeeds.enumerated() {
                let sx = Int(Double(s.logicalW) * seed.0)
                let sy = seed.1
                if abs(sx - (mx + 4)) < 11 && abs(sy - (my + 4)) < 11 { continue }
                let twinkle = sin(t * 2.3 + Double(idx) * 1.45)
                let col: Color
                if twinkle > 0.25 {
                    col = PixelGardenPalette.rgb(248, 250, 252)
                } else if twinkle > -0.30 {
                    col = PixelGardenPalette.rgb(178, 198, 226)
                } else {
                    col = PixelGardenPalette.rgb(78, 100, 136)
                }
                s.fill(sx, sy, 1, 1, col)
                if idx % 4 == 0 && twinkle > 0.42 {
                    let glint = PixelGardenPalette.rgb(203, 213, 225).opacity(0.48)
                    s.fill(sx - 1, sy, 3, 1, glint)
                    s.fill(sx, sy - 1, 1, 3, glint)
                }
            }

            // Subtle periodic shooting star across the starry twilight sky
            let shootCycle = t.truncatingRemainder(dividingBy: 11.0)
            if shootCycle < 0.75 {
                let frac = shootCycle / 0.75
                let stX = Int(Double(s.logicalW) * 0.62 - frac * 34.0)
                let stY = Int(5.0 + frac * 11.0)
                s.fill(stX, stY, 2, 1, Color.white.opacity(0.95))
                s.fill(stX + 2, stY - 1, 3, 1, PixelGardenPalette.rgb(224, 242, 254).opacity(0.55))
                s.fill(stX + 5, stY - 2, 3, 1, PixelGardenPalette.rgb(186, 230, 253).opacity(0.25))
            }
        } else {
            let sx0 = s.logicalW - 26
            let sy0 = 6
            let sunPulse = sin(t * 1.4) * 0.4
            let sunGlow = PixelGardenPalette.rgb(254, 240, 138)
            s.fillDisc(cx: sx0 + 4, cy: sy0 + 4, radius: 10.5 + sunPulse, color: sunGlow.opacity(0.11))
            s.fillDisc(cx: sx0 + 4, cy: sy0 + 4, radius: 7.2 + sunPulse * 0.5, color: sunGlow.opacity(0.20))
            s.draw(PixelGardenSprites.morningSun, x: sx0, y: sy0)

            // Multi-layered drifting puffy pixel clouds at parallax speeds
            let span = Double(s.logicalW + 34)
            let c1X = Int((t * 2.1 + 16.0).truncatingRemainder(dividingBy: span)) - 24
            let c2X = Int((t * 1.3 + span * 0.54).truncatingRemainder(dividingBy: span)) - 18
            let c3X = Int((t * 0.9 + span * 0.30).truncatingRemainder(dividingBy: span)) - 18
            s.draw(PixelGardenSprites.cloudLarge, x: c1X, y: 6)
            s.draw(PixelGardenSprites.cloudSmall, x: c2X, y: 12)
            s.draw(PixelGardenSprites.cloudSmall, x: c3X, y: 18)
        }
    }

    // MARK: Layer 2 — Pine-Crested Distant Rolling Hills & Weathered Cedar Picket Fence

    private func drawHillsAndFence(_ s: PixelDrawSurface, originX: Int, gY: Int, dark: Bool) {
        let hillFar = dark
            ? PixelGardenPalette.rgb(19, 36, 56)
            : PixelGardenPalette.rgb(130, 186, 178)
        let hillFarRim = dark
            ? PixelGardenPalette.rgb(28, 52, 78)
            : PixelGardenPalette.rgb(156, 208, 196)
        let hillMid = dark
            ? PixelGardenPalette.rgb(20, 50, 52)
            : PixelGardenPalette.rgb(86, 158, 116)
        let hillMidRim = dark
            ? PixelGardenPalette.rgb(32, 76, 70)
            : PixelGardenPalette.rgb(120, 192, 132)

        for x in 0..<s.logicalW {
            let wx = Double(x - originX)
            let yf = gY - 12 - Int((sin(wx * 0.042 + 0.4) * 5.5 + cos(wx * 0.021) * 3.0).rounded())
            s.fill(x, yf, 1, gY - yf, hillFar)
            s.fill(x, yf, 1, 1, hillFarRim)

            // Tiny atmospheric pine silhouettes along the distant mountain crest
            let pineSeed = ((x - originX) % 19 + 19) % 19
            if pineSeed == 3 || pineSeed == 11 {
                s.fill(x, yf - 2, 1, 2, hillFar)
                s.fill(x - 1, yf - 1, 3, 1, hillFar)
            }

            let ym = gY - 6 - Int((sin(wx * 0.058 + 2.2) * 3.8 + cos(wx * 0.03) * 1.5).rounded())
            s.fill(x, ym, 1, gY - ym, hillMid)
            s.fill(x, ym, 1, 1, hillMidRim)
        }

        // Weathered cedar picket fence with welcoming gap around the stone stepping path
        let postHi = dark
            ? PixelGardenPalette.rgb(107, 74, 56)
            : PixelGardenPalette.rgb(196, 152, 112)
        let postMid = dark
            ? PixelGardenPalette.rgb(74, 49, 39)
            : PixelGardenPalette.rgb(156, 112, 78)
        let postSh = dark
            ? PixelGardenPalette.rgb(48, 31, 27)
            : PixelGardenPalette.rgb(112, 78, 54)
        let railCol = dark
            ? PixelGardenPalette.rgb(64, 42, 34)
            : PixelGardenPalette.rgb(138, 98, 66)

        let gapStart = originX + 63
        let gapEnd = originX + 83

        // Horizontal fence rails left & right of garden entrance
        s.fill(0, gY - 5, gapStart, 1, railCol)
        s.fill(0, gY - 4, gapStart, 1, postSh)
        s.fill(0, gY - 2, gapStart, 1, railCol)

        s.fill(gapEnd, gY - 5, s.logicalW - gapEnd, 1, railCol)
        s.fill(gapEnd, gY - 4, s.logicalW - gapEnd, 1, postSh)
        s.fill(gapEnd, gY - 2, s.logicalW - gapEnd, 1, railCol)

        let firstPost = ((originX + 4) % 11 + 11) % 11
        var px = firstPost
        while px < s.logicalW {
            if px < gapStart - 1 || px >= gapEnd {
                s.fill(px, gY - 7, 1, 7, postHi)
                s.fill(px + 1, gY - 8, 1, 8, postMid)
                s.fill(px + 2, gY - 7, 1, 7, postSh)
            }
            px += 11
        }
    }

    // MARK: Layer 3 — Meadow Turf, Overhanging Grass, Stepping Stones & Soil Cutaway

    private func drawMeadowPathAndSoil(_ s: PixelDrawSurface, originX: Int, gY: Int, dark: Bool) {
        let turfTop = dark
            ? PixelGardenPalette.rgb(36, 94, 64)
            : PixelGardenPalette.rgb(98, 184, 96)
        let turfMid = dark
            ? PixelGardenPalette.rgb(26, 72, 52)
            : PixelGardenPalette.rgb(68, 148, 82)
        let turfDeep = dark
            ? PixelGardenPalette.rgb(19, 54, 42)
            : PixelGardenPalette.rgb(49, 118, 69)
        let bladeHi = dark
            ? PixelGardenPalette.rgb(56, 134, 82)
            : PixelGardenPalette.rgb(138, 218, 114)

        let soilRim = dark
            ? PixelGardenPalette.rgb(42, 27, 22)
            : PixelGardenPalette.rgb(102, 66, 44)
        let soilTop = dark
            ? PixelGardenPalette.rgb(58, 39, 30)
            : PixelGardenPalette.rgb(130, 88, 58)
        let soilMid = dark
            ? PixelGardenPalette.rgb(42, 28, 23)
            : PixelGardenPalette.rgb(105, 68, 45)
        let soilDeep = dark
            ? PixelGardenPalette.rgb(29, 20, 18)
            : PixelGardenPalette.rgb(82, 51, 35)

        // Layered meadow turf bands
        s.fill(0, gY, s.logicalW, 3, turfTop)
        s.fill(0, gY + 3, s.logicalW, 5, turfMid)
        s.fill(0, gY + 8, s.logicalW, 4, turfDeep)

        // Subterranean soil cutaway
        s.fill(0, gY + 12, s.logicalW, 1, soilRim)
        s.fill(0, gY + 13, s.logicalW, 3, soilTop)
        s.fill(0, gY + 16, s.logicalW, 4, soilMid)
        s.fill(0, gY + 20, s.logicalW, max(2, s.logicalH - (gY + 20)), soilDeep)

        // Organic horizon grass blades, meadow texture specks & scalloped turf overhang
        for x in stride(from: 0, to: s.logicalW, by: 2) {
            let h = abs(x - originX)
            if (h * 13) % 5 == 0 {
                let bladeH = 1 + ((h * 7) % 2)
                s.fill(x, gY - bladeH, 1, bladeH, h % 4 == 0 ? bladeHi : turfTop)
            }
            if (h * 11) % 13 == 0 {
                s.fill(x, gY + 4 + (h % 3), 2, 1, turfTop)
            }
            if (h * 17) % 15 == 0 {
                s.fill(x, gY + 6 + (h % 3), 2, 1, turfDeep)
            }
            let drip = (h * 7 + (h / 4) * 3) % 4
            if drip > 1 {
                s.fill(x, gY + 12, 2, drip - 1, turfDeep)
            }
        }

        // Subterranean pebbles & delicate pale root wisps beneath grown plants
        let pebHi = dark
            ? PixelGardenPalette.rgb(88, 66, 56)
            : PixelGardenPalette.rgb(164, 128, 96)
        let pebSh = dark
            ? PixelGardenPalette.rgb(22, 14, 14)
            : PixelGardenPalette.rgb(66, 40, 28)
        let rootCol = dark
            ? PixelGardenPalette.rgb(94, 72, 56).opacity(0.6)
            : PixelGardenPalette.rgb(176, 140, 104).opacity(0.65)

        var pebbleX = ((originX + 12) % 24 + 24) % 24
        var pIdx = 0
        while pebbleX < s.logicalW {
            let py = gY + 15 + (pIdx * 3) % 5
            let pw = 2 + (pIdx % 3)
            s.fill(pebbleX, py, pw, 2, pebSh)
            s.fill(pebbleX, py, pw - 1, 1, pebHi)
            pebbleX += 21 + (pIdx % 7)
            pIdx += 1
        }

        // Subtle living roots descending into soil under mature trees
        if effectiveDays >= 120 {
            let rx = originX + 122
            s.fill(rx - 3, gY + 14, 1, 3, rootCol)
            s.fill(rx - 4, gY + 17, 1, 2, rootCol)
            s.fill(rx + 2, gY + 14, 1, 4, rootCol)
        }
        if effectiveDays >= 210 {
            let rx = originX + 66
            s.fill(rx - 4, gY + 14, 1, 4, rootCol)
            s.fill(rx - 5, gY + 18, 2, 1, rootCol)
            s.fill(rx + 3, gY + 14, 1, 3, rootCol)
            s.fill(rx + 4, gY + 17, 1, 2, rootCol)
        }

        // Curved cobblestone stepping path leading from fence opening
        let stones: [(Int, Int, Int, Int)] = [
            (originX + 69, gY + 2, 7, 2),
            (originX + 66, gY + 5, 8, 2),
            (originX + 61, gY + 8, 9, 3),
            (originX + 73, gY + 9, 8, 2),
            (originX + 54, gY + 10, 7, 2)
        ]
        let stSh = dark
            ? PixelGardenPalette.rgb(42, 54, 70)
            : PixelGardenPalette.rgb(130, 148, 166)
        let stMid = dark
            ? PixelGardenPalette.rgb(76, 94, 116)
            : PixelGardenPalette.rgb(184, 198, 212)
        let stHi = dark
            ? PixelGardenPalette.rgb(112, 132, 156)
            : PixelGardenPalette.rgb(222, 232, 240)

        for (sx, sy, sw, sh) in stones {
            s.fill(sx + 1, sy, sw - 2, sh, stMid)
            s.fill(sx, sy + 1, sw, max(1, sh - 1), stSh)
            s.fill(sx + 1, sy, sw - 3, 1, stHi)
        }
    }

    // MARK: Layer 3b — Wide-Screen Wing Scenery (Inner 7.6" Duo Expansive Meadow)

    private func drawPeripheralWings(_ s: PixelDrawSurface, originX: Int, gY: Int, dark: Bool) {
        guard originX >= 14 else { return }

        // Left meadow wing: mossy river boulder & tiny wildflower specks
        s.drawCentered(PixelGardenSprites.mossyRock, cx: originX - 11, baseY: gY + 8, shadowRadius: 5)
        let cloverDot = dark
            ? PixelGardenPalette.rgb(168, 220, 130)
            : PixelGardenPalette.rgb(255, 246, 184)
        if originX >= 22 {
            s.fill(originX - 20, gY + 4, 1, 1, cloverDot)
            s.fill(originX - 17, gY + 6, 1, 1, Color.white.opacity(0.85))
        }

        // Right meadow wing: charming wooden garden signpost & wildflowers
        let rightEdge = originX + 160
        if s.logicalW - rightEdge >= 14 {
            s.drawCentered(PixelGardenSprites.gardenSignpost, cx: rightEdge + 10, baseY: gY + 7, shadowRadius: 4)
            s.fill(rightEdge + 18, gY + 5, 1, 1, cloverDot)
            s.fill(rightEdge + 16, gY + 9, 1, 1, PixelGardenPalette.rgb(247, 161, 196))
        }
    }

    // MARK: Layer 4 — Organic Oval Shimmering Lily-Pad Pond & Lotus (Day 200+)

    private func drawLilyPond(_ s: PixelDrawSurface, originX: Int, gY: Int, dark: Bool, t: Double) {
        guard effectiveDays >= 200 else { return }
        let pondP = min(1.0, (effectiveDays - 200.0) / 100.0)
        let rx = 9.0 + pondP * 10.0
        let pcx = originX + 115
        let pcy = gY + 7

        let shore = dark
            ? PixelGardenPalette.rgb(32, 60, 50)
            : PixelGardenPalette.rgb(106, 144, 112)
        let pebble = dark
            ? PixelGardenPalette.rgb(64, 82, 98)
            : PixelGardenPalette.rgb(164, 178, 192)
        let wEdge = dark
            ? PixelGardenPalette.rgb(16, 38, 72)
            : PixelGardenPalette.rgb(30, 120, 188)
        let wMid = dark
            ? PixelGardenPalette.rgb(28, 72, 134)
            : PixelGardenPalette.rgb(62, 178, 234)
        let wHi = dark
            ? PixelGardenPalette.rgb(54, 118, 192)
            : PixelGardenPalette.rgb(126, 218, 248)

        s.fillDisc(cx: pcx, cy: pcy, radius: rx + 1.4, color: shore, aspectY: 3.2)
        s.fillDisc(cx: pcx, cy: pcy, radius: rx, color: wEdge, aspectY: 3.4)
        s.fillDisc(cx: pcx, cy: pcy + 1, radius: rx - 1.5, color: wMid, aspectY: 3.8)
        s.fillDisc(cx: pcx - 1, cy: pcy + 1, radius: max(2.0, rx - 4.5), color: wHi, aspectY: 4.4)

        // Shore pebbles along the northern rim
        s.fill(pcx - Int(rx) + 3, pcy - 3, 3, 1, pebble)
        s.fill(pcx + Int(rx) - 7, pcy - 3, 2, 1, pebble)

        // Animated gliding water sparkle ripples
        let driftSpan = max(4, Int(rx))
        let sp1 = pcx - Int(rx) + 5 + (Int(t * 4.0) % driftSpan)
        let sp2 = pcx - 5 + (Int(t * 2.5 + 3.0) % 7)
        let sparkle = PixelGardenPalette.rgb(224, 242, 254)
        s.fill(sp1, pcy, 3, 1, sparkle)
        s.fill(sp2, pcy + 2, 2, 1, sparkle.opacity(0.85))

        // Warm golden stone-lantern reflection shimmering on the eastern water edge
        let lanternP = chapterProgress(for: .lantern)
        if lanternP >= 0.35 && !(isWilted && activeChapterKey == .lantern) {
            let shimmer = sin(t * 4.5) > 0 ? 1 : 0
            s.fill(
                pcx + Int(rx) - 7 + shimmer,
                pcy,
                4,
                1,
                PixelGardenPalette.rgb(253, 224, 71).opacity(dark ? 0.62 : 0.24)
            )
            s.fill(
                pcx + Int(rx) - 6,
                pcy + 2,
                3,
                1,
                PixelGardenPalette.rgb(245, 158, 11).opacity(dark ? 0.48 : 0.18)
            )
        }

        // Notched emerald lily pads + blooming multi-tone pink lotus
        if pondP > 0.35 {
            let lpX = pcx + 3
            s.fill(lpX, pcy + 1, 6, 2, PixelGardenPalette.rgb(23, 88, 52))
            s.fill(lpX + 1, pcy + 1, 4, 1, PixelGardenPalette.rgb(76, 178, 86))
            s.fill(lpX + 5, pcy + 1, 1, 1, wMid)
            if pondP > 0.55 {
                s.fill(lpX + 1, pcy, 4, 1, PixelGardenPalette.rgb(244, 114, 182))
                s.fill(lpX + 2, pcy - 1, 2, 1, PixelGardenPalette.rgb(255, 228, 240))
                s.fill(pcx - Int(rx) + 5, pcy + 2, 4, 1, PixelGardenPalette.rgb(56, 146, 76))
            }
        }
    }

    // MARK: Layer 5 — Depth-Sorted 7-Chapter Botanical & Sanctuary Sprites

    private func drawGardenChapters(_ s: PixelDrawSurface, originX: Int, gY: Int, dark: Bool, t: Double) {
        let flicker = Int(t * 4.2) % 2 == 0

        // 1. CH 06: Ancient Oak (Back Left-Center, Days 180 -> 365)
        let oakP = chapterProgress(for: .oak)
        if oakP > 0.02 {
            let sprite = PixelGardenSprites.sprite(for: .oak, progress: oakP, flickerFrame: flicker)
            let shadowR: Double = oakP < 0.35 ? 5 : (oakP < 0.72 ? 9 : 14)
            s.drawCentered(
                sprite,
                cx: originX + 66,
                baseY: gY + 3,
                wilted: isWilted && activeChapterKey == .oak,
                shadowRadius: shadowR
            )
        }

        // 2. CH 05: Sakura Tree (Back Right, Days 90 -> 180)
        let sakuraP = chapterProgress(for: .sakura)
        if sakuraP > 0.02 {
            let sprite = PixelGardenSprites.sprite(for: .sakura, progress: sakuraP, flickerFrame: flicker)
            let shadowR: Double = sakuraP < 0.35 ? 5 : (sakuraP < 0.72 ? 9 : 14)
            s.drawCentered(
                sprite,
                cx: originX + 122,
                baseY: gY + 3,
                wilted: isWilted && activeChapterKey == .sakura,
                shadowRadius: shadowR
            )
        }

        // 3. CH 04: Mammoth Sunflower (Mid Left, Days 45 -> 90)
        let sunP = chapterProgress(for: .sunflower)
        if sunP > 0.02 {
            let sprite = PixelGardenSprites.sprite(for: .sunflower, progress: sunP, flickerFrame: flicker)
            s.drawCentered(
                sprite,
                cx: originX + 29,
                baseY: gY + 4,
                wilted: isWilted && activeChapterKey == .sunflower,
                shadowRadius: 5
            )
        }

        // 4. CH 03: Wild Berry Bush (Mid Center-Right, Days 21 -> 45)
        let berryP = chapterProgress(for: .berry)
        if berryP > 0.02 {
            let sprite = PixelGardenSprites.sprite(for: .berry, progress: berryP, flickerFrame: flicker)
            let shadowR: Double = berryP < 0.35 ? 6 : (berryP < 0.72 ? 8 : 10)
            s.drawCentered(
                sprite,
                cx: originX + 88,
                baseY: gY + 4,
                wilted: isWilted && activeChapterKey == .berry,
                shadowRadius: shadowR
            )
        }

        // 5. CH 07: Japanese Stone Lantern (Right Foreground beside Pond, Days 365 -> 730)
        let lanternP = chapterProgress(for: .lantern)
        if lanternP > 0.02 {
            let wiltLantern = isWilted && activeChapterKey == .lantern
            let lx = originX + 146
            let flameY = gY - 1

            if !wiltLantern {
                if lanternP >= 0.72 {
                    let pulse = sin(t * 3.8) > 0 ? 1.0 : 0.0
                    s.fillDisc(
                        cx: lx,
                        cy: flameY,
                        radius: 15.0 + pulse,
                        color: PixelGardenPalette.rgb(251, 191, 36).opacity(dark ? 0.09 : 0.04)
                    )
                    s.fillDisc(
                        cx: lx,
                        cy: flameY,
                        radius: 10.0 + pulse,
                        color: PixelGardenPalette.rgb(253, 224, 71).opacity(dark ? 0.15 : 0.07)
                    )
                    s.fillDisc(
                        cx: lx,
                        cy: flameY,
                        radius: 5.5,
                        color: PixelGardenPalette.rgb(255, 248, 196).opacity(dark ? 0.24 : 0.11)
                    )
                    // Soft golden light spill onto meadow grass beneath lantern
                    s.fillDisc(
                        cx: lx,
                        cy: gY + 7,
                        radius: 10.0,
                        color: PixelGardenPalette.rgb(253, 224, 71).opacity(dark ? 0.14 : 0.06),
                        aspectY: 3.2
                    )
                } else if lanternP >= 0.35 {
                    s.fillDisc(
                        cx: lx,
                        cy: flameY,
                        radius: 9.5,
                        color: PixelGardenPalette.rgb(251, 191, 36).opacity(dark ? 0.10 : 0.05)
                    )
                    s.fillDisc(
                        cx: lx,
                        cy: flameY,
                        radius: 5.5,
                        color: PixelGardenPalette.rgb(253, 224, 71).opacity(dark ? 0.16 : 0.08)
                    )
                }
            }

            let sprite = PixelGardenSprites.sprite(for: .lantern, progress: lanternP, flickerFrame: flicker)
            s.drawCentered(
                sprite,
                cx: lx,
                baseY: gY + 7,
                wilted: wiltLantern,
                shadowRadius: lanternP < 0.35 ? 6 : 7
            )
        }

        // 6. CH 02: Tulip & Lavender Bed (Foreground Left-Center, Days 7 -> 21)
        let tulipP = chapterProgress(for: .tulip)
        if tulipP > 0.02 {
            let sprite = PixelGardenSprites.sprite(for: .tulip, progress: tulipP, flickerFrame: flicker)
            s.drawCentered(
                sprite,
                cx: originX + 46,
                baseY: gY + 9,
                wilted: isWilted && activeChapterKey == .tulip,
                shadowRadius: 9
            )
        }

        // 7. CH 01: Clover & Daisy Patch (Foreground Left, Days 0 -> 7)
        let daisyP = chapterProgress(for: .daisy)
        if effectiveDays < 0.5 {
            s.drawCentered(
                PixelGardenSprites.seedMound,
                cx: originX + 15,
                baseY: gY + 10,
                wilted: isWilted && activeChapterKey == .daisy,
                shadowRadius: 6
            )
        } else {
            let sprite = PixelGardenSprites.sprite(for: .daisy, progress: daisyP, flickerFrame: flicker)
            s.drawCentered(
                sprite,
                cx: originX + 15,
                baseY: gY + 10,
                wilted: isWilted && activeChapterKey == .daisy,
                shadowRadius: 9
            )
        }
    }

    // MARK: Layer 6 — Alive Wildlife, Sakura Petals, Fireflies, Wilt Cloud & Watering Shower

    private func drawWildlifeAndAtmosphere(
        _ s: PixelDrawSurface,
        originX: Int,
        gY: Int,
        dark: Bool,
        t: Double,
        isWatering: Bool
    ) {
        // 2-frame flapping pixel butterfly (Day 21+, healthy)
        if effectiveDays >= 21 && !isWilted {
            let bx = originX + 52 + Int((sin(t * 1.25) * 18.0).rounded())
            let by = gY - 14 + Int((cos(t * 2.5) * 4.0).rounded())
            let wingsUp = Int(t * 8.0) % 2 == 0
            let wingH = wingsUp ? 2 : 1
            let wingY = wingsUp ? by : by + 1
            s.fill(bx, wingY, 2, wingH, PixelGardenPalette.rgb(244, 114, 182))
            if wingsUp {
                s.fill(bx, wingY, 1, 1, PixelGardenPalette.rgb(255, 228, 240))
            }
            s.fill(bx + 2, by + 1, 1, 2, PixelGardenPalette.rgb(30, 41, 59))
            s.fill(bx + 3, wingY, 2, wingH, PixelGardenPalette.rgb(249, 168, 212))
        }

        // Hovering honeybee near the Mammoth Sunflower (Day 75+, healthy)
        if effectiveDays >= 75 && !isWilted {
            let hx = originX + 36 + Int((cos(t * 2.4) * 7.0).rounded())
            let hy = gY - 24 + Int((sin(t * 3.7) * 3.0).rounded())
            let wingOff = Int(t * 16.0) % 2
            s.fill(hx, hy, 3, 2, PixelGardenPalette.rgb(250, 204, 21))
            s.fill(hx + 1, hy, 1, 2, PixelGardenPalette.rgb(30, 41, 59))
            s.fill(hx + 1, hy - 1 - wingOff, 2, 1, PixelGardenPalette.rgb(224, 242, 254))
        }

        // Gently drifting sakura petals on a diagonal breeze (Day 130+, healthy)
        if effectiveDays >= 130 && !isWilted {
            let spanW = Double(max(160, s.logicalW))
            let spanH = Double(max(30, gY - 12))
            for i in 0..<7 {
                let id = Double(i)
                let rawX = (t * 8.5 + id * 29.0).truncatingRemainder(dividingBy: spanW)
                let rawY = (t * 6.0 + id * 17.0).truncatingRemainder(dividingBy: spanH)
                let flutter = sin(t * 3.2 + id * 1.9) * 2.5
                let px = s.logicalW - Int(rawX) + Int(flutter.rounded())
                let py = 16 + Int(rawY)
                let petalCol = i % 2 == 0
                    ? PixelGardenPalette.rgb(255, 224, 236)
                    : PixelGardenPalette.rgb(247, 161, 196)
                s.fill(px, py, 2, 1, petalCol)
            }
        }

        // Drifting golden fireflies with soft cross-shaped pixel halos (Day 300+, healthy)
        if effectiveDays >= 300 && !isWilted {
            let glowOpacity = dark ? 0.36 : 0.16
            let glowColor = PixelGardenPalette.rgb(253, 224, 71).opacity(glowOpacity)
            let coreColor = PixelGardenPalette.rgb(255, 253, 210)
            for i in 0..<6 {
                let id = Double(i)
                let pulse = sin(t * 3.4 + id * 1.8)
                guard pulse > -0.25 else { continue }
                let fx = originX + 18 + i * 25 + Int((sin(t * 1.2 + id * 2.1) * 8.0).rounded())
                let fy = gY - 11 + Int((cos(t * 1.7 + id * 1.3) * 8.0).rounded())
                s.fill(fx - 1, fy, 3, 1, glowColor)
                s.fill(fx, fy - 1, 1, 3, glowColor)
                s.fill(fx, fy, 1, 1, coreColor)
            }
        }

        // Animated puffy stormcloud + drizzle directly over the currently active wilted plant
        if isWilted {
            let targetX = activeChapterCenterX(originX: originX)
            let drift = Int((sin(t * 1.1) * 3.0).rounded())
            let cloudX = max(4, min(s.logicalW - 30, targetX - 13 + drift))
            let cloudY = 6
            s.draw(PixelGardenSprites.stormCloud, x: cloudX, y: cloudY)

            let dropCol = PixelGardenPalette.rgb(147, 197, 253)
            let fallH = max(20, gY - 10)
            for i in 0..<6 {
                let ry = cloudY + 8 + ((Int(t * 26.0) + i * 11) % fallH)
                let rx = cloudX + 3 + i * 4
                s.fill(rx, ry, 1, 3, dropCol)
            }
        }

        // Refreshing full-garden pixel rain shower when user waters their garden!
        if isWatering {
            let dropColor = PixelGardenPalette.rgb(56, 189, 248)
            let splashColor = PixelGardenPalette.rgb(224, 242, 254)
            let dropCount = max(20, s.logicalW / 7)
            let fallRange = gY + 6
            for i in 0..<dropCount {
                let rx = (i * 11 + Int(t * 16.0)) % s.logicalW
                let ry = (Int(t * 52.0) + i * 13) % fallRange
                s.fill(rx, ry, 1, 3, dropColor)
                if ry > gY - 2 {
                    s.fill(rx - 1, gY + 2 + (i % 5), 1, 1, splashColor)
                    s.fill(rx + 1, gY + 2 + (i % 5), 1, 1, splashColor)
                }
            }
        }
    }
}

// MARK: - Crisp 48x48 Active Specimen Close-Up Portrait (Circular Progress Ring Habitat)

struct ActiveSpecimenPortraitCanvas: View {
    let chapterKey: GardenChapterID
    let chapterProgress: Double
    let effectiveDays: Double
    let isWilted: Bool

    @Environment(\.colorScheme) private var scheme

    init(
        chapterKey: GardenChapterID,
        chapterProgress: Double,
        effectiveDays: Double,
        isWilted: Bool
    ) {
        self.chapterKey = chapterKey
        self.chapterProgress = chapterProgress
        self.effectiveDays = effectiveDays
        self.isWilted = isWilted
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 24.0)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate

            Canvas { context, size in
                guard size.width > 1, size.height > 1 else { return }
                let pxSize = max(0.5, min(size.width, size.height) / 48.0)
                let s = PixelDrawSurface(context: context, pxSize: pxSize, logicalW: 48, logicalH: 48)
                let dark = scheme == .dark
                let prog = min(1.0, max(0.0, chapterProgress))

                // 1. Cozy 3-band Bayer-dithered sky habitat
                let sky: [Color]
                if isWilted {
                    sky = dark
                        ? [
                            PixelGardenPalette.rgb(24, 28, 38),
                            PixelGardenPalette.rgb(33, 39, 52),
                            PixelGardenPalette.rgb(44, 52, 68)
                        ]
                        : [
                            PixelGardenPalette.rgb(178, 190, 206),
                            PixelGardenPalette.rgb(198, 209, 222),
                            PixelGardenPalette.rgb(218, 226, 235)
                        ]
                } else {
                    sky = dark
                        ? [
                            PixelGardenPalette.rgb(13, 20, 40),
                            PixelGardenPalette.rgb(21, 33, 60),
                            PixelGardenPalette.rgb(31, 47, 80)
                        ]
                        : [
                            PixelGardenPalette.rgb(140, 202, 238),
                            PixelGardenPalette.rgb(182, 224, 246),
                            PixelGardenPalette.rgb(224, 244, 236)
                        ]
                }

                for (idx, col) in sky.enumerated() {
                    s.fill(0, idx * 12, 48, 14, col)
                }
                for b in 1..<sky.count {
                    let seam = b * 12
                    for x in 0..<48 {
                        if (x + b) % 2 == 1 {
                            s.fill(x, seam - 1, 1, 1, sky[b])
                            s.fill(x, seam, 1, 1, sky[b - 1])
                        }
                    }
                }

                // Subtle twilight stars inside dark portrait
                if dark && !isWilted {
                    let pts: [(Int, Int)] = [(11, 10), (35, 9), (15, 17), (37, 16)]
                    for (idx, pt) in pts.enumerated() {
                        let tw = sin(t * 2.4 + Double(idx) * 1.5)
                        s.fill(pt.0, pt.1, 1, 1, tw > 0 ? Color.white.opacity(0.9) : PixelGardenPalette.rgb(148, 163, 184))
                    }
                }

                // 2. Soft distant rolling hill silhouette
                let hillCol = dark
                    ? PixelGardenPalette.rgb(20, 44, 48)
                    : PixelGardenPalette.rgb(130, 190, 148)
                for x in 0..<48 {
                    let yh = 33 - Int((sin(Double(x) * 0.11 + 0.5) * 2.5).rounded())
                    s.fill(x, yh, 1, 36 - yh, hillCol)
                }

                // 3. Cozy foreground turf mound & soil rim
                s.fill(0, 35, 48, 3, dark ? PixelGardenPalette.rgb(34, 90, 62) : PixelGardenPalette.rgb(94, 180, 94))
                s.fill(0, 38, 48, 3, dark ? PixelGardenPalette.rgb(24, 68, 50) : PixelGardenPalette.rgb(66, 146, 80))
                s.fill(0, 41, 48, 7, dark ? PixelGardenPalette.rgb(46, 31, 25) : PixelGardenPalette.rgb(126, 86, 58))
                // Tiny grass blades along the turf crest
                for gx in stride(from: 6, to: 42, by: 6) {
                    s.fill(gx, 34, 1, 1, dark ? PixelGardenPalette.rgb(56, 134, 82) : PixelGardenPalette.rgb(138, 218, 114))
                }

                // 4. Active chapter specimen sprite (seedling on early Day 0..6 if chapterProgress < 0.16)
                let flicker = Int(t * 4.2) % 2 == 0
                let sprite: PixelSprite
                if prog < 0.16 && effectiveDays < 7 {
                    sprite = PixelGardenSprites.seedMound
                } else {
                    sprite = PixelGardenSprites.sprite(for: chapterKey, progress: prog, flickerFrame: flicker)
                }

                let scale = (sprite.width <= 20 && sprite.height <= 18) ? 2 : 1
                let baseY = (sprite.height * scale > 28 && isWilted) ? 41 : 39
                let drawX = (48 - sprite.width * scale) / 2
                let drawY = baseY - sprite.height * scale + (isWilted ? 1 : 0)

                // Soft contact shadow under specimen
                let shadowR = Double(min(14, max(4, (sprite.width * scale) / 2 - 2)))
                s.fillDisc(
                    cx: 24,
                    cy: baseY - 1,
                    radius: shadowR,
                    color: PixelGardenPalette.rgb(10, 26, 24).opacity(0.35),
                    aspectY: 3.0
                )

                // Warm lantern halo inside portrait when growing mature Lantern
                if chapterKey == .lantern && prog >= 0.35 && !isWilted {
                    let glowR: Double = prog >= 0.72 ? (13.0 + (sin(t * 3.8) > 0 ? 1.0 : 0.0)) : 9.0
                    s.fillDisc(
                        cx: 24,
                        cy: drawY + 8 * scale,
                        radius: glowR,
                        color: PixelGardenPalette.rgb(253, 224, 71).opacity(dark ? 0.20 : 0.10)
                    )
                }

                s.draw(sprite, x: drawX, y: drawY, scale: scale, wilted: isWilted)

                // 5. Atmospheric weather or gentle firefly sparkle
                if isWilted {
                    let cloudDrift = Int((sin(t * 1.4) * 1.5).rounded())
                    let cx = (sprite.height * scale > 28 ? 10 : 16) + cloudDrift
                    let cy = sprite.height * scale > 28 ? 4 : 6
                    s.draw(PixelGardenSprites.miniStormCloud, x: cx, y: cy)
                    let dropCol = PixelGardenPalette.rgb(147, 197, 253)
                    for i in 0..<3 {
                        let ry = cy + 6 + ((Int(t * 20.0) + i * 7) % 16)
                        s.fill(cx + 3 + i * 4, ry, 1, 2, dropCol)
                    }
                } else if prog > 0.12 {
                    let fx = 24 + Int((cos(t * 1.8) * 11.0).rounded())
                    let fy = 15 + Int((sin(t * 2.6) * 4.0).rounded())
                    let glowCol = dark
                        ? PixelGardenPalette.rgb(253, 224, 71)
                        : Color.white
                    s.fill(fx - 1, fy, 3, 1, glowCol.opacity(0.35))
                    s.fill(fx, fy - 1, 1, 3, glowCol.opacity(0.35))
                    s.fill(fx, fy, 1, 1, dark ? PixelGardenPalette.rgb(255, 253, 210) : Color.white)
                }
            }
        }
    }
}
