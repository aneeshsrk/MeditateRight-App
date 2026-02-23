//
//  WhyMeditateContent.swift
//  MeditateRight
//
//  Content for the "Why Meditate?" section on the Wisdom tab. Edit as needed.
//

import Foundation

enum WhyMeditateContent {
    static let introParagraph = "The empirical study of meditation focuses on neuroplasticity and the structural changes resulting from consistent mental training."

    static let neurobiologicalItems: [(label: String, body: String)] = [
        ("Cortical Thickness", "Research has established a link between long-term practice and increased thickness in the medial prefrontal cortex and orbitofrontal cortex, which govern executive function and emotional regulation."),
        ("Gray Matter Density", "Longitudinal studies on Mindfulness-Based Stress Reduction (MBSR) indicate increased gray matter in the left hippocampus. As documented by Hölzel et al., these changes extend to the posterior cingulate cortex and the temporo-parietal junction, improving perspective-taking and social cognition."),
        ("The Default Mode Network (DMN)", "Meditation facilitates a shift from self-referential to experiential focus. Studies show decreased activity in the DMN, correlating with reduced anxiety and enhanced vigilance."),
        ("Telomere Maintenance", "Some evidence suggests meditation can positively influence telomere length—a marker of biological aging. A meta-analysis by Schutte and Malouff found that meditators generally possess longer telomeres, potentially due to reduced cortisol and increased telomerase activity."),
        ("Epigenetics", "Intensive practice may down-regulate pro-inflammatory genes. Preliminary findings by Kaliman et al. suggest that mental states can influence physical health outcomes by altering gene expression through DNA methylation.")
    ]

    static let scripturalHeader = "The report traces modern techniques back to four primary millenarian traditions:"

    static let scripturalItems: [(label: String, body: String)] = [
        ("Buddhism", "Based on the Satipaṭṭhāna Sutta, meditation is a systematic process of observing the body, feelings, mind, and mental qualities to dismantle the illusion of self and achieve Nibbāna."),
        ("Taoism", "Focused on the concept of Zuowang (\"sitting and forgetting\"), Taoist practice aims for harmony with the Tao. As described in the Zhuangzi, the goal is to empty the heart-mind to achieve Wu Wei, or effortless action."),
        ("Hinduism (Raja Yoga)", "According to the Yoga Sutras of Patanjali, meditation is the \"cessation of the movements of the mind.\" The Bhagavad Gita provides instructions on disciplined living and focus, aiming for Samādhi or self-realization.")
    ]

    static let whyYouShouldntCareTitle = "Why you shouldn't care:"

    static let whyYouShouldntCareBody = """
    I do not believe in the spiritual quest, nor do I believe in science. By belief, I simply mean I rest faith in neither. Everything is transitory, there is no rule, piece of knowledge, nor practice that grants us eternal happiness. But neither is there one that grants eternal suffering. Most people don't know what death really means. What is born, must die, but your consciousness, and the seat of your experience is beyond these things. Meditation strips You of all your baggage, this is why I consider it (practically) fruitless. The meditator who can reverse his age, knows that these things mean nothing.
    Do not misconstrue this: I do not think a lack of baggage is worth it, because you are not fixed. You may wake up one day, with all your meditative prowess down by the wayside. It simply demonstrates that working for an aim is futile; rather, whatever you do, must be done with full concentration, for you may just as well be given a palace for your meditative practices, as a shack for your years of toiling away at a business idea. Probability is merely perceived from past experience which you assume in the present. Outcomes matching these perceived probabilities are hindsight bias, referencing knowledge that's also assumed. In essence, don't seek.
    """

    /// Sections 2, 3, 4 as separate box content (no leading number in string).
    static let box2 = "You are always completely and totally present; completely and totally immersed in God. Just because the movie you're watching tells you \"this isn't a movie,\" doesn't make it any less the case. Stop seeking enlightenment. It's always been here."

    static let box3 = "God is the Eternal. Ask yourself \"what is it that doesn't change\" and you will find God."

    static let box4 = "Wisdom is unimportant. We can never seem to be at our best in the moment, and our \"wisdom\" always seems crystal clear in retrospect. And because of the randomness of the universe, even at our best we are flying blind. So let wisdom come and go as it pleases."
}
