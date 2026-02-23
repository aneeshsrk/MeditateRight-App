//
//  PreparationContent.swift
//  MeditateRight
//
//  Pre-meditation guidelines. Content is fixed; mutate as needed in this file.
//

import Foundation

struct PreparationSection: Identifiable {
    let id: String
    let title: String
    let body: String
}

enum PreparationContent {
    static let sections: [PreparationSection] = [
        PreparationSection(
            id: "posture",
            title: "Posture & Spinal Alignment",
            body: """
            Keeping the neck and back straight is inherently linked to concentration, so start your meditation with a straight back.

            i) If you find the body naturally slumping a bit mid-meditation, don't adjust. In all likelihood, you are experiencing proprioceptive distortion - a phenomenon where you experience the illusion of tilting or slouching. A way to test if you are really tilting is the "wall test": try meditating with your back about one inch away from a wall.

            ii) Additionally, keep your head tilted up ever so slightly - you will find yourself naturally doing this, and there is no need to adjust it.
            """
        ),
        PreparationSection(
            id: "hands",
            title: "Hand Placement",
            body: """
            The Interlock: While hands can rest anywhere, the "Cosmic Mudra" or simply interlocking fingers is a technique that has been quite successful for me. Some say certain hand postures help transfer energy better. You can try them, but perfectly optimizing energy is not the goal of meditation. Rest them comfortably in the lap to minimize muscle strain.
            """
        ),
        PreparationSection(
            id: "breathing",
            title: "Breathing",
            body: """
            Before every meditation, you should, when exhailing, start observing the top of your head, and work your way towards your feet, at which point you should have exhaled completely. Do the same thing in reverse upon inhailing. This helps the mind not linger too long on any uncomfortable spots. After the inhale, one should slowly decrease the length of the breath, until the breath is as short as it can be while being comfortable.
            """
        ),
        PreparationSection(
            id: "Eye",
            title: "The Spiritual Eye",
            body: """
            Meditation should generally be done with the eyes focused forward. Over time, you may begin to notice pressure in the area between your eyebrows. This is often called the "spiritual eye," and though this is generally a good sign, it is not of concern. Not all days will be good, and assessing the "goodness" of a meditation on any basis other than the act itself, is a bar to progress.
            """
        ),
        PreparationSection(
            id: "seating",
            title: "Elevated Seating (The Bio-mechanics)",
            body: """
            The Sit-Bones: By sitting on a cushion or block so the knees are lower than the hips, you tilt the pelvis forward. This maintains the natural curve of the lower back, allowing you to sit for long periods without the "aching lower back" that comes from a flat-footed seat.
            """
        ),
        PreparationSection(
            id: "fluidity",
            title: "The \"Fluidity\" Clause",
            body: """
            * Crucial Instruction: These are pointers, not laws. If you have a physical injury or unique anatomy, you should prioritize comfort. The goal is "stillness," and if a chair or lying down is what achieves that today, you should adapt without guilt.
            """
        ),
        PreparationSection(
            id: "method",
            title: "The Method",
            body: """
            Single-Point Focus: Do nothing but watch your breath. If the mind wanders, notice the wander, and return to the breath. Avoid "visualizations" or "mantras" for this specific app—simplicity is the antidote to mental clutter.
            The goal is not complete mental clarity, merely the act is beneficial, regardless of how well it's done, for how long, or with what degree of concentration.
            """
        )
    ]
}
