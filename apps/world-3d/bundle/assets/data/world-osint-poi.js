/* ============================================================================
 * FuturisticSoftwares v6.0 — Accurate Global & Metro Manila OSINT Dataset
 * Contains:
 *   - 6 Cyber Attack Categories Reference (2025–2026 Threat Taxonomy)
 *   - Recent Major Data Breaches (2025–2026 Verified Disclosures)
 *   - Accurate Public Road / Expressway Highway Routing & Traffic Monitoring
 *   - Train Station Routing System (Exact Named Stations + Corridors)
 *   - Accurate Real-World POIs with HUD Icon Classifications:
 *       Casinos (Okada, Solaire, City of Dreams), Malls, Landmarks, Parks,
 *       Hotels/Condos, Hospitals, Police, Fire Dept, Military Bases, Gov Agencies,
 *       Airports, Weather Sensors, ISPs / Exact IP Infrastructure Nodes
 * ============================================================================ */

(function initWorldOsintPoi(global) {
  'use strict';

  const ATTACK_TYPES_EXPLAINED = [
    {
      id: 'ddos',
      code: 'DDOS',
      name: 'DDoS (Distributed Denial of Service)',
      color: '#ff3b5c',
      summary:
        'Floods servers or network infrastructure with high-volume traffic bursts (>1 Tbps via IoT botnets) from distributed source countries converging on a target to degrade or knock services offline.'
    },
    {
      id: 'phishing',
      code: 'PHISH',
      name: 'Phishing & Spear Phishing',
      color: '#ff66c4',
      summary:
        'Deceptive messages or spoofed portals engineered to capture credentials or deploy malware. Accounted for over 60% of human-factor initial access incidents in 2025, accelerated by AI-crafted lures.'
    },
    {
      id: 'ransomware',
      code: 'RANSOM',
      name: 'Ransomware (Double Extortion)',
      color: '#ffb648',
      summary:
        'Encrypts operational files while exfiltrating sensitive datasets for extortion leverage. Healthcare, education, and manufacturing remain top targets with active operators such as LockBit, Akira, and Qilin.'
    },
    {
      id: 'botnet',
      code: 'BOTNET',
      name: 'Botnet C2 Activity',
      color: '#38ecff',
      summary:
        'Networks of compromised routers, IoT devices, and endpoints communicating with Command-and-Control (C2) servers across dozens of countries to coordinate DDoS, proxying, and credential stuffing.'
    },
    {
      id: 'credstuff',
      code: 'CRED',
      name: 'Credential Stuffing & Account Takeover',
      color: '#c58aff',
      summary:
        'Automated login replay using leaked username-password pairs via rotating residential proxies and headless browsers. Mitigated via MFA/TOTP, scrypt/Argon2 hashing, and rate lockouts.'
    },
    {
      id: 'supplychain',
      code: 'SUPPLY',
      name: 'Supply Chain Attacks',
      color: '#2ef2a4',
      summary:
        'Compromises a trusted vendor, package registry, or contractor credential to reach downstream customer environments — nearly doubling from 660 impacted entities in 2024 to 1,251 in 2025.'
    }
  ];

  const RECENT_BREACHES_2025_2026 = [
    { year: '2025', org: 'PowerSchool (Education SaaS)', records: '72M+ (62M students, 10M teachers)', vector: 'Supply Chain / Contractor Credential', sector: 'Education' },
    { year: '2025', org: 'Marks & Spencer (UK Retail)', records: 'Customer PII & Online Orders Halted', vector: 'Social Engineering / Ransomware', sector: 'Retail' },
    { year: '2025', org: 'Qantas Contact Centre Platform', records: '5.7M Customer Records', vector: 'Third-Party Platform Compromise', sector: 'Aviation' },
    { year: '2025', org: 'Allianz Life North America', records: '1.4M+ Policyholders', vector: 'Cloud CRM Social Engineering', sector: 'Finance / Insurance' },
    { year: '2025', org: 'SK Telecom (HSS SIM Keys)', records: '23M+ Subscriber USIM Records', vector: 'BPFdoor Malware Intrusion', sector: 'Telecom' },
    { year: '2025', org: 'Yale New Haven Health', records: '5.5M Patient Records', vector: 'Network Intrusion / Exfiltration', sector: 'Healthcare' },
    { year: '2025', org: 'Coinbase Support Outsourcing', records: '69K+ Customer Accounts', vector: 'Insider / Support Supply Chain', sector: 'FinTech' },
    { year: '2026', org: 'Global Enterprise Edge Appliance Wave', records: 'Multi-Sector Active Exploitation', vector: 'Zero-Day Edge VPN / CISA KEV', sector: 'Enterprise / Gov' }
  ];

  // Accurate Categorized Public Roads, Expressways, Busways & Vehicle Routing Telemetry
  const ROAD_EXPRESSWAY_ROUTES = [
    {
      id: 'HWY-PH-EDSA', name: 'EDSA (AH26) — Metro Manila Arterial & Bus Carousel', kind: 'PUBLIC BUSWAY / ARTERIAL',
      operator: 'MMDA / DOTr EDSA Carousel', vehicleType: 'Public Carousel Bus / City Transit', lanes: '10 Lanes + Dedicated BRT',
      traffic: 'HEAVY', color: '#ff5d73', speedKmh: 24,
      pts: [[120.9960, 14.6568], [121.0322, 14.6563], [121.0419, 14.6330], [121.0558, 14.6025], [121.0562, 14.5855], [121.0449, 14.5665], [121.0281, 14.5491], [121.0002, 14.5378], [120.9854, 14.5356]]
    },
    {
      id: 'HWY-PH-SKYWAY3', name: 'Metro Manila Skyway Stage 3 (Elevated Tollway)', kind: 'EXPRESS HIGHWAY',
      operator: 'SMC Infrastructure', vehicleType: 'Expressway Shuttle / Class 1–3', lanes: '6 Elevated Lanes',
      traffic: 'FLOWING', color: '#2ef2a4', speedKmh: 76,
      pts: [[121.0012, 14.6566], [120.9968, 14.6320], [121.0074, 14.6075], [121.0095, 14.5850], [121.0110, 14.5570], [121.0228, 14.5270], [121.0435, 14.4820]]
    },
    {
      id: 'HWY-PH-SLEX', name: 'SLEX (South Luzon Expressway E2)', kind: 'EXPRESS HIGHWAY',
      operator: 'SMC / SLEX Corp', vehicleType: 'Provincial Bus / Cargo / Private', lanes: '8–10 Lanes',
      traffic: 'MODERATE', color: '#ffb648', speedKmh: 68,
      pts: [[121.0228, 14.5270], [121.0435, 14.4820], [121.0462, 14.4200], [121.0645, 14.3420], [121.0890, 14.2380], [121.1320, 14.1650]]
    },
    {
      id: 'HWY-PH-NLEX', name: 'NLEX (North Luzon Expressway E1)', kind: 'EXPRESS HIGHWAY',
      operator: 'MPTC / NLEX Corp', vehicleType: 'Northbound Coach / Freight / P2P', lanes: '8–10 Lanes',
      traffic: 'FLOWING', color: '#2ef2a4', speedKmh: 88,
      pts: [[121.0012, 14.6566], [120.9960, 14.7020], [120.9620, 14.7780], [120.8920, 14.8650], [120.7280, 15.0420], [120.5980, 15.1720]]
    },
    {
      id: 'HWY-PH-C5', name: 'C-5 Road (Carlos P. Garcia Ave)', kind: 'PUBLIC ROAD / RING',
      operator: 'DPWH / MMDA', vehicleType: 'City Bus / Freight Truck / UV Express', lanes: '8 Lanes',
      traffic: 'MODERATE', color: '#ffb648', speedKmh: 46,
      pts: [[121.0736, 14.6525], [121.0748, 14.6210], [121.0785, 14.5865], [121.0655, 14.5545], [121.0532, 14.5240], [121.0362, 14.4990]]
    },
    {
      id: 'HWY-PH-COMMONWEALTH', name: 'Commonwealth Ave (R-7 Quezon City)', kind: 'PUBLIC ROAD / TRANSIT',
      operator: 'DPWH / QC Traffic', vehicleType: 'Modern Jeepney / City Bus / MRT-7 Corridor', lanes: '12–18 Lanes',
      traffic: 'MODERATE', color: '#ffb648', speedKmh: 42,
      pts: [[121.0492, 14.6515], [121.0642, 14.6682], [121.0808, 14.6860], [121.0955, 14.7042], [121.1120, 14.7235]]
    },
    {
      id: 'HWY-PH-ROXAS', name: 'Roxas Blvd — Entertainment City & Bay', kind: 'PUBLIC ROAD / COASTAL',
      operator: 'DPWH / MMDA', vehicleType: 'Airport Shuttle / Tourist Coach / Transit', lanes: '8 Lanes',
      traffic: 'FLOWING', color: '#38ecff', speedKmh: 52,
      pts: [[120.9742, 14.5915], [120.9802, 14.5745], [120.9874, 14.5540], [120.9918, 14.5342], [120.9904, 14.5145], [120.9860, 14.4920]]
    },
    {
      id: 'HWY-PH-NAIAX', name: 'NAIAX (NAIA Airport Elevated Expressway E6)', kind: 'AIRPORT EXPRESSWAY',
      operator: 'SMC / NAIAX Corp', vehicleType: 'Airport P2P Bus / Skyway Link', lanes: '4 Elevated Lanes',
      traffic: 'FLOWING', color: '#38ecff', speedKmh: 72,
      pts: [[120.9808, 14.5226], [120.9922, 14.5220], [121.0082, 14.5180], [121.0195, 14.5150], [121.0280, 14.5110]]
    },
    {
      id: 'HWY-PH-CAVITEX', name: 'CAVITEX (Manila–Cavite Expressway E3)', kind: 'EXPRESS HIGHWAY',
      operator: 'MPTC / CAVITEX', vehicleType: 'PITX Provincial Bus / Coastal Commuter', lanes: '6 Lanes',
      traffic: 'FLOWING', color: '#2ef2a4', speedKmh: 78,
      pts: [[120.9860, 14.4920], [120.9680, 14.4620], [120.9410, 14.4420], [120.9030, 14.4390]]
    },
    {
      id: 'HWY-PH-CALAX', name: 'CALAX (Cavite–Laguna Expressway)', kind: 'EXPRESS HIGHWAY',
      operator: 'MPTC / MPCALA', vehicleType: 'Inter-Provincial Express / Logistics', lanes: '4 Lanes',
      traffic: 'FLOWING', color: '#2ef2a4', speedKmh: 84,
      pts: [[121.0890, 14.2380], [121.0440, 14.2480], [120.9960, 14.2620], [120.9580, 14.2940]]
    },
    {
      id: 'HWY-JP-SHUTO', name: 'Tokyo Shuto Expressway C1 Loop', kind: 'EXPRESS HIGHWAY',
      operator: 'Metropolitan Expressway Co.', vehicleType: 'Urban Express / Highway Bus', lanes: '4–6 Lanes',
      traffic: 'MODERATE', color: '#ffb648', speedKmh: 62,
      pts: [[139.7580, 35.6910], [139.7760, 35.6760], [139.7590, 35.6540], [139.7360, 35.6640], [139.7400, 35.6890], [139.7580, 35.6910]]
    },
    {
      id: 'HWY-SG-PIE', name: 'Singapore Pan-Island Expressway (PIE)', kind: 'EXPRESS HIGHWAY',
      operator: 'Singapore LTA', vehicleType: 'SBS/SMRT Express Bus / Freight', lanes: '6–8 Lanes',
      traffic: 'FLOWING', color: '#2ef2a4', speedKmh: 82,
      pts: [[103.6550, 1.3350], [103.7320, 1.3450], [103.8160, 1.3340], [103.8890, 1.3260], [103.9720, 1.3460]]
    },
    {
      id: 'HWY-UK-M25', name: 'London M25 Orbital & A40 Corridor', kind: 'EXPRESS HIGHWAY',
      operator: 'National Highways UK', vehicleType: 'National Express Coach / Logistics', lanes: '8 Lanes',
      traffic: 'MODERATE', color: '#ffb648', speedKmh: 88,
      pts: [[-0.4543, 51.4700], [-0.3020, 51.5350], [-0.1276, 51.5072], [0.0680, 51.5120], [0.2240, 51.4820]]
    },
    {
      id: 'HWY-US-I95', name: 'US Interstate 95 Northeast Corridor', kind: 'EXPRESS HIGHWAY',
      operator: 'US DOT / State Highway Agencies', vehicleType: 'Interstate Freight / Express Coach', lanes: '6–10 Lanes',
      traffic: 'MODERATE', color: '#ffb648', speedKmh: 96,
      pts: [[-77.0369, 38.8895], [-76.6122, 39.2904], [-75.1652, 39.9526], [-74.0060, 40.7128], [-71.0589, 42.3601]]
    }
  ];

  // Exact Named Train Stations (Paired with Rail Routing Lines)
  const TRAIN_STATIONS = [
    { id: 'STN-MRT-NORTH', name: 'MRT-3 North Avenue Station', lon: 121.0322, lat: 14.6522, line: 'MRT-3 EDSA', status: 'OPERATIONAL' },
    { id: 'STN-MRT-CUBAO', name: 'MRT-3 / LRT-2 Araneta-Cubao Hub', lon: 121.0511, lat: 14.6195, line: 'MRT-3 / LRT-2 Transfer', status: 'OPERATIONAL' },
    { id: 'STN-MRT-AYALA', name: 'MRT-3 Ayala Makati Station', lon: 121.0281, lat: 14.5491, line: 'MRT-3 EDSA', status: 'OPERATIONAL' },
    { id: 'STN-MRT-TAFT', name: 'MRT-3 Taft / LRT-1 EDSA Transfer', lon: 121.0002, lat: 14.5378, line: 'MRT-3 / LRT-1 Hub', status: 'OPERATIONAL' },
    { id: 'STN-LRT1-CENTRAL', name: 'LRT-1 Central Terminal Manila', lon: 120.9816, lat: 14.5928, line: 'LRT-1 Manila', status: 'OPERATIONAL' },
    { id: 'STN-LRT1-PITX', name: 'LRT-1 Asiaworld–PITX Station', lon: 120.9912, lat: 14.5101, line: 'LRT-1 Cavite Ext.', status: 'OPERATIONAL' },
    { id: 'STN-PNR-TUTUBAN', name: 'PNR Tutuban Central Terminal', lon: 120.9729, lat: 14.6096, line: 'PNR Metro Commuter', status: 'NSCR UPGRADE' },
    { id: 'STN-JP-TOKYO', name: 'Tokyo Central Shinkansen Station', lon: 139.7671, lat: 35.6812, line: 'JR Tokaido / Tohoku HSR', status: 'HIGH-SPEED HUB' },
    { id: 'STN-UK-STPANC', name: 'London St Pancras International', lon: -0.1261, lat: 51.5319, line: 'Eurostar HS1', status: 'INTERNATIONAL' },
    { id: 'STN-US-PENN', name: 'New York Penn Station (Amtrak)', lon: -73.9935, lat: 40.7505, line: 'Amtrak NEC / Acela', status: 'OPERATIONAL' },
    { id: 'STN-SG-RAFFLES', name: 'Singapore Raffles Place MRT Hub', lon: 103.8515, lat: 1.2839, line: 'NSL / EWL Interchange', status: 'OPERATIONAL' },
    { id: 'STN-KR-SEOUL', name: 'Seoul Station KTX Terminal', lon: 126.9707, lat: 37.5547, line: 'Korail KTX HSR', status: 'HIGH-SPEED HUB' }
  ];

  // Exact Real-World OSINT POIs & Infrastructure Subjects (With HUD Icon Groups!)
  // group: 'civil' (Landmarks/Malls/Casinos/Hotels/Parks), 'emergency' (Hospitals/Police/Fire),
  //        'govMil' (Gov Agencies/Military Bases), 'infra' (Airports/Weather Sensors/ISPs/IP Cores)
  const WORLD_POIS = [
    // --- CASINOS, RESORTS, MALLS, LANDMARKS, PARKS, HOTELS & CONDOS ---
    { id: 'CAS-OKADA', group: 'civil', icon: 'CSN', type: 'CASINO & RESORT', name: 'Okada Manila Casino & Resort', lon: 120.9806, lat: 14.5150, meta: 'New Seaside Dr, Entertainment City, Parañaque • Integrated Casino Resort' },
    { id: 'CAS-SOLAIRE', group: 'civil', icon: 'CSN', type: 'CASINO & RESORT', name: 'Solaire Resort & Casino Manila', lon: 120.9808, lat: 14.5226, meta: '1 Aseana Ave, Entertainment City, Parañaque • Bayfront Casino Hotel' },
    { id: 'CAS-COD', group: 'civil', icon: 'CSN', type: 'CASINO & RESORT', name: 'City of Dreams Manila', lon: 120.9912, lat: 14.5245, meta: 'Aseana Ave cor Roxas Blvd • Integrated Resort & Casino' },
    { id: 'CAS-NWR', group: 'civil', icon: 'CSN', type: 'CASINO & RESORT', name: 'Newport World Resorts (Pasay)', lon: 121.0195, lat: 14.5186, meta: 'Newport Blvd opposite NAIA Terminal 3 • Casino & Hotel Complex' },
    { id: 'MAL-MOA', group: 'civil', icon: 'MLL', type: 'MALL / LANDMARK', name: 'SM Mall of Asia (MOA Complex)', lon: 120.9822, lat: 14.5352, meta: 'Bay City, Pasay • Major Commercial Hub & Arena' },
    { id: 'MAL-GBLT', group: 'civil', icon: 'MLL', type: 'MALL / COMMERCIAL', name: 'Greenbelt & Glorietta Makati CBD', lon: 121.0218, lat: 14.5527, meta: 'Ayala Center, Makati • Prime Commercial & Transit Complex' },
    { id: 'MAL-MEGA', group: 'civil', icon: 'MLL', type: 'MALL / COMMERCIAL', name: 'SM Megamall Ortigas', lon: 121.0567, lat: 14.5844, meta: 'EDSA cor Julia Vargas, Mandaluyong • Major Metro Mall' },
    { id: 'MAL-BGC', group: 'civil', icon: 'MLL', type: 'MALL / DISTRICT', name: 'Bonifacio High Street (BGC)', lon: 121.0509, lat: 14.5506, meta: 'Taguig • Urban Commercial & Tech Promenade' },
    { id: 'PRK-LUNETA', group: 'civil', icon: 'PRK', type: 'POPULAR PARK / TOURIST', name: 'Rizal Park (Luneta National Park)', lon: 120.9787, lat: 14.5826, meta: 'Ermita, Manila • Historic National Park & Monument' },
    { id: 'LMK-INTRA', group: 'civil', icon: 'LMK', type: 'TOURIST LANDMARK', name: 'Intramuros & Fort Santiago', lon: 120.9704, lat: 14.5943, meta: 'Walled City, Manila • Historic Spanish-Era Citadel' },
    { id: 'PRK-EK', group: 'civil', icon: 'PRK', type: 'AMUSEMENT PARK', name: 'Enchanted Kingdom Theme Park', lon: 121.0954, lat: 14.2825, meta: 'Santa Rosa, Laguna • Premier Philippine Amusement Park' },
    { id: 'PRK-STAR', group: 'civil', icon: 'PRK', type: 'AMUSEMENT PARK', name: 'Star City & CCP Complex', lon: 120.9850, lat: 14.5567, meta: 'Pasay Bayfront • Amusement & Cultural Center' },
    { id: 'HTL-MANILA', group: 'civil', icon: 'HTL', type: 'HOTEL / LANDMARK', name: 'The Manila Hotel', lon: 120.9735, lat: 14.5833, meta: 'One Rizal Park, Manila • Historic 5-Star Heritage Hotel' },
    { id: 'CND-HYATT', group: 'civil', icon: 'HTL', type: 'HOTEL / CONDOMINIUM', name: 'Grand Hyatt Manila & Residences', lon: 121.0502, lat: 14.5567, meta: '8th Ave, BGC Taguig • Tallest Tower in the Philippines (318m)' },
    { id: 'CND-GRAM', group: 'civil', icon: 'HTL', type: 'CONDOMINIUM', name: 'The Gramercy Residences Makati', lon: 121.0279, lat: 14.5651, meta: 'Century City, Kalayaan Ave, Makati • High-Rise Condominium' },
    { id: 'HTL-SHANG', group: 'civil', icon: 'HTL', type: 'HOTEL / RESIDENCES', name: 'Shangri-La The Fort Manila', lon: 121.0472, lat: 14.5522, meta: '30th St cor 5th Ave, BGC • Luxury Hotel & Horizon Homes' },
    { id: 'LMK-MBS', group: 'civil', icon: 'CSN', type: 'LANDMARK / CASINO', name: 'Marina Bay Sands Singapore', lon: 103.8591, lat: 1.2834, meta: '10 Bayfront Ave, Singapore • Integrated Resort & SkyPark' },
    { id: 'LMK-SHIBUYA', group: 'civil', icon: 'LMK', type: 'TOURIST LANDMARK', name: 'Shibuya Crossing & Scramble Square', lon: 139.7016, lat: 35.6580, meta: 'Tokyo, Japan • Iconic Urban Pedestrian Crossing' },
    { id: 'LMK-EIFFEL', group: 'civil', icon: 'LMK', type: 'TOURIST LANDMARK', name: 'Tour Eiffel Paris', lon: 2.2945, lat: 48.8584, meta: 'Champ de Mars, Paris • 330m Broadcast & Landmark Tower' },
    { id: 'LMK-OPERA', group: 'civil', icon: 'LMK', type: 'TOURIST LANDMARK', name: 'Sydney Opera House', lon: 151.2153, lat: -33.8568, meta: 'Bennelong Point, Sydney Harbour • UNESCO Landmark' },

    // --- EMERGENCY SERVICES (HOSPITALS, POLICE STATIONS, FIRE DEPARTMENTS) ---
    { id: 'HSP-PGH', group: 'emergency', icon: 'HSP', type: 'HOSPITAL (TERTIARY)', name: 'Philippine General Hospital (UP-PGH)', lon: 120.9857, lat: 14.5778, meta: 'Taft Ave, Ermita, Manila • National Referral Hospital' },
    { id: 'HSP-SLMC-BGC', group: 'emergency', icon: 'HSP', type: 'HOSPITAL (TERTIARY)', name: "St. Luke's Medical Center Global City", lon: 121.0484, lat: 14.5553, meta: 'Rizal Dr cor 32nd St, BGC Taguig • Level-3 Medical Center' },
    { id: 'HSP-MMC', group: 'emergency', icon: 'HSP', type: 'HOSPITAL (TERTIARY)', name: 'Makati Medical Center', lon: 121.0145, lat: 14.5591, meta: '2 Amorsolo St, Legazpi Village, Makati • 24/7 Trauma Center' },
    { id: 'HSP-TMC', group: 'emergency', icon: 'HSP', type: 'HOSPITAL (TERTIARY)', name: 'The Medical City Ortigas', lon: 121.0694, lat: 14.5896, meta: 'Ortigas Ave, Pasig • Tertiary Hospital Network Hub' },
    { id: 'HSP-SLMC-QC', group: 'emergency', icon: 'HSP', type: 'HOSPITAL (TERTIARY)', name: "St. Luke's Medical Center Quezon City", lon: 121.0235, lat: 14.6226, meta: '279 E Rodriguez Sr Ave, QC • Major Referral Center' },
    { id: 'POL-CRAME', group: 'emergency', icon: 'POL', type: 'POLICE HQ', name: 'PNP National HQ — Camp Crame', lon: 121.0560, lat: 14.6114, meta: 'EDSA cor Boni Serrano, QC • Philippine National Police HQ & ACG' },
    { id: 'POL-MPD', group: 'emergency', icon: 'POL', type: 'POLICE STATION', name: 'Manila Police District HQ (UN Ave)', lon: 120.9847, lat: 14.5822, meta: 'United Nations Ave, Ermita, Manila • NCRPO District HQ' },
    { id: 'POL-MAKATI', group: 'emergency', icon: 'POL', type: 'POLICE STATION', name: 'Makati City Central Police Station', lon: 121.0214, lat: 14.5646, meta: 'Ayala Ave Ext cor Yakal, Makati • City Police Command' },
    { id: 'POL-NYPD', group: 'emergency', icon: 'POL', type: 'POLICE HQ', name: 'NYPD One Police Plaza (NYC)', lon: -74.0018, lat: 40.7123, meta: 'Lower Manhattan, New York • Municipal Police HQ' },
    { id: 'FIR-BFP', group: 'emergency', icon: 'FIR', type: 'FIRE DEPARTMENT HQ', name: 'BFP National Headquarters (QC)', lon: 121.0419, lat: 14.6458, meta: 'Agham Rd, Diliman, Quezon City • Bureau of Fire Protection HQ' },
    { id: 'FIR-MNL', group: 'emergency', icon: 'FIR', type: 'FIRE STATION', name: 'Manila Central Fire Station', lon: 120.9810, lat: 14.5997, meta: 'Santa Cruz, Manila • Central Fire & Rescue Dispatch' },
    { id: 'FIR-MAKATI', group: 'emergency', icon: 'FIR', type: 'FIRE STATION', name: 'Makati Central Fire Station', lon: 121.0155, lat: 14.5649, meta: 'Ayala Ave Ext cor Malugay, Makati • Emergency Fire Response' },

    // --- GOVERNMENT AGENCIES & PUBLIC KNOWN MILITARY BASES ---
    { id: 'GOV-PALACE', group: 'govMil', icon: 'GOV', type: 'GOVERNMENT AGENCY', name: 'Malacañang Palace (Office of the President)', lon: 120.9942, lat: 14.5936, meta: 'J.P. Laurel St, San Miguel, Manila • Executive Branch Seat' },
    { id: 'GOV-SENATE', group: 'govMil', icon: 'GOV', type: 'GOVERNMENT AGENCY', name: 'Senate of the Philippines (GSIS Complex)', lon: 120.9873, lat: 14.5535, meta: 'Diokno Blvd, Pasay City • Upper Legislative Chamber' },
    { id: 'GOV-HOUSE', group: 'govMil', icon: 'GOV', type: 'GOVERNMENT AGENCY', name: 'House of Representatives (Batasang Pambansa)', lon: 121.0956, lat: 14.6914, meta: 'Batasan Hills, Quezon City • Lower Legislative Chamber' },
    { id: 'GOV-SC', group: 'govMil', icon: 'GOV', type: 'GOVERNMENT AGENCY', name: 'Supreme Court of the Philippines', lon: 120.9854, lat: 14.5795, meta: 'Padre Faura St, Ermita, Manila • Highest Judicial Court' },
    { id: 'GOV-DICT', group: 'govMil', icon: 'GOV', type: 'GOVERNMENT / CYBER', name: 'DICT & CERT-PH Central Office', lon: 121.0616, lat: 14.6512, meta: 'C.P. Garcia Ave, Diliman, QC • National ICT & Cybersecurity Agency' },
    { id: 'GOV-NTC', group: 'govMil', icon: 'GOV', type: 'GOVERNMENT / RF', name: 'National Telecommunications Commission (NTC)', lon: 121.0431, lat: 14.6450, meta: 'BIR Rd, East Triangle, Diliman, QC • RF Spectrum Regulator' },
    { id: 'MIL-AGUINALDO', group: 'govMil', icon: 'MIL', type: 'MILITARY BASE', name: 'Camp General Emilio Aguinaldo (AFP GHQ)', lon: 121.0631, lat: 14.6075, meta: 'EDSA / Col Bonny Serrano, QC • Armed Forces General HQ' },
    { id: 'MIL-BONIFACIO', group: 'govMil', icon: 'MIL', type: 'MILITARY BASE', name: 'Fort Andres Bonifacio (Philippine Army HQ)', lon: 121.0405, lat: 14.5273, meta: 'Lawton Ave, Taguig • Philippine Army Headquarters' },
    { id: 'MIL-VILLAMOR', group: 'govMil', icon: 'MIL', type: 'MILITARY AIR BASE', name: 'Colonel Jesus Villamor Air Base (PAF HQ)', lon: 121.0205, lat: 14.5210, meta: 'Pasay City • Philippine Air Force Headquarters' },
    { id: 'MIL-SANGLEY', group: 'govMil', icon: 'MIL', type: 'NAVAL BASE', name: 'Naval Base Heracleo Alano (Sangley Point)', lon: 120.9039, lat: 14.4969, meta: 'Cavite City • Philippine Fleet Naval Installation' },
    { id: 'MIL-PENTAGON', group: 'govMil', icon: 'MIL', type: 'DEFENSE HQ', name: 'The Pentagon (US Dept of Defense)', lon: -77.0563, lat: 38.8719, meta: 'Arlington, Virginia • US Defense Headquarters' },

    // --- AIRPORTS, WEATHER SENSORS & EXACT ISP / IP INFRASTRUCTURE ---
    { id: 'APT-MNL', group: 'infra', icon: 'APT', type: 'INTL AIRPORT (RPLL)', name: 'Ninoy Aquino International Airport (NAIA)', lon: 121.0194, lat: 14.5086, meta: 'IATA: MNL / ICAO: RPLL • Terminals 1–4 • ATC 118.1 MHz' },
    { id: 'APT-CRK', group: 'infra', icon: 'APT', type: 'INTL AIRPORT (RPLC)', name: 'Clark International Airport', lon: 120.5603, lat: 15.1859, meta: 'IATA: CRK / ICAO: RPLC • Pampanga Aviation Hub' },
    { id: 'APT-CEB', group: 'infra', icon: 'APT', type: 'INTL AIRPORT (RPVM)', name: 'Mactan-Cebu International Airport', lon: 123.9794, lat: 10.3075, meta: 'IATA: CEB / ICAO: RPVM • Central Visayas Hub' },
    { id: 'APT-SIN', group: 'infra', icon: 'APT', type: 'INTL AIRPORT (WSSS)', name: 'Singapore Changi International Airport', lon: 103.9915, lat: 1.3644, meta: 'IATA: SIN / ICAO: WSSS • Global Asia Aviation Gateway' },
    { id: 'APT-HND', group: 'infra', icon: 'APT', type: 'INTL AIRPORT (RJTT)', name: 'Tokyo Haneda International Airport', lon: 139.7798, lat: 35.5494, meta: 'IATA: HND / ICAO: RJTT • Tokyo Bay Hub' },
    { id: 'APT-LHR', group: 'infra', icon: 'APT', type: 'INTL AIRPORT (EGLL)', name: 'London Heathrow Airport', lon: -0.4543, lat: 51.4700, meta: 'IATA: LHR / ICAO: EGLL • Major Transatlantic Hub' },
    { id: 'WTH-PAGASA-QC', group: 'infra', icon: 'WTH', type: 'WEATHER SENSOR', name: 'PAGASA Science Garden Synoptic Station', lon: 121.0445, lat: 14.6456, meta: 'WMO 98430 • Diliman QC • Real-Time Barometer & Rain Gauge' },
    { id: 'WTH-TAGAYTAY', group: 'infra', icon: 'WTH', type: 'DOPPLER RADAR', name: 'PAGASA Tagaytay S-Band Doppler Weather Radar', lon: 120.9742, lat: 14.1225, meta: 'Cavite Ridge • 400 km Typhoon & Precipitation Scan Radius' },
    { id: 'WTH-SUBIC', group: 'infra', icon: 'WTH', type: 'DOPPLER RADAR', name: 'PAGASA Subic Doppler Weather Station', lon: 120.3633, lat: 14.8222, meta: 'Zambales • West Philippine Sea Storm Tracking Sensor' },
    { id: 'ISP-PLDT', group: 'infra', icon: 'ISP', type: 'ISP CORE / DATA CENTER', name: 'PLDT Vitro Makati Core (AS9299)', lon: 121.0199, lat: 14.5586, meta: 'IPv4 Core Block 112.198.0.0/16 • Tier-1 PH Fiber & Subsea Gateway' },
    { id: 'ISP-GLOBE', group: 'infra', icon: 'ISP', type: 'ISP CORE / TELCO HQ', name: 'Globe Telecom Tower BGC (AS4775)', lon: 121.0499, lat: 14.5533, meta: 'IPv4 Core Block 112.199.0.0/16 • 5G SA & Broadband Core' },
    { id: 'ISP-CONVERGE', group: 'infra', icon: 'ISP', type: 'ISP FIBER CORE', name: 'Converge ICT Reliance Core (AS17639)', lon: 121.0808, lat: 14.5858, meta: 'IPv4 Core Block 136.158.0.0/16 • Pure End-to-End Fiber Backbone' },
    { id: 'ISP-PHOPENIX', group: 'infra', icon: 'ISP', type: 'IXP / PEERING NODE', name: 'PHOpenIX DOST-ASTI Diliman', lon: 121.0720, lat: 14.6473, meta: 'National Internet Exchange Point • Local BGP Peering Fabric' },
    { id: 'ISP-DITO', group: 'infra', icon: 'ISP', type: 'ISP / 5G CORE', name: 'DITO Telecommunity Core BGC (AS139831)', lon: 121.0531, lat: 14.5515, meta: '5G Standalone Cloud-Native Mobile Core • Taguig' },
    { id: 'ISP-EQSG', group: 'infra', icon: 'ISP', type: 'GLOBAL IXP / IP CORE', name: 'Equinix SG1 / SGIX Singapore', lon: 103.7575, lat: 1.3189, meta: 'Asia-Pacific Subsea Interconnect • 400+ Networks' },
    { id: 'ISP-GITHUB', group: 'infra', icon: 'ISP', type: 'HOST IP / CDN NODE', name: 'GitHub Fastly Edge (185.199.108.153)', lon: -77.4875, lat: 39.0437, meta: 'FuturisticSoftwares.github.io Primary Anycast IPv4 Pool' }
  ];

  // Real World Capitals, Major Cities & Regions Reference (Displayed crisply on Offline Cyber Radar)
  const WORLD_CAPITALS_REGIONS = [
    { name: 'Manila ★ (PH)', lon: 120.9842, lat: 14.5995 },
    { name: 'Cebu (PH)', lon: 123.8854, lat: 10.3157 },
    { name: 'Davao (PH)', lon: 125.6128, lat: 7.1907 },
    { name: 'Tokyo ★ (JP)', lon: 139.6917, lat: 35.6895 },
    { name: 'Seoul ★ (KR)', lon: 126.9780, lat: 37.5665 },
    { name: 'Taipei ★ (TW)', lon: 121.5654, lat: 25.0330 },
    { name: 'Beijing ★ (CN)', lon: 116.4074, lat: 39.9042 },
    { name: 'Hong Kong', lon: 114.1694, lat: 22.3193 },
    { name: 'Singapore ★ (SG)', lon: 103.8198, lat: 1.3521 },
    { name: 'Bangkok ★ (TH)', lon: 100.5018, lat: 13.7563 },
    { name: 'Jakarta ★ (ID)', lon: 106.8456, lat: -6.2088 },
    { name: 'New Delhi ★ (IN)', lon: 77.2090, lat: 28.6139 },
    { name: 'Dubai (AE)', lon: 55.2708, lat: 25.2048 },
    { name: 'Sydney (AU)', lon: 151.2093, lat: -33.8688 },
    { name: 'Canberra ★ (AU)', lon: 149.1300, lat: -35.2809 },
    { name: 'London ★ (UK)', lon: -0.1276, lat: 51.5072 },
    { name: 'Paris ★ (FR)', lon: 2.3522, lat: 48.8566 },
    { name: 'Berlin ★ (DE)', lon: 13.4050, lat: 52.5200 },
    { name: 'Helsinki ★ (FI)', lon: 24.9384, lat: 60.1699 },
    { name: 'Moscow ★ (RU)', lon: 37.6173, lat: 55.7558 },
    { name: 'Cairo ★ (EG)', lon: 31.2357, lat: 30.0444 },
    { name: 'Washington D.C. ★', lon: -77.0369, lat: 38.9072 },
    { name: 'New York (NY)', lon: -74.0060, lat: 40.7128 },
    { name: 'Los Angeles (CA)', lon: -118.2437, lat: 34.0522 },
    { name: 'Ottawa ★ (CA)', lon: -75.6972, lat: 45.4215 },
    { name: 'Brasília ★ (BR)', lon: -47.8825, lat: -15.7939 },
    { name: 'São Paulo (BR)', lon: -46.6333, lat: -23.5505 }
  ];

  // Expanded Cyber-Warfare Attack Methods, Offensive vs. Defensive Comparison, Infographic, Threat Actors & Military Doctrine
  const CYBER_WARFARE_DOCTRINE = {
    categories: [
      {
        num: '01',
        code: 'INTRUSION',
        tone: 'red',
        name: 'Technical Intrusion & Exploitation',
        purpose: 'Gain unauthorized access',
        shortExamples: 'Zero-day, RCE, privilege escalation',
        topology: 'Perimeter Edge → Vulnerability Entry → Kernel / Identity Escalation',
        mitre: 'TA0001 / TA0004',
        severityPct: 96,
        methods: [
          { name: 'Zero-day exploits', desc: 'Attacks using vulnerabilities unknown to vendors.' },
          { name: 'Remote code execution (RCE)', desc: 'Taking control of systems remotely.' },
          { name: 'Privilege escalation', desc: 'Gaining higher-level access inside a system.' },
          { name: 'Supply-chain attacks', desc: 'Compromising software updates or vendors.' },
          { name: 'Firmware/BIOS attacks', desc: 'Deep system compromise below the OS level.' }
        ]
      },
      {
        num: '02',
        code: 'MALWARE',
        tone: 'amber',
        name: 'Malware-Based Operations',
        purpose: 'Disrupt, destroy, or extort',
        shortExamples: 'Ransomware, wipers, botnets',
        topology: 'Dropper / Loader → C2 Beacon Mesh → Payload Detonation / Encryption',
        mitre: 'TA0002 / TA0040',
        severityPct: 94,
        methods: [
          { name: 'Viruses, worms, Trojans', desc: 'Self-spreading or stealth infiltration.' },
          { name: 'Ransomware', desc: 'Encrypting systems for extortion or disruption.' },
          { name: 'Wipers', desc: 'Destroying data permanently (e.g., NotPetya).' },
          { name: 'Botnets', desc: 'Large networks of infected devices used for attacks.' }
        ]
      },
      {
        num: '03',
        code: 'NETWORK',
        tone: 'cyan',
        name: 'Network-Level Attacks',
        purpose: 'Disable or intercept systems',
        shortExamples: 'DDoS, MITM, BGP hijacking',
        topology: 'Botnet Fan-In / Rogue ASN Route Announcement → Core Transit Saturation',
        mitre: 'T1498 / T1557',
        severityPct: 91,
        methods: [
          { name: 'DDoS / DoS', desc: 'Overloading networks to shut down services.' },
          { name: 'BGP hijacking', desc: 'Redirecting internet traffic.' },
          { name: 'Man-in-the-Middle (MITM)', desc: 'Intercepting communications.' },
          { name: 'Packet injection / spoofing', desc: 'Manipulating network traffic.' }
        ]
      },
      {
        num: '04',
        code: 'DATA OPS',
        tone: 'purple',
        name: 'Data & Information Operations',
        purpose: 'Steal or manipulate information',
        shortExamples: 'Espionage, breaches',
        topology: 'Internal Staging Server → Encrypted DNS/HTTPS Covert Exfiltration',
        mitre: 'TA0009 / TA0010',
        severityPct: 89,
        methods: [
          { name: 'Espionage', desc: 'Stealing classified or strategic data.' },
          { name: 'Database breaches', desc: 'Extracting large volumes of sensitive information.' },
          { name: 'Data manipulation', desc: 'Altering records to cause confusion or sabotage.' }
        ]
      },
      {
        num: '05',
        code: 'INFRA / ICS',
        tone: 'red',
        name: 'Infrastructure & Industrial Attacks',
        purpose: 'Damage critical systems',
        shortExamples: 'SCADA attacks, power-grid hacks',
        topology: 'Enterprise IT Bridge → DMZ Historian → OT PLC / SCADA Field Bus (Purdue L0–L3)',
        mitre: 'ICS-TA0108 / T0855',
        severityPct: 98,
        methods: [
          { name: 'SCADA/ICS attacks', desc: 'Targeting industrial control systems.' },
          { name: 'Power-grid disruption', desc: 'Causing blackouts or infrastructure failure.' },
          { name: 'Telecom sabotage', desc: 'Disrupting communication networks.' },
          { name: 'Satellite hacking', desc: 'Interfering with military or civilian satellites.' }
        ]
      },
      {
        num: '06',
        code: 'PSYOPS',
        tone: 'amber',
        name: 'Psychological & Influence Operations',
        purpose: 'Influence populations',
        shortExamples: 'Disinformation, deepfakes',
        topology: 'Synthetic Media Forge → Coordinated Bot Clusters → Social Algorithm Amplification',
        mitre: 'DISARM / FIMI',
        severityPct: 84,
        methods: [
          { name: 'Disinformation campaigns', desc: 'Spreading false narratives.' },
          { name: 'Propaganda amplification', desc: 'Using bots to influence public opinion.' },
          { name: 'Deepfake operations', desc: 'Fabricating realistic fake audio/video.' }
        ]
      },
      {
        num: '07',
        code: 'STRATEGIC',
        tone: 'green',
        name: 'Strategic & Military-Grade Cyber Operations',
        purpose: 'Support warfare objectives',
        shortExamples: 'Reconnaissance, coordinated strikes',
        topology: 'Multi-Domain Cyber ISR → Synchronized Multi-Vector Strike → C2 Degradation',
        mitre: 'JP 3-12 / NATO CCDCOE',
        severityPct: 99,
        methods: [
          { name: 'Cyber-enabled sabotage', desc: 'Damaging military assets or logistics.' },
          { name: 'Cyber reconnaissance', desc: 'Mapping enemy networks before attack.' },
          { name: 'Coordinated multi-vector strikes', desc: 'Combining malware, DDoS, and espionage.' },
          { name: 'AI-driven autonomous attacks', desc: 'Machine-learning-based targeting.' }
        ]
      }
    ],
    toolsOverview: {
      offensive: 'Used to simulate or perform authorized security assessments and attacks to identify weaknesses. Examples include penetration testing frameworks, red-team tools, exploit kits, vulnerability scanners, and social-engineering toolkits.',
      defensive: 'Used to detect, prevent, and respond to attacks. Examples include firewalls, antivirus, SIEM platforms, intrusion detection systems, encryption tools, and multi-factor authentication systems.'
    },
    toolsComparison: [
      { aspect: 'Goal', offensive: 'Find vulnerabilities before attackers do', defensive: 'Prevent, detect, and respond to attacks' },
      { aspect: 'Approach', offensive: 'Simulate real attacks', defensive: 'Monitor and block threats' },
      { aspect: 'Examples', offensive: 'Metasploit, Kali Linux, Burp Suite', defensive: 'Firewalls, SIEM, IDS/IPS' },
      { aspect: 'Teams', offensive: 'Red teams / ethical hackers', defensive: 'Blue teams / SOC analysts' },
      { aspect: 'Strength', offensive: 'Proactive discovery of weaknesses', defensive: 'Real-time protection and resilience' },
      { aspect: 'Limitation', offensive: 'Requires expertise and controlled testing', defensive: 'Reactive by nature; walls may fail' }
    ],
    infographicKillChain: [
      { stage: '01 // RECON', redAction: 'Cyber ISR, OSINT, Port/ASN Mapping', blueDefense: 'Attack Surface Management, Honeyports, Passive Telemetry' },
      { stage: '02 // ACCESS', redAction: 'Zero-Day, RCE, Phishing, Supply-Chain', blueDefense: 'WAF, Patch SLA (CISA KEV), FIDO2 MFA, SBOM Signing' },
      { stage: '03 // C2 & SPREAD', redAction: 'Botnets, Trojans, Privilege Escalation', blueDefense: 'Zero-Trust Micro-Segmentation, EDR, DNS Sinkholing' },
      { stage: '04 // IMPACT', redAction: 'Ransomware, Wipers, DDoS, BGP, SCADA', blueDefense: 'Anycast Scrubbing, RPKI BGP, Air-Gapped OT, Immutable Backups' },
      { stage: '05 // EXFIL / INFO', redAction: 'Espionage, Breaches, Disinformation', blueDefense: 'DLP, SIEM/SOAR Correlation, Cryptographic Integrity & Provenance' }
    ],
    threatActors: [
      {
        tier: 'TIER 1 // STATE-SPONSORED',
        name: 'Nation-State APT Groups',
        motivation: 'Strategic espionage, geopolitical leverage & critical infrastructure pre-positioning',
        primaryCats: 'Cat 01 (Zero-Day/Firmware), Cat 04 (Espionage), Cat 05 (SCADA/Grid/Sat), Cat 07 (Strategic)',
        topology: 'Multi-Hop Compromised Edge Router Mesh → Living-off-the-Land (LotL) → Encrypted Covert Exfil',
        methodology: 'Long-dwell covert persistence, custom firmware/kernel implants, supply-chain poisoning & synchronized Cyber ISR.',
        countermeasures: 'Hardware Root-of-Trust, Zero-Trust IAM, Threat Hunting, RPKI/BGP Validation & Air-Gapped OT.'
      },
      {
        tier: 'TIER 2 // ORGANIZED CYBERCRIME',
        name: 'Ransomware-as-a-Service (RaaS) Syndicates',
        motivation: 'High-volume financial extortion via double/triple extortion (LockBit, Akira, Qilin)',
        primaryCats: 'Cat 01 (RCE/PrivEsc), Cat 02 (Ransomware), Cat 04 (Database Breaches)',
        topology: 'Initial Access Broker → Active Directory Domain Controller → Automated Fleet Encryption & Leak Site',
        methodology: 'Exploiting exposed VPN/RDP appliances, credential harvesting, lateral movement via SMB/WMI & simultaneous data exfiltration.',
        countermeasures: 'Offline 3-2-1 Immutable Backups, EDR Behavioral Isolation, Privileged Access Workstations & MFA.'
      },
      {
        tier: 'TIER 3 // DISRUPTION & HACKTIVISM',
        name: 'Hacktivist & Botnet DDoS Collectives',
        motivation: 'Ideological disruption, public visibility & service denial against gov/media/finance',
        primaryCats: 'Cat 02 (IoT Botnets), Cat 03 (DDoS / BGP / Spoofing), Cat 06 (Propaganda Amplification)',
        topology: 'Compromised IoT / Cloud Botnet Star Fan-In → L3/L4 Volumetric Flood + L7 HTTP/2 Rapid Reset',
        methodology: 'High-velocity volumetric bursts (>1 Tbps), application-layer request storms & coordinated social-media amplification.',
        countermeasures: 'Cloudflare/Anycast Edge Scrubbing, Rate-Limiting, BGP Flowspec & Automated Bot Challenges.'
      },
      {
        tier: 'TIER 4 // COMMERCIAL / ACCESS BROKERS',
        name: 'Initial Access Brokers & Credential Stuffers',
        motivation: 'Monetizing leaked credentials, session cookies & initial network footholds',
        primaryCats: 'Cat 01 (Exploitation), Cat 04 (Data Breaches), Cat 02 (Info-Stealer Trojans)',
        topology: 'Rotating Residential Proxy Pool → Headless Automated Login Spray → Resale to RaaS / APTs',
        methodology: 'Replaying billions of breached credentials, infostealer session-token theft & automated CVE perimeter scanning.',
        countermeasures: 'Phishing-Resistant FIDO2/Passkeys, Continuous Credential Leak Monitoring & Behavioral Anomaly Detection.'
      },
      {
        tier: 'TIER 5 // UPSTREAM & INSIDER',
        name: 'Supply-Chain & Insider Compromise Actors',
        motivation: 'Bypassing perimeter defenses via trusted vendor updates or privileged internal access',
        primaryCats: 'Cat 01 (Supply-Chain), Cat 04 (Data Manipulation), Cat 05 (Telecom / Grid Sabotage)',
        topology: 'Compromised CI/CD Build Server / Signed Vendor Update Tree → Downstream Enterprise Fan-Out',
        methodology: 'Trojanizing open-source dependencies, stolen contractor credentials & tampering with signed software releases.',
        countermeasures: 'Reproducible Builds, Signed SBOM Attestation, Least-Privilege CI/CD & Hardware Code-Signing HSMs.'
      }
    ],
    militaryDoctrine: {
      overview: 'Joint Multi-Domain Cyberspace Doctrine (aligned with open-source JP 3-12, NATO CCDCOE & MITRE ATT&CK / D3FEND frameworks) synchronizes Cyberspace with Land, Maritime, Air, and Space domains.',
      domains: [
        { domain: 'CYBERSPACE', role: 'Core digital maneuver space — BGP routing, cloud compute, endpoints, C2 & data fabric.' },
        { domain: 'SPACE / SATCOM', role: 'GNSS timing (GPS/Galileo), LEO constellations & ground-station telemetry links.' },
        { domain: 'ELECTROMAGNETIC / RF', role: '5G/4G/3G cellular cores, LoRa mesh repeaters, radar spectrum & EW resilience.' },
        { domain: 'CRITICAL INFRASTRUCTURE', role: 'Purdue Model L0–L5 SCADA/ICS grids, maritime ports, rail dispatch & telecom backbones.' }
      ],
      pillars: [
        {
          name: 'PILLAR 01 // DODIN & DEFENSIVE CYBERSPACE OPERATIONS (DCO)',
          scope: 'Continuous hardening, active threat hunting, SOC/SIEM telemetry fusion, zero-trust enclave isolation & rapid mission recovery under active attack.'
        },
        {
          name: 'PILLAR 02 // CYBER ISR (INTELLIGENCE, SURVEILLANCE & RECONNAISSANCE)',
          scope: 'Passive & sensor-grid mapping of hostile ASN infrastructure, botnet C2 topologies, malware signatures & real-time threat attribution.'
        },
        {
          name: 'PILLAR 03 // MULTI-DOMAIN SYNCHRONIZED RESILIENCE & DETERRENCE',
          scope: 'Coordinating cyber defense with physical, RF, and space-domain protections to preserve Command & Control (C2) continuity against multi-vector strikes.'
        }
      ],
      topologies: [
        { name: 'Hub-and-Spoke C2 Topology', desc: 'Centralized controller directing remote beacons; fast coordination but single-point takedown via IP/ASN sinkholing.' },
        { name: 'Peer-to-Peer (P2P) Mesh C2', desc: 'Decentralized resilient botnet/relay overlay with no single controller; requires behavioral traffic & flow correlation.' },
        { name: 'Fast-Flux / Multi-Hop Proxy Cascade', desc: 'Rapidly rotating DNS A-records & compromised residential/VPS relays masking true origin servers.' },
        { name: 'Purdue Model Defense-in-Depth (ICS/OT)', desc: 'Strict unidirectional security gateways separating Enterprise IT (L4–L5) from DMZ (L3.5) and Industrial Field PLCs (L0–L2).' }
      ]
    }
  };

  // Comprehensive Verified Historical Archive: Real-World Website Defacements & Major Cyber Attacks (1996–2025)
  const CYBER_DEFACEMENTS_AND_ATTACKS_ARCHIVE = [
    // --- REAL-WORLD HISTORICAL WEBSITE DEFACEMENTS ---
    {
      id: 'ARC-DEF-1996',
      year: 1996,
      date: '1996-08-17 / 1996-09-18',
      category: 'defacement',
      categoryLabel: 'WEBSITE DEFACEMENT',
      title: 'U.S. Department of Justice (usdoj.gov) & CIA (cia.gov) Historic Web Defacements',
      targets: 'U.S. Department of Justice & Central Intelligence Agency Public Web Servers',
      domains: 'usdoj[.]gov • cia[.]gov',
      country: 'United States',
      lon: -77.0369,
      lat: 38.9072,
      actor: 'Independent Early Web Hackers (Swedish Hacker Collective for CIA)',
      vector: 'Early CGI Script Misconfiguration & Exposed Web Server Vulnerabilities',
      cve: 'Pre-CVE Era (CGI / NCSA HTTPd Flaws)',
      mitre: 'T1491.002 — External Defacement',
      summary: 'Two of the earliest high-profile government website defacements in internet history. Attackers exploited unpatched early CGI scripts and weak server isolation on public federal web hosts, altering the homepage banners of the Department of Justice and CIA before administrators pulled the servers offline.',
      impact: 'Global media attention forced early federal web teams to separate public web servers from internal agency networks and established baseline web integrity monitoring.',
      defenses: 'Read-only static web roots, strict DMZ separation, File Integrity Monitoring (FIM), and disabling unused CGI modules.'
    },
    {
      id: 'ARC-DEF-1998',
      year: 1998,
      date: '1998-09-13',
      category: 'defacement',
      categoryLabel: 'WEBSITE DEFACEMENT',
      title: 'The New York Times (nytimes.com) Homepage Defacement',
      targets: 'The New York Times Public Web Portal',
      domains: 'nytimes[.]com',
      country: 'United States',
      lon: -73.9903,
      lat: 40.7561,
      actor: 'Hacking For Girlies (HFG)',
      vector: 'Weak Host Trust Relationships & Cracked Unix Password Files',
      cve: 'Weak Credentials / Trusted Host Exploitation',
      mitre: 'T1491.002 / T1078 — Valid Accounts & External Defacement',
      summary: 'Attackers leveraged trust relationships between perimeter systems and cracked password hashes to gain write access to The New York Times web server, replacing the front page with a defacement banner and forcing the newspaper offline for roughly nine hours.',
      impact: 'Nine-hour public website outage at a flagship global news organization; accelerated enterprise adoption of shadow passwords, SSH migration, and isolated publishing pipelines.',
      defenses: 'Eliminate rlogin/trust files, enforce MFA & key-based SSH, and deploy automated immutable static rollbacks.'
    },
    {
      id: 'ARC-DEF-2001',
      year: 2001,
      date: '2001-07-19',
      category: 'defacement',
      categoryLabel: 'MASS DEFACEMENT WORM',
      title: 'Code Red Worm Mass IIS Defacement ("Hacked By Chinese!")',
      targets: '359,000+ Microsoft IIS Web Servers Worldwide & White House IP Target',
      domains: 'whitehouse[.]gov (DDoS target) • 359,000+ IIS hosts',
      country: 'Global',
      lon: -77.0365,
      lat: 38.8977,
      actor: 'Automated Self-Propagating Worm (Code Red v1 / v2)',
      vector: 'Microsoft IIS Indexing Service Buffer Overflow (Memory-Resident Worm)',
      cve: 'CVE-2001-0500 (MS01-033)',
      mitre: 'T1190 / T1491.002 / T1498',
      summary: 'Code Red exploited a buffer overflow in Microsoft IIS 4.0/5.0 Indexing Service DLLs, running entirely in RAM. Infected English-language web servers displayed the famous "Welcome to http://www.worm.com! Hacked By Chinese!" defacement message while coordinating a synchronized DDoS flood against the White House IP address.',
      impact: 'Infected over 359,000 web servers in under 14 hours causing an estimated $2+ billion in remediation and downtime costs worldwide.',
      defenses: 'Memory-safe bounds checking, ASLR/DEP exploit mitigation, automatic emergency patching, and DNS-backed Anycast IP rotation.'
    },
    {
      id: 'ARC-DEF-2009',
      year: 2009,
      date: '2009-12-18',
      category: 'defacement',
      categoryLabel: 'DNS HIJACK DEFACEMENT',
      title: 'Twitter (twitter.com) & Baidu DNS Hijack Defacements',
      targets: 'Twitter.com & Baidu.com Authoritative DNS Records',
      domains: 'twitter[.]com • baidu[.]com',
      country: 'United States / China',
      lon: -122.4194,
      lat: 37.7749,
      actor: 'Iranian Cyber Army',
      vector: 'Domain Registrar Account Compromise & Authoritative DNS Redirection',
      cve: 'Registrar Account Takeover (No Server Breach)',
      mitre: 'T1584.002 / T1491.002 — DNS Hijacking & External Defacement',
      summary: 'Without breaching Twitter or Baidu application servers, attackers compromised domain registrar credentials and altered authoritative NS/A DNS records, redirecting millions of global visitors to an attacker-controlled defacement page for roughly one hour.',
      impact: 'Demonstrated that domain registrars are a critical Tier-0 attack surface capable of defacing even hardened Tier-1 web platforms.',
      defenses: 'Registry Lock, DNSSEC signing, hardware security keys (FIDO2) on registrar accounts, and continuous external DNS drift monitoring.'
    },
    {
      id: 'ARC-DEF-2011',
      year: 2011,
      date: '2011-05-29 / 2011-06-02',
      category: 'defacement',
      categoryLabel: 'WEBSITE DEFACEMENT',
      title: 'LulzSec 50-Day Campaign (PBS.org Defacement & Sony Pictures SQLi)',
      targets: 'PBS NewsHour, SonyPictures.com, InfraGard, Senate.gov Public Subdomains',
      domains: 'pbs[.]org • sonypictures[.]com',
      country: 'United States / Global',
      lon: -77.0886,
      lat: 38.8904,
      actor: 'LulzSec (Anonymous Splinter Collective)',
      vector: 'SQL Injection (SQLi), Unpatched CMS Admin Panels & Weak Passwords',
      cve: 'CWE-89 (SQL Injection)',
      mitre: 'T1190 / T1491.002 / T1530',
      summary: 'During a high-profile 50-day hacktivist campaign, LulzSec exploited classic SQL injection and exposed CMS credentials to deface PBS.org with a fabricated news story and dump over 1 million unencrypted user records from SonyPictures.com.',
      impact: 'Catalyzed mainstream enterprise adoption of parameterized SQL queries, salted password hashing (bcrypt/scrypt), and managed Web Application Firewalls.',
      defenses: 'Strict parameterized queries / ORM binding, WAF SQLi signatures, salted slow password hashes, and MFA on CMS backends.'
    },
    {
      id: 'ARC-DEF-2013-PH',
      year: 2013,
      date: '2013-11-03',
      category: 'defacement',
      categoryLabel: 'GOV DEFACEMENT WAVE',
      title: 'Philippine Government Websites Mass Defacement Wave (Operation Philippines)',
      targets: '30+ Philippine Local Government (LGU), Municipal & National Agency Sub-Portals',
      domains: 'Multiple *.gov[.]ph agency & municipal portals',
      country: 'Philippines',
      lon: 120.9842,
      lat: 14.5995,
      actor: 'Anonymous Philippines (Hacktivist Collective)',
      vector: 'Unpatched WordPress/Joomla CMS Plugins, SQL Injection & Shared Hosting Misconfigurations',
      cve: 'Multiple Unpatched CMS / cPanel Flaws',
      mitre: 'T1190 / T1491.002 — Public Web App Exploit & Defacement',
      summary: 'Coordinated hacktivist protest targeting decentralized Philippine government web servers running outdated CMS builds and shared cPanel hosts. Over 30 agency and municipal homepages were replaced with protest video banners ahead of the November 2013 Million Mask March.',
      impact: 'Prompted the Philippine government to accelerate the Government Web Hosting Service (GWHS) centralization under DOST-ICTO / DICT and strengthen CERT-PH monitoring.',
      defenses: 'Centralized hardened government hosting (GWHS), automated CMS patching, strict CSP headers, and immutable static site delivery.'
    },
    {
      id: 'ARC-DEF-2013-SEA',
      year: 2013,
      date: '2013-08-27',
      category: 'defacement',
      categoryLabel: 'DNS HIJACK DEFACEMENT',
      title: 'Syrian Electronic Army (SEA) Global Media DNS Hijacks & Defacements',
      targets: 'New York Times, Twitter DNS, Associated Press, Financial Times, BBC',
      domains: 'nytimes[.]com • twimg[.]com • ft[.]com',
      country: 'United States / United Kingdom',
      lon: -0.1276,
      lat: 51.5072,
      actor: 'Syrian Electronic Army (SEA)',
      vector: 'Targeted Spear-Phishing Against Domain Registrar Reseller (Melbourne IT) & Staff',
      cve: 'Credential Phishing / Registrar Hijack',
      mitre: 'T1566.002 / T1584.002 / T1491.002',
      summary: 'Using tailored spear-phishing emails against media employees and registrar resellers, SEA hijacked DNS records for nytimes.com and Twitter image CDN domains, briefly displaying defacement pages and hijacking high-trust media social accounts (including the AP tweet that briefly shook the Dow Jones).',
      impact: 'Highlighted supply-chain risk in DNS resellers and caused financial market volatility from hijacked verified media accounts.',
      defenses: 'Hardware FIDO2 MFA for staff & registrars, Registrar Lock, and strict out-of-band verification for DNS changes.'
    },
    {
      id: 'ARC-DEF-2015-MAS',
      year: 2015,
      date: '2015-01-26',
      category: 'defacement',
      categoryLabel: 'DNS HIJACK DEFACEMENT',
      title: 'Malaysia Airlines (malaysiaairlines.com) Global DNS Defacement',
      targets: 'Malaysia Airlines Official Booking & Corporate Domain',
      domains: 'malaysiaairlines[.]com',
      country: 'Malaysia',
      lon: 101.6869,
      lat: 3.1390,
      actor: 'Lizard Squad',
      vector: 'Domain Name System (DNS) Hijacking Redirecting Visitors to Defacement Host',
      cve: 'Authoritative DNS Redirection',
      mitre: 'T1584.002 / T1491.002',
      summary: 'Attackers redirected Malaysia Airlines authoritative DNS records so global visitors attempting to access malaysiaairlines.com were served a Lizard Squad defacement banner ("404 – Plane Not Found") for several hours while airline reservation backends remained intact.',
      impact: 'Global brand disruption across aviation booking traffic without compromising core passenger reservation databases.',
      defenses: 'DNSSEC validation, Registrar Registry Lock, and redundant multi-provider authoritative DNS monitoring.'
    },
    {
      id: 'ARC-DEF-2015-TV5',
      year: 2015,
      date: '2015-04-08',
      category: 'defacement',
      categoryLabel: 'BROADCAST & WEB DEFACEMENT',
      title: 'TV5Monde France Simultaneous Broadcast Blackout & Website Defacement',
      targets: 'TV5Monde 12 Television Channels, Websites & Official Social Media Accounts',
      domains: 'tv5monde[.]com',
      country: 'France',
      lon: 2.3522,
      lat: 48.8566,
      actor: 'APT28 / Sofacy (False-Flag "CyberCaliphate" Persona)',
      vector: 'VPN Credential Compromise, Custom Broadcast Encoder Wiper & Web/Social Defacement',
      cve: 'Network Intrusion + Custom Destructive Firmware Malware',
      mitre: 'T1078 / T1485 / T1491.002',
      summary: 'After months of covert reconnaissance inside TV5Monde networks, attackers simultaneously bricked broadcast encoder hardware across 12 live TV channels and defaced TV5Monde websites and Facebook/Twitter accounts under a false-flag persona.',
      impact: '18-hour television broadcast outage and €5+ million in recovery costs; proved nation-state actors could pair false-flag web defacements with destructive OT sabotage.',
      defenses: 'Network segmentation between IT and broadcast OT, MFA on all VPN/social accounts, and offline bare-metal recovery backups.'
    },
    {
      id: 'ARC-DEF-2020-FDLP',
      year: 2020,
      date: '2020-01-04',
      category: 'defacement',
      categoryLabel: 'GOV DEFACEMENT',
      title: 'U.S. Federal Depository Library Program (fdlp.gov) Defacement',
      targets: 'U.S. Government Publishing Office (GPO) FDLP Public Portal',
      domains: 'fdlp[.]gov',
      country: 'United States',
      lon: -77.0091,
      lat: 38.8999,
      actor: 'Self-Proclaimed "Iran Cyber Security Group Hackers"',
      vector: 'Unpatched Public CMS Vulnerability on Federal Portal',
      cve: 'Unpatched CMS Web Exploit',
      mitre: 'T1190 / T1491.002',
      summary: 'Opportunistic attackers exploited a known unpatched CMS vulnerability on fdlp.gov, replacing the homepage with geopolitical defacement imagery before GPO administrators isolated the server within hours.',
      impact: 'Prompted CISA to issue an advisory urging all federal and state agencies to audit public-facing CMS platforms and patch exposed web servers.',
      defenses: 'CISA KEV patch SLA enforcement, static site generation for public portals, and strict WAF virtual patching.'
    },
    {
      id: 'ARC-DEF-2022-UA',
      year: 2022,
      date: '2022-01-14',
      category: 'defacement',
      categoryLabel: 'GOV MASS DEFACEMENT + WIPER',
      title: 'Ukraine 70+ Government Websites Mass Defacement & WhisperGate Wiper',
      targets: '70+ Ukrainian Ministries (MFA, Education, Treasury, Diia Portal)',
      domains: 'mfa[.]gov[.]ua • mon[.]gov[.]ua • 70+ *.gov[.]ua sites',
      country: 'Ukraine',
      lon: 30.5234,
      lat: 50.4501,
      actor: 'DEV-0586 / Cadet Blizzard (State-Aligned Cyber Operation)',
      vector: 'Supply-Chain CMS Vendor Compromise (OctoberCMS CVE-2021-32648) + WhisperGate MBR Wiper',
      cve: 'CVE-2021-32648 (OctoberCMS Authentication Bypass)',
      mitre: 'T1195 / T1491.002 / T1561.002',
      summary: 'Attackers compromised a shared government web development contractor and exploited CVE-2021-32648 in OctoberCMS to simultaneously deface over 70 Ukrainian government websites with trilingual intimidation messages, serving as cover while deploying the destructive WhisperGate Master Boot Record (MBR) wiper.',
      impact: 'Simultaneous offline disruption of dozens of national ministries weeks before the February 2022 invasion; demonstrated defacement used as psychological cover for destructive wipers.',
      defenses: 'Vendor access isolation, rapid cloud-edge migration, immutable offline backups, and EDR MBR-write blocking.'
    },
    {
      id: 'ARC-DEF-2023-24',
      year: 2024,
      date: '2023–2024',
      category: 'defacement',
      categoryLabel: 'GLOBAL HACKTIVIST DEFACEMENTS',
      title: '2023–2024 Global Pro-Conflict Hacktivist Defacement & DDoS Wave',
      targets: 'Municipal Portals, Regional Utilities, Aviation & Public Sector Sites Across EU, MENA & APAC',
      domains: 'Hundreds of unpatched municipal & CMS portals globally',
      country: 'Global (EU / MENA / APAC)',
      lon: 10.4515,
      lat: 51.1657,
      actor: 'Multiple Hacktivist Collectives (NoName057(16), Anonymous Sudan, CyberAv3ngers, etc.)',
      vector: 'Automated WordPress/Elementor Plugin Exploits, Weak Admin Panels & L7 HTTP/2 Rapid Reset DDoS',
      cve: 'CVE-2023-44487 (HTTP/2 Rapid Reset) + CMS Plugin CVEs',
      mitre: 'T1498 / T1491.002 / T1190',
      summary: 'A sustained global wave of ideologically motivated hacktivist campaigns paired automated CMS defacement scripts with record-breaking HTTP/2 Rapid Reset DDoS floods targeting government, transport, and municipal websites worldwide.',
      impact: 'Repeated short-duration public portal outages and defacements, accelerating global adoption of Anycast WAF scrubbing and automated CMS hardening.',
      defenses: 'HTTP/2 stream reset limits, Cloudflare/Anycast DDoS shielding, zero-exposed CMS admin panels, and strict CSP.'
    },

    // --- REAL-WORLD MAJOR CYBER ATTACKS & INFRASTRUCTURE INCIDENTS ---
    {
      id: 'ARC-MAJ-2010-STUX',
      year: 2010,
      date: '2010-06 (Discovered)',
      category: 'gov_infra',
      categoryLabel: 'CYBER-PHYSICAL ICS ATTACK',
      title: 'Stuxnet — Natanz Nuclear Centrifuge SCADA/PLC Cyber Weapon',
      targets: 'Siemens Step7 / S7-315 & S7-417 Industrial PLCs at Natanz Facility',
      domains: 'Air-Gapped Industrial OT Network (USB Propagation)',
      country: 'Iran',
      lon: 51.7271,
      lat: 33.7244,
      actor: 'Nation-State Advanced Cyber Operation (Widely Attributed to US/Israel Olympic Games)',
      vector: 'Four Windows Zero-Days, Stolen Realtek/JMicron Code-Signing Certificates & PLC Rootkit',
      cve: 'CVE-2010-2568 (LNK), CVE-2010-2729 (Print Spooler), CVE-2010-2743, CVE-2010-3338',
      mitre: 'ICS-T0839 / T0855 — Unauthorized Command Message',
      summary: 'The first documented nation-state cyber-physical weapon. Stuxnet crossed an air-gapped facility via USB flash drives, chained four Windows zero-days with stolen digital driver certificates, silently reprogrammed Siemens frequency-converter PLCs to spin uranium centrifuges beyond physical tolerances, and replayed normal sensor telemetry to operators.',
      impact: 'Physically destroyed roughly 1,000 IR-1 centrifuges and permanently redefined cyber warfare as a kinetic-capable military domain.',
      defenses: 'Strict USB hardware blocking in OT enclaves, cryptographic PLC logic verification, and out-of-band physical safety interlocks.'
    },
    {
      id: 'ARC-MAJ-2014-SONY',
      year: 2014,
      date: '2014-11-24',
      category: 'major_attack',
      categoryLabel: 'DESTRUCTIVE WIPER & EXTORTION',
      title: 'Sony Pictures Entertainment Destructive Wiper & Data Leak',
      targets: 'Sony Pictures Corporate Windows Fleet, Film Vaults & Email Servers',
      domains: 'sonypictures[.]com (Corporate Network)',
      country: 'United States',
      lon: -118.4019,
      lat: 34.0178,
      actor: 'Lazarus Group ("Guardians of Peace" Persona)',
      vector: 'Spear-Phishing, Domain Admin Credential Theft & Custom Destructive SMB Wiper',
      cve: 'Lateral Movement + MBR Wiper Deployment',
      mitre: 'T1561.002 / T1041 — Disk Wipe & Exfiltration',
      summary: 'Attackers spent months mapping Sony Pictures networks, exfiltrated over 100 TB of unreleased films, scripts, and executive emails, and then deployed a custom MBR-wiping worm that displayed a red skull screen across thousands of corporate PCs.',
      impact: 'Destroyed ~70% of corporate laptops/servers, cost $35M+ in direct IT rebuilding, and marked a watershed moment for destructive corporate cyber warfare.',
      defenses: 'Network tiering, Privileged Access Management (PAM), immutable offline backups, and outbound DLP anomaly alerts.'
    },
    {
      id: 'ARC-MAJ-2015-GRID',
      year: 2015,
      date: '2015-12-23 / 2016-12-17',
      category: 'gov_infra',
      categoryLabel: 'POWER GRID ICS ATTACK',
      title: 'Ukraine Power Grid Cyberattacks (BlackEnergy 3 & Industroyer)',
      targets: 'Prykarpattyaoblenergo, Kyivoblenergo & Ukrenergo Electrical Substations',
      domains: 'Regional Energy SCADA / ICS Dispatch Networks',
      country: 'Ukraine',
      lon: 30.5234,
      lat: 50.4501,
      actor: 'Sandworm Team (APT44)',
      vector: 'Spear-Phishing Macros → VPN Lateral Movement → SCADA Breaker Hijack + KillDisk Firmware Brick',
      cve: 'ICS Protocol Abuse (IEC 60870-5-104 / IEC 61850) + KillDisk',
      mitre: 'ICS-T0855 / T0809 — Data Destruction & Breaker Manipulation',
      summary: 'The first publicly confirmed cyberattacks to cause power grid blackouts. In Dec 2015, attackers hijacked operator HMI screens remotely to trip 30 substations while overwriting serial-to-Ethernet converter firmware and flooding call centers with TDoS calls; in Dec 2016, automated Industroyer malware tripped a Kyiv transmission substation.',
      impact: 'Cut electricity to 230,000+ residents in winter 2015 and 20% of Kyiv power capacity in 2016, forcing manual substation switching for months.',
      defenses: 'MFA on all OT VPN bridges, Purdue Model unidirectional gateways, manual-override readiness, and ICS protocol anomaly sensors.'
    },
    {
      id: 'ARC-MAJ-2016-MIRAI',
      year: 2016,
      date: '2016-10-21',
      category: 'major_attack',
      categoryLabel: 'IOT BOTNET DDOS (1.2 TBPS)',
      title: 'Mirai IoT Botnet Record DDoS Attack Against Dyn DNS',
      targets: 'Dyn Managed DNS Infrastructure (Cascading Outage Across Major Web Platforms)',
      domains: 'dyn[.]com • Cascaded to github[.]com, twitter[.]com, reddit[.]com, netflix[.]com',
      country: 'United States / Europe',
      lon: -71.4548,
      lat: 42.9956,
      actor: 'Mirai Botnet Operators (Compromised Consumer IoT Cameras & DVRs)',
      vector: 'Default Telnet Credential Scanning Across 600,000+ IoT Devices → Volumetric DNS Flood',
      cve: 'Default Hardcoded IoT Telnet Credentials',
      mitre: 'T1498.001 / T1583.005 — Botnet Volumetric DDoS',
      summary: 'The Mirai worm scanned the internet for consumer IP cameras, routers, and DVRs using 62 hardcoded factory default Telnet passwords, assembling hundreds of thousands of infected IoT devices to blast Dyn DNS infrastructure with over 1.2 Tbps of synchronized TCP/UDP/DNS query floods.',
      impact: 'Disrupted major websites across North America and Europe for hours and exposed systemic global insecurity in consumer IoT hardware.',
      defenses: 'Multi-provider redundant Anycast DNS, eliminating factory default passwords, BCP38 ingress filtering, and edge DDoS scrubbing.'
    },
    {
      id: 'ARC-MAJ-2016-COMELEC',
      year: 2016,
      date: '2016-03-27',
      category: 'gov_infra',
      categoryLabel: 'GOV DEFACEMENT & DATA BREACH',
      title: 'Philippine COMELEC Website Defacement & "Comeleak" Voter Breach',
      targets: 'Commission on Elections (COMELEC) Public Website & Voter Database',
      domains: 'comelec[.]gov[.]ph',
      country: 'Philippines',
      lon: 120.9736,
      lat: 14.5906,
      actor: 'Anonymous Philippines (Defacement) & LulzSec Pilipinas (Database Dump)',
      vector: 'Web Application / SQL Injection Vulnerabilities on Public Elections Portal',
      cve: 'Web / SQLi Exposure of Unencrypted Voter Tables',
      mitre: 'T1190 / T1491.002 / T1530',
      summary: 'Weeks before the 2016 Philippine national elections, Anonymous Philippines defaced comelec.gov.ph demanding security validation of vote-counting machines; shortly afterward, LulzSec Pilipinas exfiltrated and published a ~340 GB SQL dump containing 55 million registered voter records.',
      impact: 'One of the largest government-held voter data breaches in history; directly galvanized enforcement of the Philippine Data Privacy Act (RA 10173) by the National Privacy Commission (NPC).',
      defenses: 'Strict database isolation from public web servers, encryption at rest for PII, continuous VAPT audits, and WAF shielding.'
    },
    {
      id: 'ARC-MAJ-2017-WANNACRY',
      year: 2017,
      date: '2017-05-12',
      category: 'supply_ransom',
      categoryLabel: 'GLOBAL RANSOMWARE WORM',
      title: 'WannaCry Global Ransomware Cryptoworm (EternalBlue MS17-010)',
      targets: '230,000+ Windows Systems Across 150 Countries (UK NHS Hospitals, Telefónica, FedEx)',
      domains: 'Global SMB Port 445 Worm Propagation',
      country: 'Global (150+ Countries)',
      lon: -0.1276,
      lat: 51.5072,
      actor: 'Lazarus Group (Attributed by UK NCSC & US Agencies)',
      vector: 'SMBv1 Remote Code Execution Exploit (EternalBlue MS17-010) Self-Propagating Ransomware',
      cve: 'CVE-2017-0144 (MS17-010 EternalBlue)',
      mitre: 'T1210 / T1486 — Lateral Exploitation & Data Encryption',
      summary: 'WannaCry weaponized the leaked EternalBlue SMBv1 exploit to spread automatically across unpatched Windows networks worldwide without user clicks. Spreading slowed abruptly after security researcher Marcus Hutchins discovered and sinkholed an unregistered kill-switch domain hardcoded inside the binary.',
      impact: 'Crippled 80+ UK NHS hospital trusts (canceling 19,000+ appointments), disrupted global logistics & telecoms, and caused ~$4B in damages.',
      defenses: 'Disable SMBv1, block TCP/445 at perimeters, rapid OS security patching, and immutable offline backups.'
    },
    {
      id: 'ARC-MAJ-2017-NOTPETYA',
      year: 2017,
      date: '2017-06-27',
      category: 'supply_ransom',
      categoryLabel: 'SUPPLY-CHAIN DESTRUCTIVE WIPER',
      title: 'NotPetya — Most Costly Destructive Supply-Chain Cyberattack ($10B+)',
      targets: 'Ukraine Infrastructure & Global Multinationals (Maersk, Merck, TNT Express, Saint-Gobain)',
      domains: 'M.E.Doc Accounting Update Server (Supply-Chain Trojan)',
      country: 'Ukraine / Global',
      lon: 30.5234,
      lat: 50.4501,
      actor: 'Sandworm Team (Russian GRU Unit 74455 Attribution)',
      vector: 'Trojanized M.E.Doc Software Update + EternalBlue + Mimikatz Credential Dumping → Irreversible Disk Wiper',
      cve: 'CVE-2017-0144 / CVE-2017-0145 + Supply-Chain Poisoning',
      mitre: 'T1195.002 / T1561.002 — Supply Chain & Irreversible Disk Wipe',
      summary: 'Disguised visually as Petya ransomware, NotPetya was actually a pure destructive wiper with an unrecoverable encryption key. Injected into updates for Ukrainian tax software M.E.Doc, it spread automatically via EternalBlue and stolen Active Directory credentials across multinational corporate WANs in minutes.',
      impact: 'Estimated $10+ billion in global damages; forced shipping giant Maersk to rebuild 4,000 servers and 45,000 PCs from a single offline domain controller in Ghana.',
      defenses: 'Strict regional WAN segmentation, offline AD domain controller backups, signed build verification, and disabling NTLM/credential caching.'
    },
    {
      id: 'ARC-MAJ-2020-SOLARWINDS',
      year: 2020,
      date: '2020-12-13 (Disclosed)',
      category: 'supply_ransom',
      categoryLabel: 'SUPPLY-CHAIN ESPIONAGE',
      title: 'SolarWinds Orion Supply-Chain Compromise (SUNBURST)',
      targets: '18,000+ SolarWinds Orion Customers Including Fortune 500 & 9 U.S. Federal Agencies',
      domains: 'solarwinds[.]com (Build Pipeline Compromise)',
      country: 'United States / Global',
      lon: -97.7431,
      lat: 30.2672,
      actor: 'APT29 / Cozy Bear / Midnight Blizzard',
      vector: 'CI/CD Build-System Injection Signing Trojanized Orion Software Updates (SUNBURST Backdoor)',
      cve: 'Supply-Chain Signed Update Compromise',
      mitre: 'T1195.002 / T1071.004 — Supply Chain & DNS C2',
      summary: 'Attackers breached SolarWinds build infrastructure and silently injected the SUNBURST backdoor directly into compiled, digitally signed Orion IT monitoring updates. Around 18,000 organizations downloaded the signed update, allowing stealthy selective follow-on espionage against high-value government and cybersecurity targets.',
      impact: 'Redefined modern software supply-chain security, triggering U.S. Executive Order 14028 mandating SBOMs, Zero Trust, and reproducible builds.',
      defenses: 'Ephemeral reproducible CI/CD pipelines, Hardware HSM signing verification, SBOM auditing, and egress DNS/TLS inspection.'
    },
    {
      id: 'ARC-MAJ-2021-COLONIAL',
      year: 2021,
      date: '2021-05-07',
      category: 'gov_infra',
      categoryLabel: 'CRITICAL INFRA RANSOMWARE',
      title: 'Colonial Pipeline Ransomware Shutdown (DarkSide)',
      targets: 'Colonial Pipeline — 5,500-Mile U.S. East Coast Fuel Pipeline Billing & IT Core',
      domains: 'colpipe[.]com (Legacy VPN Entry)',
      country: 'United States',
      lon: -84.2941,
      lat: 34.0754,
      actor: 'DarkSide Ransomware-as-a-Service (RaaS)',
      vector: 'Single Leaked Legacy VPN Account Password Without Multi-Factor Authentication (MFA)',
      cve: 'Credential Reuse / Missing MFA on VPN',
      mitre: 'T1078 / T1486 — Valid Accounts & Ransomware Encryption',
      summary: 'Using one compromised password for an inactive legacy VPN profile lacking MFA, DarkSide affiliates breached Colonial Pipeline IT billing systems and deployed ransomware. Out of precaution to protect OT pipeline controls, operators shut down fuel transport across the U.S. East Coast for six days.',
      impact: 'Halted ~45% of East Coast jet fuel/gasoline supply, causing regional fuel shortages and prompting mandatory TSA pipeline cybersecurity directives.',
      defenses: 'Enforce phishing-resistant MFA on 100% of VPNs, disable dormant accounts immediately, and maintain strict IT/OT operational isolation.'
    },
    {
      id: 'ARC-MAJ-2021-LOG4J',
      year: 2021,
      date: '2021-12-09',
      category: 'major_attack',
      categoryLabel: 'GLOBAL ZERO-DAY RCE (CVSS 10.0)',
      title: 'Log4Shell (CVE-2021-44228) Global Apache Log4j Zero-Day Crisis',
      targets: 'Millions of Enterprise Java Applications, Cloud Services & Appliances Worldwide',
      domains: 'Global Internet-Wide Mass Exploitation',
      country: 'Global',
      lon: 8.6821,
      lat: 50.1109,
      actor: 'Mass Automated Exploitation (APT Groups, Ransomware Operators & Cryptominers)',
      vector: 'Unauthenticated JNDI/LDAP Remote Code Execution via Logged User-Controlled Strings',
      cve: 'CVE-2021-44228 (CVSS 10.0 Critical)',
      mitre: 'T1190 / T1059 — Exploit Public-Facing Application',
      summary: 'A single malicious string (`${jndi:ldap://...}`) passed via HTTP headers, User-Agent, or form fields forced vulnerable Apache Log4j2 Java loggers to fetch and execute arbitrary remote code. Mass internet scanning began within hours of public disclosure.',
      impact: 'Considered one of the most pervasive open-source software vulnerabilities ever recorded, requiring emergency patching across virtually every major cloud and enterprise stack.',
      defenses: 'Upgrade Log4j >= 2.17.1, maintain live SBOM dependency inventories, restrict outbound server LDAP/RMI egress, and deploy WAF rules.'
    },
    {
      id: 'ARC-MAJ-2023-PHILHEALTH',
      year: 2023,
      date: '2023-09-22',
      category: 'gov_infra',
      categoryLabel: 'PH GOV HEALTH RANSOMWARE',
      title: 'PhilHealth (Philippine Health Insurance Corp.) Medusa Ransomware Attack',
      targets: 'PhilHealth Workstations, Member Portal & Regional Claims Infrastructure',
      domains: 'philhealth[.]gov[.]ph',
      country: 'Philippines',
      lon: 121.0598,
      lat: 14.5818,
      actor: 'Medusa Ransomware Group',
      vector: 'Ransomware Intrusion Encrypting Endpoints & Exfiltrating ~600–734 GB of Claims/Member Data',
      cve: 'Endpoint/Perimeter Compromise & Double Extortion',
      mitre: 'T1486 / T1567 — Data Encrypted & Exfiltrated',
      summary: 'Medusa ransomware operators infiltrated PhilHealth corporate workstations, encrypted files, forced public portals offline for containment, demanded $300,000 ransom (which the Philippine government refused to pay), and subsequently leaked hundreds of gigabytes of member/employee data.',
      impact: 'Major Philippine public-health cybersecurity watershed accelerating national antivirus/EDR licensing compliance, DICT/NPC audits, and Zero-Trust government modernization.',
      defenses: 'Continuous paid EDR/XDR coverage on all workstations, MFA everywhere, strict database segmentation, and verified offline backups.'
    },
    {
      id: 'ARC-MAJ-2023-MOVEIT',
      year: 2023,
      date: '2023-05-31',
      category: 'supply_ransom',
      categoryLabel: 'ZERO-DAY MASS EXPLOITATION',
      title: 'MOVEit Transfer Zero-Day Mass Breach (Cl0p — 2,700+ Organizations)',
      targets: '2,700+ Enterprises, Banks, Airlines & Government Agencies (BBC, British Airways, US DOE, Shell)',
      domains: 'Global Managed File Transfer (MFT) Appliances',
      country: 'Global (US / UK / EU)',
      lon: -71.0589,
      lat: 42.3601,
      actor: 'Cl0p Ransomware / Extortion Group',
      vector: 'Zero-Day SQL Injection in Progress MOVEit Transfer Deploying LEMURLOOT Webshell',
      cve: 'CVE-2023-34362 (CVSS 9.8 Critical)',
      mitre: 'T1190 / T1505.003 / T1567',
      summary: 'Cl0p exploited a previously unknown SQL injection zero-day in MOVEit Transfer web applications to drop the LEMURLOOT ASPX webshell and rapidly exfiltrate sensitive enterprise files from over 2,700 organizations worldwide without deploying traditional file encryption.',
      impact: 'Exposed personal records of over 95 million individuals globally and cemented pure data-theft extortion via edge-appliance zero-days as a dominant threat model.',
      defenses: 'Isolate MFT appliances behind WAF/VPN, monitor web directories for unauthorized webshells, and enforce rapid zero-day isolation playbooks.'
    }
  ];

  global.FS_WORLD_OSINT_DATA = Object.freeze({
    ATTACK_TYPES_EXPLAINED,
    RECENT_BREACHES_2025_2026,
    ROAD_EXPRESSWAY_ROUTES,
    TRAIN_STATIONS,
    WORLD_POIS,
    WORLD_CAPITALS_REGIONS,
    CYBER_WARFARE_DOCTRINE,
    CYBER_DEFACEMENTS_AND_ATTACKS_ARCHIVE
  });
})(window);
