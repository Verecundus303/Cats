$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$SiteName = "Purrfect Home Journal"
$SiteUrl = "https://www.purrfecthomejournal.com"
$Today = "2026-06-06"
$PerPage = 8

$Categories = @(
  @{ Name="Cat Care"; Desc="Everyday routines, grooming, litter boxes, enrichment, and home life with cats." },
  @{ Name="Cat Health"; Desc="Practical wellness guidance with clear reminders to involve your veterinarian." },
  @{ Name="Cat Breeds"; Desc="Breed profiles and adoption-minded guides for choosing the right companion." },
  @{ Name="Cat Nutrition"; Desc="Feeding, hydration, weight, treats, and meal planning for cats in the United States." },
  @{ Name="Kitten Care"; Desc="First-year advice for feeding, socializing, litter training, and safe kitten homes." },
  @{ Name="Cat Behavior"; Desc="Real-world explanations for the things cats do and what they may be asking for." },
  @{ Name="Cat Training"; Desc="Positive, patient training for manners, carriers, scratching, and household routines." },
  @{ Name="Indoor Cats"; Desc="Enrichment, safety, window life, play, and apartment-friendly cat care." },
  @{ Name="Senior Cats"; Desc="Comfort, mobility, health monitoring, and routines for aging cats." },
  @{ Name="Funny Cat Stories"; Desc="Warm, true-to-life essays about the weird comedy of living with cats." }
)

$Images = @{
  "Cat Care"="https://images.unsplash.com/photo-1519052537078-e6302a4968d4?auto=format&fit=crop&w=1200&q=78"
  "Cat Health"="https://images.unsplash.com/photo-1573865526739-10659fec78a5?auto=format&fit=crop&w=1200&q=78"
  "Cat Breeds"="https://images.unsplash.com/photo-1513360371669-4adf3dd7dff8?auto=format&fit=crop&w=1200&q=78"
  "Cat Nutrition"="https://images.unsplash.com/photo-1601758124510-52d02ddb7cbd?auto=format&fit=crop&w=1200&q=78"
  "Kitten Care"="https://images.unsplash.com/photo-1596854407944-bf87f6fdd49e?auto=format&fit=crop&w=1200&q=78"
  "Cat Behavior"="https://images.unsplash.com/photo-1518791841217-8f162f1e1131?auto=format&fit=crop&w=1200&q=78"
  "Cat Training"="https://images.unsplash.com/photo-1543852786-1cf6624b9987?auto=format&fit=crop&w=1200&q=78"
  "Indoor Cats"="https://images.unsplash.com/photo-1514888286974-6c03e2ca1dba?auto=format&fit=crop&w=1200&q=78"
  "Senior Cats"="https://images.unsplash.com/photo-1571566882372-1598d88abd90?auto=format&fit=crop&w=1200&q=78"
  "Funny Cat Stories"="https://images.unsplash.com/photo-1533738363-b7f9aef128ce?auto=format&fit=crop&w=1200&q=78"
}

function Slugify($Text) {
  return (($Text.ToLower() -replace "[^a-z0-9]+","-").Trim("-"))
}

function Write-File($Path, $Content) {
  $Full = Join-Path $Root $Path
  $Dir = Split-Path -Parent $Full
  if (!(Test-Path $Dir)) { New-Item -ItemType Directory -Path $Dir | Out-Null }
  Set-Content -LiteralPath $Full -Value $Content -Encoding UTF8
}

function WordCount($Text) {
  return ([regex]::Matches(($Text -replace "<[^>]+>"," "), "[A-Za-z0-9']+")).Count
}

function RelatedCategories($Category) {
  switch ($Category) {
    "Cat Health" { @("Cat Care","Senior Cats","Cat Nutrition") }
    "Cat Nutrition" { @("Cat Health","Indoor Cats","Kitten Care") }
    "Kitten Care" { @("Cat Care","Cat Health","Cat Training") }
    "Cat Behavior" { @("Cat Training","Indoor Cats","Cat Care") }
    "Cat Training" { @("Cat Behavior","Cat Care","Indoor Cats") }
    "Indoor Cats" { @("Cat Behavior","Cat Care","Cat Nutrition") }
    "Senior Cats" { @("Cat Health","Cat Care","Cat Nutrition") }
    "Cat Breeds" { @("Cat Care","Cat Behavior","Cat Health") }
    "Funny Cat Stories" { @("Cat Behavior","Indoor Cats","Cat Care") }
    default { @("Cat Behavior","Cat Health","Indoor Cats") }
  }
}

function Get-ArticleSpecs {
  $Lines = Get-Content (Join-Path $Root "build_site.py")
  $Specs = @()
  foreach ($Line in $Lines) {
    if ($Line -match '^\s+\("([^"]+)", "([^"]+)", "([^"]+)", "([^"]+)", \[(.+)\]\),') {
      $Keys = @()
      foreach ($Match in [regex]::Matches($Matches[5], '"([^"]+)"')) { $Keys += $Match.Groups[1].Value }
      $Specs += [pscustomobject]@{ Title=$Matches[1]; Category=$Matches[2]; Slug=$Matches[3]; Description=$Matches[4]; Keywords=$Keys }
    }
  }
  return $Specs
}

function New-ArticleBody($Article, $AllArticles) {
  $Related = $AllArticles | Where-Object { $_.Slug -ne $Article.Slug -and (($_.Category -eq $Article.Category) -or ($Article.RelatedCategories -contains $_.Category)) } | Select-Object -First 3
  $Links = ($Related | ForEach-Object { "<a href=""/articles/$($_.Slug)/"">$($_.Title)</a>" }) -join " "
  $Health = ""
  if (@("Cat Health","Senior Cats","Kitten Care","Cat Nutrition") -contains $Article.Category) {
    $Health = '<p class="note"><strong>Veterinary note:</strong> This guide is educational and cannot replace an exam. If your cat stops eating, seems painful, has trouble breathing, cannot urinate, is repeatedly vomiting, or simply seems suddenly unlike themselves, call your veterinarian or an emergency clinic.</p>'
  }
  $Example = switch ($Article.Category) {
    "Cat Care" { "the cat who eats breakfast at 6:42 sharp, the one who judges a new litter mat for three days, and the one who forgives you only after the good brush comes out" }
    "Cat Health" { "the quiet cat who hides a sore mouth, the playful cat who suddenly sleeps under the bed, and the senior cat whose small changes are easy to miss until you write them down" }
    "Cat Breeds" { "the breed description on a website, the cat in your living room, and the shelter volunteer who knows the cat's everyday habits" }
    "Cat Nutrition" { "the label on the bag, the food left in the bowl, and the number your veterinarian writes down at the next weigh-in" }
    "Kitten Care" { "the tiny climber behind the sofa, the kitten who thinks shoes are caves, and the little stomach that needs more frequent meals than an adult cat" }
    "Cat Behavior" { "the tail flick at the edge of the couch, the slow blink across the room, and the sudden decision that your keyboard is now a bed" }
    "Cat Training" { "five calm seconds near the carrier, one paw on the scratching post, and the first time your cat chooses the better option without being forced" }
    "Indoor Cats" { "the window nap, the hallway sprint, the paper bag investigation, and the very serious hunt for a feather toy that has never fought back" }
    "Senior Cats" { "the older cat who still wants the sunny spot but appreciates a lower step, a warmer bed, and a food bowl that does not make their neck ache" }
    default { "the expensive toy ignored beside a shipping box, the dramatic stare at an empty food bowl, and the mysterious 2 a.m. noise that somehow involved one sock" }
  }
  $Specific = switch ($Article.Slug) {
    "why-cat-follows-me-everywhere" { "<h2>Why the shadow-cat routine can feel so personal</h2><p>Following is often a compliment wrapped in supervision. Some cats trail their people because the person predicts good things: breakfast, a lap, an open closet, or the faucet that sometimes drips. Others follow because they are checking whether the household is still following the usual script. If the behavior is new, intense, or paired with crying, appetite changes, or clinginess after a move, treat it as information instead of a cute quirk alone.</p>" }
    "how-to-introduce-two-cats-successfully" { "<h2>The introduction is not a single meeting</h2><p>The biggest mistake is treating the first face-to-face moment as the introduction. The real introduction starts with scent, sound, and predictable barriers. A towel swap, meals on opposite sides of a door, and short visual sessions can do more good than one dramatic meeting in the living room. Progress looks like boredom: eating, grooming, and walking away without a scene.</p>" }
    "best-foods-for-indoor-cats" { "<h2>Indoor food should match indoor movement</h2><p>Indoor cats are not automatically lazy, but many have fewer chances to run, climb, and hunt than outdoor cats. A good food plan considers calories, protein quality, fiber tolerance, moisture, and your cat's body condition score. The best choice is not the most expensive bag; it is the food your cat can digest well while maintaining a healthy weight and steady energy.</p>" }
    "signs-your-cat-may-be-stressed" { "<h2>Stress often shows up sideways</h2><p>A stressed cat may not look dramatic. They may overgroom one patch, nap in a new hiding spot, eat only at night, avoid a hallway, or swat a housemate they usually tolerate. Look for clusters and timing. A single odd day can happen, but a pattern after guests, construction noise, a new baby, or schedule changes deserves a calmer home plan.</p>" }
    "common-mistakes-new-cat-owners-make" { "<h2>Most beginner mistakes are fixable</h2><p>New owners often buy plenty of supplies but miss layout: where the litter box sits, whether the scratching post is sturdy, and whether the cat has a place to disappear. The fix is not guilt. Move the box to a quieter spot, add a tall scratcher near the sofa, and let your cat earn trust at their own pace.</p>" }
    "help-shy-rescue-cat-adjust" { "<h2>Shy cats need permission to be unseen</h2><p>A shy rescue cat may spend the first days behind furniture, and that can be healthy decompression. Sit nearby, read aloud, slide treats without staring, and leave before the cat feels cornered. Trust grows faster when the cat learns that people can enter the room without demanding a performance.</p>" }
    "understanding-cat-body-language" { "<h2>Read the whole cat, not one body part</h2><p>A tail can mislead if you ignore the ears, pupils, whiskers, and weight shift. A raised tail can mean greeting, but a stiff body and hard stare change the message. Practice watching before touching. Many bites happen because the cat gave three smaller signals before using teeth as punctuation.</p>" }
    "how-much-should-a-kitten-eat" { "<h2>Kitten meals are small but frequent</h2><p>Kittens burn through energy quickly and usually need more frequent meals than adult cats. Instead of chasing one perfect number from the internet, follow the food label, track growth, watch stool quality, and ask your veterinarian at vaccine visits whether your kitten's body condition looks right.</p>" }
    "ways-to-keep-indoor-cats-active" { "<h2>Activity should look like hunting, not cardio class</h2><p>Many cats prefer short bursts: stalk, chase, pounce, pause, repeat. Two ten-minute play sessions can beat one long session where the cat loses interest. End with a small meal or treat when possible, because the hunt-eat-groom-sleep rhythm feels satisfying to many indoor cats.</p>" }
    "why-cats-knead-blankets" { "<h2>Kneading is comfort with claws attached</h2><p>Kneading can be sweet until a relaxed cat finds bare skin. Keep a thick throw nearby if your cat loves lap biscuits. Do not punish the behavior; redirect the paws to a blanket and keep nails trimmed so affection does not require first aid.</p>" }
    "trim-cat-nails-without-drama" { "<h2>Do not start with the clippers</h2><p>The nail trim begins days before the trim. Touch one paw, treat, stop. Press one toe, treat, stop. Let the clipper appear on the floor without using it. When the first real trim happens, one nail is a win. Many cats cooperate better when the session ends before they feel trapped.</p>" }
    "cat-stops-using-litter-box" { "<h2>Assume the box is telling you something</h2><p>Litter box avoidance is one of the clearest times to call your veterinarian, especially if your cat strains, cries, produces little urine, or keeps returning to the box. Once urgent health issues are ruled out, evaluate box size, litter texture, cleanliness, location, and whether another pet is guarding the route.</p>" }
    "maine-coon-cats-owner-guide" { "<h2>Big cats still need cat-sized respect</h2><p>Maine Coons are often described as gentle giants, but size does not erase individual preference. A large cat needs sturdy furniture, wide scratching posts, grooming before mats form, and a household that understands playful does not always mean cuddly. Meet the individual cat, not only the breed legend.</p>" }
    "siamese-cats-personality-care" { "<h2>Conversation is part of the package</h2><p>Many Siamese cats are social, bright, and vocal. That can be wonderful in a home that enjoys interaction and frustrating in a home that expects quiet independence. Puzzle feeders, training games, and predictable attention can turn the volume into communication instead of constant demand.</p>" }
    "switch-cat-food-safely" { "<h2>The slow switch protects everyone</h2><p>A sudden food change can lead to vomiting, loose stool, or a hunger strike from a suspicious cat. Mix the new food gradually over a week or longer, slow down if the stomach protests, and avoid changing several things at once. For cats with medical diets, ask your veterinarian before experimenting.</p>" }
    "wet-food-vs-dry-food-cats" { "<h2>Mixed feeding can be a practical middle</h2><p>Wet food brings moisture and can help cats who do not drink much. Dry food is convenient and often easier for puzzle feeders. Many households use both. The right answer depends on budget, dental health, urinary history, weight goals, and what your cat will reliably eat.</p>" }
    "safe-room-for-new-cat" { "<h2>A smaller world feels safer at first</h2><p>A safe room is not a punishment or a delay. It gives a new cat one place to map completely: food, water, litter, bed, scratcher, hiding spot, and your calm visits. Once the cat eats, uses the box, and approaches with curiosity, the rest of the home can open in stages.</p>" }
    "carrier-training-cats-who-hide" { "<h2>The carrier should stop predicting disaster</h2><p>If the carrier only appears before vet visits, hiding makes sense. Leave it out as furniture, add a washable blanket, feed treats near it, then inside it, and close the door for one second before opening it again. Tiny repetitions make the carrier ordinary.</p>" }
    "stop-destructive-scratching" { "<h2>Scratching is normal, location is negotiable</h2><p>Your cat is not ruining furniture to make a point. Scratching stretches muscles, marks territory, and sheds claw layers. Put a better scratching surface right where the problem happens, make it stable, reward use, and make the old target less satisfying while the new habit forms.</p>" }
    "senior-cat-care-small-changes" { "<h2>Older cats benefit from quiet upgrades</h2><p>Senior care often looks like small kindnesses: a lower-sided litter box, an extra water bowl, a heated bed with an escape option, rugs on slippery floors, and twice-yearly veterinary visits. These changes help older cats keep routines without working so hard for them.</p>" }
    "help-overweight-cat-lose-weight" { "<h2>Weight loss should be measured, not guessed</h2><p>Cats should not crash diet. Work with your veterinarian to choose a target weight, calorie plan, and check-in schedule. Measure food with a gram scale or real measuring cup, account for treats, and use play and puzzle feeders to add movement without turning meals into conflict.</p>" }
    "tell-if-cat-is-dehydrated" { "<h2>Hydration clues are subtle until they are not</h2><p>Dry gums, sunken eyes, weakness, poor appetite, and reduced urination can all matter. Skin tenting can be hard to interpret, especially in older or thin cats. If dehydration is possible, call your veterinarian. At home, encourage water with clean bowls, fountains, wet food, and stations away from the food dish.</p>" }
    "best-toys-for-bored-cats" { "<h2>The best toy changes after the catch</h2><p>A bored cat may not need more toys; they may need rotation and interaction. Put most toys away, bring out two at a time, and retire them before they become wallpaper. Wand toys should move like prey: hide, pause, dart, and let the cat win.</p>" }
    "window-perches-cat-tv" { "<h2>Birdwatching should be safe and comfortable</h2><p>A window perch needs sturdy installation, shade options, and enough room for the cat to turn around. Cat TV can be fun, but watch for frustration. If your cat chatters, swats the screen, or cannot settle afterward, use shorter sessions and follow with a real toy hunt.</p>" }
    "kitten-proofing-home-room-by-room" { "<h2>Kittens inspect with teeth and momentum</h2><p>Kitten-proofing means assuming every cord, plant, blind string, rubber band, pill, recliner, and open dryer is interesting. Work room by room from floor level. If a kitten can climb it, chew it, squeeze behind it, or knock it down, secure it before curiosity does the testing.</p>" }
    "litter-training-kitten-gentle-way" { "<h2>Make the right place obvious</h2><p>Most kittens want to use a suitable litter box, but they need easy access and gentle reminders. Use low sides, unscented litter, quiet placement, and several trips to the box after meals and naps. Clean accidents with enzymatic cleaner and avoid punishment, which only teaches fear.</p>" }
    "ragdoll-cats-care-personality" { "<h2>Calm does not mean low-maintenance</h2><p>Ragdolls are often affectionate and relaxed, but they still need brushing, play, safe indoor routines, and protection from rough handling. Their trusting nature can be a reason to supervise children carefully and keep outdoor access controlled.</p>" }
    "do-cats-get-lonely" { "<h2>Independence is not the same as isolation</h2><p>Some cats truly enjoy long quiet stretches, while others struggle when the house empties out. Loneliness may look like overgrooming, clinginess, door waiting, appetite shifts, or destructive behavior. A predictable goodbye routine, food puzzles, window time, and quality attention when you return can help.</p>" }
    "why-cat-favorite-cardboard-box" { "<h2>The box is cheap architecture</h2><p>A cardboard box offers walls, scent, warmth, and ambush potential. It is a bed, fort, hunting blind, and emotional support object. Cut a second doorway if multiple cats use it, remove staples or tape, and accept that the box may outrank the furniture you carefully selected.</p>" }
    default { "<h2>The night sprint has a reason</h2><p>Zoomies often arrive when a cat has stored energy, a successful litter box trip, or a schedule that leaves hunting games until the household is trying to sleep. Add active play before the final meal, keep daytime enrichment available, and avoid turning the hallway sprint into a midnight attention party.</p>" }
  }
@"
<p>$($Article.Title) is the kind of question that usually starts in an ordinary moment. You are making coffee, folding laundry, or trying to answer an email, and your cat turns the scene into a small investigation. Cat owners in the United States often hear simple explanations, but real life is messier and more interesting. The useful answer lives between instinct, routine, health, home setup, and the personality of the particular cat in front of you.</p>
<p>Good cat advice should sound like it has met actual cats. That means making room for $Example. It also means avoiding one-size-fits-all rules. A confident young cat in a quiet apartment may need a different plan than a shy rescue in a busy family home, even when the surface problem looks the same.</p>
$Health
$Specific
<h2>Start with the everyday context</h2>
<p>Before changing anything, notice when the issue appears. Is it tied to meals, litter box use, visitors, storms, work schedules, a new pet, or a closed door? Cats are excellent pattern readers. If something happens every weekday at 5 p.m., your cat may treat that as an appointment. If something changes suddenly, your cat may spend a few days trying to understand the new rules.</p>
<p>A simple notebook can help more than an expensive gadget. Write down the date, what happened, what your cat ate, litter box notes, play sessions, sleep changes, and anything unusual in the home. After a week, patterns often become visible. You might realize the problem begins after the dog walks past the litter box, or that your cat is calmer on days with a hard play session before dinner.</p>
<h2>What your cat may be trying to solve</h2>
<p>Cats repeat behavior when it works for them. That does not mean they are being spiteful or stubborn. It means the behavior produces an outcome: attention, safety, food, distance, warmth, height, access, or relief from boredom. When you ask what the cat gets from the behavior, the solution becomes kinder and more practical.</p>
<p>For example, a cat who cries outside a bedroom door may want company, but may also be responding to a schedule that accidentally trained midnight attention. A cat who scratches the sofa may prefer that texture, that location, or the chance to stretch after waking. A cat who refuses a new food may dislike the smell, shape, temperature, or sudden change, not the idea of dinner itself.</p>
<h2>Practical steps that usually help</h2>
<p><strong>Protect the basics first.</strong> Make sure your cat has clean water, predictable meals, a litter box that is easy to reach, safe resting places, and a few choices about where to sleep or hide. Many behavior problems get worse when the home offers only one important resource. In multi-cat homes, duplicate key resources so cats do not have to negotiate every trip to the bowl or box.</p>
<p><strong>Use small changes.</strong> Cats often accept a new routine when it arrives in quiet pieces. Move furniture a few inches at a time, mix foods gradually, leave the carrier open for weeks before the appointment, and introduce new cats by scent before sight. Slow progress can feel boring to a human, but boring is often exactly what a nervous cat needs.</p>
<p><strong>Reward the behavior you want.</strong> If your cat uses the scratching post, calmly praise and offer play. If they step into the carrier, drop a treat nearby and let them leave. If they relax while a visitor is present, give them distance and do not force a greeting. Punishment may stop a moment, but it often teaches a cat that people are unpredictable.</p>
<h2>Home setup matters more than people expect</h2>
<p>A cat's environment is not background scenery. It is part of the care plan. Think about vertical space, hiding spots, litter box placement, food station location, sound, light, and traffic through the room. In many American homes and apartments, the most convenient place for the human is not the most comfortable place for the cat. A box beside a loud washer, a food bowl near a hallway, or a bed in a drafty corner can quietly create stress.</p>
<p>Look at the home from cat height. Are there escape routes? Can one cat trap another at a doorway? Is the water bowl next to the food, where some cats drink less? Can your cat watch birds without balancing on a narrow sill? Small adjustments like a second litter box, a sturdy window perch, or a covered bed in a quiet room can change the mood of the entire household.</p>
<h2>When to ask for professional help</h2>
<p>Sudden changes deserve special attention. If a friendly cat hides, a tidy cat misses the box, an eager eater refuses food, or a playful cat becomes withdrawn, do not assume it is just attitude. Cats are famous for hiding discomfort. A veterinary exam can catch dental pain, urinary problems, arthritis, digestive trouble, thyroid disease, parasites, and other issues that look like behavior from the outside.</p>
<p>For persistent behavior concerns, a credentialed cat behavior consultant can be worth the investment, especially when there is fighting, fear, house soiling, or a new baby or pet in the home. The best plans are usually boring in the best way: clear, repeatable, and gentle enough that every adult in the house can follow them.</p>
<h2>A realistic owner plan</h2>
<p>For the next seven days, choose one thing to observe, one thing to improve, and one thing to leave alone. Observation keeps you from guessing. Improvement gives your cat a better option. Leaving something alone prevents you from changing so many variables that you cannot tell what helped. If you are working on $($Article.Title.ToLower()), that steady approach will usually teach you more than a dramatic reset.</p>
<p>It also helps to connect this topic to nearby care questions. Readers often find useful next steps in $Links. Cat care is rarely a single isolated answer. Feeding affects energy, energy affects behavior, behavior affects sleep, and sleep affects everyone in the home.</p>
<h2>FAQ</h2>
<h3>How long should I try a change before deciding it failed?</h3>
<p>For non-urgent behavior or routine changes, give a small adjustment at least one to two weeks unless your cat becomes more stressed. Food changes, introductions, and litter box fixes may need longer, but health concerns should be checked promptly.</p>
<h3>Should I correct my cat when they do something I dislike?</h3>
<p>Interrupt gently when needed for safety, then redirect to a better option. Cats learn more reliably from an appealing alternative than from scolding. Make the right choice easy, nearby, and rewarding.</p>
<h3>What is the first thing I should rule out?</h3>
<p>Rule out pain, illness, and resource problems. A clean bill of health, enough litter boxes, reliable food and water, and safe resting places make every other solution more likely to work.</p>
<h2>The bottom line</h2>
<p>$($Article.Title) has a better answer when you treat your cat like a small, sensitive roommate with instincts that still matter. Watch the pattern, make the home easier to navigate, reward the behavior you want, and involve your veterinarian when a change is sudden, intense, or tied to eating, drinking, litter box habits, pain, or energy. That is the kind of advice that holds up in real homes.</p>
"@
}

function New-Layout($Title, $Description, $Body, $Canonical, $PageType="website", $Image=$Images["Cat Care"], $ExtraHead="") {
  $NavCats = ($Categories | ForEach-Object { '<a href="/categories/' + (Slugify $_.Name) + '/">' + $_.Name + '</a>' }) -join "`n"
@"
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>$Title</title>
  <meta name="description" content="$Description">
  <link rel="canonical" href="$Canonical">
  <meta name="robots" content="index, follow">
  <meta property="og:type" content="$PageType">
  <meta property="og:site_name" content="$SiteName">
  <meta property="og:title" content="$Title">
  <meta property="og:description" content="$Description">
  <meta property="og:url" content="$Canonical">
  <meta property="og:image" content="$Image">
  <meta name="twitter:card" content="summary_large_image">
  <meta name="twitter:title" content="$Title">
  <meta name="twitter:description" content="$Description">
  <meta name="twitter:image" content="$Image">
  <link rel="preconnect" href="https://images.unsplash.com">
  <link rel="stylesheet" href="/assets/styles.css">
  <script defer src="/assets/search-index.js"></script>
  <script defer src="/assets/main.js"></script>
  $ExtraHead
</head>
<body>
  <a class="skip-link" href="#main">Skip to content</a>
  <header class="site-header">
    <div class="topbar">
      <a class="brand" href="/" aria-label="$SiteName home"><span class="brand-mark">PH</span><span>$SiteName</span></a>
      <button class="nav-toggle" type="button" aria-expanded="false" aria-controls="site-nav">Menu</button>
      <nav id="site-nav" class="site-nav" aria-label="Primary navigation"><a href="/about/">About</a><a href="/contact/">Contact</a><a href="/sitemap/">Sitemap</a></nav>
      <button id="theme-toggle" class="icon-button" type="button" aria-label="Toggle dark mode">Dark</button>
    </div>
    <div class="category-strip" aria-label="Cat topics">$NavCats</div>
  </header>
  <main id="main">$Body</main>
  <footer class="site-footer">
    <div><strong>$SiteName</strong><p>Practical cat care for real homes, written for readers first and search engines second.</p></div>
    <form class="newsletter" data-newsletter><label for="footer-email">Join our monthly cat care letter</label><div><input id="footer-email" name="email" type="email" placeholder="you@example.com" required><button type="submit">Subscribe</button></div><p class="form-message" role="status"></p></form>
    <nav aria-label="Footer links"><a href="/privacy-policy/">Privacy Policy</a><a href="/terms-of-service/">Terms</a><a href="/disclaimer/">Disclaimer</a></nav>
  </footer>
  <div class="cookie-banner" data-cookie-banner><p>We use cookies for basic site preferences and privacy-friendly analytics planning. You can accept or keep browsing with essential cookies only.</p><button type="button" data-cookie-accept>Accept</button></div>
</body>
</html>
"@
}

function AdSlot($Label="Advertisement") { return '<aside class="ad-slot" aria-label="' + $Label + '"><span>' + $Label + '</span></aside>' }

function Card($Article) {
@"
<article class="post-card"><a href="/articles/$($Article.Slug)/"><img src="$($Article.Image)" alt="" loading="lazy" width="420" height="260"></a><div><a class="eyebrow" href="/categories/$(Slugify $Article.Category)/">$($Article.Category)</a><h3><a href="/articles/$($Article.Slug)/">$($Article.Title)</a></h3><p>$($Article.Description)</p><span>$($Article.ReadingTime) min read</span></div></article>
"@
}

$Specs = Get-ArticleSpecs
$Authors = @("Mara Ellis","Jordan Reed","Tessa Cole","Ben Harper")
$Articles = @()
$Index = 0
foreach ($Spec in $Specs) {
  $Articles += [pscustomobject]@{
    Title=$Spec.Title; Category=$Spec.Category; Slug=$Spec.Slug; Description=$Spec.Description; Keywords=$Spec.Keywords
    Author=$Authors[$Index % 4]; Date=("2026-05-{0:d2}" -f (($Index % 28) + 1)); Updated=$Today
    Image=$Images[$Spec.Category]; RelatedCategories=(RelatedCategories $Spec.Category); Body=""; ReadingTime=0
  }
  $Index++
}
foreach ($Article in $Articles) {
  $Article.Body = New-ArticleBody $Article $Articles
  $Article.ReadingTime = [Math]::Max(4, [Math]::Ceiling((WordCount $Article.Body) / 220))
}

$Css = @'
:root{color-scheme:light;--bg:#fbfaf7;--panel:#fff;--text:#1f2520;--muted:#667067;--line:#ded8ce;--brand:#2f6f58;--brand-2:#b24c3d;--accent:#e7b84d;--shadow:0 14px 36px rgba(35,42,38,.12);font-family:Inter,ui-sans-serif,system-ui,-apple-system,BlinkMacSystemFont,"Segoe UI",sans-serif}body.dark{color-scheme:dark;--bg:#101412;--panel:#171d1a;--text:#edf1ed;--muted:#aeb8af;--line:#334039;--brand:#78c6a3;--brand-2:#f08b74;--accent:#f1c963;--shadow:0 16px 36px rgba(0,0,0,.3)}*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--text);line-height:1.65}a{color:inherit}img{max-width:100%;height:auto;display:block}button,input,textarea{font:inherit}.skip-link{position:absolute;left:-999px}.skip-link:focus{left:1rem;top:1rem;background:var(--panel);padding:.7rem;z-index:10}.site-header{position:sticky;top:0;background:color-mix(in srgb,var(--bg) 92%,transparent);backdrop-filter:blur(12px);border-bottom:1px solid var(--line);z-index:5}.topbar{display:flex;align-items:center;gap:1rem;max-width:1180px;margin:auto;padding:.8rem 1rem}.brand{display:flex;align-items:center;gap:.65rem;text-decoration:none;font-weight:800}.brand-mark{display:grid;place-items:center;width:2.4rem;height:2.4rem;border-radius:50%;background:var(--brand);color:#fff;font-size:.86rem}.site-nav{margin-left:auto;display:flex;gap:1rem}.site-nav a,.category-strip a{text-decoration:none;color:var(--muted);font-weight:650}.site-nav a:hover,.category-strip a:hover{color:var(--brand)}.category-strip{display:flex;gap:1rem;overflow:auto;max-width:1180px;margin:auto;padding:.45rem 1rem .75rem}.icon-button,.nav-toggle,button{border:1px solid var(--line);background:var(--panel);color:var(--text);border-radius:6px;padding:.62rem .85rem;cursor:pointer}.nav-toggle{display:none}.hero{display:grid;grid-template-columns:minmax(0,1.05fr) minmax(320px,.95fr);gap:2rem;align-items:center;max-width:1180px;margin:auto;padding:3rem 1rem 1.5rem}.hero h1{font-size:clamp(2.5rem,6vw,5.5rem);line-height:.98;margin:.3rem 0 1rem;letter-spacing:0}.hero p{font-size:1.1rem;color:var(--muted);max-width:62ch}.hero img{border-radius:8px;aspect-ratio:1.32/1;object-fit:cover;box-shadow:var(--shadow)}.eyebrow{color:var(--brand-2);font-weight:800;text-transform:uppercase;font-size:.78rem;letter-spacing:.08em;text-decoration:none}.search-box label{font-weight:750}.search-box div:first-of-type,.newsletter div{display:flex;gap:.5rem;margin-top:.45rem}.search-box input,.newsletter input,.contact-form input,.contact-form textarea{width:100%;border:1px solid var(--line);background:var(--panel);color:var(--text);border-radius:6px;padding:.8rem}.search-results{position:absolute;background:var(--panel);border:1px solid var(--line);border-radius:8px;box-shadow:var(--shadow);margin-top:.5rem;max-width:620px;overflow:hidden}.search-results a{display:block;padding:.75rem 1rem;text-decoration:none;border-bottom:1px solid var(--line)}.section{max-width:1180px;margin:auto;padding:2rem 1rem}.section-heading{display:flex;justify-content:space-between;gap:1rem;align-items:end;margin-bottom:1rem}.section-heading h1,.section-heading h2{margin:0;font-size:clamp(1.7rem,3vw,2.5rem);line-height:1.1}.post-grid{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:1rem}.post-card{background:var(--panel);border:1px solid var(--line);border-radius:8px;overflow:hidden}.post-card img{aspect-ratio:1.6/1;object-fit:cover;width:100%}.post-card div{padding:1rem}.post-card h3{line-height:1.2;margin:.35rem 0}.post-card h3 a{text-decoration:none}.post-card p{color:var(--muted);margin:.4rem 0}.post-card span{font-size:.9rem;color:var(--muted)}.topic-grid{display:grid;grid-template-columns:repeat(5,minmax(0,1fr));gap:.75rem}.topic-grid a{display:block;background:var(--panel);border:1px solid var(--line);border-radius:8px;padding:1rem;text-decoration:none}.topic-grid span{display:block;color:var(--muted);font-size:.92rem;margin-top:.35rem}.trust-band{background:var(--panel);border-top:1px solid var(--line);border-bottom:1px solid var(--line);max-width:none;padding-inline:max(1rem,calc((100vw - 1180px)/2))}.ad-slot{max-width:970px;min-height:90px;margin:1.5rem auto;padding:1rem;border:1px dashed var(--line);display:grid;place-items:center;color:var(--muted);background:color-mix(in srgb,var(--panel) 72%,var(--bg));border-radius:6px}.breadcrumbs{max-width:1180px;margin:1rem auto 0;padding:0 1rem;color:var(--muted);display:flex;gap:.5rem;flex-wrap:wrap;font-size:.92rem}.breadcrumbs a{color:var(--brand);text-decoration:none}.article{max-width:1120px;margin:auto;padding:0 1rem 3rem}.article-header{max-width:820px;margin:2rem auto;text-align:center}.article-header h1{font-size:clamp(2.2rem,5vw,4.5rem);line-height:1.02;margin:.4rem 0}.article-header p{font-size:1.15rem;color:var(--muted)}.byline{color:var(--muted);font-size:.95rem}.article-image{border-radius:8px;aspect-ratio:1.78/1;object-fit:cover;width:100%;box-shadow:var(--shadow)}.article-body{max-width:760px;margin:2rem auto;font-size:1.08rem}.article-body h2{font-size:1.75rem;line-height:1.18;margin-top:2.2rem}.article-body h3{font-size:1.2rem;margin-top:1.4rem}.article-body p{margin:1rem 0}.note{border-left:4px solid var(--accent);background:var(--panel);padding:1rem;border-radius:0 8px 8px 0}.related{margin-top:2rem}.pagination{display:flex;gap:.5rem;justify-content:center;margin-top:1.5rem}.pagination a{display:grid;place-items:center;min-width:2.3rem;height:2.3rem;border:1px solid var(--line);border-radius:6px;text-decoration:none}.pagination .active{background:var(--brand);color:#fff}.page-shell{max-width:820px;margin:auto;padding:1rem 1rem 4rem}.page-shell h1{font-size:clamp(2rem,4vw,3.5rem);line-height:1.08}.contact-form{display:grid;gap:1rem}.contact-form label{display:grid;gap:.35rem;font-weight:700}.sitemap-list{columns:2}.site-footer{display:grid;grid-template-columns:1fr 1.2fr 1fr;gap:1.5rem;max-width:1180px;margin:auto;padding:2rem 1rem;border-top:1px solid var(--line);color:var(--muted)}.site-footer a{display:block;color:var(--muted);margin:.25rem 0}.site-footer strong{color:var(--text)}.form-message{font-size:.9rem}.cookie-banner{position:fixed;left:1rem;right:1rem;bottom:1rem;display:none;align-items:center;gap:1rem;background:var(--panel);border:1px solid var(--line);box-shadow:var(--shadow);border-radius:8px;padding:1rem;z-index:20}.cookie-banner.show{display:flex}.cookie-banner p{margin:0;flex:1}@media (max-width:900px){.nav-toggle{display:block;margin-left:auto}.site-nav{display:none;position:absolute;right:1rem;top:4.2rem;background:var(--panel);border:1px solid var(--line);border-radius:8px;padding:1rem;box-shadow:var(--shadow)}.site-nav.open{display:grid}.hero{grid-template-columns:1fr;padding-top:2rem}.hero h1{font-size:3rem}.post-grid{grid-template-columns:repeat(2,minmax(0,1fr))}.topic-grid{grid-template-columns:repeat(2,minmax(0,1fr))}.site-footer{grid-template-columns:1fr}.section-heading{align-items:start;flex-direction:column}.sitemap-list{columns:1}}@media (max-width:560px){.topbar{gap:.5rem}.brand span:last-child{font-size:.95rem}.icon-button,.nav-toggle{padding:.5rem}.post-grid{grid-template-columns:1fr}.search-box div:first-of-type,.newsletter div,.cookie-banner{display:grid}.hero{padding-inline:1rem}.article{padding-inline:.85rem}.article-body{font-size:1rem}.category-strip{font-size:.92rem}.topic-grid{grid-template-columns:1fr}}
'@
$Js = @'
const root=document.body;const savedTheme=localStorage.getItem("theme");if(savedTheme==="dark")root.classList.add("dark");document.getElementById("theme-toggle")?.addEventListener("click",()=>{root.classList.toggle("dark");localStorage.setItem("theme",root.classList.contains("dark")?"dark":"light")});document.querySelector(".nav-toggle")?.addEventListener("click",e=>{const nav=document.getElementById("site-nav");const open=!nav.classList.contains("open");nav.classList.toggle("open",open);e.currentTarget.setAttribute("aria-expanded",String(open))});const banner=document.querySelector("[data-cookie-banner]");if(banner&&!localStorage.getItem("cookies-ok"))banner.classList.add("show");document.querySelector("[data-cookie-accept]")?.addEventListener("click",()=>{localStorage.setItem("cookies-ok","1");banner?.classList.remove("show")});document.querySelectorAll("[data-newsletter]").forEach(form=>form.addEventListener("submit",e=>{e.preventDefault();form.querySelector(".form-message").textContent="Thanks. You are on the list for the next monthly note."}));document.querySelectorAll(".contact-form").forEach(form=>form.addEventListener("submit",e=>{e.preventDefault();alert("Thanks for reaching out. This demo form is ready to connect to your mail provider.")}));function wireSearch(form){const input=form.querySelector("input[type='search']");const box=form.querySelector("[data-search-results]");if(!input||!box||!window.SEARCH_INDEX)return;function render(){const q=input.value.trim().toLowerCase();box.innerHTML="";if(q.length<2)return;const results=window.SEARCH_INDEX.filter(item=>(item.title+" "+item.description+" "+item.category+" "+item.keywords).toLowerCase().includes(q)).slice(0,6);box.innerHTML=results.map(r=>`<a href="${r.url}"><strong>${r.title}</strong><br><span>${r.category}</span></a>`).join("")||'<a href="/sitemap/">No exact match. Browse the sitemap.</a>'}input.addEventListener("input",render);form.addEventListener("submit",e=>{e.preventDefault();render()})}document.querySelectorAll("[data-search-form]").forEach(wireSearch);
'@
Write-File "assets/styles.css" $Css
Write-File "assets/main.js" $Js
$SearchJson = $Articles | ForEach-Object { [pscustomobject]@{ title=$_.Title; description=$_.Description; category=$_.Category; keywords=($_.Keywords -join ", "); url="/articles/$($_.Slug)/" } } | ConvertTo-Json -Depth 4
Write-File "assets/search-index.js" ("window.SEARCH_INDEX=" + $SearchJson + ";")

function RenderListing($Items, $Page=1, $Category=$null) {
  $Selected = if ($Category) { @($Items | Where-Object { $_.Category -eq $Category }) } else { @($Items) }
  $Start = ($Page - 1) * $PerPage
  $PageItems = @($Selected | Select-Object -Skip $Start -First $PerPage)
  $Title = if ($Category) { $Category } else { "All Articles" }
  $Cards = ($PageItems | ForEach-Object { Card $_ }) -join ""
  $TotalPages = [Math]::Ceiling($Selected.Count / $PerPage)
  $Pagination = ""
  if ($TotalPages -gt 1) {
    $Links = for ($p=1; $p -le $TotalPages; $p++) {
      $Href = if ($Category) { if ($p -eq 1) { "/categories/$(Slugify $Category)/" } else { "/categories/$(Slugify $Category)/page/$p/" } } else { if ($p -eq 1) { "/" } else { "/page/$p/" } }
      '<a class="' + ($(if ($p -eq $Page) { "active" } else { "" })) + '" href="' + $Href + '">' + $p + '</a>'
    }
    $Pagination = '<nav class="pagination" aria-label="Pagination">' + ($Links -join "") + '</nav>'
  }
  return '<nav class="breadcrumbs" aria-label="Breadcrumb"><a href="/">Home</a><span>/</span><span>' + $Title + '</span></nav><section class="section"><div class="section-heading"><h1>' + $Title + '</h1><p>' + $Selected.Count + ' carefully written guides</p></div><div class="post-grid">' + $Cards + '</div>' + $Pagination + '</section>'
}

$LatestCards = ($Articles | Select-Object -First 6 | ForEach-Object { Card $_ }) -join ""
$TopicCards = ($Categories | ForEach-Object { '<a href="/categories/' + (Slugify $_.Name) + '/"><strong>' + $_.Name + '</strong><span>' + $_.Desc + '</span></a>' }) -join ""
$HomeBody = @"
<section class="hero"><div class="hero-copy"><p class="eyebrow">Cat care for real American homes</p><h1>Purrfect Home Journal</h1><p>Plainspoken guidance for feeding, behavior, health routines, kittens, senior cats, and the odd comedy of sharing your home with a small opinionated roommate.</p><form class="search-box" role="search" data-search-form><label for="site-search">Search cat care articles</label><div><input id="site-search" type="search" placeholder="Try litter box, kitten food, shy cat..." autocomplete="off"><button type="submit">Search</button></div><div class="search-results" data-search-results></div></form></div><img src="$($Images["Indoor Cats"])" alt="A relaxed tabby cat resting at home" width="900" height="620" fetchpriority="high"></section>
$(AdSlot)
<section class="section"><div class="section-heading"><h2>Latest Cat Articles</h2><a href="/page/2/">More articles</a></div><div class="post-grid">$LatestCards</div></section>
<section class="section topics"><div class="section-heading"><h2>Explore by Category</h2></div><div class="topic-grid">$TopicCards</div></section>
<section class="section trust-band"><h2>Built for careful cat owners</h2><p>Our articles favor observation, gentle routines, and veterinary care when symptoms or sudden changes show up. We do not diagnose pets online, and we do not dress guesses up as certainty.</p></section>
"@
Write-File "index.html" (New-Layout "$SiteName | Cat Care, Behavior, Health, Breeds, and Nutrition" "A practical cat-care publication for U.S. readers with expert-minded articles on behavior, health, breeds, nutrition, kittens, indoor cats, and senior cats." $HomeBody "$SiteUrl/")

$TotalPages = [Math]::Ceiling($Articles.Count / $PerPage)
for ($p=2; $p -le $TotalPages; $p++) {
  Write-File "page/$p/index.html" (New-Layout "Cat Articles Page $p | $SiteName" "Browse more practical cat-care articles from Purrfect Home Journal." (RenderListing $Articles $p) "$SiteUrl/page/$p/")
}
foreach ($Cat in $Categories) {
  Write-File "categories/$(Slugify $Cat.Name)/index.html" (New-Layout "$($Cat.Name) Articles | $SiteName" $Cat.Desc (RenderListing $Articles 1 $Cat.Name) "$SiteUrl/categories/$(Slugify $Cat.Name)/")
}
foreach ($Article in $Articles) {
  $RelatedCards = ($Articles | Where-Object { $_.Slug -ne $Article.Slug -and (($_.Category -eq $Article.Category) -or ($Article.RelatedCategories -contains $_.Category)) } | Select-Object -First 3 | ForEach-Object { Card $_ }) -join ""
  $Schema = @{ "@context"="https://schema.org"; "@type"="Article"; headline=$Article.Title; description=$Article.Description; image=$Article.Image; datePublished=$Article.Date; dateModified=$Article.Updated; author=@{ "@type"="Person"; name=$Article.Author }; publisher=@{ "@type"="Organization"; name=$SiteName }; mainEntityOfPage="$SiteUrl/articles/$($Article.Slug)/" } | ConvertTo-Json -Depth 5 -Compress
  $ArticleBody = '<article class="article"><nav class="breadcrumbs" aria-label="Breadcrumb"><a href="/">Home</a><span>/</span><a href="/categories/' + (Slugify $Article.Category) + '/">' + $Article.Category + '</a><span>/</span><span>' + $Article.Title + '</span></nav><header class="article-header"><p class="eyebrow">' + $Article.Category + '</p><h1>' + $Article.Title + '</h1><p>' + $Article.Description + '</p><div class="byline">By ' + $Article.Author + ' | Published ' + $Article.Date + ' | Updated ' + $Article.Updated + ' | ' + $Article.ReadingTime + ' min read</div></header><img class="article-image" src="' + $Article.Image + '" alt="" width="1100" height="620" loading="eager">' + (AdSlot "Advertisement after introduction") + '<div class="article-body">' + $Article.Body + '</div>' + (AdSlot) + '<section class="related"><h2>Related Posts</h2><div class="post-grid">' + $RelatedCards + '</div></section></article>'
  Write-File "articles/$($Article.Slug)/index.html" (New-Layout "$($Article.Title) | $SiteName" $Article.Description $ArticleBody "$SiteUrl/articles/$($Article.Slug)/" "article" $Article.Image ('<script type="application/ld+json">' + $Schema + '</script>'))
}

$StaticPages = @(
  @{Slug="about";Title="About Purrfect Home Journal";Desc="Meet the cat owners and editors behind Purrfect Home Journal.";Content="<h1>About Purrfect Home Journal</h1><p>We are a small cat-focused publication built around the kind of questions that come up in real homes: why the litter box suddenly matters, how to help a shy rescue cat, what to feed an indoor cat, and when a small change deserves a veterinarian's attention.</p><p>Our editorial approach is simple: observe first, write plainly, avoid scare tactics, and remind readers that online articles cannot examine a pet. We write for cat owners across the United States who want useful routines, kinder behavior plans, and enough context to ask better questions at the vet clinic.</p>"},
  @{Slug="contact";Title="Contact";Desc="Contact the editors of Purrfect Home Journal.";Content='<h1>Contact</h1><p>Have a question, correction, or story idea? Send a note to <a href="mailto:hello@purrfecthomejournal.com">hello@purrfecthomejournal.com</a>.</p><form class="contact-form"><label>Name<input type="text" required></label><label>Email<input type="email" required></label><label>Message<textarea rows="6" required></textarea></label><button type="submit">Send Message</button></form>'},
  @{Slug="privacy-policy";Title="Privacy Policy";Desc="How Purrfect Home Journal handles privacy, cookies, analytics, advertising, and email subscriptions.";Content="<h1>Privacy Policy</h1><p>We collect only the information needed to run this website, respond to messages, measure general site performance, and manage newsletter subscriptions. If advertising is enabled, ad partners such as Google AdSense may use cookies or similar technologies according to their own policies.</p><p>We do not sell personal information. Newsletter subscribers can unsubscribe at any time. Contact us at hello@purrfecthomejournal.com for privacy questions.</p>"},
  @{Slug="terms-of-service";Title="Terms of Service";Desc="Terms for using Purrfect Home Journal.";Content="<h1>Terms of Service</h1><p>By using this website, you agree to read our content for general educational purposes only. You may not copy articles, scrape the site, or misuse contact forms. We may update content, policies, and features over time.</p><p>We try to publish accurate, practical information, but we cannot guarantee that every article applies to every cat or household.</p>"},
  @{Slug="disclaimer";Title="Disclaimer";Desc="Educational and veterinary disclaimer for Purrfect Home Journal.";Content="<h1>Disclaimer</h1><p>Purrfect Home Journal provides general cat-care education. We are not a veterinary clinic, and our articles do not diagnose, treat, or replace professional veterinary advice. If your cat is sick, injured, in pain, not eating, unable to urinate, breathing abnormally, or behaving very differently, contact a veterinarian promptly.</p><p>Some pages may include affiliate links or advertising placements in the future. Editorial decisions are made for readers first.</p>"}
)
$SitemapList = ($Articles | ForEach-Object { '<li><a href="/articles/' + $_.Slug + '/">' + $_.Title + '</a></li>' }) -join ""
$StaticPages += @{Slug="sitemap";Title="HTML Sitemap";Desc="Browse every page and article on Purrfect Home Journal.";Content='<h1>HTML Sitemap</h1><h2>Articles</h2><ul class="sitemap-list">' + $SitemapList + '</ul>'}
foreach ($Page in $StaticPages) {
  $Body = '<section class="page-shell"><nav class="breadcrumbs" aria-label="Breadcrumb"><a href="/">Home</a><span>/</span><span>' + $Page.Title + '</span></nav>' + $Page.Content + '</section>'
  Write-File "$($Page.Slug)/index.html" (New-Layout "$($Page.Title) | $SiteName" $Page.Desc $Body "$SiteUrl/$($Page.Slug)/")
}

$Urls = @("/", "/about/", "/contact/", "/privacy-policy/", "/terms-of-service/", "/disclaimer/", "/sitemap/")
$Urls += $Categories | ForEach-Object { "/categories/$(Slugify $_.Name)/" }
$Urls += $Articles | ForEach-Object { "/articles/$($_.Slug)/" }
for ($p=2; $p -le $TotalPages; $p++) { $Urls += "/page/$p/" }
$Xml = @('<?xml version="1.0" encoding="UTF-8"?>','<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">')
foreach ($Url in $Urls) { $Xml += "  <url><loc>$SiteUrl$Url</loc><lastmod>$Today</lastmod><changefreq>weekly</changefreq><priority>0.8</priority></url>" }
$Xml += "</urlset>"
Write-File "sitemap.xml" ($Xml -join "`n")
Write-File "robots.txt" "User-agent: *`nAllow: /`nSitemap: $SiteUrl/sitemap.xml`n"

$Average = [Math]::Floor((($Articles | ForEach-Object { WordCount $_.Body } | Measure-Object -Average).Average))
Write-Host "Generated $($Articles.Count) articles, $($Categories.Count) categories, and support pages."
Write-Host "Average article body words: $Average"
