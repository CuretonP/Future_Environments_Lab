// =====================================================================
//  Card deck + About/Instructions text, taken from the Figma board
//  'DTNET+ Skelton Card Pack' (sections: Digital Twins Societal Benefits,
//  Digital Twins Societal Harms, DTNET+ About).
//  Card images live in Included Files: datafiles/cards/<key>_front.png
//  (category cover) and <key>_reverse.png (the card's content side).
// =====================================================================

function deck_define() {
    global.deck = [
        { key: "b00", set: "benefit", category: "Health and Personalised Medicine", colour: make_colour_rgb(218, 210, 178),
          title: "Enabling real-time biometric monitoring, predictive diagnostics, and personalised treatment",
          text: "Digital Human Twins are increasingly seen as transformative for healthcare: enabling real-time biometric monitoring, predictive diagnostics, and personalised treatment." },
        { key: "b01", set: "benefit", category: "Health and Personalised Medicine", colour: make_colour_rgb(218, 210, 178),
          title: "Virtual humans in surgery, drug testing, and patient-specific care",
          text: "Innovations such as The Living Heart Project show the potential of virtual humans in surgery, drug testing, and patient-specific care." },
        { key: "b02", set: "benefit", category: "Health and Personalised Medicine", colour: make_colour_rgb(218, 210, 178),
          title: "Remote monitoring and home-based care",
          text: "There's a strong push for remote monitoring and home-based care, which could reduce hospital burdens and improve patient experience." },
        { key: "b03", set: "benefit", category: "Health and Personalised Medicine", colour: make_colour_rgb(218, 210, 178),
          title: "Concerns about ownership, privacy, and informed consent around personal health data",
          text: "Ethical concerns about ownership, privacy, and informed consent around personal health data are rising." },
        { key: "b04", set: "benefit", category: "Infrastructure and Urban Planning", colour: make_colour_rgb(174, 212, 234),
          title: "Reduce costs, downtime, and risks of catastrophic failures",
          text: "Digital twins are enhancing predictive maintenance and infrastructure lifecycle management, helping reduce costs, downtime, and risks of catastrophic failures." },
        { key: "b05", set: "benefit", category: "Infrastructure and Urban Planning", colour: make_colour_rgb(174, 212, 234),
          title: "Scenario testing, modelling, and public engagement",
          text: "Support smart city planning, including scenario testing, resilience modelling, and public engagement." },
        { key: "b06", set: "benefit", category: "Infrastructure and Urban Planning", colour: make_colour_rgb(174, 212, 234),
          title: "Modelling critical aspects of infrastructure",
          text: "Examples include modelling energy systems, active travel networks, and climate-resilient urban design." },
        { key: "b07", set: "benefit", category: "Environment and Sustainability", colour: make_colour_rgb(89, 155, 154),
          title: "Resource-efficient farming",
          text: "There is growing application in climate impact simulation, carbon footprint analysis, and agritech for resource-efficient farming." },
        { key: "b08", set: "benefit", category: "Environment and Sustainability", colour: make_colour_rgb(89, 155, 154),
          title: "Optimisation in production to reduce waste and promoting circular economy",
          text: "Digital twins are used to track and reduce waste in fashion, packaging, and consumer products, promoting circular economy principles." },
        { key: "b09", set: "benefit", category: "Environment and Sustainability", colour: make_colour_rgb(89, 155, 154),
          title: "Controlling the critical areas of ecosystem including biodiversity and heat island.",
          text: "Ecosystem modelling, including heat islands and biodiversity, is enabling more sustainable land use and conservation strategies." },
        { key: "b10", set: "benefit", category: "Governance and Decision-Making", colour: make_colour_rgb(164, 230, 192),
          title: "Data-driven governance",
          text: "Digital twins are empowering data-driven governance, including regulatory sandbox testing, scenario analysis, and transparent policy-making." },
        { key: "b11", set: "benefit", category: "Governance and Decision-Making", colour: make_colour_rgb(164, 230, 192),
          title: "Precision governance",
          text: "There's a trend toward \"precision governance\"—using real-time data to simulate tax systems, resource allocation, and public service delivery." },
        { key: "b12", set: "benefit", category: "Governance and Decision-Making", colour: make_colour_rgb(164, 230, 192),
          title: "Democratic engagement and community co-design",
          text: "The technology promotes improved democratic engagement and community co-design through visualisation and simulation tools." },
        { key: "b13", set: "benefit", category: "Culture, Heritage, and Social Impact", colour: make_colour_rgb(160, 224, 219),
          title: "Cultural heritage preservation",
          text: "Digital twins are being used for cultural heritage preservation, urban history mapping, and virtual representation in planning." },
        { key: "b14", set: "benefit", category: "Culture, Heritage, and Social Impact", colour: make_colour_rgb(160, 224, 219),
          title: "Enhancing cultural understanding through data",
          text: "There's an opportunity to enhance cultural understanding through data, but also risk of reinforcing biases if not managed carefully." },
        { key: "b15", set: "benefit", category: "Education and Workforce Development", colour: make_colour_rgb(208, 211, 203),
          title: "Experiential learning",
          text: "Digital twins are emerging as powerful tools for experiential learning, especially in STEM and engineering education." },
        { key: "b16", set: "benefit", category: "Education and Workforce Development", colour: make_colour_rgb(208, 211, 203),
          title: "Skills forecasting, workforce planning, and equitable access to training",
          text: "They support skills forecasting, workforce planning, and equitable access to training, aligning with emerging job markets." },
        { key: "b17", set: "benefit", category: "Education and Workforce Development", colour: make_colour_rgb(208, 211, 203),
          title: "Real-time facility monitoring and global collaboration platforms",
          text: "Use in academia includes real-time facility monitoring and global collaboration platforms." },
        { key: "h18", set: "harm", category: "Data Ownership, Privacy, and Consent", colour: make_colour_rgb(208, 217, 160),
          title: "Data ownership and controlling",
          text: "Persistent ethical concerns about who owns and controls the data, especially sensitive health and mental health data." },
        { key: "h19", set: "harm", category: "Data Ownership, Privacy, and Consent", colour: make_colour_rgb(208, 217, 160),
          title: "Fears of unauthorized data access, surveillance, and data exploitation",
          text: "Fears of unauthorized data access, surveillance, and data exploitation, particularly in healthcare, smart cities, and infrastructure." },
        { key: "h20", set: "harm", category: "Data Ownership, Privacy, and Consent", colour: make_colour_rgb(208, 217, 160),
          title: "Lack of clear governance frameworks for informed consent, data transparency, and public accountability",
          text: "Lack of clear governance frameworks for ensuring informed consent, data transparency, and public accountability." },
        { key: "h21", set: "harm", category: "Bias, Discrimination, and Exclusion", colour: make_colour_rgb(169, 171, 201),
          title: "Algorithmic bias and unrepresentative data",
          text: "Algorithmic bias and unrepresentative data are seen as major risks—especially for marginalised communities and low-income regions." },
        { key: "h22", set: "harm", category: "Bias, Discrimination, and Exclusion", colour: make_colour_rgb(169, 171, 201),
          title: "Inequalities",
          text: "Worries about data-driven decisions that reinforce existing inequalities, e.g. prioritising city centres over smaller or vulnerable communities." },
        { key: "h23", set: "harm", category: "Bias, Discrimination, and Exclusion", colour: make_colour_rgb(169, 171, 201),
          title: "Digital divide",
          text: "Concerns that DTs may exclude groups based on economic, geographic, or cultural factors (digital divide)." },
        { key: "h24", set: "harm", category: "Cost and Economic Inequality", colour: make_colour_rgb(194, 205, 191),
          title: "High development and maintenance costs",
          text: "High development and maintenance costs of DTs raise questions about who pays and who benefits." },
        { key: "h25", set: "harm", category: "Cost and Economic Inequality", colour: make_colour_rgb(194, 205, 191),
          title: "Fear that DTs will be dominated by large tech firms",
          text: "Fear that DTs will be dominated by large tech firms or governments, disempowering local users, such as small-scale farmers or NHS practitioners." },
        { key: "h26", set: "harm", category: "Cost and Economic Inequality", colour: make_colour_rgb(194, 205, 191),
          title: "Risk that public funding may prioritise high-tech solutions",
          text: "Risk that public funding may prioritise high-tech solutions over pressing social or sustainability needs." },
        { key: "h27", set: "harm", category: "Ethics, Trust, and Public Acceptance", colour: make_colour_rgb(203, 186, 202),
          title: "Low trust in DT systems",
          text: "Low trust in DT systems, especially where they replace human judgment or centralise decision-making." },
        { key: "h28", set: "harm", category: "Ethics, Trust, and Public Acceptance", colour: make_colour_rgb(203, 186, 202),
          title: "Resistance to adoption",
          text: "Resistance to adoption due to lack of digital literacy, public engagement, and concerns about technocratic control." },
        { key: "h29", set: "harm", category: "Ethics, Trust, and Public Acceptance", colour: make_colour_rgb(203, 186, 202),
          title: "Inclusive governance",
          text: "Calls for inclusive governance that reflects the needs and voices of communities, not just institutions." },
        { key: "h30", set: "harm", category: "Energy, Infrastructure, and Sustainability", colour: make_colour_rgb(218, 184, 154),
          title: "Recourses and sustainability concerns",
          text: "DT systems require large-scale computing resources, raising issues of carbon footprint, e-waste, and climate responsibility." },
        { key: "h31", set: "harm", category: "Energy, Infrastructure, and Sustainability", colour: make_colour_rgb(218, 184, 154),
          title: "Lack of interoperability and outdated infrastructure",
          text: "Lack of interoperability and outdated infrastructure (e.g., in healthcare) makes DT integration complex and risky." },
        { key: "h32", set: "harm", category: "Energy, Infrastructure, and Sustainability", colour: make_colour_rgb(218, 184, 154),
          title: "Sustainability concerns",
          text: "Concern that sustainability benefits are overstated if environmental costs are not accounted for." },
        { key: "h33", set: "harm", category: "Governance, Regulation, and Accountability", colour: make_colour_rgb(152, 173, 201),
          title: "Lack of international standards, regulations, and ethical frameworks",
          text: "Lack of international standards, regulations, and ethical frameworks for DT development and deployment." },
        { key: "h34", set: "harm", category: "Governance, Regulation, and Accountability", colour: make_colour_rgb(152, 173, 201),
          title: "DTs may outpace legislation",
          text: "Worries about data-driven decisions that reinforce existing inequalities, e.g. prioritising city centres over smaller or vulnerable communities." },
        { key: "h35", set: "harm", category: "Governance, Regulation, and Accountability", colour: make_colour_rgb(152, 173, 201),
          title: "Need for public oversight",
          text: "Need for public oversight, independent audits, and possibly a DT regulator to ensure safety and fairness." },
        { key: "h36", set: "harm", category: "Digital Divides and Disempowerment", colour: make_colour_rgb(173, 206, 183),
          title: "DTs risk creating two-tier systems",
          text: "DTs risk creating two-tier systems—those with access to real-time data and modelling, and those left out." },
        { key: "h37", set: "harm", category: "Digital Divides and Disempowerment", colour: make_colour_rgb(173, 206, 183),
          title: "Concerns about \"data rentiership\"",
          text: "Concerns about \"data rentiership\", where access to key societal information is centralised by private actors." },
        { key: "h38", set: "harm", category: "Digital Divides and Disempowerment", colour: make_colour_rgb(173, 206, 183),
          title: "Fear that DTs reinforce power asymmetries",
          text: "Fear that DTs reinforce power asymmetries, marginalising those who don’t have a say in their design or deployment." },
        { key: "h39", set: "harm", category: "Over-Reliance on Models", colour: make_colour_rgb(233, 217, 224),
          title: "Reduce community participation and override expert or local knowledge",
          text: "Reduce community participation and override expert or local knowledge: Overconfidence in DT models may reduce community participation and override expert or local knowledge." },
        { key: "h40", set: "harm", category: "Over-Reliance on Models", colour: make_colour_rgb(233, 217, 224),
          title: "Poor at disruptive or transformative change",
          text: "DTs are good at incremental improvement, but poor at disruptive or transformative change, which is often needed for sustainability transitions." },
        { key: "h41", set: "harm", category: "Over-Reliance on Models", colour: make_colour_rgb(233, 217, 224),
          title: "Unclarity on where and when DTs are appropriate",
          text: "Questions raised around when and where DTs are appropriate, and whether they risk oversimplifying complex social systems." }
    ];

    global.card_map = {};
    global.n_benefit = 0;
    global.n_harm = 0;
    for (var i = 0; i < array_length(global.deck); i++) {
        var _c = global.deck[i];
        _c.spr_front = -1;
        _c.spr_reverse = -1;
        global.card_map[$ _c.key] = _c;
        if (_c.set == "benefit") global.n_benefit++; else global.n_harm++;
    }
}

function deck_load_sprites() {
    var _dir = working_directory + "cards/";
    for (var i = 0; i < array_length(global.deck); i++) {
        var _c = global.deck[i];
        _c.spr_front = sprite_add(_dir + _c.key + "_front.png", 1, false, false, 0, 0);
        _c.spr_reverse  = sprite_add(_dir + _c.key + "_reverse.png", 1, false, false, 0, 0);
    }
}

function deck_free_sprites() {
    for (var i = 0; i < array_length(global.deck); i++) {
        var _c = global.deck[i];
        if (sprite_exists(_c.spr_front)) sprite_delete(_c.spr_front);
        if (sprite_exists(_c.spr_reverse)) sprite_delete(_c.spr_reverse);
    }
}

/// The "DTNET+ About" section of the Figma board, used as the main menu
function about_define() {
    global.about_pages = [
        {
            tab: "About", img: 0, title: "About", art: 0, cats: "", link: "", after: "",
            body: "Mission: to build a UK-wide community that will transform the UK’s national capability in digital twinning.\n\nOur objectives are to:\n1.  facilitate knowledge exchange & cross-disciplinary collaborations\n2.  accelerate the development of underpinning research\n3.  articulate the challenges & future roadmap via thought leadership activities\n4.  facilitate explorative pilot research projects & feasibility studies\n5.  support outreach, skills development & sustainability"
        },
        {
            tab: "Team", img: 1, title: "About", art: 0, cats: "", after: "", link: "https://www.dtnetplus.ac.uk/",
            body: "This DTNET+ project is run by the Societal Impacts of Digital Twins special interest group (SIG) lead and members.\n\n•  Jennifer Schooling (Lead)\n•  Negar Ahmadpoor\n•  Paul Cureton\n•  Chris Burr\n\nContribute to the next generation of digital twins:"
        },
        {
            tab: "Instructions 1", img: 2, title: "Instructions 1", art: 0, cats: "", link: "", after: "",
            body: "Digital twins and related solutions are becoming pervasive tools in many aspects of modern life, from urban planning to healthcare to heritage and nature conservation. But what implications does this have for the way society functions, how decisions are made and how we are governed? Who should have a say in designing these tools, and how should they be engaged?\n\nPlease use this skeleton card pack to facilitate discussions and utilise the prompts to structure dialogue and help shape the future of digital twins."
        },
        {
            tab: "Instructions 2", img: 3, title: "Instructions 2", art: 1, cats: "benefit", link: "",
            body: "The skeleton cards for the societal benefits of digital twins are structured in the following categories:",
            after: "Please use the gameboard to ‘play’ each card and map and discuss benefits and harms."
        },
        {
            tab: "Instructions 3", img: 4, title: "Instructions 3", art: 2, cats: "harm", link: "",
            body: "The skeleton cards for the societal harms of digital twins are structured in the following categories:",
            after: "Please use the gameboard to ‘play’ each card and map harms."
        },
        {
            tab: "How to play", img: -1, title: "How to play", art: 2, cats: "", link: "", after: "",
            body: "1.  Start a session and add your Project and Iteration on the gameboard.\n2.  Drag cards onto the board, or draw a random card.\n3.  Sort them into Need, Want or Nice to Have, Irrelevant, or the Discussion Space.\n4.  Add post-its and double-click to write on them.\n5.  Mark the Review Decision, Conflict? and Resolution?\n6.  Export your boards as a PDF.\n\nDouble-click a card to see its front and reverse. Press F to flip it, M to mute sounds."
        }
    ];
}
