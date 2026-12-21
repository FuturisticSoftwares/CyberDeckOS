/* ============================================================================
 * FuturisticSoftwares // Verified Global Website Headquarters, Regional HQs
 * & Physical Data Center / Database Infrastructure Registry
 *
 * Strictly public, verifiable corporate headquarters & published data center
 * campus locations (zero private residential data, zero simulated points).
 * Used jointly by GOD'S EYE 3D OSINT (static & live) and backend/server.mjs.
 * ============================================================================ */
(function initWebsiteInfraRegistry(root) {
  const REGISTRY = {
    'google.com': {
      org: 'Google LLC / Alphabet Inc.',
      aliases: ['www.google.com', 'youtube.com', 'gmail.com', 'cloud.google.com', 'alphabet.com', 'abc.xyz', 'android.com', 'google.com.ph'],
      asn: 'AS15169',
      sites: [
        { role: 'MAIN HEADQUARTERS', name: 'Googleplex — Alphabet Global Headquarters', address: '1600 Amphitheatre Parkway, Mountain View, CA 94043, USA', city: 'Mountain View', state: 'California', country: 'United States', lat: 37.422066, lon: -122.084090, info: 'Global Corporate HQ, Core Search & AI Engineering Campus' },
        { role: 'DATA CENTER', name: 'Google Council Bluffs Hyperscale Data Center', address: '15001 S 25th St, Council Bluffs, IA 51501, USA', city: 'Council Bluffs', state: 'Iowa', country: 'United States', lat: 41.158300, lon: -95.847700, info: 'Flagship US Central Cloud & Core Search Database Campus (us-central1)' },
        { role: 'DATA CENTER', name: 'Google The Dalles Hyperscale Data Center', address: '2600 Bargeway Rd, The Dalles, OR 97058, USA', city: 'The Dalles', state: 'Oregon', country: 'United States', lat: 45.631900, lon: -121.201600, info: 'US West Cloud & Hydro-Powered Data Center Campus (us-west1)' },
        { role: 'DATA CENTER', name: 'Google Mayes County Data Center', address: '5498 Webb St, Pryor, OK 74361, USA', city: 'Pryor', state: 'Oklahoma', country: 'United States', lat: 36.242600, lon: -95.329200, info: 'MidAmerica Industrial Park Hyperscale Server Campus' },
        { role: 'DATA CENTER', name: 'Google Moncks Corner Data Center', address: '428 Cypress Gardens Rd, Moncks Corner, SC 29461, USA', city: 'Moncks Corner', state: 'South Carolina', country: 'United States', lat: 33.149600, lon: -80.043400, info: 'US East Cloud & Database Cluster (us-east1)' },
        { role: 'DATA CENTER', name: 'Google Hamina Seawater-Cooled Data Center', address: 'Summan Paperitehtaantie, 49420 Hamina, Finland', city: 'Hamina', state: 'Kymenlaakso', country: 'Finland', lat: 60.537800, lon: 27.116700, info: 'Europe North Seawater-Cooled Cloud & Database Campus (europe-north1)' },
        { role: 'DATA CENTER', name: 'Google St. Ghislain Data Center', address: 'Rue de Ghlin, 7331 Saint-Ghislain, Belgium', city: 'Saint-Ghislain', state: 'Wallonia', country: 'Belgium', lat: 50.470600, lon: 3.864400, info: 'Europe West Core Server Campus (europe-west1)' },
        { role: 'DATA CENTER', name: 'Google Jurong West Singapore Data Center', address: '2 Lok Yang Way, Jurong West, Singapore 628624', city: 'Singapore', state: 'West Region', country: 'Singapore', lat: 1.351400, lon: 103.694700, info: 'Southeast Asia Hyperscale Data Center (asia-southeast1)' },
        { role: 'DATA CENTER', name: 'Google Changhua Coastal Data Center', address: 'Changbin Industrial Park, Xianxi Township, Changhua County, Taiwan', city: 'Changhua', state: 'Taiwan', country: 'Taiwan', lat: 24.139400, lon: 120.427500, info: 'Asia East Core Database & Cloud Campus (asia-east1)' },
        { role: 'REGIONAL HQ', name: 'Google EMEA Headquarters (Dublin)', address: 'Barrow Street, Grand Canal Dock, Dublin 4, Ireland', city: 'Dublin', state: 'Leinster', country: 'Ireland', lat: 53.339688, lon: -6.236688, info: 'European, Middle East & Africa Regional Headquarters' },
        { role: 'REGIONAL HQ', name: 'Google APAC Headquarters (Singapore)', address: '70 Pasir Panjang Rd, Mapletree Business City II, Singapore 117371', city: 'Singapore', state: 'Central Region', country: 'Singapore', lat: 1.276100, lon: 103.799500, info: 'Asia-Pacific Regional Headquarters' },
        { role: 'REGIONAL OFFICE', name: 'Google Philippines Office (BGC)', address: 'Seven/NEO Building, 5th Ave, Bonifacio Global City, Taguig, Philippines', city: 'Taguig', state: 'Metro Manila', country: 'Philippines', lat: 14.550300, lon: 121.047200, info: 'Google Philippines Regional Operations Office' }
      ]
    },
    'facebook.com': {
      org: 'Meta Platforms, Inc. (Facebook / Instagram / WhatsApp)',
      aliases: ['www.facebook.com', 'fb.com', 'meta.com', 'instagram.com', 'whatsapp.com', 'messenger.com', 'threads.net'],
      asn: 'AS32934',
      sites: [
        { role: 'MAIN HEADQUARTERS', name: 'Meta / Facebook Global Headquarters (MPK)', address: '1 Hacker Way, Menlo Park, CA 94025, USA', city: 'Menlo Park', state: 'California', country: 'United States', lat: 37.484722, lon: -122.148333, info: 'Global Main Corporate HQ — Facebook, Instagram, WhatsApp & Reality Labs' },
        { role: 'DATA CENTER', name: 'Meta Prineville Data Center', address: '735 SW Connect Way, Prineville, OR 97754, USA', city: 'Prineville', state: 'Oregon', country: 'United States', lat: 44.281600, lon: -120.892700, info: 'Meta First Custom Open Compute Hyperscale Data Center Campus' },
        { role: 'DATA CENTER', name: 'Meta Forest City Data Center', address: '600 Social Circle, Forest City, NC 28043, USA', city: 'Forest City', state: 'North Carolina', country: 'United States', lat: 35.302500, lon: -81.894600, info: 'US East Social Graph & Media Storage Data Center' },
        { role: 'DATA CENTER', name: 'Meta Altoona Data Center', address: '100 Share Way NW, Altoona, IA 50009, USA', city: 'Altoona', state: 'Iowa', country: 'United States', lat: 41.662600, lon: -93.495900, info: 'US Midwest Hyperscale AI & Database Server Campus' },
        { role: 'DATA CENTER', name: 'Meta Fort Worth Data Center', address: '4500 Like Way, Fort Worth, TX 76177, USA', city: 'Fort Worth', state: 'Texas', country: 'United States', lat: 32.971800, lon: -97.309100, info: '100% Wind-Powered US South Data Center Campus' },
        { role: 'DATA CENTER', name: 'Meta Luleå Arctic Data Center', address: 'Datavägen 1, 977 54 Luleå, Sweden', city: 'Luleå', state: 'Norrbotten', country: 'Sweden', lat: 65.617700, lon: 22.140000, info: 'Sub-Arctic Hydro-Powered European Core Database Center' },
        { role: 'DATA CENTER', name: 'Meta Clonee Data Center', address: 'Portan, Clonee, Co. Meath, Ireland', city: 'Clonee', state: 'Meath', country: 'Ireland', lat: 53.419300, lon: -6.425200, info: 'European Wind-Powered Hyperscale Server Campus' },
        { role: 'DATA CENTER', name: 'Meta Odense Data Center', address: 'Tietgenbyen, 5220 Odense SØ, Denmark', city: 'Odense', state: 'Southern Denmark', country: 'Denmark', lat: 55.360900, lon: 10.464800, info: 'Nordic Renewable-Energy Hyperscale Data Center' },
        { role: 'DATA CENTER', name: 'Meta Singapore Data Center (Tanjong Kling)', address: '11 Tanjong Kling Rd, Singapore 628040', city: 'Singapore', state: 'West Region', country: 'Singapore', lat: 1.310600, lon: 103.702400, info: '11-Story Asia-Pacific Core Hyperscale Data Center Campus' },
        { role: 'REGIONAL HQ', name: 'Meta International / EMEA Headquarters', address: 'Fibonacci Square, Ballsbridge, Dublin 4, Ireland', city: 'Dublin', state: 'Leinster', country: 'Ireland', lat: 53.329200, lon: -6.229800, info: 'Meta International & European Regional HQ' },
        { role: 'REGIONAL HQ', name: 'Meta APAC Headquarters (Marina One)', address: '9 Straits View, Marina One West Tower, Singapore 018937', city: 'Singapore', state: 'Central Region', country: 'Singapore', lat: 1.277700, lon: 103.853500, info: 'Asia-Pacific Regional Headquarters' },
        { role: 'REGIONAL OFFICE', name: 'Meta Philippines Office (BGC)', address: 'One Bonifacio High Street, 5th Ave, Taguig, Philippines', city: 'Taguig', state: 'Metro Manila', country: 'Philippines', lat: 14.551300, lon: 121.046800, info: 'Meta / Facebook Philippines Operations Office' }
      ]
    },
    'microsoft.com': {
      org: 'Microsoft Corporation (Azure / GitHub / LinkedIn)',
      aliases: ['www.microsoft.com', 'azure.com', 'azure.microsoft.com', 'bing.com', 'outlook.com', 'live.com', 'office.com', 'xbox.com', 'linkedin.com'],
      asn: 'AS8075',
      sites: [
        { role: 'MAIN HEADQUARTERS', name: 'Microsoft Redmond Global Headquarters', address: 'One Microsoft Way, Redmond, WA 98052, USA', city: 'Redmond', state: 'Washington', country: 'United States', lat: 47.642300, lon: -122.136900, info: 'Global Corporate HQ & Core OS / Azure Engineering Campus' },
        { role: 'DATA CENTER', name: 'Microsoft Azure Quincy Data Center', address: '1515 Road U NW, Quincy, WA 98848, USA', city: 'Quincy', state: 'Washington', country: 'United States', lat: 47.234300, lon: -119.882500, info: 'Azure West US 2 Core Hyperscale Campus' },
        { role: 'DATA CENTER', name: 'Microsoft Azure Boydton Virginia Data Center', address: '101 Herbert Dr, Boydton, VA 23917, USA', city: 'Boydton', state: 'Virginia', country: 'United States', lat: 36.654000, lon: -78.374900, info: 'Azure East US 2 Flagship Cloud & Database Campus' },
        { role: 'DATA CENTER', name: 'Microsoft Azure Des Moines Data Center', address: '8855 Grand Ave, West Des Moines, IA 50266, USA', city: 'West Des Moines', state: 'Iowa', country: 'United States', lat: 41.556700, lon: -93.832100, info: 'Azure Central US Hyperscale AI & Cloud Campus' },
        { role: 'DATA CENTER', name: 'Microsoft Azure Dublin Data Center', address: 'Grange Castle Business Park, Clondalkin, Dublin 22, Ireland', city: 'Dublin', state: 'Leinster', country: 'Ireland', lat: 53.321200, lon: -6.432600, info: 'Azure North Europe Core Data Center Campus' },
        { role: 'DATA CENTER', name: 'Microsoft Azure Middenmeer Data Center', address: 'Agriport A7, Middenmeer, Netherlands', city: 'Middenmeer', state: 'North Holland', country: 'Netherlands', lat: 52.810500, lon: 4.996400, info: 'Azure West Europe Hyperscale Cloud Campus' },
        { role: 'DATA CENTER', name: 'Microsoft Azure Singapore Data Center', address: 'Jurong Industrial Estate, Singapore', city: 'Singapore', state: 'West Region', country: 'Singapore', lat: 1.326600, lon: 103.681100, info: 'Azure Southeast Asia Core Cloud & Database Region' },
        { role: 'REGIONAL OFFICE', name: 'Microsoft Philippines HQ (Makati)', address: '6750 Ayala Avenue, Makati City, Metro Manila, Philippines', city: 'Makati', state: 'Metro Manila', country: 'Philippines', lat: 14.552800, lon: 121.023800, info: 'Microsoft Philippines Country Office' }
      ]
    },
    'github.com': {
      org: 'GitHub, Inc. (Microsoft Subsidiary)',
      aliases: ['www.github.com', 'github.io', 'raw.githubusercontent.com', 'api.github.com'],
      asn: 'AS36459',
      sites: [
        { role: 'MAIN HEADQUARTERS', name: 'GitHub Global Headquarters', address: '88 Colin P Kelly Jr St, San Francisco, CA 94107, USA', city: 'San Francisco', state: 'California', country: 'United States', lat: 37.782267, lon: -122.391248, info: 'GitHub Global HQ (SoMa, San Francisco)' },
        { role: 'DATA CENTER', name: 'GitHub / Azure US East Ashburn Core Servers', address: 'Ashburn Data Center Alley, Loudoun County, VA 20147, USA', city: 'Ashburn', state: 'Virginia', country: 'United States', lat: 39.043757, lon: -77.487442, info: 'Primary Git Repository & Actions Server Cluster (US-East)' },
        { role: 'DATA CENTER', name: 'GitHub / Azure West US Core Servers', address: 'Quincy / Seattle Cloud Cluster, WA, USA', city: 'Quincy', state: 'Washington', country: 'United States', lat: 47.234300, lon: -119.882500, info: 'Secondary Replication & GitHub Pages CDN Origin' },
        { role: 'DATA CENTER', name: 'GitHub European Cloud & CDN Edge (Netherlands)', address: 'Amsterdam / Middenmeer, Netherlands', city: 'Amsterdam', state: 'North Holland', country: 'Netherlands', lat: 52.367600, lon: 4.904100, info: 'EU Data Residency & Fastly Edge PoP' }
      ]
    },
    'amazon.com': {
      org: 'Amazon.com, Inc. & Amazon Web Services (AWS)',
      aliases: ['www.amazon.com', 'aws.amazon.com', 'twitch.tv', 'primevideo.com'],
      asn: 'AS16509',
      sites: [
        { role: 'MAIN HEADQUARTERS', name: 'Amazon Global Headquarters (Day 1 / Spheres)', address: '410 Terry Ave N, Seattle, WA 98109, USA', city: 'Seattle', state: 'Washington', country: 'United States', lat: 47.622460, lon: -122.336775, info: 'Amazon Global Main Corporate Headquarters' },
        { role: 'REGIONAL HQ', name: 'Amazon HQ2 (Arlington, Virginia)', address: '1770 Crystal Dr, Arlington, VA 22202, USA', city: 'Arlington', state: 'Virginia', country: 'United States', lat: 38.858800, lon: -77.050500, info: 'Amazon Second North American Headquarters (Metropolitan Park)' },
        { role: 'DATA CENTER', name: 'AWS us-east-1 (Ashburn Data Center Alley)', address: '21500 Loudoun County Pkwy, Ashburn, VA 20147, USA', city: 'Ashburn', state: 'Virginia', country: 'United States', lat: 39.043757, lon: -77.487442, info: 'World Largest Cloud Data Center Concentration (us-east-1)' },
        { role: 'DATA CENTER', name: 'AWS us-west-2 (Boardman / Umatilla, Oregon)', address: 'Boardman Industrial Park, Boardman, OR 97818, USA', city: 'Boardman', state: 'Oregon', country: 'United States', lat: 45.839900, lon: -119.700600, info: 'AWS US West Core Cloud & S3 Data Center Cluster' },
        { role: 'DATA CENTER', name: 'AWS eu-west-1 (Dublin, Ireland)', address: 'Tallaght & Blanchardstown, Dublin, Ireland', city: 'Dublin', state: 'Leinster', country: 'Ireland', lat: 53.290300, lon: -6.382200, info: 'AWS Primary European Cloud Region' },
        { role: 'DATA CENTER', name: 'AWS eu-central-1 (Frankfurt, Germany)', address: 'Hanauer Landstraße, Frankfurt am Main, Germany', city: 'Frankfurt', state: 'Hesse', country: 'Germany', lat: 50.118000, lon: 8.716000, info: 'AWS Central Europe Core Server Region' },
        { role: 'DATA CENTER', name: 'AWS ap-southeast-1 (Singapore)', address: 'Jurong & Loyang Data Center Parks, Singapore', city: 'Singapore', state: 'East Region', country: 'Singapore', lat: 1.373600, lon: 103.967500, info: 'AWS Southeast Asia Primary Cloud Hub' },
        { role: 'DATA CENTER', name: 'AWS ap-northeast-1 (Tokyo, Japan)', address: 'Inzai / Chiba & Tokyo Bay Data Center Corridor, Japan', city: 'Tokyo', state: 'Tokyo', country: 'Japan', lat: 35.803700, lon: 140.132800, info: 'AWS Japan Cloud & Database Region' }
      ]
    },
    'apple.com': {
      org: 'Apple Inc.',
      aliases: ['www.apple.com', 'icloud.com', 'itunes.com'],
      asn: 'AS714',
      sites: [
        { role: 'MAIN HEADQUARTERS', name: 'Apple Park — Global Headquarters', address: 'One Apple Park Way, Cupertino, CA 95014, USA', city: 'Cupertino', state: 'California', country: 'United States', lat: 37.334606, lon: -122.009102, info: 'Apple Global Main Corporate Headquarters (The Ring)' },
        { role: 'DATA CENTER', name: 'Apple Maiden Data Center (iCloud Core)', address: '5977 Startown Rd, Maiden, NC 28650, USA', city: 'Maiden', state: 'North Carolina', country: 'United States', lat: 35.588800, lon: -81.261200, info: 'Solar-Powered Flagship iCloud & App Store Data Center' },
        { role: 'DATA CENTER', name: 'Apple Mesa Global Command Center', address: '3740 S Signal Butte Rd, Mesa, AZ 85212, USA', city: 'Mesa', state: 'Arizona', country: 'United States', lat: 33.346800, lon: -111.601200, info: 'Apple Global Data Network Command Center' },
        { role: 'DATA CENTER', name: 'Apple Reno Technology Park Data Center', address: '8100 Innovation Dr, Sparks, NV 89434, USA', city: 'Reno', state: 'Nevada', country: 'United States', lat: 39.546900, lon: -119.512500, info: 'iCloud West Coast Storage & Compute Campus' },
        { role: 'DATA CENTER', name: 'Apple Viborg European Data Center', address: 'Foulumvej, 8830 Tjele, Viborg, Denmark', city: 'Viborg', state: 'Central Denmark', country: 'Denmark', lat: 56.494400, lon: 9.575000, info: '100% Renewable European iCloud & Siri Data Center' },
        { role: 'REGIONAL HQ', name: 'Apple European Headquarters (Cork)', address: 'Hollyhill Industrial Estate, Cork, Ireland', city: 'Cork', state: 'Munster', country: 'Ireland', lat: 51.908200, lon: -8.504800, info: 'Apple EMEA Operations Headquarters' }
      ]
    },
    'cloudflare.com': {
      org: 'Cloudflare, Inc.',
      aliases: ['www.cloudflare.com', '1.1.1.1', 'workers.dev', 'pages.dev'],
      asn: 'AS13335',
      sites: [
        { role: 'MAIN HEADQUARTERS', name: 'Cloudflare Global Headquarters', address: '101 Townsend St, San Francisco, CA 94107, USA', city: 'San Francisco', state: 'California', country: 'United States', lat: 37.780300, lon: -122.390500, info: 'Global Corporate HQ — Anycast Edge, Zero-Trust & DDoS Mitigation' },
        { role: 'REGIONAL HQ', name: 'Cloudflare EMEA Headquarters (London)', address: 'County Hall, Belvedere Rd, London SE1 7PB, UK', city: 'London', state: 'England', country: 'United Kingdom', lat: 51.501900, lon: -0.118600, info: 'European Regional HQ & Threat Intelligence Operations' },
        { role: 'REGIONAL HQ', name: 'Cloudflare APAC Headquarters (Singapore)', address: '182 Cecil St, Frasers Tower, Singapore 069547', city: 'Singapore', state: 'Central Region', country: 'Singapore', lat: 1.277500, lon: 103.847300, info: 'Asia-Pacific Regional HQ & Core Anycast Hub' },
        { role: 'DATA CENTER', name: 'Cloudflare Ashburn Anycast Core PoP (IAD)', address: 'Equinix DC11, Ashburn, VA 20147, USA', city: 'Ashburn', state: 'Virginia', country: 'United States', lat: 39.016100, lon: -77.459000, info: 'Primary North America Anycast Scrubbing & R2 Storage Hub' },
        { role: 'DATA CENTER', name: 'Cloudflare Manila Edge PoP (MNL)', address: 'Makati / Vitro Pasig IXP Colocation, Metro Manila, Philippines', city: 'Makati', state: 'Metro Manila', country: 'Philippines', lat: 14.554700, lon: 121.024400, info: 'Philippine Anycast Edge PoP & 1.1.1.1 Resolver Node' },
        { role: 'DATA CENTER', name: 'Cloudflare Frankfurt Edge PoP (FRA)', address: 'DE-CIX / Interxion Campus, Frankfurt, Germany', city: 'Frankfurt', state: 'Hesse', country: 'Germany', lat: 50.119000, lon: 8.732000, info: 'European High-Capacity Anycast Hub' }
      ]
    },
    'openai.com': {
      org: 'OpenAI, Inc.',
      aliases: ['www.openai.com', 'chatgpt.com', 'api.openai.com'],
      asn: 'AS20473',
      sites: [
        { role: 'MAIN HEADQUARTERS', name: 'OpenAI Global Headquarters', address: '3180 18th St (Pioneer Building) & 1455 3rd St, San Francisco, CA 94110, USA', city: 'San Francisco', state: 'California', country: 'United States', lat: 37.762300, lon: -122.414800, info: 'OpenAI Research & Engineering Global HQ' },
        { role: 'DATA CENTER', name: 'OpenAI / Azure AI Supercomputer Cluster (Iowa)', address: 'West Des Moines AI Supercompute Region, IA, USA', city: 'West Des Moines', state: 'Iowa', country: 'United States', lat: 41.556700, lon: -93.832100, info: 'Core AI Training & ChatGPT Inference Supercompute Cluster' },
        { role: 'DATA CENTER', name: 'OpenAI Stargate / Texas AI Campus (Abilene)', address: 'Abilene, Taylor County, TX, USA', city: 'Abilene', state: 'Texas', country: 'United States', lat: 32.495000, lon: -99.733100, info: 'Next-Gen AI Infrastructure & GPU Data Center Campus' },
        { role: 'REGIONAL HQ', name: 'OpenAI EMEA Office (Dublin & London)', address: 'Dublin 2, Ireland', city: 'Dublin', state: 'Leinster', country: 'Ireland', lat: 53.341800, lon: -6.254500, info: 'European Regional Operations Hub' },
        { role: 'REGIONAL OFFICE', name: 'OpenAI Japan Office (Tokyo)', address: 'Marunouchi, Chiyoda-ku, Tokyo, Japan', city: 'Tokyo', state: 'Tokyo', country: 'Japan', lat: 35.681200, lon: 139.767100, info: 'First Asia-Pacific Engineering & Enterprise Office' }
      ]
    },
    'tiktok.com': {
      org: 'TikTok / ByteDance Ltd.',
      aliases: ['www.tiktok.com', 'bytedance.com', 'douyin.com'],
      asn: 'AS138699',
      sites: [
        { role: 'MAIN HEADQUARTERS', name: 'TikTok Global Operational HQ (Singapore)', address: 'One Raffles Quay, North Tower, Singapore 048583', city: 'Singapore', state: 'Central Region', country: 'Singapore', lat: 1.281500, lon: 103.851800, info: 'Global Executive & APAC Headquarters' },
        { role: 'REGIONAL HQ', name: 'TikTok US Headquarters (Culver City)', address: '5800 Bristol Pkwy, Culver City, CA 90230, USA', city: 'Culver City', state: 'California', country: 'United States', lat: 33.987900, lon: -118.393500, info: 'North America Operations Headquarters' },
        { role: 'DATA CENTER', name: 'TikTok US Data Security (Project Texas / Oracle)', address: 'Austin / Ashburn Oracle Cloud Infrastructure, USA', city: 'Austin', state: 'Texas', country: 'United States', lat: 30.242700, lon: -97.721900, info: 'US User Data Residency & Oracle Cloud Data Center' },
        { role: 'DATA CENTER', name: 'TikTok European Data Center (Project Clover — Dublin)', address: 'Dublin, Ireland', city: 'Dublin', state: 'Leinster', country: 'Ireland', lat: 53.349800, lon: -6.260300, info: 'EEA & UK User Data Residency Center' },
        { role: 'DATA CENTER', name: 'TikTok Hamar Renewable Data Center', address: 'Hamar, Innlandet, Norway', city: 'Hamar', state: 'Innlandet', country: 'Norway', lat: 60.794500, lon: 11.068000, info: '100% Hydro-Powered European Data Campus' },
        { role: 'REGIONAL HQ', name: 'ByteDance Global Founding HQ (Beijing)', address: 'Haidian District, Beijing, China', city: 'Beijing', state: 'Beijing', country: 'China', lat: 39.978800, lon: 116.327400, info: 'Parent Company ByteDance Founding Headquarters' }
      ]
    },
    'netflix.com': {
      org: 'Netflix, Inc.',
      aliases: ['www.netflix.com', 'nflxvideo.net'],
      asn: 'AS2906',
      sites: [
        { role: 'MAIN HEADQUARTERS', name: 'Netflix Global Headquarters', address: '121 Albright Way, Los Gatos, CA 95032, USA', city: 'Los Gatos', state: 'California', country: 'United States', lat: 37.259100, lon: -121.962300, info: 'Global Corporate & Streaming Engineering HQ' },
        { role: 'REGIONAL HQ', name: 'Netflix Studios (Hollywood)', address: '5808 Sunset Blvd, Los Angeles, CA 90028, USA', city: 'Los Angeles', state: 'California', country: 'United States', lat: 34.098100, lon: -118.316800, info: 'Primary Production Studio & Content HQ' },
        { role: 'DATA CENTER', name: 'Netflix Open Connect / AWS Core (us-east-1)', address: 'Ashburn, Virginia, USA', city: 'Ashburn', state: 'Virginia', country: 'United States', lat: 39.043757, lon: -77.487442, info: 'Control Plane on AWS + Global Open Connect CDN Origin' },
        { role: 'REGIONAL HQ', name: 'Netflix EMEA Headquarters (Amsterdam)', address: 'Karperstraat 8, 1075 KZ Amsterdam, Netherlands', city: 'Amsterdam', state: 'North Holland', country: 'Netherlands', lat: 52.346900, lon: 4.853500, info: 'European Regional HQ' },
        { role: 'REGIONAL HQ', name: 'Netflix APAC Headquarters (Singapore)', address: '9 Straits View, Marina One, Singapore', city: 'Singapore', state: 'Central Region', country: 'Singapore', lat: 1.277700, lon: 103.853500, info: 'Asia-Pacific Regional Hub' }
      ]
    },
    'x.com': {
      org: 'X Corp. (formerly Twitter)',
      aliases: ['www.x.com', 'twitter.com', 'www.twitter.com', 'x.ai'],
      asn: 'AS13414',
      sites: [
        { role: 'MAIN HEADQUARTERS', name: 'X Corp. Global Headquarters', address: '865 FM 1209, Bastrop, TX 78602, USA', city: 'Bastrop', state: 'Texas', country: 'United States', lat: 30.130100, lon: -97.372800, info: 'X Corp. Corporate Headquarters (Texas)' },
        { role: 'DATA CENTER', name: 'X / xAI Colossus Supercomputer Data Center', address: 'Paul R Lowry Rd, Memphis, TN 38109, USA', city: 'Memphis', state: 'Tennessee', country: 'United States', lat: 35.069500, lon: -90.153800, info: 'Colossus GPU Supercluster & AI Compute Facility' },
        { role: 'DATA CENTER', name: 'X Hillsboro / Portland Data Center', address: 'Hillsboro, OR 97124, USA', city: 'Hillsboro', state: 'Oregon', country: 'United States', lat: 45.545000, lon: -122.948000, info: 'Primary West Coast Core Timeline & Media Data Center' },
        { role: 'DATA CENTER', name: 'X Atlanta Data Center', address: 'Lithia Springs / Atlanta Metro, GA, USA', city: 'Atlanta', state: 'Georgia', country: 'United States', lat: 33.767000, lon: -84.622000, info: 'US East Serving & Edge Data Center' }
      ]
    },
    'nvidia.com': {
      org: 'NVIDIA Corporation',
      aliases: ['www.nvidia.com', 'geforce.com'],
      asn: 'AS11414',
      sites: [
        { role: 'MAIN HEADQUARTERS', name: 'NVIDIA Global Headquarters (Endeavor & Voyager)', address: '2788 San Tomas Expressway, Santa Clara, CA 95051, USA', city: 'Santa Clara', state: 'California', country: 'United States', lat: 37.370800, lon: -121.966500, info: 'Global Corporate HQ & GPU / AI Architecture Campus' },
        { role: 'DATA CENTER', name: 'NVIDIA Selene / Eos AI Supercomputer Facility', address: 'Santa Clara Data Center Campus, CA, USA', city: 'Santa Clara', state: 'California', country: 'United States', lat: 37.374000, lon: -121.961000, info: 'DGX SuperPOD Internal Research Supercomputer' },
        { role: 'REGIONAL OFFICE', name: 'NVIDIA Taiwan Asia R&D Hub', address: 'Neihu District, Taipei, Taiwan', city: 'Taipei', state: 'Taipei', country: 'Taiwan', lat: 25.080200, lon: 121.564900, info: 'Asia Semiconductor & Supply-Chain Engineering Hub' }
      ]
    },
    'reddit.com': {
      org: 'Reddit, Inc.',
      aliases: ['www.reddit.com', 'redd.it'],
      asn: 'AS54113',
      sites: [
        { role: 'MAIN HEADQUARTERS', name: 'Reddit Global Headquarters', address: '303 2nd St, South Tower, San Francisco, CA 94107, USA', city: 'San Francisco', state: 'California', country: 'United States', lat: 37.785200, lon: -122.395800, info: 'Reddit Corporate Headquarters' },
        { role: 'DATA CENTER', name: 'Reddit Cloud Origin (AWS us-east-1 + Fastly CDN)', address: 'Ashburn, Virginia, USA', city: 'Ashburn', state: 'Virginia', country: 'United States', lat: 39.043757, lon: -77.487442, info: 'Core Application & Database Infrastructure on AWS + Fastly Edge' }
      ]
    },
    'discord.com': {
      org: 'Discord Inc.',
      aliases: ['www.discord.com', 'discord.gg', 'discordapp.com'],
      asn: 'AS13335',
      sites: [
        { role: 'MAIN HEADQUARTERS', name: 'Discord Global Headquarters', address: '444 De Haro St, Suite 200, San Francisco, CA 94107, USA', city: 'San Francisco', state: 'California', country: 'United States', lat: 37.764400, lon: -122.401700, info: 'Discord Global HQ (Potrero Hill, San Francisco)' },
        { role: 'DATA CENTER', name: 'Discord Core Message & Voice Cluster (Google Cloud)', address: 'Council Bluffs, Iowa & Ashburn, Virginia, USA', city: 'Council Bluffs', state: 'Iowa', country: 'United States', lat: 41.158300, lon: -95.847700, info: 'ScyllaDB Message Clusters & Global Voice Edge Relays' }
      ]
    },
    'gov.ph': {
      org: 'Republic of the Philippines — DICT National Government Portal',
      aliases: ['www.gov.ph', 'dict.gov.ph', 'op-proper.gov.ph', 'dfa.gov.ph', 'bir.gov.ph', 'nbi.gov.ph', 'pnp.gov.ph'],
      asn: 'AS132199',
      sites: [
        { role: 'MAIN HEADQUARTERS', name: 'Malacañang Palace — Office of the President (gov.ph)', address: 'J.P. Laurel St, San Miguel, Manila, 1005 Metro Manila, Philippines', city: 'Manila', state: 'Metro Manila', country: 'Philippines', lat: 14.593600, lon: 120.994200, info: 'Official Seat of the Philippine National Government' },
        { role: 'REGIONAL HQ', name: 'DICT Central Office (GovCloud & Cybersecurity Bureau)', address: 'C.P. Garcia Ave, Diliman, Quezon City, 1101 Metro Manila, Philippines', city: 'Quezon City', state: 'Metro Manila', country: 'Philippines', lat: 14.651700, lon: 121.055800, info: 'Department of Information and Communications Technology HQ & CERT-PH' },
        { role: 'DATA CENTER', name: 'DICT National Government Data Center 1 (NGDC1)', address: 'Roces Ave / Quezon City, Metro Manila, Philippines', city: 'Quezon City', state: 'Metro Manila', country: 'Philippines', lat: 14.633100, lon: 121.025800, info: 'Primary Philippine GovCloud & Agency Hosting Data Center' },
        { role: 'DATA CENTER', name: 'DICT National Government Data Center 2 (NGDC2 — Subic)', address: 'Subic Bay Freeport Zone, Zambales, Philippines', city: 'Subic', state: 'Central Luzon', country: 'Philippines', lat: 14.819000, lon: 120.282000, info: 'Disaster Recovery & Redundant National GovCloud Facility' }
      ]
    },
    'pldt.com': {
      org: 'PLDT Inc. / Smart Communications / VITRO Data Centers',
      aliases: ['www.pldt.com', 'pldthome.com', 'smart.com.ph', 'vitrodc.com'],
      asn: 'AS9299',
      sites: [
        { role: 'MAIN HEADQUARTERS', name: 'PLDT Ramon Cojuangco Building (Main HQ)', address: 'Makati Ave cor. Ayala Ave, Makati City, Metro Manila, Philippines', city: 'Makati', state: 'Metro Manila', country: 'Philippines', lat: 14.557200, lon: 121.024600, info: 'PLDT Corporate Headquarters & Core Backbone NOC' },
        { role: 'DATA CENTER', name: 'VITRO Santa Rosa Hyperscale Data Center (50MW)', address: 'Santa Rosa, Laguna, Philippines', city: 'Santa Rosa', state: 'Calabarzon', country: 'Philippines', lat: 14.273500, lon: 121.080200, info: 'Largest AI-Ready Hyperscale Data Center in the Philippines' },
        { role: 'DATA CENTER', name: 'VITRO Makati 2 Data Center', address: 'Chino Roces Ave Ext, Makati City, Philippines', city: 'Makati', state: 'Metro Manila', country: 'Philippines', lat: 14.539800, lon: 121.021100, info: 'Tier-3 Carrier-Neutral Enterprise & IXP Data Center' },
        { role: 'DATA CENTER', name: 'VITRO Pasig Data Center', address: 'E. Rodriguez Jr Ave (C5), Pasig City, Philippines', city: 'Pasig', state: 'Metro Manila', country: 'Philippines', lat: 14.588000, lon: 121.078500, info: 'Core Metro Manila Interconnection & Cloud Hosting Facility' },
        { role: 'DATA CENTER', name: 'VITRO Cebu 2 Data Center', address: 'Mandaue City, Cebu, Philippines', city: 'Mandaue', state: 'Central Visayas', country: 'Philippines', lat: 10.332400, lon: 123.935100, info: 'Visayas Regional Telecom & Enterprise Data Center' }
      ]
    },
    'globe.com.ph': {
      org: 'Globe Telecom, Inc. & STT GDC Philippines',
      aliases: ['www.globe.com.ph', 'gcash.com'],
      asn: 'AS4775',
      sites: [
        { role: 'MAIN HEADQUARTERS', name: 'The Globe Tower — Main Headquarters', address: '32nd St cor. 7th Ave, Bonifacio Global City, Taguig, Philippines', city: 'Taguig', state: 'Metro Manila', country: 'Philippines', lat: 14.553500, lon: 121.049900, info: 'Globe Telecom & GCash Corporate Headquarters' },
        { role: 'DATA CENTER', name: 'STT Fairview Hyperscale Data Center Campus', address: 'Fairview, Quezon City, Metro Manila, Philippines', city: 'Quezon City', state: 'Metro Manila', country: 'Philippines', lat: 14.716500, lon: 121.063800, info: '124MW Carrier-Neutral Hyperscale Data Center Campus' },
        { role: 'DATA CENTER', name: 'STT Makati Data Center', address: 'Makati City, Metro Manila, Philippines', city: 'Makati', state: 'Metro Manila', country: 'Philippines', lat: 14.554000, lon: 121.018500, info: 'Core Metro Manila Peering & Enterprise Colocation' }
      ]
    },
    'futuristicsoftwares.github.io': {
      org: 'FuturisticSoftwares — White Hat Developer (Cabin Castle / Team White Hat)',
      aliases: ['futuristicsoftwares.github.io', 'pinoyunknown.github.io'],
      asn: 'AS36459',
      sites: [
        { role: 'MAIN HEADQUARTERS', name: 'FuturisticSoftwares Engineering Unit (Philippines)', address: 'Metro Manila / Philippines • https://futuristicsoftwares.github.io', city: 'Manila', state: 'Metro Manila', country: 'Philippines', lat: 14.599512, lon: 120.984222, info: 'Independent White Hat Developer Studio — Cabin Castle (PinoyUnknown) / Team White Hat' },
        { role: 'DATA CENTER', name: 'GitHub Pages Global Anycast CDN Origin', address: 'San Francisco & Ashburn Global Edge Network, USA', city: 'San Francisco', state: 'California', country: 'United States', lat: 37.782267, lon: -122.391248, info: 'HTTPS Static Edge Hosting & Zero-Leak Production Delivery' }
      ]
    }
  };

  // Build fast lowercase alias lookup map
  const ALIAS_MAP = {};
  Object.keys(REGISTRY).forEach((primary) => {
    ALIAS_MAP[primary] = primary;
    const rec = REGISTRY[primary];
    (rec.aliases || []).forEach((al) => { ALIAS_MAP[al.toLowerCase()] = primary; });
  });

  function lookupWebsiteInfra(domain) {
    const clean = String(domain || '').trim().toLowerCase().replace(/^https?:\/\//, '').replace(/\/.*$/, '').replace(/:\d+$/, '').replace(/^www\./, '');
    if (!clean) return null;
    if (ALIAS_MAP[clean]) return { domain: clean, primary: ALIAS_MAP[clean], ...REGISTRY[ALIAS_MAP[clean]] };
    const parts = clean.split('.');
    if (parts.length > 2) {
      const apex2 = parts.slice(-2).join('.');
      const apex3 = parts.slice(-3).join('.');
      if (ALIAS_MAP[apex3]) return { domain: clean, primary: ALIAS_MAP[apex3], ...REGISTRY[ALIAS_MAP[apex3]] };
      if (ALIAS_MAP[apex2]) return { domain: clean, primary: ALIAS_MAP[apex2], ...REGISTRY[ALIAS_MAP[apex2]] };
    }
    return null;
  }

  const api = Object.freeze({ REGISTRY, lookupWebsiteInfra });
  if (typeof module !== 'undefined' && module.exports) {
    module.exports = api;
  } else if (root) {
    root.FS_WEBSITE_INFRA_REGISTRY = api;
  }
})(typeof window !== 'undefined' ? window : globalThis);
