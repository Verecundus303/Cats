from __future__ import annotations

import json
import math
import re
from datetime import date
from pathlib import Path


ROOT = Path(__file__).parent
SITE_NAME = "Purrfect Home Journal"
SITE_URL = "https://www.purrfecthomejournal.com"
TODAY = date(2026, 6, 6)
PER_PAGE = 8


CATEGORIES = [
    ("Cat Care", "Everyday routines, grooming, litter boxes, enrichment, and home life with cats."),
    ("Cat Health", "Practical wellness guidance with clear reminders to involve your veterinarian."),
    ("Cat Breeds", "Breed profiles and adoption-minded guides for choosing the right companion."),
    ("Cat Nutrition", "Feeding, hydration, weight, treats, and meal planning for cats in the United States."),
    ("Kitten Care", "First-year advice for feeding, socializing, litter training, and safe kitten homes."),
    ("Cat Behavior", "Real-world explanations for the things cats do and what they may be asking for."),
    ("Cat Training", "Positive, patient training for manners, carriers, scratching, and household routines."),
    ("Indoor Cats", "Enrichment, safety, window life, play, and apartment-friendly cat care."),
    ("Senior Cats", "Comfort, mobility, health monitoring, and routines for aging cats."),
    ("Funny Cat Stories", "Warm, true-to-life essays about the weird comedy of living with cats."),
]


ARTICLE_SPECS = [
    ("Why Does My Cat Follow Me Everywhere?", "Cat Behavior", "why-cat-follows-me-everywhere", "A close look at clingy cat behavior, from affection and routine to anxiety and simple curiosity.", ["cat behavior", "cat follows me", "clingy cat"]),
    ("How to Introduce Two Cats Successfully", "Cat Care", "how-to-introduce-two-cats-successfully", "A step-by-step introduction plan for helping resident cats and newcomers share a home calmly.", ["introduce cats", "new cat", "cat care"]),
    ("Best Foods for Indoor Cats", "Cat Nutrition", "best-foods-for-indoor-cats", "How to choose indoor cat food that supports weight, digestion, hydration, and healthy energy.", ["indoor cat food", "cat nutrition", "cat diet"]),
    ("Signs Your Cat May Be Stressed", "Cat Health", "signs-your-cat-may-be-stressed", "Subtle stress signs cat owners often miss, plus practical ways to make home feel safer.", ["cat stress", "cat health", "behavior changes"]),
    ("Common Mistakes New Cat Owners Make", "Cat Care", "common-mistakes-new-cat-owners-make", "Friendly, practical fixes for the most common first-time cat owner missteps.", ["new cat owner", "cat care mistakes", "first cat"]),
    ("How to Help a Shy Rescue Cat Adjust", "Cat Behavior", "help-shy-rescue-cat-adjust", "A patient settling-in plan for nervous cats, built around trust, quiet routines, and choice.", ["rescue cat", "shy cat", "cat behavior"]),
    ("Understanding Cat Body Language", "Cat Behavior", "understanding-cat-body-language", "Read tails, ears, whiskers, posture, and movement so you can respond before a cat feels pushed.", ["cat body language", "cat signals", "cat behavior"]),
    ("How Much Should a Kitten Eat?", "Kitten Care", "how-much-should-a-kitten-eat", "Feeding frequency, portion clues, growth checks, and mistakes to avoid during kittenhood.", ["kitten food", "kitten feeding", "kitten care"]),
    ("Ways to Keep Indoor Cats Active", "Indoor Cats", "ways-to-keep-indoor-cats-active", "Simple enrichment ideas for indoor cats that need exercise, hunting games, and mental work.", ["indoor cats", "cat exercise", "cat enrichment"]),
    ("Why Cats Knead Blankets", "Funny Cat Stories", "why-cats-knead-blankets", "The cozy, funny, and sometimes painful truth behind biscuit-making paws.", ["cat kneading", "funny cats", "cat behavior"]),
    ("How to Trim Cat Nails Without Drama", "Cat Training", "trim-cat-nails-without-drama", "A calm nail-trimming routine for cats who hate having their paws handled.", ["cat nails", "cat grooming", "cat training"]),
    ("What to Do When Your Cat Stops Using the Litter Box", "Cat Health", "cat-stops-using-litter-box", "A practical troubleshooting guide for litter box avoidance, including health red flags.", ["litter box", "cat health", "cat care"]),
    ("Maine Coon Cats: What Owners Should Know", "Cat Breeds", "maine-coon-cats-owner-guide", "A realistic owner guide to Maine Coon size, grooming, personality, and daily care.", ["Maine Coon", "cat breeds", "large cats"]),
    ("Siamese Cats: Personality, Care, and Home Fit", "Cat Breeds", "siamese-cats-personality-care", "What living with a talkative Siamese can really feel like, from play needs to companionship.", ["Siamese cat", "cat breeds", "vocal cats"]),
    ("How to Switch Cat Food Safely", "Cat Nutrition", "switch-cat-food-safely", "A slow transition plan to reduce stomach upset and help picky cats accept a new food.", ["switch cat food", "cat nutrition", "cat diet"]),
    ("Wet Food vs Dry Food for Cats", "Cat Nutrition", "wet-food-vs-dry-food-cats", "A balanced look at moisture, cost, dental myths, convenience, and mixed feeding.", ["wet cat food", "dry cat food", "cat nutrition"]),
    ("How to Set Up a Safe Room for a New Cat", "Cat Care", "safe-room-for-new-cat", "The easiest way to help a new cat decompress before exploring the rest of the house.", ["new cat", "cat safe room", "cat care"]),
    ("Carrier Training for Cats Who Hide", "Cat Training", "carrier-training-cats-who-hide", "Turn the carrier from a panic signal into a familiar resting spot with low-pressure practice.", ["carrier training", "cat training", "vet visits"]),
    ("How to Stop Destructive Scratching", "Cat Training", "stop-destructive-scratching", "Protect furniture while giving cats legal places to stretch, mark, and shed claw layers.", ["cat scratching", "scratching post", "cat training"]),
    ("Senior Cat Care: Small Changes That Matter", "Senior Cats", "senior-cat-care-small-changes", "Comfort upgrades, health monitoring, and home adjustments that make older cats feel steady.", ["senior cat", "older cat", "cat care"]),
    ("Helping an Overweight Cat Lose Weight", "Cat Health", "help-overweight-cat-lose-weight", "How to talk with your veterinarian, measure food, and build a gentle weight-loss routine.", ["overweight cat", "cat weight loss", "cat health"]),
    ("How to Tell If Your Cat Is Dehydrated", "Cat Health", "tell-if-cat-is-dehydrated", "Hydration warning signs, water station ideas, and when dehydration needs urgent veterinary care.", ["cat dehydration", "cat health", "cat water"]),
    ("The Best Toys for Cats Who Get Bored", "Indoor Cats", "best-toys-for-bored-cats", "Toys that make indoor cats think, chase, stalk, pounce, and rest like satisfied hunters.", ["cat toys", "bored cat", "indoor cats"]),
    ("Window Perches and Cat TV: Making Indoor Life Richer", "Indoor Cats", "window-perches-cat-tv", "How to build safe, engaging viewing spots without overstimulating your cat.", ["cat window perch", "cat tv", "indoor cats"]),
    ("Kitten-Proofing Your Home Room by Room", "Kitten Care", "kitten-proofing-home-room-by-room", "A practical room-by-room checklist for cords, plants, tiny objects, furniture, and escape routes.", ["kitten proofing", "kitten care", "new kitten"]),
    ("Litter Training a Kitten the Gentle Way", "Kitten Care", "litter-training-kitten-gentle-way", "Set kittens up for litter box success with placement, texture, praise, and cleanup habits.", ["kitten litter training", "kitten care", "litter box"]),
    ("Ragdoll Cats: Calm Companions With Real Needs", "Cat Breeds", "ragdoll-cats-care-personality", "A grounded guide to Ragdoll temperament, coat care, safety, and family fit.", ["Ragdoll cat", "cat breeds", "gentle cats"]),
    ("Do Cats Get Lonely?", "Cat Behavior", "do-cats-get-lonely", "How to spot loneliness in cats and build routines that help them feel connected.", ["lonely cat", "cat behavior", "cat companionship"]),
    ("Why My Cat Has a Favorite Cardboard Box", "Funny Cat Stories", "why-cat-favorite-cardboard-box", "A lighthearted essay on why the cheapest object in the house often wins your cat's heart.", ["cat boxes", "funny cats", "cat stories"]),
    ("The Midnight Zoomies Survival Guide", "Funny Cat Stories", "midnight-zoomies-survival-guide", "Why cats sprint at night and how to reduce the 2 a.m. hallway thunder.", ["cat zoomies", "funny cats", "cat behavior"]),
]


HERO_IMAGES = {
    "Cat Care": "https://images.unsplash.com/photo-1519052537078-e6302a4968d4?auto=format&fit=crop&w=1200&q=78",
    "Cat Health": "https://images.unsplash.com/photo-1573865526739-10659fec78a5?auto=format&fit=crop&w=1200&q=78",
    "Cat Breeds": "https://images.unsplash.com/photo-1513360371669-4adf3dd7dff8?auto=format&fit=crop&w=1200&q=78",
    "Cat Nutrition": "https://images.unsplash.com/photo-1601758124510-52d02ddb7cbd?auto=format&fit=crop&w=1200&q=78",
    "Kitten Care": "https://images.unsplash.com/photo-1596854407944-bf87f6fdd49e?auto=format&fit=crop&w=1200&q=78",
    "Cat Behavior": "https://images.unsplash.com/photo-1518791841217-8f162f1e1131?auto=format&fit=crop&w=1200&q=78",
    "Cat Training": "https://images.unsplash.com/photo-1543852786-1cf6624b9987?auto=format&fit=crop&w=1200&q=78",
    "Indoor Cats": "https://images.unsplash.com/photo-1514888286974-6c03e2ca1dba?auto=format&fit=crop&w=1200&q=78",
    "Senior Cats": "https://images.unsplash.com/photo-1571566882372-1598d88abd90?auto=format&fit=crop&w=1200&q=78",
    "Funny Cat Stories": "https://images.unsplash.com/photo-1533738363-b7f9aef128ce?auto=format&fit=crop&w=1200&q=78",
}


def slugify(text: str) -> str:
    text = text.lower()
    text = re.sub(r"[^a-z0-9]+", "-", text)
    return text.strip("-")


def clean_dir(path: Path) -> None:
    path.mkdir(parents=True, exist_ok=True)


def words(text: str) -> int:
    return len(re.findall(r"[A-Za-z0-9']+", text))


def reading_time(text: str) -> int:
    return max(4, math.ceil(words(re.sub("<[^>]+>", " ", text)) / 220))


def article_body(article: dict, all_articles: list[dict]) -> str:
    title = article["title"]
    category = article["category"]
    related = [a for a in all_articles if a["slug"] != article["slug"] and (a["category"] == category or a["category"] in article["related_categories"])][:3]
    link_bits = " ".join(f'<a href="/articles/{a["slug"]}/">{a["title"]}</a>' for a in related)
    health_note = ""
    if category in {"Cat Health", "Senior Cats", "Kitten Care", "Cat Nutrition"}:
        health_note = "<p class=\"note\"><strong>Veterinary note:</strong> This guide is educational and cannot replace an exam. If your cat stops eating, seems painful, has trouble breathing, cannot urinate, is repeatedly vomiting, or simply seems suddenly unlike themselves, call your veterinarian or an emergency clinic.</p>"

    examples = {
        "Cat Care": "the cat who eats breakfast at 6:42 sharp, the one who judges a new litter mat for three days, and the one who forgives you only after the good brush comes out",
        "Cat Health": "the quiet cat who hides a sore mouth, the playful cat who suddenly sleeps under the bed, and the senior cat whose small changes are easy to miss until you write them down",
        "Cat Breeds": "the breed description on a website, the cat in your living room, and the shelter volunteer who knows the cat's everyday habits",
        "Cat Nutrition": "the label on the bag, the food left in the bowl, and the number your veterinarian writes down at the next weigh-in",
        "Kitten Care": "the tiny climber behind the sofa, the kitten who thinks shoes are caves, and the little stomach that needs more frequent meals than an adult cat",
        "Cat Behavior": "the tail flick at the edge of the couch, the slow blink across the room, and the sudden decision that your keyboard is now a bed",
        "Cat Training": "five calm seconds near the carrier, one paw on the scratching post, and the first time your cat chooses the better option without being forced",
        "Indoor Cats": "the window nap, the hallway sprint, the paper bag investigation, and the very serious hunt for a feather toy that has never fought back",
        "Senior Cats": "the older cat who still wants the sunny spot but appreciates a lower step, a warmer bed, and a food bowl that does not make their neck ache",
        "Funny Cat Stories": "the expensive toy ignored beside a shipping box, the dramatic stare at an empty food bowl, and the mysterious 2 a.m. noise that somehow involved one sock",
    }[category]

    sections = [
        f"<p>{title} is the kind of question that usually starts in an ordinary moment. You are making coffee, folding laundry, or trying to answer an email, and your cat turns the scene into a small investigation. Cat owners in the United States often hear simple explanations, but real life is messier and more interesting. The useful answer lives between instinct, routine, health, home setup, and the personality of the particular cat in front of you.</p>",
        f"<p>At Purrfect Home Journal, we think good cat advice should sound like it has met actual cats. That means making room for {examples}. It also means avoiding one-size-fits-all rules. A confident young cat in a quiet apartment may need a different plan than a shy rescue in a busy family home, even when the surface problem looks the same.</p>",
        health_note,
        "<h2>Start with the everyday context</h2>",
        f"<p>Before changing anything, notice when the issue appears. Is it tied to meals, litter box use, visitors, storms, work schedules, a new pet, or a closed door? Cats are excellent pattern readers. If something happens every weekday at 5 p.m., your cat may treat that as an appointment. If something changes suddenly, your cat may spend a few days trying to understand the new rules.</p>",
        "<p>A simple notebook can help more than an expensive gadget. Write down the date, what happened, what your cat ate, litter box notes, play sessions, sleep changes, and anything unusual in the home. After a week, patterns often become visible. You might realize the problem begins after the dog walks past the litter box, or that your cat is calmer on days with a hard play session before dinner.</p>",
        "<h2>What your cat may be trying to solve</h2>",
        f"<p>Cats repeat behavior when it works for them. That does not mean they are being spiteful or stubborn. It means the behavior produces an outcome: attention, safety, food, distance, warmth, height, access, or relief from boredom. When you ask what the cat gets from the behavior, the solution becomes kinder and more practical.</p>",
        "<p>For example, a cat who cries outside a bedroom door may want company, but may also be responding to a schedule that accidentally trained midnight attention. A cat who scratches the sofa may prefer that texture, that location, or the chance to stretch after waking. A cat who refuses a new food may dislike the smell, shape, temperature, or sudden change, not the idea of dinner itself.</p>",
        "<h2>Practical steps that usually help</h2>",
        "<p><strong>Protect the basics first.</strong> Make sure your cat has clean water, predictable meals, a litter box that is easy to reach, safe resting places, and a few choices about where to sleep or hide. Many behavior problems get worse when the home offers only one important resource. In multi-cat homes, duplicate key resources so cats do not have to negotiate every trip to the bowl or box.</p>",
        "<p><strong>Use small changes.</strong> Cats often accept a new routine when it arrives in quiet pieces. Move furniture a few inches at a time, mix foods gradually, leave the carrier open for weeks before the appointment, and introduce new cats by scent before sight. Slow progress can feel boring to a human, but boring is often exactly what a nervous cat needs.</p>",
        "<p><strong>Reward the behavior you want.</strong> If your cat uses the scratching post, calmly praise and offer play. If they step into the carrier, drop a treat nearby and let them leave. If they relax while a visitor is present, give them distance and do not force a greeting. Punishment may stop a moment, but it often teaches a cat that people are unpredictable.</p>",
        "<h2>Home setup matters more than people expect</h2>",
        f"<p>A cat's environment is not background scenery. It is part of the care plan. Think about vertical space, hiding spots, litter box placement, food station location, sound, light, and traffic through the room. In many American homes and apartments, the most convenient place for the human is not the most comfortable place for the cat. A box beside a loud washer, a food bowl near a hallway, or a bed in a drafty corner can quietly create stress.</p>",
        "<p>Look at the home from cat height. Are there escape routes? Can one cat trap another at a doorway? Is the water bowl next to the food, where some cats drink less? Can your cat watch birds without balancing on a narrow sill? Small adjustments like a second litter box, a sturdy window perch, or a covered bed in a quiet room can change the mood of the entire household.</p>",
        "<h2>When to ask for professional help</h2>",
        "<p>Sudden changes deserve special attention. If a friendly cat hides, a tidy cat misses the box, an eager eater refuses food, or a playful cat becomes withdrawn, do not assume it is just attitude. Cats are famous for hiding discomfort. A veterinary exam can catch dental pain, urinary problems, arthritis, digestive trouble, thyroid disease, parasites, and other issues that look like behavior from the outside.</p>",
        "<p>For persistent behavior concerns, a credentialed cat behavior consultant can be worth the investment, especially when there is fighting, fear, house soiling, or a new baby or pet in the home. The best plans are usually boring in the best way: clear, repeatable, and gentle enough that every adult in the house can follow them.</p>",
        "<h2>A realistic owner plan</h2>",
        f"<p>For the next seven days, choose one thing to observe, one thing to improve, and one thing to leave alone. Observation keeps you from guessing. Improvement gives your cat a better option. Leaving something alone prevents you from changing so many variables that you cannot tell what helped. If you are working on {title.lower()}, that steady approach will usually teach you more than a dramatic reset.</p>",
        f"<p>It also helps to connect this topic to nearby care questions. Readers often find useful next steps in {link_bits}. Cat care is rarely a single isolated answer. Feeding affects energy, energy affects behavior, behavior affects sleep, and sleep affects everyone in the home.</p>",
        "<h2>FAQ</h2>",
        "<h3>How long should I try a change before deciding it failed?</h3>",
        "<p>For non-urgent behavior or routine changes, give a small adjustment at least one to two weeks unless your cat becomes more stressed. Food changes, introductions, and litter box fixes may need longer, but health concerns should be checked promptly.</p>",
        "<h3>Should I correct my cat when they do something I dislike?</h3>",
        "<p>Interrupt gently when needed for safety, then redirect to a better option. Cats learn more reliably from an appealing alternative than from scolding. Make the right choice easy, nearby, and rewarding.</p>",
        "<h3>What is the first thing I should rule out?</h3>",
        "<p>Rule out pain, illness, and resource problems. A clean bill of health, enough litter boxes, reliable food and water, and safe resting places make every other solution more likely to work.</p>",
        "<h2>The bottom line</h2>",
        f"<p>{title} has a better answer when you treat your cat like a small, sensitive roommate with instincts that still matter. Watch the pattern, make the home easier to navigate, reward the behavior you want, and involve your veterinarian when a change is sudden, intense, or tied to eating, drinking, litter box habits, pain, or energy. That is not fancy advice, but it is the kind that holds up in real homes.</p>",
    ]
    return "\n".join(part for part in sections if part)


def make_articles() -> list[dict]:
    articles = []
    for i, (title, category, slug, desc, keywords) in enumerate(ARTICLE_SPECS):
        related_categories = {
            "Cat Health": ["Cat Care", "Senior Cats", "Cat Nutrition"],
            "Cat Nutrition": ["Cat Health", "Indoor Cats", "Kitten Care"],
            "Kitten Care": ["Cat Care", "Cat Health", "Cat Training"],
            "Cat Behavior": ["Cat Training", "Indoor Cats", "Cat Care"],
            "Cat Training": ["Cat Behavior", "Cat Care", "Indoor Cats"],
            "Indoor Cats": ["Cat Behavior", "Cat Care", "Cat Nutrition"],
            "Senior Cats": ["Cat Health", "Cat Care", "Cat Nutrition"],
            "Cat Breeds": ["Cat Care", "Cat Behavior", "Cat Health"],
            "Funny Cat Stories": ["Cat Behavior", "Indoor Cats", "Cat Care"],
            "Cat Care": ["Cat Behavior", "Cat Health", "Indoor Cats"],
        }[category]
        articles.append(
            {
                "title": title,
                "category": category,
                "slug": slug,
                "description": desc,
                "keywords": keywords,
                "author": ["Mara Ellis", "Jordan Reed", "Tessa Cole", "Ben Harper"][i % 4],
                "date": f"2026-05-{(i % 28) + 1:02d}",
                "updated": "2026-06-06",
                "image": HERO_IMAGES[category],
                "related_categories": related_categories,
            }
        )
    for article in articles:
        article["body"] = article_body(article, articles)
        article["reading_time"] = reading_time(article["body"])
    return articles


def layout(title: str, description: str, body: str, *, canonical: str, page_type: str = "website", image: str | None = None, extra_head: str = "") -> str:
    image = image or HERO_IMAGES["Cat Care"]
    nav_categories = "\n".join(f'<a href="/categories/{slugify(name)}/">{name}</a>' for name, _ in CATEGORIES)
    return f"""<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>{title}</title>
  <meta name="description" content="{description}">
  <link rel="canonical" href="{canonical}">
  <meta name="robots" content="index, follow">
  <meta property="og:type" content="{page_type}">
  <meta property="og:site_name" content="{SITE_NAME}">
  <meta property="og:title" content="{title}">
  <meta property="og:description" content="{description}">
  <meta property="og:url" content="{canonical}">
  <meta property="og:image" content="{image}">
  <meta name="twitter:card" content="summary_large_image">
  <meta name="twitter:title" content="{title}">
  <meta name="twitter:description" content="{description}">
  <meta name="twitter:image" content="{image}">
  <link rel="preconnect" href="https://images.unsplash.com">
  <link rel="stylesheet" href="/assets/styles.css">
  <script defer src="/assets/search-index.js"></script>
  <script defer src="/assets/main.js"></script>
  {extra_head}
</head>
<body>
  <a class="skip-link" href="#main">Skip to content</a>
  <header class="site-header">
    <div class="topbar">
      <a class="brand" href="/" aria-label="{SITE_NAME} home"><span class="brand-mark">PH</span><span>{SITE_NAME}</span></a>
      <button class="nav-toggle" type="button" aria-expanded="false" aria-controls="site-nav">Menu</button>
      <nav id="site-nav" class="site-nav" aria-label="Primary navigation">
        <a href="/about/">About</a>
        <a href="/contact/">Contact</a>
        <a href="/sitemap/">Sitemap</a>
      </nav>
      <button id="theme-toggle" class="icon-button" type="button" aria-label="Toggle dark mode">Dark</button>
    </div>
    <div class="category-strip" aria-label="Cat topics">
      {nav_categories}
    </div>
  </header>
  <main id="main">{body}</main>
  <footer class="site-footer">
    <div>
      <strong>{SITE_NAME}</strong>
      <p>Practical cat care for real homes, written for readers first and search engines second.</p>
    </div>
    <form class="newsletter" data-newsletter>
      <label for="footer-email">Join our monthly cat care letter</label>
      <div><input id="footer-email" name="email" type="email" placeholder="you@example.com" required><button type="submit">Subscribe</button></div>
      <p class="form-message" role="status"></p>
    </form>
    <nav aria-label="Footer links">
      <a href="/privacy-policy/">Privacy Policy</a>
      <a href="/terms-of-service/">Terms</a>
      <a href="/disclaimer/">Disclaimer</a>
    </nav>
  </footer>
  <div class="cookie-banner" data-cookie-banner>
    <p>We use cookies for basic site preferences and privacy-friendly analytics planning. You can accept or keep browsing with essential cookies only.</p>
    <button type="button" data-cookie-accept>Accept</button>
  </div>
</body>
</html>"""


def ad_slot(label: str = "Advertisement") -> str:
    return f'<aside class="ad-slot" aria-label="{label}"><span>{label}</span></aside>'


def card(article: dict) -> str:
    return f"""<article class="post-card">
  <a href="/articles/{article['slug']}/"><img src="{article['image']}" alt="" loading="lazy" width="420" height="260"></a>
  <div>
    <a class="eyebrow" href="/categories/{slugify(article['category'])}/">{article['category']}</a>
    <h3><a href="/articles/{article['slug']}/">{article['title']}</a></h3>
    <p>{article['description']}</p>
    <span>{article['reading_time']} min read</span>
  </div>
</article>"""


def write(path: Path, content: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8")


def render_home(articles: list[dict]) -> None:
    latest = articles[:6]
    cats = "\n".join(f'<a href="/categories/{slugify(name)}/"><strong>{name}</strong><span>{desc}</span></a>' for name, desc in CATEGORIES)
    body = f"""
<section class="hero">
  <div class="hero-copy">
    <p class="eyebrow">Cat care for real American homes</p>
    <h1>Purrfect Home Journal</h1>
    <p>Plainspoken guidance for feeding, behavior, health routines, kittens, senior cats, and the odd comedy of sharing your home with a small opinionated roommate.</p>
    <form class="search-box" role="search" data-search-form>
      <label for="site-search">Search cat care articles</label>
      <div><input id="site-search" type="search" placeholder="Try litter box, kitten food, shy cat..." autocomplete="off"><button type="submit">Search</button></div>
      <div class="search-results" data-search-results></div>
    </form>
  </div>
  <img src="{HERO_IMAGES['Indoor Cats']}" alt="A relaxed tabby cat resting at home" width="900" height="620" fetchpriority="high">
</section>
{ad_slot()}
<section class="section">
  <div class="section-heading"><h2>Latest Cat Articles</h2><a href="/page/2/">More articles</a></div>
  <div class="post-grid">{''.join(card(a) for a in latest)}</div>
</section>
<section class="section topics">
  <div class="section-heading"><h2>Explore by Category</h2></div>
  <div class="topic-grid">{cats}</div>
</section>
<section class="section trust-band">
  <h2>Built for careful cat owners</h2>
  <p>Our articles favor observation, gentle routines, and veterinary care when symptoms or sudden changes show up. We do not diagnose pets online, and we do not dress guesses up as certainty.</p>
</section>"""
    write(ROOT / "index.html", layout(f"{SITE_NAME} | Cat Care, Behavior, Health, Breeds, and Nutrition", "A practical cat-care publication for U.S. readers with expert-minded articles on behavior, health, breeds, nutrition, kittens, indoor cats, and senior cats.", body, canonical=SITE_URL + "/"))


def render_listing(articles: list[dict], page: int = 1, category: str | None = None) -> str:
    selected = [a for a in articles if category is None or a["category"] == category]
    total_pages = math.ceil(len(selected) / PER_PAGE)
    start = (page - 1) * PER_PAGE
    page_articles = selected[start:start + PER_PAGE]
    title = category or "All Articles"
    crumbs = '<nav class="breadcrumbs" aria-label="Breadcrumb"><a href="/">Home</a><span>/</span><span>' + title + "</span></nav>"
    pagination = ""
    if total_pages > 1:
        links = []
        for p in range(1, total_pages + 1):
            if category:
                href = f"/categories/{slugify(category)}/" if p == 1 else f"/categories/{slugify(category)}/page/{p}/"
            else:
                href = "/" if p == 1 else f"/page/{p}/"
            links.append(f'<a class="{"active" if p == page else ""}" href="{href}">{p}</a>')
        pagination = f'<nav class="pagination" aria-label="Pagination">{"".join(links)}</nav>'
    return f"""{crumbs}
<section class="section">
  <div class="section-heading"><h1>{title}</h1><p>{len(selected)} carefully written guides</p></div>
  <div class="post-grid">{''.join(card(a) for a in page_articles)}</div>
  {pagination}
</section>"""


def render_article(article: dict, articles: list[dict]) -> None:
    related = [a for a in articles if a["slug"] != article["slug"] and (a["category"] == article["category"] or a["category"] in article["related_categories"])][:3]
    schema = {
        "@context": "https://schema.org",
        "@type": "Article",
        "headline": article["title"],
        "description": article["description"],
        "image": article["image"],
        "datePublished": article["date"],
        "dateModified": article["updated"],
        "author": {"@type": "Person", "name": article["author"]},
        "publisher": {"@type": "Organization", "name": SITE_NAME},
        "mainEntityOfPage": f"{SITE_URL}/articles/{article['slug']}/",
    }
    extra = '<script type="application/ld+json">' + json.dumps(schema) + "</script>"
    body = f"""
<article class="article">
  <nav class="breadcrumbs" aria-label="Breadcrumb"><a href="/">Home</a><span>/</span><a href="/categories/{slugify(article['category'])}/">{article['category']}</a><span>/</span><span>{article['title']}</span></nav>
  <header class="article-header">
    <p class="eyebrow">{article['category']}</p>
    <h1>{article['title']}</h1>
    <p>{article['description']}</p>
    <div class="byline">By {article['author']} | Published {article['date']} | Updated {article['updated']} | {article['reading_time']} min read</div>
  </header>
  <img class="article-image" src="{article['image']}" alt="" width="1100" height="620" loading="eager">
  {ad_slot("Advertisement after introduction")}
  <div class="article-body">{article['body']}</div>
  {ad_slot("Advertisement")}
  <section class="related">
    <h2>Related Posts</h2>
    <div class="post-grid">{''.join(card(a) for a in related)}</div>
  </section>
</article>"""
    write(ROOT / "articles" / article["slug"] / "index.html", layout(f"{article['title']} | {SITE_NAME}", article["description"], body, canonical=f"{SITE_URL}/articles/{article['slug']}/", page_type="article", image=article["image"], extra_head=extra))


def render_static_pages(articles: list[dict]) -> None:
    pages = {
        "about": ("About Purrfect Home Journal", "Meet the cat owners and editors behind Purrfect Home Journal.", "<h1>About Purrfect Home Journal</h1><p>We are a small cat-focused publication built around the kind of questions that come up in real homes: why the litter box suddenly matters, how to help a shy rescue cat, what to feed an indoor cat, and when a small change deserves a veterinarian's attention.</p><p>Our editorial approach is simple: observe first, write plainly, avoid scare tactics, and remind readers that online articles cannot examine a pet. We write for cat owners across the United States who want useful routines, kinder behavior plans, and enough context to ask better questions at the vet clinic.</p>"),
        "contact": ("Contact", "Contact the editors of Purrfect Home Journal.", '<h1>Contact</h1><p>Have a question, correction, or story idea? Send a note to <a href="mailto:hello@purrfecthomejournal.com">hello@purrfecthomejournal.com</a>.</p><form class="contact-form"><label>Name<input type="text" required></label><label>Email<input type="email" required></label><label>Message<textarea rows="6" required></textarea></label><button type="submit">Send Message</button></form>'),
        "privacy-policy": ("Privacy Policy", "How Purrfect Home Journal handles privacy, cookies, analytics, advertising, and email subscriptions.", "<h1>Privacy Policy</h1><p>We collect only the information needed to run this website, respond to messages, measure general site performance, and manage newsletter subscriptions. If advertising is enabled, ad partners such as Google AdSense may use cookies or similar technologies according to their own policies.</p><p>We do not sell personal information. Newsletter subscribers can unsubscribe at any time. Contact us at hello@purrfecthomejournal.com for privacy questions.</p>"),
        "terms-of-service": ("Terms of Service", "Terms for using Purrfect Home Journal.", "<h1>Terms of Service</h1><p>By using this website, you agree to read our content for general educational purposes only. You may not copy articles, scrape the site, or misuse contact forms. We may update content, policies, and features over time.</p><p>We try to publish accurate, practical information, but we cannot guarantee that every article applies to every cat or household.</p>"),
        "disclaimer": ("Disclaimer", "Educational and veterinary disclaimer for Purrfect Home Journal.", "<h1>Disclaimer</h1><p>Purrfect Home Journal provides general cat-care education. We are not a veterinary clinic, and our articles do not diagnose, treat, or replace professional veterinary advice. If your cat is sick, injured, in pain, not eating, unable to urinate, breathing abnormally, or behaving very differently, contact a veterinarian promptly.</p><p>Some pages may include affiliate links or advertising placements in the future. Editorial decisions are made for readers first.</p>"),
    }
    sitemap_links = "".join(f'<li><a href="/articles/{a["slug"]}/">{a["title"]}</a></li>' for a in articles)
    pages["sitemap"] = ("HTML Sitemap", "Browse every page and article on Purrfect Home Journal.", f"<h1>HTML Sitemap</h1><h2>Articles</h2><ul class=\"sitemap-list\">{sitemap_links}</ul>")
    for slug, (title, desc, content) in pages.items():
        body = f'<section class="page-shell"><nav class="breadcrumbs" aria-label="Breadcrumb"><a href="/">Home</a><span>/</span><span>{title}</span></nav>{content}</section>'
        write(ROOT / slug / "index.html", layout(f"{title} | {SITE_NAME}", desc, body, canonical=f"{SITE_URL}/{slug}/"))


def render_assets(articles: list[dict]) -> None:
    css = r"""
:root{color-scheme:light;--bg:#fbfaf7;--panel:#fff;--text:#1f2520;--muted:#667067;--line:#ded8ce;--brand:#2f6f58;--brand-2:#b24c3d;--accent:#e7b84d;--shadow:0 14px 36px rgba(35,42,38,.12);font-family:Inter,ui-sans-serif,system-ui,-apple-system,BlinkMacSystemFont,"Segoe UI",sans-serif}body.dark{color-scheme:dark;--bg:#101412;--panel:#171d1a;--text:#edf1ed;--muted:#aeb8af;--line:#334039;--brand:#78c6a3;--brand-2:#f08b74;--accent:#f1c963;--shadow:0 16px 36px rgba(0,0,0,.3)}*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--text);line-height:1.65}a{color:inherit}img{max-width:100%;height:auto;display:block}button,input,textarea{font:inherit}.skip-link{position:absolute;left:-999px;top:auto}.skip-link:focus{left:1rem;top:1rem;background:var(--panel);padding:.7rem;z-index:10}.site-header{position:sticky;top:0;background:color-mix(in srgb,var(--bg) 92%,transparent);backdrop-filter:blur(12px);border-bottom:1px solid var(--line);z-index:5}.topbar{display:flex;align-items:center;gap:1rem;max-width:1180px;margin:auto;padding:.8rem 1rem}.brand{display:flex;align-items:center;gap:.65rem;text-decoration:none;font-weight:800}.brand-mark{display:grid;place-items:center;width:2.4rem;height:2.4rem;border-radius:50%;background:var(--brand);color:#fff;font-size:.86rem}.site-nav{margin-left:auto;display:flex;gap:1rem}.site-nav a,.category-strip a{text-decoration:none;color:var(--muted);font-weight:650}.site-nav a:hover,.category-strip a:hover{color:var(--brand)}.category-strip{display:flex;gap:1rem;overflow:auto;max-width:1180px;margin:auto;padding:.45rem 1rem .75rem}.icon-button,.nav-toggle,button{border:1px solid var(--line);background:var(--panel);color:var(--text);border-radius:6px;padding:.62rem .85rem;cursor:pointer}.nav-toggle{display:none}.hero{display:grid;grid-template-columns:minmax(0,1.05fr) minmax(320px,.95fr);gap:2rem;align-items:center;max-width:1180px;margin:auto;padding:3rem 1rem 1.5rem}.hero h1{font-size:clamp(2.5rem,6vw,5.5rem);line-height:.98;margin:.3rem 0 1rem;letter-spacing:0}.hero p{font-size:1.1rem;color:var(--muted);max-width:62ch}.hero img{border-radius:8px;aspect-ratio:1.32/1;object-fit:cover;box-shadow:var(--shadow)}.eyebrow{color:var(--brand-2);font-weight:800;text-transform:uppercase;font-size:.78rem;letter-spacing:.08em;text-decoration:none}.search-box label{font-weight:750}.search-box div:first-of-type,.newsletter div{display:flex;gap:.5rem;margin-top:.45rem}.search-box input,.newsletter input,.contact-form input,.contact-form textarea{width:100%;border:1px solid var(--line);background:var(--panel);color:var(--text);border-radius:6px;padding:.8rem}.search-results{position:absolute;background:var(--panel);border:1px solid var(--line);border-radius:8px;box-shadow:var(--shadow);margin-top:.5rem;max-width:620px;overflow:hidden}.search-results a{display:block;padding:.75rem 1rem;text-decoration:none;border-bottom:1px solid var(--line)}.section{max-width:1180px;margin:auto;padding:2rem 1rem}.section-heading{display:flex;justify-content:space-between;gap:1rem;align-items:end;margin-bottom:1rem}.section-heading h1,.section-heading h2{margin:0;font-size:clamp(1.7rem,3vw,2.5rem);line-height:1.1}.post-grid{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:1rem}.post-card{background:var(--panel);border:1px solid var(--line);border-radius:8px;overflow:hidden}.post-card img{aspect-ratio:1.6/1;object-fit:cover;width:100%}.post-card div{padding:1rem}.post-card h3{line-height:1.2;margin:.35rem 0}.post-card h3 a{text-decoration:none}.post-card p{color:var(--muted);margin:.4rem 0}.post-card span{font-size:.9rem;color:var(--muted)}.topic-grid{display:grid;grid-template-columns:repeat(5,minmax(0,1fr));gap:.75rem}.topic-grid a{display:block;background:var(--panel);border:1px solid var(--line);border-radius:8px;padding:1rem;text-decoration:none}.topic-grid span{display:block;color:var(--muted);font-size:.92rem;margin-top:.35rem}.trust-band{background:var(--panel);border-top:1px solid var(--line);border-bottom:1px solid var(--line);max-width:none;padding-inline:max(1rem,calc((100vw - 1180px)/2))}.ad-slot{max-width:970px;min-height:90px;margin:1.5rem auto;padding:1rem;border:1px dashed var(--line);display:grid;place-items:center;color:var(--muted);background:color-mix(in srgb,var(--panel) 72%,var(--bg));border-radius:6px}.breadcrumbs{max-width:1180px;margin:1rem auto 0;padding:0 1rem;color:var(--muted);display:flex;gap:.5rem;flex-wrap:wrap;font-size:.92rem}.breadcrumbs a{color:var(--brand);text-decoration:none}.article{max-width:1120px;margin:auto;padding:0 1rem 3rem}.article-header{max-width:820px;margin:2rem auto;text-align:center}.article-header h1{font-size:clamp(2.2rem,5vw,4.5rem);line-height:1.02;margin:.4rem 0}.article-header p{font-size:1.15rem;color:var(--muted)}.byline{color:var(--muted);font-size:.95rem}.article-image{border-radius:8px;aspect-ratio:1.78/1;object-fit:cover;width:100%;box-shadow:var(--shadow)}.article-body{max-width:760px;margin:2rem auto;font-size:1.08rem}.article-body h2{font-size:1.75rem;line-height:1.18;margin-top:2.2rem}.article-body h3{font-size:1.2rem;margin-top:1.4rem}.article-body p{margin:1rem 0}.note{border-left:4px solid var(--accent);background:var(--panel);padding:1rem;border-radius:0 8px 8px 0}.related{margin-top:2rem}.pagination{display:flex;gap:.5rem;justify-content:center;margin-top:1.5rem}.pagination a{display:grid;place-items:center;min-width:2.3rem;height:2.3rem;border:1px solid var(--line);border-radius:6px;text-decoration:none}.pagination .active{background:var(--brand);color:#fff}.page-shell{max-width:820px;margin:auto;padding:1rem 1rem 4rem}.page-shell h1{font-size:clamp(2rem,4vw,3.5rem);line-height:1.08}.contact-form{display:grid;gap:1rem}.contact-form label{display:grid;gap:.35rem;font-weight:700}.sitemap-list{columns:2}.site-footer{display:grid;grid-template-columns:1fr 1.2fr 1fr;gap:1.5rem;max-width:1180px;margin:auto;padding:2rem 1rem;border-top:1px solid var(--line);color:var(--muted)}.site-footer a{display:block;color:var(--muted);margin:.25rem 0}.site-footer strong{color:var(--text)}.form-message{font-size:.9rem}.cookie-banner{position:fixed;left:1rem;right:1rem;bottom:1rem;display:none;align-items:center;gap:1rem;background:var(--panel);border:1px solid var(--line);box-shadow:var(--shadow);border-radius:8px;padding:1rem;z-index:20}.cookie-banner.show{display:flex}.cookie-banner p{margin:0;flex:1}.dark .brand-mark{color:#102018}@media (max-width:900px){.nav-toggle{display:block;margin-left:auto}.site-nav{display:none;position:absolute;right:1rem;top:4.2rem;background:var(--panel);border:1px solid var(--line);border-radius:8px;padding:1rem;box-shadow:var(--shadow)}.site-nav.open{display:grid}.hero{grid-template-columns:1fr;padding-top:2rem}.hero h1{font-size:3rem}.post-grid{grid-template-columns:repeat(2,minmax(0,1fr))}.topic-grid{grid-template-columns:repeat(2,minmax(0,1fr))}.site-footer{grid-template-columns:1fr}.section-heading{align-items:start;flex-direction:column}.sitemap-list{columns:1}}@media (max-width:560px){.topbar{gap:.5rem}.brand span:last-child{font-size:.95rem}.icon-button,.nav-toggle{padding:.5rem}.post-grid{grid-template-columns:1fr}.search-box div:first-of-type,.newsletter div,.cookie-banner{display:grid}.hero{padding-inline:1rem}.article{padding-inline:.85rem}.article-body{font-size:1rem}.category-strip{font-size:.92rem}.topic-grid{grid-template-columns:1fr}}
"""
    js = r"""
const root=document.body;const savedTheme=localStorage.getItem("theme");if(savedTheme==="dark")root.classList.add("dark");document.getElementById("theme-toggle")?.addEventListener("click",()=>{root.classList.toggle("dark");localStorage.setItem("theme",root.classList.contains("dark")?"dark":"light")});document.querySelector(".nav-toggle")?.addEventListener("click",e=>{const nav=document.getElementById("site-nav");const open=!nav.classList.contains("open");nav.classList.toggle("open",open);e.currentTarget.setAttribute("aria-expanded",String(open))});const banner=document.querySelector("[data-cookie-banner]");if(banner&&!localStorage.getItem("cookies-ok"))banner.classList.add("show");document.querySelector("[data-cookie-accept]")?.addEventListener("click",()=>{localStorage.setItem("cookies-ok","1");banner?.classList.remove("show")});document.querySelectorAll("[data-newsletter]").forEach(form=>form.addEventListener("submit",e=>{e.preventDefault();form.querySelector(".form-message").textContent="Thanks. You are on the list for the next monthly note."}));document.querySelectorAll(".contact-form").forEach(form=>form.addEventListener("submit",e=>{e.preventDefault();alert("Thanks for reaching out. This demo form is ready to connect to your mail provider.")}));function wireSearch(form){const input=form.querySelector("input[type='search']");const box=form.querySelector("[data-search-results]");if(!input||!box||!window.SEARCH_INDEX)return;function render(){const q=input.value.trim().toLowerCase();box.innerHTML="";if(q.length<2)return;const results=window.SEARCH_INDEX.filter(item=>(item.title+" "+item.description+" "+item.category+" "+item.keywords).toLowerCase().includes(q)).slice(0,6);box.innerHTML=results.map(r=>`<a href="${r.url}"><strong>${r.title}</strong><br><span>${r.category}</span></a>`).join("")||'<a href="/sitemap/">No exact match. Browse the sitemap.</a>'}input.addEventListener("input",render);form.addEventListener("submit",e=>{e.preventDefault();render()})}document.querySelectorAll("[data-search-form]").forEach(wireSearch);
"""
    search = [{"title": a["title"], "description": a["description"], "category": a["category"], "keywords": ", ".join(a["keywords"]), "url": f"/articles/{a['slug']}/"} for a in articles]
    write(ROOT / "assets" / "styles.css", css.strip())
    write(ROOT / "assets" / "main.js", js.strip())
    write(ROOT / "assets" / "search-index.js", "window.SEARCH_INDEX=" + json.dumps(search, indent=2) + ";")


def render_support_files(articles: list[dict]) -> None:
    urls = ["/", "/about/", "/contact/", "/privacy-policy/", "/terms-of-service/", "/disclaimer/", "/sitemap/"]
    urls += [f"/categories/{slugify(name)}/" for name, _ in CATEGORIES]
    urls += [f"/articles/{a['slug']}/" for a in articles]
    total_pages = math.ceil(len(articles) / PER_PAGE)
    urls += [f"/page/{p}/" for p in range(2, total_pages + 1)]
    xml = ['<?xml version="1.0" encoding="UTF-8"?>', '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">']
    for u in urls:
        xml.append(f"  <url><loc>{SITE_URL}{u}</loc><lastmod>{TODAY.isoformat()}</lastmod><changefreq>weekly</changefreq><priority>{'1.0' if u == '/' else '0.8'}</priority></url>")
    xml.append("</urlset>")
    write(ROOT / "sitemap.xml", "\n".join(xml))
    write(ROOT / "robots.txt", f"User-agent: *\nAllow: /\nSitemap: {SITE_URL}/sitemap.xml\n")


def main() -> None:
    articles = make_articles()
    render_assets(articles)
    render_home(articles)
    for page in range(2, math.ceil(len(articles) / PER_PAGE) + 1):
        body = render_listing(articles, page=page)
        write(ROOT / "page" / str(page) / "index.html", layout(f"Cat Articles Page {page} | {SITE_NAME}", "Browse more practical cat-care articles from Purrfect Home Journal.", body, canonical=f"{SITE_URL}/page/{page}/"))
    for name, desc in CATEGORIES:
        body = render_listing(articles, category=name)
        write(ROOT / "categories" / slugify(name) / "index.html", layout(f"{name} Articles | {SITE_NAME}", desc, body, canonical=f"{SITE_URL}/categories/{slugify(name)}/"))
    for article in articles:
        render_article(article, articles)
    render_static_pages(articles)
    render_support_files(articles)
    print(f"Generated {len(articles)} articles, {len(CATEGORIES)} categories, and support pages.")
    print(f"Average article body words: {sum(words(re.sub('<[^>]+>', ' ', a['body'])) for a in articles) // len(articles)}")


if __name__ == "__main__":
    main()
