import Foundation

// MARK: - Biological Renewal Clocks

struct BodyClock: Identifiable, Equatable {
    let id: String
    let title: String
    let targetHours: Double
    let systemImage: String
    let shortDescription: String
    let completedMessage: String

    var shortTitle: String {
        switch id {
        case "co_clear": return "CO Clear"
        case "nicotine_zero": return "0% Nicotine"
        case "taste_buds": return "Taste Buds"
        case "skin_turnover": return "Skin Renewal"
        case "lung_cilia": return "Lung Cilia"
        case "dopamine_reset": return "Dopamine Reset"
        case "rbc_turnover": return "Fresh RBCs"
        case "heart_year": return "1-Yr Heart"
        case "two_year_mastery": return "2-Yr Mastery"
        default: return title
        }
    }

    func progress(elapsedHours: Double) -> Double {
        min(1.0, max(0.0, elapsedHours / targetHours))
    }

    func isComplete(elapsedHours: Double) -> Bool {
        elapsedHours >= targetHours
    }

    var targetLabel: String {
        if targetHours < 24 {
            return "\(Int(targetHours)) hours"
        }
        let days = Int((targetHours / 24.0).rounded())
        return days == 1 ? "1 day" : "\(days) days"
    }
}

// MARK: - Daily Change & Fun Fact Card

struct DailyBodyCard: Identifiable, Equatable {
    let day: Int
    let headline: String
    let bodyChange: String
    let funFact: String

    var id: Int { day }
}

enum BodyRenewalData {
    static let renewalClocks: [BodyClock] = [
        BodyClock(
            id: "co_clear",
            title: "Carbon Monoxide Clears",
            targetHours: 12,
            systemImage: "wind",
            shortDescription: "Blood oxygen levels rebound back to normal as carbon monoxide leaves hemoglobin.",
            completedMessage: "Your red blood cells are carrying full oxygen again."
        ),
        BodyClock(
            id: "nicotine_zero",
            title: "Nicotine Leaves Bloodstream",
            targetHours: 72,
            systemImage: "drop.fill",
            shortDescription: "Nicotine and its primary metabolites clear out—physical withdrawal peaks and begins falling.",
            completedMessage: "Zero nicotine in your bloodstream. From here, cravings are mental habits, not physical need."
        ),
        BodyClock(
            id: "taste_buds",
            title: "Taste Bud Regeneration",
            targetHours: 14 * 24,
            systemImage: "sparkles",
            shortDescription: "Human taste bud cells completely replace themselves roughly every 10–14 days.",
            completedMessage: "A brand-new generation of taste buds is live—flavors and aromas are noticeably sharper."
        ),
        BodyClock(
            id: "skin_turnover",
            title: "Outer Skin Renewal",
            targetHours: 28 * 24,
            systemImage: "sun.max.fill",
            shortDescription: "Your epidermis cycles through a fresh layer of skin cells with improved micro-circulation.",
            completedMessage: "Your outer skin layer has fully turned over with richer oxygen delivery."
        ),
        BodyClock(
            id: "lung_cilia",
            title: "Lung Cilia Recovery",
            targetHours: 60 * 24,
            systemImage: "lungs.fill",
            shortDescription: "Microscopic hair-like cilia lining your airways regrow and resume sweeping mucus clean.",
            completedMessage: "Airway cilia are actively clearing your lungs again—breathing feels deeper and lighter."
        ),
        BodyClock(
            id: "dopamine_reset",
            title: "Dopamine Receptor Reset",
            targetHours: 90 * 24,
            systemImage: "brain.head.profile",
            shortDescription: "Extra nicotinic acetylcholine receptors down-regulate back toward non-user baseline.",
            completedMessage: "Brain reward wiring has normalized—ordinary good moments feel genuinely rewarding again."
        ),
        BodyClock(
            id: "rbc_turnover",
            title: "Full Red Blood Cell Turnover",
            targetHours: 120 * 24,
            systemImage: "heart.fill",
            shortDescription: "Red blood cells live about 120 days; every single one is gradually replaced smoke-free.",
            completedMessage: "Every red blood cell circulating in your body right now was made completely nicotine-free."
        ),
        BodyClock(
            id: "heart_year",
            title: "One-Year Cardiovascular Milestone",
            targetHours: 365 * 24,
            systemImage: "shield.checkered",
            shortDescription: "For former smokers, excess risk of coronary heart disease drops roughly in half at 1 year.",
            completedMessage: "One full year clean—a massive long-term drop in cardiovascular strain."
        ),
        BodyClock(
            id: "two_year_mastery",
            title: "Two-Year Permanent Horizon",
            targetHours: 730 * 24,
            systemImage: "checkmark.seal.fill",
            shortDescription: "Long-term cessation studies show relapse risk drops near baseline past two full years smoke-free.",
            completedMessage: "Two full years nicotine-free—your long-term quit is deeply rooted and your sanctuary is complete."
        )
    ]

    /// Unique, scientifically grounded daily updates for Day 0 through Day 30, plus key long-term milestones.
    static let dailyCards: [DailyBodyCard] = [
        DailyBodyCard(
            day: 0,
            headline: "The First Hours: Immediate Reset",
            bodyChange: "Within 20 minutes of your last hit, your heart rate and blood pressure start dropping back toward baseline. By hour 8–12, carbon monoxide falls and blood oxygen climbs.",
            funFact: "A single nicotine craving wave usually peaks and fades in just 3 to 5 minutes—whether you give in or not."
        ),
        DailyBodyCard(
            day: 1,
            headline: "24 Hours: Oxygen Rebound",
            bodyChange: "One full day down. Carbon monoxide from smoke has cleared from your bloodstream, and your heart doesn't have to pump as hard to deliver oxygen to your muscles.",
            funFact: "Your body starts repairing tiny blood-vessel linings within the very first 24 hours without nicotine."
        ),
        DailyBodyCard(
            day: 2,
            headline: "48 Hours: Nerve Endings Wake Up",
            bodyChange: "Damaged nerve endings in your nose and mouth begin regenerating. Food, coffee, and fresh air start smelling and tasting subtly richer.",
            funFact: "Nicotine has a half-life of only about 2 hours—by Day 2, over 90% of it has already been flushed out."
        ),
        DailyBodyCard(
            day: 3,
            headline: "72 Hours: Zero Nicotine Milestone",
            bodyChange: "Huge milestone: nicotine is officially out of your bloodstream. Bronchial tubes begin relaxing, making each breath feel a touch easier. Withdrawal peaks here and starts easing.",
            funFact: "Getting past Day 3 is the steepest biological hill of cold turkey—your body no longer physically needs nicotine after today."
        ),
        DailyBodyCard(
            day: 4,
            headline: "Day 4: Beyond the Peak",
            bodyChange: "Physical withdrawal symptoms begin trending downward. Your brain is starting to learn that no nicotine spike is coming, lowering background restlessness.",
            funFact: "Drinking cold water during a craving triggers a mild vagus-nerve calming response and occupies the hand-to-mouth loop."
        ),
        DailyBodyCard(
            day: 5,
            headline: "Day 5: Fewer Craving Spikes",
            bodyChange: "Most quitters notice cravings shifting from constant background noise to brief, predictable triggers (after meals, driving, stress) that pass quickly.",
            funFact: "Every time you survive a trigger without nicotine, your brain weakens that conditioned link—a process called extinction learning."
        ),
        DailyBodyCard(
            day: 6,
            headline: "Day 6: Steady Blood Sugar & Focus",
            bodyChange: "Nicotine used to cause artificial adrenaline and blood-sugar jolts. Your natural energy curve is starting to smooth out without the mini-crashes.",
            funFact: "Nicotine actually increases stress between hits—the 'relief' smokers feel is just temporarily stopping withdrawal."
        ),
        DailyBodyCard(
            day: 7,
            headline: "One Full Week Clean",
            bodyChange: "Seven days! You've survived every day of the week—Monday stress through weekend routines—completely nicotine-free. Circulation to your hands and feet is improving.",
            funFact: "People who make it through Week 1 cold turkey are roughly 9x more likely to stay quit long-term."
        ),
        DailyBodyCard(
            day: 8,
            headline: "Day 8: Calmer Resting Pulse",
            bodyChange: "Without repeated stimulant surges, your resting heart rate stays noticeably steadier throughout the day, saving thousands of unnecessary heartbeats every week.",
            funFact: "Lowering resting heart rate by just 6 beats per minute saves your heart over 3 million beats a year."
        ),
        DailyBodyCard(
            day: 9,
            headline: "Day 9: Deeper Sleep Architecture",
            bodyChange: "Nicotine is a stimulant that fragments REM and deep sleep. Your nighttime sleep cycles are beginning to consolidate into more restorative rest.",
            funFact: "Vivid dreams during weeks 1–2 are super common—it's your REM sleep rebounding as brain chemistry rebalances."
        ),
        DailyBodyCard(
            day: 10,
            headline: "Day 10: New Taste Buds Arriving",
            bodyChange: "Your tongue replaces taste receptor cells roughly every 10–14 days. Fresh taste buds that have never been dulled by smoke or vapor are taking over.",
            funFact: "You have between 2,000 and 10,000 taste buds, and each one contains 50–100 receptor cells constantly renewing."
        ),
        DailyBodyCard(
            day: 11,
            headline: "Day 11: Gum & Mouth Circulation",
            bodyChange: "Blood flow to your gums and oral tissues is rebounding toward normal levels, helping reduce dryness, irritation, and gum sensitivity.",
            funFact: "Nicotine is a vasoconstrictor—it narrows tiny capillaries in your gums and fingertips within minutes of each use."
        ),
        DailyBodyCard(
            day: 12,
            headline: "Day 12: Airways Starting to Clear",
            bodyChange: "Your lungs are gradually mobilizing trapped debris. If you notice occasional throat clearing, that's actually a positive sign of self-cleaning waking back up.",
            funFact: "Your lungs contain roughly 1,500 miles of airways and over 300 million tiny air sacs called alveoli."
        ),
        DailyBodyCard(
            day: 13,
            headline: "Day 13: Morning Energy Shift",
            bodyChange: "Waking up without immediate overnight withdrawal means less morning grogginess and fewer frantic first-thing urges.",
            funFact: "Regular users actually enter mild withdrawal every single night while sleeping—quitting ends that daily cycle."
        ),
        DailyBodyCard(
            day: 14,
            headline: "Two Weeks: Circulation Upgrade",
            bodyChange: "At the 2-week mark, blood circulation and lung efficiency begin measurable improvements. Walking briskly or taking stairs feels a little smoother.",
            funFact: "By Day 14, your taste buds have completed a full fresh turnover cycle!"
        ),
        DailyBodyCard(
            day: 15,
            headline: "Day 15: Halfway to a Month",
            bodyChange: "Your brain's extra nicotine receptors are actively scaling back. Daily habits—morning coffee, breaks, evenings—are rewiring around your new normal.",
            funFact: "Heavy nicotine use causes the brain to grow billions of extra receptors; quitting tells the brain to prune them back."
        ),
        DailyBodyCard(
            day: 16,
            headline: "Day 16: Stronger Immune Frontline",
            bodyChange: "White blood cells and airway mucus defenses work more effectively without chemical irritation slowing them down.",
            funFact: "Warm, hydrated airways trap dust and viruses far better once microscopic cilia begin recovering."
        ),
        DailyBodyCard(
            day: 17,
            headline: "Day 17: Sharper Sense of Smell",
            bodyChange: "Olfactory receptors continue recovering, making subtle scents—rain, cedar, fresh food—stand out much more vividly.",
            funFact: "About 80% of what we perceive as 'flavor' actually comes from our sense of smell, not just our tongue."
        ),
        DailyBodyCard(
            day: 18,
            headline: "Day 18: Calmer Nervous System",
            bodyChange: "Baseline cortisol and adrenaline fluctuations settle down, giving you steadier emotional balance during stressful afternoons.",
            funFact: "Long-term studies show quitting nicotine reduces anxiety and stress levels comparably to mindfulness programs."
        ),
        DailyBodyCard(
            day: 19,
            headline: "Day 19: Better Workout Oxygen",
            bodyChange: "With full hemoglobin oxygen capacity and improving peripheral blood flow, muscles fatigue more slowly during cardio or lifting.",
            funFact: "Even a 10-minute brisk walk releases endorphins that naturally satisfy the brain's reward pathways."
        ),
        DailyBodyCard(
            day: 20,
            headline: "Day 20: Quiet Mind Space",
            bodyChange: "Notice how much mental bandwidth you've gotten back—no checking battery levels, counting remaining cigarettes, or planning where you can step outside.",
            funFact: "Decision fatigue drops noticeably when you remove dozens of micro-craving decisions from every single day."
        ),
        DailyBodyCard(
            day: 21,
            headline: "Day 21: Three Weeks Strong",
            bodyChange: "Three full weeks! Brain imaging studies show nicotinic receptor density drops substantially around the 3-week mark, making random cravings much rarer.",
            funFact: "By Day 21, most physical withdrawal symptoms are completely gone—what remains is just guarding against 'just one' thoughts."
        ),
        DailyBodyCard(
            day: 22,
            headline: "Day 22: Skin Tone & Hydration",
            bodyChange: "Improved micro-circulation brings more nutrients and oxygen to facial skin cells, reducing dullness and dryness.",
            funFact: "Your skin is your body's largest organ and responds rapidly to improved capillary blood flow."
        ),
        DailyBodyCard(
            day: 23,
            headline: "Day 23: Steadier Afternoon Focus",
            bodyChange: "Without chasing hourly dopamine spikes, sustained focus on deep work or reading lasts longer without restless interruptions.",
            funFact: "Each nicotine spike lasts only minutes before dipping below baseline—creating the illusion that you need another hit to focus."
        ),
        DailyBodyCard(
            day: 24,
            headline: "Day 24: Clearer Sinuses",
            bodyChange: "Nasal passages and sinuses experience less chronic inflammation, easing congestion and helping you breathe cleanly through your nose.",
            funFact: "Nasal breathing naturally produces nitric oxide, which helps widen blood vessels and boost oxygen uptake."
        ),
        DailyBodyCard(
            day: 25,
            headline: "Day 25: Automatic Non-User Habits",
            bodyChange: "Old cues—finishing dinner, getting in the car—increasingly pass by without even sparking a thought of nicotine.",
            funFact: "Watch out for 'euphoric recall' around Week 4: when you feel great, your brain may whisper 'I can handle just one.' Stay sharp!"
        ),
        DailyBodyCard(
            day: 26,
            headline: "Day 26: Resilient Blood Vessels",
            bodyChange: "Endothelial cells lining your arteries function more flexibly, allowing vessels to dilate smoothly when you move or exercise.",
            funFact: "Your body contains roughly 60,000 miles of blood vessels—more than twice the circumference of Earth."
        ),
        DailyBodyCard(
            day: 27,
            headline: "Day 27: Deep Lung Expansion",
            bodyChange: "Airway inflammation continues subsiding, letting you take fuller, quieter breaths without chest tightness.",
            funFact: "You take around 20,000 breaths every day—that's over half a million clean breaths since you quit!"
        ),
        DailyBodyCard(
            day: 28,
            headline: "Day 28: Full Outer Skin Renewal",
            bodyChange: "A full ~28-day epidermal cycle is complete. Your outer skin layer has renewed itself from the inside out on cleaner, oxygen-rich blood.",
            funFact: "Human epidermis turns over roughly once every 28 days in young adults—your newest layer is 100% nicotine-free."
        ),
        DailyBodyCard(
            day: 29,
            headline: "Day 29: Momentum Locked In",
            bodyChange: "Tomorrow marks a full month. Your identity is shifting from 'someone trying to quit' to simply someone who doesn't use nicotine.",
            funFact: "Identity-based habits ('I'm a non-smoker') stick significantly better than willpower-only rules ('I can't smoke')."
        ),
        DailyBodyCard(
            day: 30,
            headline: "One Full Month Clean!",
            bodyChange: "30 real days! Lung cilia are regenerating, insulin sensitivity is improving, and dopamine pathways are steadily recalibrating.",
            funFact: "Crossing Day 30 puts you solidly into your Wild Berry Bush chapter—your living garden keeps growing without ever resetting."
        ),
        DailyBodyCard(
            day: 45,
            headline: "Day 45: Halfway to 90",
            bodyChange: "Cardiovascular endurance and lung clearance keep climbing. Coughing, throat dryness, and shortness of breath steadily fade.",
            funFact: "At Day 45, you've taken close to 900,000 nicotine-free breaths."
        ),
        DailyBodyCard(
            day: 60,
            headline: "60 Days: Lung Cilia Back in Action",
            bodyChange: "Two full months clean. Microscopic cilia lining your lungs are actively regrowing and sweeping away years of residue.",
            funFact: "Two full months smoke-free: roughly 1.2 million clean breaths taken as your Mammoth Sunflower climbs toward Day 90."
        ),
        DailyBodyCard(
            day: 75,
            headline: "Day 75: Natural Reward Baseline",
            bodyChange: "Your brain increasingly derives steady satisfaction from music, food, workouts, and conversation without craving chemical shortcuts.",
            funFact: "By Day 75, most former users go entire days—and even full weeks—without nicotine crossing their mind once."
        ),
        DailyBodyCard(
            day: 90,
            headline: "90 Days: Dopamine Reset Complete",
            bodyChange: "Landmark milestone! Research shows brain dopamine function and nicotinic receptor levels normalize right around the 3-month mark.",
            funFact: "A Mammoth Sunflower reaches full golden maturity right around Day 90—matching your brain's reset almost to the day."
        ),
        DailyBodyCard(
            day: 120,
            headline: "120 Days: 100% Fresh Red Blood Cells",
            bodyChange: "Red blood cells have a natural lifespan of ~120 days. Today, literally every red blood cell in your body was created completely nicotine-free.",
            funFact: "Your bone marrow produces about 2 million brand-new red blood cells every single second."
        ),
        DailyBodyCard(
            day: 180,
            headline: "6 Months: Breathing Easy",
            bodyChange: "Half a year! Airways are dramatically less inflamed, exercise stamina is noticeably higher, and stress resilience feels second nature.",
            funFact: "Former smokers often report up to a 10% gain in lung function over the first 6–9 months after quitting."
        ),
        DailyBodyCard(
            day: 365,
            headline: "One Full Year Nicotine-Free!",
            bodyChange: "365 days clean. For former smokers, the excess risk of coronary heart disease drops roughly in half compared to someone who still smokes.",
            funFact: "You've walked through every season, holiday, and stressful week of a full calendar year completely free."
        ),
        DailyBodyCard(
            day: 730,
            headline: "Two-Year Sanctuary",
            bodyChange: "Two full years nicotine-free! Long-term cessation studies show relapse risk drops near baseline past the 2-year horizon, while cardiovascular and lung gains continue compounding.",
            funFact: "Quitting smoking in adulthood can reclaim up to 9–10 full years of life expectancy—and your entire 7-chapter pixel sanctuary is now complete."
        )
    ]

    private static let bonusFacts: [String] = [
        "Every clean day compounds—your vascular system continues healing steadily for years after quitting.",
        "You take about 20,000 breaths per day; every single one is nourishing recovering lung tissue.",
        "Your bone marrow makes roughly 2 million fresh nicotine-free red blood cells every second.",
        "Just 5 minutes of slow exhales (longer exhale than inhale) drops heart rate via the parasympathetic nervous system.",
        "Sunflowers arrange their seeds in Fibonacci spirals (34 and 55) to pack the maximum number of seeds with zero wasted space.",
        "Once brain dopamine receptors normalize around Day 90, everyday pleasures feel noticeably brighter and steadier.",
        "Clean micro-circulation improves collagen maintenance and skin healing from head to toe.",
        "Guarding against the 'just one' trap is the #1 secret of long-term quitters—keeping zero keeps freedom effortless."
    ]

    static func card(forDay day: Int) -> DailyBodyCard {
        let clamped = max(0, day)
        if let exact = dailyCards.first(where: { $0.day == clamped }) {
            return exact
        }
        // For days > 30 that fall between milestone cards, provide the latest active physiological phase + a rotating verified fun fact
        let previous = dailyCards.last(where: { $0.day <= clamped }) ?? dailyCards[0]
        let fact = bonusFacts[clamped % bonusFacts.count]
        return DailyBodyCard(
            day: clamped,
            headline: "Day \(clamped): Steady Biological Renewal",
            bodyChange: previous.bodyChange,
            funFact: fact
        )
    }
}
