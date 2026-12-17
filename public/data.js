// Card deck and menu pages, from the Figma "DTNET+ Skelton Card Pack" board.
const DECK = [
 {
  "key": "b00",
  "set": "benefit",
  "category": "Health and Personalised Medicine",
  "colour": "#DAD2B2",
  "title": "Enabling real-time biometric monitoring, predictive diagnostics, and personalised treatment",
  "text": "Digital Human Twins are increasingly seen as transformative for healthcare: enabling real-time biometric monitoring, predictive diagnostics, and personalised treatment."
 },
 {
  "key": "b01",
  "set": "benefit",
  "category": "Health and Personalised Medicine",
  "colour": "#DAD2B2",
  "title": "Virtual humans in surgery, drug testing, and patient-specific care",
  "text": "Innovations such as The Living Heart Project show the potential of virtual humans in surgery, drug testing, and patient-specific care."
 },
 {
  "key": "b02",
  "set": "benefit",
  "category": "Health and Personalised Medicine",
  "colour": "#DAD2B2",
  "title": "Remote monitoring and home-based care",
  "text": "There's a strong push for remote monitoring and home-based care, which could reduce hospital burdens and improve patient experience."
 },
 {
  "key": "b03",
  "set": "benefit",
  "category": "Health and Personalised Medicine",
  "colour": "#DAD2B2",
  "title": "Concerns about ownership, privacy, and informed consent around personal health data",
  "text": "Ethical concerns about ownership, privacy, and informed consent around personal health data are rising."
 },
 {
  "key": "b04",
  "set": "benefit",
  "category": "Infrastructure and Urban Planning",
  "colour": "#AED4EA",
  "title": "Reduce costs, downtime, and risks of catastrophic failures",
  "text": "Digital twins are enhancing predictive maintenance and infrastructure lifecycle management, helping reduce costs, downtime, and risks of catastrophic failures."
 },
 {
  "key": "b05",
  "set": "benefit",
  "category": "Infrastructure and Urban Planning",
  "colour": "#AED4EA",
  "title": "Scenario testing, modelling, and public engagement",
  "text": "Support smart city planning, including scenario testing, resilience modelling, and public engagement."
 },
 {
  "key": "b06",
  "set": "benefit",
  "category": "Infrastructure and Urban Planning",
  "colour": "#AED4EA",
  "title": "Modelling critical aspects of infrastructure",
  "text": "Examples include modelling energy systems, active travel networks, and climate-resilient urban design."
 },
 {
  "key": "b07",
  "set": "benefit",
  "category": "Environment and Sustainability",
  "colour": "#599B9A",
  "title": "Resource-efficient farming",
  "text": "There is growing application in climate impact simulation, carbon footprint analysis, and agritech for resource-efficient farming."
 },
 {
  "key": "b08",
  "set": "benefit",
  "category": "Environment and Sustainability",
  "colour": "#599B9A",
  "title": "Optimisation in production to reduce waste and promoting circular economy",
  "text": "Digital twins are used to track and reduce waste in fashion, packaging, and consumer products, promoting circular economy principles."
 },
 {
  "key": "b09",
  "set": "benefit",
  "category": "Environment and Sustainability",
  "colour": "#599B9A",
  "title": "Controlling the critical areas of ecosystem including biodiversity and heat island.",
  "text": "Ecosystem modelling, including heat islands and biodiversity, is enabling more sustainable land use and conservation strategies."
 },
 {
  "key": "b10",
  "set": "benefit",
  "category": "Governance and Decision-Making",
  "colour": "#A4E6C0",
  "title": "Data-driven governance",
  "text": "Digital twins are empowering data-driven governance, including regulatory sandbox testing, scenario analysis, and transparent policy-making."
 },
 {
  "key": "b11",
  "set": "benefit",
  "category": "Governance and Decision-Making",
  "colour": "#A4E6C0",
  "title": "Precision governance",
  "text": "There's a trend toward \"precision governance\"—using real-time data to simulate tax systems, resource allocation, and public service delivery."
 },
 {
  "key": "b12",
  "set": "benefit",
  "category": "Governance and Decision-Making",
  "colour": "#A4E6C0",
  "title": "Democratic engagement and community co-design",
  "text": "The technology promotes improved democratic engagement and community co-design through visualisation and simulation tools."
 },
 {
  "key": "b13",
  "set": "benefit",
  "category": "Culture, Heritage, and Social Impact",
  "colour": "#A0E0DB",
  "title": "Cultural heritage preservation",
  "text": "Digital twins are being used for cultural heritage preservation, urban history mapping, and virtual representation in planning."
 },
 {
  "key": "b14",
  "set": "benefit",
  "category": "Culture, Heritage, and Social Impact",
  "colour": "#A0E0DB",
  "title": "Enhancing cultural understanding through data",
  "text": "There's an opportunity to enhance cultural understanding through data, but also risk of reinforcing biases if not managed carefully."
 },
 {
  "key": "b15",
  "set": "benefit",
  "category": "Education and Workforce Development",
  "colour": "#D0D3CB",
  "title": "Experiential learning",
  "text": "Digital twins are emerging as powerful tools for experiential learning, especially in STEM and engineering education."
 },
 {
  "key": "b16",
  "set": "benefit",
  "category": "Education and Workforce Development",
  "colour": "#D0D3CB",
  "title": "Skills forecasting, workforce planning, and equitable access to training",
  "text": "They support skills forecasting, workforce planning, and equitable access to training, aligning with emerging job markets."
 },
 {
  "key": "b17",
  "set": "benefit",
  "category": "Education and Workforce Development",
  "colour": "#D0D3CB",
  "title": "Real-time facility monitoring and global collaboration platforms",
  "text": "Use in academia includes real-time facility monitoring and global collaboration platforms."
 },
 {
  "key": "h18",
  "set": "harm",
  "category": "Data Ownership, Privacy, and Consent",
  "colour": "#D0D9A0",
  "title": "Data ownership and controlling",
  "text": "Persistent ethical concerns about who owns and controls the data, especially sensitive health and mental health data."
 },
 {
  "key": "h19",
  "set": "harm",
  "category": "Data Ownership, Privacy, and Consent",
  "colour": "#D0D9A0",
  "title": "Fears of unauthorized data access, surveillance, and data exploitation",
  "text": "Fears of unauthorized data access, surveillance, and data exploitation, particularly in healthcare, smart cities, and infrastructure."
 },
 {
  "key": "h20",
  "set": "harm",
  "category": "Data Ownership, Privacy, and Consent",
  "colour": "#D0D9A0",
  "title": "Lack of clear governance frameworks for informed consent, data transparency, and public accountability",
  "text": "Lack of clear governance frameworks for ensuring informed consent, data transparency, and public accountability."
 },
 {
  "key": "h21",
  "set": "harm",
  "category": "Bias, Discrimination, and Exclusion",
  "colour": "#A9ABC9",
  "title": "Algorithmic bias and unrepresentative data",
  "text": "Algorithmic bias and unrepresentative data are seen as major risks—especially for marginalised communities and low-income regions."
 },
 {
  "key": "h22",
  "set": "harm",
  "category": "Bias, Discrimination, and Exclusion",
  "colour": "#A9ABC9",
  "title": "Inequalities",
  "text": "Worries about data-driven decisions that reinforce existing inequalities, e.g. prioritising city centres over smaller or vulnerable communities."
 },
 {
  "key": "h23",
  "set": "harm",
  "category": "Bias, Discrimination, and Exclusion",
  "colour": "#A9ABC9",
  "title": "Digital divide",
  "text": "Concerns that DTs may exclude groups based on economic, geographic, or cultural factors (digital divide)."
 },
 {
  "key": "h24",
  "set": "harm",
  "category": "Cost and Economic Inequality",
  "colour": "#C2CDBF",
  "title": "High development and maintenance costs",
  "text": "High development and maintenance costs of DTs raise questions about who pays and who benefits."
 },
 {
  "key": "h25",
  "set": "harm",
  "category": "Cost and Economic Inequality",
  "colour": "#C2CDBF",
  "title": "Fear that DTs will be dominated by large tech firms",
  "text": "Fear that DTs will be dominated by large tech firms or governments, disempowering local users, such as small-scale farmers or NHS practitioners."
 },
 {
  "key": "h26",
  "set": "harm",
  "category": "Cost and Economic Inequality",
  "colour": "#C2CDBF",
  "title": "Risk that public funding may prioritise high-tech solutions",
  "text": "Risk that public funding may prioritise high-tech solutions over pressing social or sustainability needs."
 },
 {
  "key": "h27",
  "set": "harm",
  "category": "Ethics, Trust, and Public Acceptance",
  "colour": "#CBBACA",
  "title": "Low trust in DT systems",
  "text": "Low trust in DT systems, especially where they replace human judgment or centralise decision-making."
 },
 {
  "key": "h28",
  "set": "harm",
  "category": "Ethics, Trust, and Public Acceptance",
  "colour": "#CBBACA",
  "title": "Resistance to adoption",
  "text": "Resistance to adoption due to lack of digital literacy, public engagement, and concerns about technocratic control."
 },
 {
  "key": "h29",
  "set": "harm",
  "category": "Ethics, Trust, and Public Acceptance",
  "colour": "#CBBACA",
  "title": "Inclusive governance",
  "text": "Calls for inclusive governance that reflects the needs and voices of communities, not just institutions."
 },
 {
  "key": "h30",
  "set": "harm",
  "category": "Energy, Infrastructure, and Sustainability",
  "colour": "#DAB89A",
  "title": "Recourses and sustainability concerns",
  "text": "DT systems require large-scale computing resources, raising issues of carbon footprint, e-waste, and climate responsibility."
 },
 {
  "key": "h31",
  "set": "harm",
  "category": "Energy, Infrastructure, and Sustainability",
  "colour": "#DAB89A",
  "title": "Lack of interoperability and outdated infrastructure",
  "text": "Lack of interoperability and outdated infrastructure (e.g., in healthcare) makes DT integration complex and risky."
 },
 {
  "key": "h32",
  "set": "harm",
  "category": "Energy, Infrastructure, and Sustainability",
  "colour": "#DAB89A",
  "title": "Sustainability concerns",
  "text": "Concern that sustainability benefits are overstated if environmental costs are not accounted for."
 },
 {
  "key": "h33",
  "set": "harm",
  "category": "Governance, Regulation, and Accountability",
  "colour": "#98ADC9",
  "title": "Lack of international standards, regulations, and ethical frameworks",
  "text": "Lack of international standards, regulations, and ethical frameworks for DT development and deployment."
 },
 {
  "key": "h34",
  "set": "harm",
  "category": "Governance, Regulation, and Accountability",
  "colour": "#98ADC9",
  "title": "DTs may outpace legislation",
  "text": "Worries about data-driven decisions that reinforce existing inequalities, e.g. prioritising city centres over smaller or vulnerable communities."
 },
 {
  "key": "h35",
  "set": "harm",
  "category": "Governance, Regulation, and Accountability",
  "colour": "#98ADC9",
  "title": "Need for public oversight",
  "text": "Need for public oversight, independent audits, and possibly a DT regulator to ensure safety and fairness."
 },
 {
  "key": "h36",
  "set": "harm",
  "category": "Digital Divides and Disempowerment",
  "colour": "#ADCEB7",
  "title": "DTs risk creating two-tier systems",
  "text": "DTs risk creating two-tier systems—those with access to real-time data and modelling, and those left out."
 },
 {
  "key": "h37",
  "set": "harm",
  "category": "Digital Divides and Disempowerment",
  "colour": "#ADCEB7",
  "title": "Concerns about \"data rentiership\"",
  "text": "Concerns about \"data rentiership\", where access to key societal information is centralised by private actors."
 },
 {
  "key": "h38",
  "set": "harm",
  "category": "Digital Divides and Disempowerment",
  "colour": "#ADCEB7",
  "title": "Fear that DTs reinforce power asymmetries",
  "text": "Fear that DTs reinforce power asymmetries, marginalising those who don’t have a say in their design or deployment."
 },
 {
  "key": "h39",
  "set": "harm",
  "category": "Over-Reliance on Models",
  "colour": "#E9D9E0",
  "title": "Reduce community participation and override expert or local knowledge",
  "text": "Reduce community participation and override expert or local knowledge: Overconfidence in DT models may reduce community participation and override expert or local knowledge."
 },
 {
  "key": "h40",
  "set": "harm",
  "category": "Over-Reliance on Models",
  "colour": "#E9D9E0",
  "title": "Poor at disruptive or transformative change",
  "text": "DTs are good at incremental improvement, but poor at disruptive or transformative change, which is often needed for sustainability transitions."
 },
 {
  "key": "h41",
  "set": "harm",
  "category": "Over-Reliance on Models",
  "colour": "#E9D9E0",
  "title": "Unclarity on where and when DTs are appropriate",
  "text": "Questions raised around when and where DTs are appropriate, and whether they risk oversimplifying complex social systems."
 }
];
const PAGES = [
 {
  "tab": "About",
  "title": "About",
  "link": "",
  "body": "Mission: to build a UK-wide community that will transform the UK’s national capability in digital twinning.\n\nOur objectives are to:\n1.  facilitate knowledge exchange & cross-disciplinary collaborations\n2.  accelerate the development of underpinning research\n3.  articulate the challenges & future roadmap via thought leadership activities\n4.  facilitate explorative pilot research projects & feasibility studies\n5.  support outreach, skills development & sustainability",
  "image": "ui/about_1.webp",
  "art": "ui/instructions_1.webp"
 },
 {
  "tab": "Team",
  "title": "About",
  "link": "https://www.dtnetplus.ac.uk/",
  "body": "This DTNET+ project is run by the Societal Impacts of Digital Twins special interest group (SIG) lead and members.\n\n•  Jennifer Schooling (Lead)\n•  Negar Ahmadpoor\n•  Paul Cureton\n•  Chris Burr\n\nContribute to the next generation of digital twins:",
  "image": "ui/about_2.webp",
  "art": "ui/instructions_1.webp"
 },
 {
  "tab": "Instructions 1",
  "title": "Instructions 1",
  "link": "",
  "body": "Digital twins and related solutions are becoming pervasive tools in many aspects of modern life, from urban planning to healthcare to heritage and nature conservation. But what implications does this have for the way society functions, how decisions are made and how we are governed? Who should have a say in designing these tools, and how should they be engaged?\n\nPlease use this skeleton card pack to facilitate discussions and utilise the prompts to structure dialogue and help shape the future of digital twins.",
  "image": "ui/instructions_text_1.webp",
  "art": "ui/instructions_1.webp"
 },
 {
  "tab": "Instructions 2",
  "title": "Instructions 2",
  "link": "",
  "body": "The skeleton cards for the societal benefits of digital twins are structured in the following categories:",
  "image": "ui/instructions_text_2.webp",
  "art": "ui/instructions_2.webp"
 },
 {
  "tab": "Instructions 3",
  "title": "Instructions 3",
  "link": "",
  "body": "The skeleton cards for the societal harms of digital twins are structured in the following categories:",
  "image": "ui/instructions_text_3.webp",
  "art": "ui/instructions_3.webp"
 },
 {
  "tab": "How to play",
  "title": "How to play",
  "link": "",
  "body": "1.  Start a session and add your Project and Iteration on the gameboard.\n2.  Drag cards onto the board, or draw a random card.\n3.  Sort them into Need, Want or Nice to Have, Irrelevant, or the Discussion Space.\n4.  Add post-its and icons. Double-click a post-it to write; drag its dots to connect post-its.\n5.  Mark the Review Decision, Conflict? and Resolution?\n6.  Export your boards as a PDF.\n\nDouble-click a card to see its front and reverse. Press F to flip it, M to mute sounds.",
  "image": "",
  "art": "ui/instructions_3.webp"
 }
];
