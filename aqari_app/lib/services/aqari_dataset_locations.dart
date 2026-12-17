import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:latlong2/latlong.dart';
import '../state/aqari_app_state.dart';

/// Canonical dataset locations extracted exclusively from the Bayut Egypt dataset
/// (`bayut_encoding_artifacts.json`) with zero duplicates and Arabic translations.
class AqariDatasetLocations {
  AqariDatasetLocations._();

  static bool _loadedFromAsset = false;

  static List<String> governorates = <String>["Alexandria", "Asyut", "Cairo", "Dakahlia", "Damietta", "Gharbia", "Giza", "Ismailia", "Matruh", "Port Said", "Red Sea", "Sharqia", "Sohag", "South Sinai", "Suez"];

  static Map<String, List<String>> govToCities = <String, List<String>>{
    "Alexandria": <String>["Abu Qir", "Abu Talat", "Agami", "Al Ibrahimiyyah", "Amreya", "Asafra", "Azarita", "Bahray - Anfoshy", "Bolkly", "Borg al-Arab", "Camp Caesar", "Cleopatra", "Fleming", "Gianaclis", "Glim", "Kafr Abdo", "King Mariout", "Laurent", "Maamoura", "Mandara", "Miami", "Moharam Bik", "Montazah", "Raml Station", "Roushdy", "Saba Pasha", "San Stefano", "Seyouf", "Shatby", "Sidi Beshr", "Sidi Gaber", "Smoha", "Sporting", "Stanley", "Victoria", "Zezenia"],
    "Asyut": <String>["New Assiut"],
    "Cairo": <String>["Al Manial", "Almazah", "Badr City", "Dar al-Salaam", "Downtown Cairo", "El Fostat", "Garden City", "Gesr Al Suez", "Heliopolis", "Helmeyat El Zaytoun", "Katameya", "Maadi", "Madinaty", "Masr al-Kadema", "Mokattam", "Mostakbal City", "Nasr City", "New Cairo", "New Capital City", "New Heliopolis", "New Nozha", "Obour City", "Qasr al-Nil", "Ramses + Ramses Extension", "Sheraton", "Shorouk City", "Shubra", "Zahraa Al Maadi", "Zamalek"],
    "Dakahlia": <String>["Mansura", "New Mansoura"],
    "Damietta": <String>["New Damietta", "Ras al-Bar"],
    "Gharbia": <String>["Tanta"],
    "Giza": <String>["6th of October", "Agouza", "Badrasheen", "Dokki", "Faisal", "Giza District", "Hadayek October", "Hadayek al-Ahram", "Haram", "Mansuriyya", "Markaz al-Giza", "Maryotaya", "Mohandessin", "Sheikh Zayed"],
    "Ismailia": <String>["Fayed", "Ismailia City"],
    "Matruh": <String>["Alamein", "Dabaa", "Marsa Matrouh", "North Coast"],
    "Port Said": <String>["Zohour District"],
    "Red Sea": <String>["Gouna", "Hurghada", "Makadi Bay", "Marsa Alam", "Ras Soma", "Sahl Hasheesh", "Soma Bay"],
    "Sharqia": <String>["10th of Ramadan"],
    "Sohag": <String>["New Sohag"],
    "South Sinai": <String>["Dahab", "Ras Sedr", "Sharm al-Sheikh"],
    "Suez": <String>["Ain Sukhna"],
  };

  static Map<String, List<String>> cityToDistricts = <String, List<String>>{
    "10th of Ramadan": <String>["No Compound"],
    "6th of October": <String>["11th District", "1st District", "2nd District", "3rd District", "4th District", "5th District", "6th District", "8th District", "9th District", "ABHA Compound", "Aeon Compound", "Al Motamayez District", "Al Nada", "Al Nasayem Compound", "Al Rabwa Compound", "Al Solaimaneyah Golf City Compound", "Al Wahat Road", "Al Worood Compound", "Al Yasmine Greenland Compound", "Ashgar City Compound", "Badya Palm Hills Compound", "Bait Al Watan Al Takmely Compound", "Bamboo Palm Hills Compound", "Beit Al Watan", "Brix Compound", "Cairo Alexandria Desert Road", "Cairo Gate Compound", "City View Compound", "Club Hills Residence", "Creek Park Compound", "Dar Misr Compound", "Dara Gardens Compound", "Degla Palms Compound", "Dreamland Compound", "EL Patio 6 Compound", "El Ashgar District Compound", "El Fardous Compound", "El Karma 3 Compound", "El Reef El Orouby Compound", "Garden Hills Compound", "Garden Lakes", "Grand Heights Compound", "Green 4 Compound", "Green 5 Compound", "Green 6", "Green Belt", "Hadaba Compound", "Hyde Park Compound", "Ivory Hill Compound", "Jazebeya", "Jedar Compound", "Joulz Compound", "Joya Compound", "Kayan", "Keeva Compound", "Kings range Compound", "Kingsway", "Kite Residence", "Mena Garden City Compound", "Moon Hillls Compound", "Mountain View - Giza Plateau Compound", "Mountain View - October Park Compound", "Mountain View Chillout Park Compound", "Mountain View iCity Compound", "Murooj Compound", "New Giza Compound", "New October", "No Compound", "Northern Expansions", "Nyoum October Compound", "Nyoum Pyramids", "O West Compound", "October Hills 2 Compound", "October Plaza Sodic Compound", "PX Palm Hills", "Palm Parks Compound", "Palm Springs Compound", "Palm hills golf extension Compound", "Palm hills golf views Compound", "Porto October Compound", "Princess Compound", "Promenade Residence Compound", "Pyramids Heights Compound", "Pyramids Hills Compound", "Pyramids Wales Compound", "Pyramids Walk Compound", "Rayos Compound", "Reem Residence Compound", "Royal Valley", "Soleya Compound", "Tala Compound", "Tawny Compound", "The Axis Compound", "The Crown Compound", "Tiara Residence Compound", "Tiba Gardens Compound", "Upville Compound", "Villagio", "Wadi EL-Nakhil Compound", "Wahet El Nasr", "West Somid Compound", "Woodville Compound"],
    "Abu Qir": <String>["No Compound"],
    "Abu Talat": <String>["No Compound"],
    "Agami": <String>["Alex West"],
    "Agouza": <String>["No Compound"],
    "Ain Sukhna": <String>["Al Galala City", "Al Hayah", "Al Hegaz", "Aroma Residence", "Azha", "BOHO", "Baymount", "Bella Romance", "Bella Vento", "Bellagio", "Blue Bay Asia", "Blue Blue", "Blumar Sokhna", "Carnelia", "Coronado Marina", "Ein Bay", "Empire", "Heaven Beach", "IL Monte Galala", "Jaz Little Venice", "Jebal", "Kai", "La Jolie Marina", "La Luna Beach", "La Siesta", "La Vista 1", "La Vista 2", "La Vista 3", "La Vista 4", "La Vista 5", "La Vista 6", "La Vista 7", "La Vista Gardens", "La Vista Ray", "La Vista Topaz of Ain Sokhna", "Laguna bay", "Lasirena Sokhna", "Majada", "Malibu", "Marina Hills", "Marina Wadi Degla", "Marina Wadi El Dome", "Mountain View Sokhna", "Murano Ain Sokhna", "No Compound", "Orlando", "Palm Beach", "Piacera", "Porto Sokhna", "Porto South Beach", "Sand Beach", "Santa Claus", "Sky City", "Stella Di Mare", "Stella Di Mare Sea View", "Telal Sokhna", "The Groove", "Tulip Residence", "Viva Sokhna", "Waterfront Porto Sokhna"],
    "Al Ibrahimiyyah": <String>["No Compound"],
    "Al Manial": <String>["No Compound"],
    "Alamein": <String>["Latin District", "No Compound"],
    "Almazah": <String>["No Compound"],
    "Amreya": <String>["Palm Hills Alexandria"],
    "Asafra": <String>["No Compound"],
    "Azarita": <String>["No Compound"],
    "Badr City": <String>["Heaven Gardens", "No Compound"],
    "Badrasheen": <String>["No Compound"],
    "Bahray - Anfoshy": <String>["No Compound"],
    "Bolkly": <String>["No Compound"],
    "Borg al-Arab": <String>["No Compound"],
    "Camp Caesar": <String>["No Compound"],
    "Cleopatra": <String>["No Compound"],
    "Dabaa": <String>["No Compound"],
    "Dahab": <String>["No Compound"],
    "Dar al-Salaam": <String>["No Compound"],
    "Dokki": <String>["No Compound"],
    "Downtown Cairo": <String>["No Compound"],
    "El Fostat": <String>["Arabesque", "No Compound"],
    "Faisal": <String>["No Compound"],
    "Fayed": <String>["No Compound"],
    "Fleming": <String>["No Compound"],
    "Garden City": <String>["No Compound"],
    "Gesr Al Suez": <String>["No Compound"],
    "Gianaclis": <String>["No Compound"],
    "Giza District": <String>["No Compound"],
    "Glim": <String>["No Compound"],
    "Gouna": <String>["Ancient Sands Gouna", "Bali El Gouna", "Creek Gouna", "Cyan Gouna", "Fanadir Bay", "G Cribs", "Joubal", "Mangroovy", "No Compound", "Scarab Club", "Swan Lake Gouna", "Tawila", "West Golf Gouna"],
    "Hadayek October": <String>["Beta Greens", "Eco West", "Evergreen", "Hadayek 6th of October", "Italian Square", "Kenz", "Lakefront", "No Compound", "Palm View", "Rock Eden", "Sun Capital", "Wahet El Ryhan"],
    "Hadayek al-Ahram": <String>["No Compound"],
    "Haram": <String>["No Compound"],
    "Heliopolis": <String>["Go Heliopolis Compound", "Marriott Residence", "No Compound"],
    "Helmeyat El Zaytoun": <String>["No Compound"],
    "Hurghada": <String>["1st Avenue SouthSide", "AlHambra Waterfalls", "Arena Blanca", "Makadi Heights", "No Compound"],
    "Ismailia City": <String>["No Compound"],
    "Kafr Abdo": <String>["No Compound"],
    "Katameya": <String>["Arabella Park Compound", "Baron City", "Bavaria Town", "Cairo Festival City Compound", "Crystal Plaza", "Gharb Golf Compound", "Katameya Creeks", "Katameya Heights Compound", "Kattameya Gate", "Knights", "Maadi Gardens", "Makany", "One Kattameya", "Sama", "The Brooks"],
    "King Mariout": <String>["No Compound"],
    "Laurent": <String>["No Compound"],
    "Maadi": <String>["Degla", "El Maadi", "Hadayek El Maadi", "New Maadi", "No Compound", "Reve du nil", "Sarayat El Maadi"],
    "Maamoura": <String>["No Compound"],
    "Madinaty": <String>["No Compound", "Privado"],
    "Makadi Bay": <String>["Cape- Makadi Heights", "Makadi Heights", "No Compound", "Topio - Makadi Heights"],
    "Mandara": <String>["No Compound"],
    "Mansura": <String>["No Compound"],
    "Mansuriyya": <String>["No Compound"],
    "Markaz al-Giza": <String>["No Compound"],
    "Marsa Alam": <String>["No Compound"],
    "Marsa Matrouh": <String>["Porto Matrouh"],
    "Maryotaya": <String>["No Compound"],
    "Masr al-Kadema": <String>["No Compound"],
    "Miami": <String>["No Compound"],
    "Mohandessin": <String>["No Compound"],
    "Moharam Bik": <String>["No Compound", "Sawari"],
    "Mokattam": <String>["Al Hadaba Al Olya", "Al Hadaba Al Wosta", "Degla View", "May Fair", "Next Point", "No Compound", "Uptown Cairo"],
    "Montazah": <String>["No Compound"],
    "Mostakbal City": <String>["Alaire", "Aliva mostakbal city", "Aria Compound", "At East", "Beta Greens", "Bloomfields", "Capital Gardens", "Green Square", "Haptown", "IL Bosco City", "Kukun", "La Mirada", "L’Avenir", "Monark Residence", "Monte Napoleon", "Neo Gardens", "Neopolis", "No Compound", "Nyoum Mostakbal City", "Odyssia", "Park Central", "Rare", "Red", "Rosail City", "Sarai", "Talda Mostakbal City", "The 101", "The Butterfly", "The Ridge", "The Wonder MarQ", "Zizinia El Mostakbal"],
    "Nasr City": <String>["Degla Landmark Compound", "Degla Towers Compound", "Gardenia Compound", "Green Oasis", "No Compound", "TRUE Gate Compound", "Tag Sultan", "Zahraa Madinat Nasr"],
    "New Assiut": <String>["No Compound"],
    "New Cairo": <String>["1st District", "1st Settlement", "2nd District", "3rd District", "3rd Settlement", "4th District", "5th District", "5th Settlement", "90 Avenue Compound", "AZAD Compound", "Abu Al-Hool", "Acacia Compound", "Acasa", "Acasa Mia", "Al Andalous", "Al Defaa Al Watany Compound", "Al Diyar Compound", "Al Maram Landmark Compound", "Al Narges", "Alca New Cairo Compound", "Amara Residence", "American University Housing", "Amorada Compound", "Andalus", "Arabella Compound", "Arabella Park", "Asala Compound", "Ashrafeya Compound", "Aster Compound", "Aswar Compound", "Avelin Compound", "Azzar Compound", "Banafsag Omarat", "Begonia Residence", "Beit Al Watan", "Bellagio", "Bellagio Compound", "Blue Tree Compound", "Boutique Village Compound", "Cairo Festival City", "Cattleya - Arabco Compound", "Century City Compound", "City Gate Compound", "Cleo East Compound", "Compound Greya Compound", "Concord Gardens Compound", "Creek Town Compound", "Dar Misr", "Diplomats Compound", "District 5 Compound Compound", "Dyar Compound", "EL Patio 2", "EL Patio 3", "EL Patio 7", "EL Patio ORO Compound", "EL Shouyfat", "East Cairo Compound", "East of Academy", "Eastown Compound", "Eastshire Compound", "Eelaf Residence Compound", "El Banafseg 1", "El Banafseg 10", "El Banafseg 11", "El Banafseg 12", "El Banafseg 2", "El Banafseg 3", "El Banafseg 4", "El Banafseg 5", "El Banafseg 6", "El Banafseg 7", "El Banafseg 8", "El Banafseg 9", "El Koronfel", "El Lotus", "El Masrawia Compound", "El Patio Compound", "El Yasmeen 1", "El Yasmeen 2", "El Yasmeen 3", "El Yasmeen 4", "El Yasmeen 5", "El Yasmeen 6", "El Yasmeen 7", "El Yasmeen 8", "Emerald Park Compound", "Etoile de Ville Compound", "Ever Compound", "Family City Compound", "Fifth Square Compound", "Fleur De Ville Compound", "Flowers Park Compound", "Fountain Park Compound", "Galleria Compound", "Galleria Moon Valley Compound", "Gamal Abd Al-Nasser Axis", "Garden Heights", "Gardenia Heights", "Gardenia Springs Compound", "Garnet Compound", "Gharb Golf", "Gharb Golf & Extension Compound", "Golden Heights 2 Compound", "Golden Heights Compound", "Golden Square", "Grand Residence Compound", "Guezira Green Park Compound", "Hayah Residence", "Hayat Heights Compound", "Hayati Residence Compound", "Highland Park Compound", "Hyde Park New Cairo Compound", "Ivoire East Compound", "Jada Compound", "Jayd Compound", "Katameya Dunes Compound", "Katameya Hills Compound", "Katameya Plaza Compound", "Kattameya Gardens Compound", "Kattameya Palms Compound", "Kattameya Residence Compound", "Koronfel Heights Compound", "La Fontaine Province Compound", "La Mirada Compound", "La Nouva Vista Compound", "La Rosa", "La Rose Compound", "La Terra Compound", "La Vie", "Lake View Compound", "Lake View Residence 2", "Lake view Residence Compound", "Leena Springs Compound", "Leila Compound", "Les Rois Compound", "Life View", "Marina City Compound", "Marvel City Compound", "Maxim Country Club Compound", "Mena Residence Compound", "Midtown Compound", "Mirage City Compound", "Mivida Compound", "Mohammed Naguib Axis", "Moon Valley 2", "Moon Valley Compound", "Moray", "Mostashareen", "Mountain View 1 Compound", "Mountain View 1.1", "Mountain View 2 Compound", "Mountain View 3 Compound", "Mountain View Executive Compound", "Mountain View Hyde Park Compound", "Mountain View iCity Compound", "Nakheel Compound", "Nest Cairo Compound", "New Andalous", "New Narges", "Nile Boulevard Compound", "No Compound", "Noi", "North 90 Street", "North House Compound", "North Investors", "North Rehab", "Notion Compound", "One Ninety Compound", "Orla Residence - I Capital Compound", "Orla Residence Compound", "Palm Hills Katameya Compound", "Palm Hills Katameya Extension Compound", "Palm Hills New Cairo Compound", "Paradise", "Park View Compound", "Patio Town Compound", "Peerage Residence Compound", "Porto Cairo Compound", "Porto New Cairo - Nyoum Compound", "Promenade New Cairo Compound", "Regents Park Compound", "Rehab City Compound", "Rehab Mall 1", "Ritage Compound", "Rivali Compound", "River Walk Compound", "Riviera Heights Compound", "Rock Vera Compound", "Saada Compound", "Seasons Compound", "Sephora Heights", "Sky Condos Sodic Compound", "Solana east", "Solay", "South 90 Street", "South Investors", "South of Academy", "Stei8ht Compound", "Stella New Cairo Compound", "Stone Park Compound", "Stone Residence Compound", "Swan Lake Katameya Compound", "Swan Lake Residences", "Tag Sultan Compound", "Taj City Compound", "Tamr Henna Compound", "Teba", "Telal East", "The Address East Compound", "The Ark Compound", "The Brooks Compound", "The Crest Compound", "The Icon Residence Compound", "The MarQ Compound", "The Median Compound", "The Square Compound", "The View Compound", "The Villa", "The Village Compound", "The Water Marq Compound", "The Waterway Compound", "Trio Gardens Compound", "Trio Villa Compound", "VGK Compound", "Valencia Valley Compound", "Village Gardens Katameya Compound", "Village Gate Compound", "Villar Residence Compound", "Villette Compound", "Villino Compound", "West Arabella Compound", "White residence Compound", "Yellow residence Compound", "Zahwa Compound", "Zed East Compound", "Zizinia Gardens Compound", "layan Compound"],
    "New Capital City": <String>["Al Maqsad", "Anakaji", "Armonia", "Atika", "Blue Vert", "Capital Gardens", "Capital Heights 2", "Celia", "City Oval", "De Joya", "Downtown", "Entrada", "IL Bosco", "Il Mondo", "Ion Compound", "Kardia", "La Capital", "La Verde", "La Vista City", "Light City", "Lumia Residence", "MORAYA NEW CAPITAL", "Menorca", "Midtown Condo", "Midtown Sky", "Midtown Solo", "Mohamed Bin Zayed North Axis", "Mohamed Bin Zayed South Axis", "New Garden City", "No Compound", "Noor City", "OIA", "ORO", "Park Lane", "Pukka", "Qamari", "R3", "R5", "R7", "R8", "Ray Residence", "Rhodes", "Rivan", "Scenario", "Scene 7", "Talah", "The Capital Way", "The City", "The City Valley", "The Islands", "The Loft", "Town Gate New Capital Compound", "Vinci", "Yaru"],
    "New Damietta": <String>["Beit Al Watan"],
    "New Heliopolis": <String>["La Vida", "No Compound", "Rock White", "Sodic East", "Stella Compounds"],
    "New Mansoura": <String>["Zahya"],
    "New Nozha": <String>["No Compound"],
    "New Sohag": <String>["No Compound"],
    "North Coast": <String>["Agora", "Al Shorouk", "Alamein Towers", "Almaza Bay", "Alura", "Amwaj", "Aqua View", "Azha", "Azzar Islands", "Badr", "Blue Valley", "Blumar North Coast", "Bo Island North Coast", "Bungalows", "Caesar Bay", "Caesar Island", "Cali Coast", "Carthage", "Cecilia Lagoons", "Citystars AlSahel", "Coast Heights", "Coral Hills", "Coronado", "Crystal Lagoon", "D-Bay", "Diamond Beach", "Diplo Mountain View", "Diplomatic Village North Coast", "Direction White", "Dose", "Downtown", "EKO", "El Maadi", "El Masyaf", "Emirates Heights", "Fouka Bay", "Gaia", "Gamaet El Dewal El Arabeya", "Ghazala Bay", "Glee", "Golf Porto Marina", "Hacienda Bay", "Hacienda Heneish", "Hacienda Red", "Hacienda Waters", "Hacienda West", "Hacienda White", "Jefaira", "June Sodic", "Katameya Coast", "Koun", "La Jolie", "La Vista Bay East", "La Vista Bay North Coast", "La Vista Cascada", "La Vista Ras El Hikma", "Lasirena North Coast", "Latin District", "London North Coast", "Lyv", "Mar Bay", "Maraqia", "Marassi", "Marina 1", "Marina 2", "Marina 4", "Marina 5", "Marina 6", "Marina 7", "Marina 8", "Marina Gardens", "Marina Valley", "Marsa Baghush", "Marseilia Beach 1", "Marseilia Beach 2", "Marseilia Beach 3", "Marseilia Beach 4", "Marseilia Beach 5", "Marseilia Land", "Masaya", "Mazarine", "Mena", "Mohandesin", "Mountain View LVLS", "Mountain View North Coast", "Mountain View Ras Al Hekma", "Naia Bay", "Nice", "No Compound", "North Edge Towers", "Ogami", "Ondixa", "Palm Hills New Alamein", "Plage", "Playa", "Porto Golf Marina", "Porto Marina", "Q North", "Ramla", "Ras Al Hekma", "Remas", "Retal View", "Retan Heights", "S Bay", "SOLARE", "Safia", "Salt", "Santorini", "Sea View", "Seashell", "Seashore", "Seazen", "Shamasy", "Sia Lagoon", "Siela Resort", "Silver Sands", "Soul", "South Med", "Stella Heights", "Stella Marina", "Stella Sidi abd elrahman", "Summer", "Swan Lake", "Telal North Coast", "The Gate", "The Med", "The Waterway", "Tiba Rose", "Village Sia", "Vista Marina", "Zahra", "Zoya Ghazala Bay"],
    "Obour City": <String>["GCR Golf City", "Golden Park", "High City", "New Obour City", "No Compound", "Rock Ville"],
    "Qasr al-Nil": <String>["No Compound"],
    "Raml Station": <String>["No Compound"],
    "Ramses + Ramses Extension": <String>["No Compound"],
    "Ras Sedr": <String>["Diamond Resort", "Elite Ras Sedr", "Golden Beach Ras Sedr", "La Hacienda Ras Sedr", "La Playa", "La Sirena Ras Sedr", "La Vento", "Lasirena Bay", "Matarma Beach", "Mousa Coast", "No Compound", "Rivera Beach Ras Sedr"],
    "Ras Soma": <String>["No Compound"],
    "Ras al-Bar": <String>["No Compound"],
    "Roushdy": <String>["No Compound"],
    "Saba Pasha": <String>["No Compound"],
    "Sahl Hasheesh": <String>["Azzurra Resort", "Il Bayou", "No Compound", "Tawaya", "Veranda Resort"],
    "San Stefano": <String>["No Compound"],
    "Seyouf": <String>["No Compound"],
    "Sharm al-Sheikh": <String>["No Compound"],
    "Shatby": <String>["No Compound"],
    "Sheikh Zayed": <String>["10th District", "11th District", "12th District", "16th District", "1st District", "3rd District", "5th District", "7th District", "8th District", "9th District", "Ad_Vida Compound", "Aeon", "Al Rabwa", "Al Solaimaneyah Golf City", "Al Yasmine", "Allegria", "Allegria Residence", "Alma Compound", "Arkan Palm 205", "Atrio Compound", "Bamboo Palm Hills", "Beit Al Watan", "Bel Air - Sodic Compound", "Belle Vie Compound", "Belle Ville", "Belva", "Beverly Hills Compound", "Bliss Gate", "Cairo Gate", "Casa Compound", "Cleopatra Square Compound", "Continental Gardens Compound", "Continental Residence Compound", "De Joya Compound", "Efid", "El Karma 4 Compound", "El Karma Compound", "El Karnak Compound", "El Khamayel Compound", "El Patio Vera Compound", "El Patio Zahraa Compound", "Elora Compound", "Elysium", "Etapa Compound", "Ever west Compound", "Forty West - Sodic Compound", "Gardenia Park 2", "Gems Compound", "Genista Compound", "Green 3 Compound", "Green 4 Compound", "Green Revolution Compound", "Greens Compound", "Hadayek Al Mohandessin Compound", "Hills of one Compound", "IRA", "Isola Villas", "Ivoire Compound", "Janna 1", "Jeera Compound", "Jewar Compound", "Kanarya Compound", "Karma Gates Compound", "Karma Kay Compound", "Karma Residence Compound", "Karmell Compound", "La Colina", "La Maison Compound", "Lac Ville Compound", "Lake West Compound", "Leaves Compound", "Levels By Dunes Compound", "Lugar", "MOON HILLS 4 Compound", "Mar Ville New Zayed", "MarVille New Zayed", "Meadows Park Compound", "Midgard Residence Compound", "Montania Compound Compound", "Moon Land Compound", "Naia West Compound", "New Zayed Compound", "Nmq", "No Compound", "ONe33", "One 16 Compound", "Opera City Compound", "Palm Valley Compound", "Park Valley Compound", "Parkdale New Zayed Compound", "Pyramids Walk", "Q Hills", "Rich Mont Compound", "River Park Compound", "Rivers Compound", "Rovan", "Royal City Compound", "Royal Meadows Compound", "Silva Compound", "Six West Compound", "Sky Ramp", "Sodic Westown Compound", "Solana", "Solimar Green 3", "Somow", "Swan Lake West", "THE 8 Compound", "Tara", "Terrace", "The Address", "The Courtyard", "The Courtyards Compound", "The Estates Compound", "Toya", "Trivium Zayed", "Upove", "VYE Sodic Compound", "Vaha New Zayed Compound", "Village West Compound", "Waslet Dahshur", "West Dunes Compound", "ZED West Compound", "Zayard Compound", "Zayed 2000 Compound", "Zayed Dunes Compound", "Zayed Greens Compound", "Zayed Regency Compound"],
    "Sheraton": <String>["I-Sheraton", "No Compound", "Rock Yard", "Sheraton Residence", "Valore Sheraton"],
    "Shorouk City": <String>["Al Burouj", "Cleopatra Palace", "Divina Gardens", "EL Patio 4", "EL Patio 5", "EL Patio Casa", "EL Patio Prime", "El Patio Sola", "El Shorouk 2000", "El Shorouk Springs", "Granda Alshorouk", "Granda Life", "Heliopolis Residence", "Ivy Residence", "Maadi View", "Nakheel Residence", "No Compound", "Palm Capital", "Palm Island", "Park Side", "VIVENS", "Wesal"],
    "Shubra": <String>["No Compound"],
    "Sidi Beshr": <String>["No Compound"],
    "Sidi Gaber": <String>["No Compound"],
    "Smoha": <String>["Murooj", "No Compound", "Orouba Skyline", "Terrace Smouha", "Valore Antoniades"],
    "Soma Bay": <String>["Bay West", "Blanca", "Marina Soma Bay", "Mesca", "No Compound", "Reef Town", "Soma Breeze", "Wadi Jebal"],
    "Sporting": <String>["No Compound"],
    "Stanley": <String>["No Compound"],
    "Tanta": <String>["No Compound"],
    "Victoria": <String>["No Compound"],
    "Zahraa Al Maadi": <String>["Ashgar Darna", "Bavaria Town", "Crystal Plaza", "El Mearag City", "Grand Gate", "Jodran", "Maadi Grand City", "Maadi V", "No Compound", "Palm", "Rayhanah Avenue", "Skyline", "Tabarak", "Tijan"],
    "Zamalek": <String>["No Compound"],
    "Zezenia": <String>["No Compound"],
    "Zohour District": <String>["Porto Said"],
  };

  static const List<String> allEgyptGovernorates = <String>[
    'Alexandria',
    'Aswan',
    'Asyut',
    'Beheira',
    'Beni Suef',
    'Cairo',
    'Dakahlia',
    'Damietta',
    'Faiyum',
    'Gharbia',
    'Giza',
    'Ismailia',
    'Kafr El Sheikh',
    'Luxor',
    'Matruh',
    'Minya',
    'Monufia',
    'New Valley',
    'North Sinai',
    'Port Said',
    'Qalyubia',
    'Qena',
    'Red Sea',
    'Sharqia',
    'Sohag',
    'South Sinai',
    'Suez',
  ];

  static const Map<String, String> governorateAr = <String, String>{
    "Alexandria": "الإسكندرية",
    "Aswan": "أسوان",
    "Asyut": "أسيوط",
    "Beheira": "البحيرة",
    "Beni Suef": "بني سويف",
    "Cairo": "القاهرة",
    "Dakahlia": "الدقهلية",
    "Damietta": "دمياط",
    "Faiyum": "الفيوم",
    "Gharbia": "الغربية",
    "Giza": "الجيزة",
    "Ismailia": "الإسماعيلية",
    "Kafr El Sheikh": "كفر الشيخ",
    "Luxor": "الأقصر",
    "Matruh": "مطروح",
    "Minya": "المنيا",
    "Monufia": "المنوفية",
    "New Valley": "الوادي الجديد",
    "North Sinai": "شمال سيناء",
    "Port Said": "بورسعيد",
    "Qalyubia": "القليوبية",
    "Qena": "قنا",
    "Red Sea": "البحر الأحمر",
    "Sharqia": "الشرقية",
    "Sohag": "سوهاج",
    "South Sinai": "جنوب سيناء",
    "Suez": "السويس",
  };

  static const Map<String, String> cityAr = <String, String>{
    "New Cairo": "القاهرة الجديدة",
    "New Capital City": "العاصمة الإدارية الجديدة",
    "Maadi": "المعادي",
    "Madinaty": "مدينتي",
    "Nasr City": "مدينة نصر",
    "Heliopolis": "مصر الجديدة",
    "Shorouk City": "مدينة الشروق",
    "Mostakbal City": "مدينة المستقبل",
    "Obour City": "مدينة العبور",
    "Badr City": "مدينة بدر",
    "Zamalek": "الزمالك",
    "Mokattam": "المقطم",
    "Katameya": "القطامية",
    "Sheikh Zayed": "الشيخ زايد",
    "6th of October": "السادس من أكتوبر",
    "Hadayek October": "حدائق أكتوبر",
    "Hadayek al-Ahram": "حدائق الأهرام",
    "Haram": "الهرم",
    "Dokki": "الدقي",
    "Mohandessin": "المهندسين",
    "North Coast": "الساحل الشمالي",
    "Alamein": "العلمين",
    "Marsa Matrouh": "مرسى مطروح",
    "Gouna": "الجونة",
    "Hurghada": "الغردقة",
    "Sahl Hasheesh": "سهل حشيش",
    "Soma Bay": "سوما باي",
    "Ain Sukhna": "العين السخنة",
    "Sharm al-Sheikh": "شرم الشيخ",
    "Dahab": "دهب",
    "Ras Sedr": "رأس سدر",
    "Smoha": "سموحة",
    "San Stefano": "سان ستيفانو",
    "Miami": "ميامي",
    "Borg al-Arab": "برج العرب",
    "Mansura": "المنصورة",
    "New Mansoura": "المنصورة الجديدة",
    "New Damietta": "دمياط الجديدة",
    "Tanta": "طنطا",
    "10th of Ramadan": "العاشر من رمضان",
    "Ismailia City": "الإسماعيلية",
    "Fayed": "فايد",
    "New Assiut": "أسيوط الجديدة",
    "New Sohag": "سوهاج الجديدة",
    "Zohour District": "حي الزهور",
  };

  static Future<void> ensureLoaded() async {
    if (_loadedFromAsset) return;
    try {
      final raw = await rootBundle.loadString('assets/data/bayut_locations.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final govs = (decoded['governorates'] as List?)
              ?.map((e) => e.toString())
              .where((e) => e.isNotEmpty)
              .toSet()
              .toList() ??
          const <String>[];
      if (govs.isNotEmpty) {
        govs.sort();
        governorates = govs;
      }
      final g2c = decoded['gov_to_districts'];
      if (g2c is Map<String, dynamic>) {
        govToCities = g2c.map((k, v) {
          final list = (v as List).map((e) => e.toString()).toSet().toList()..sort();
          return MapEntry(k, list);
        });
      }
      final c2d = decoded['district_to_compounds'];
      if (c2d is Map<String, dynamic>) {
        cityToDistricts = c2d.map((k, v) {
          final list = (v as List).map((e) => e.toString()).toSet().toList()..sort();
          return MapEntry(k, list);
        });
      }
      _loadedFromAsset = true;
    } catch (_) {}
  }

  static String localizedGovernorate(String gov) =>
      AqariAppState.instance.isArabic ? (governorateAr[gov] ?? gov) : gov;

  static String localizedCity(String city) =>
      AqariAppState.instance.isArabic ? (cityAr[city] ?? city) : city;

  static String localizedDistrict(String district) {
    if (district == 'No Compound' || district == 'General District') {
      return AqariAppState.instance.isArabic ? 'عام / بدون كمبوند' : district;
    }
    return district;
  }

  static List<String> citiesFor(String governorate) {
    final list = govToCities[governorate];
    if (list == null || list.isEmpty) return const <String>[];
    return list.toSet().toList();
  }

  static List<String> districtsFor(String city) {
    final list = cityToDistricts[city];
    if (list == null || list.isEmpty) {
      return const <String>['General District'];
    }
    final filtered = list.where((e) => e != 'No Compound').toSet().toList();
    return filtered.isNotEmpty ? filtered : const <String>['General District'];
  }

  static LatLng coordinatesFor(String governorate, String city) {
    final key = '$governorate|$city'.toLowerCase();
    if (key.contains('new cairo')) return const LatLng(30.0074, 31.4913);
    if (key.contains('new capital')) return const LatLng(30.0131, 31.7347);
    if (key.contains('maadi')) return const LatLng(29.9602, 31.2569);
    if (key.contains('madinaty')) return const LatLng(30.0886, 31.6443);
    if (key.contains('nasr city')) return const LatLng(30.0511, 31.3656);
    if (key.contains('heliopolis')) return const LatLng(30.0910, 31.3249);
    if (key.contains('zamalek')) return const LatLng(30.0609, 31.2197);
    if (key.contains('sheikh zayed')) return const LatLng(30.0363, 30.9773);
    if (key.contains('october')) return const LatLng(29.9723, 30.9420);
    if (key.contains('north coast') || key.contains('alamein')) return const LatLng(30.8418, 28.9522);
    if (key.contains('matruh')) return const LatLng(31.3543, 27.2373);
    if (key.contains('gouna')) return const LatLng(27.3941, 33.6782);
    if (key.contains('hurghada') || key.contains('red sea')) return const LatLng(27.2579, 33.8116);
    if (key.contains('sukhna') || key.contains('suez')) return const LatLng(29.6002, 32.3167);
    if (key.contains('sharm') || key.contains('south sinai')) return const LatLng(27.9158, 34.3300);
    if (key.contains('alexandria')) return const LatLng(31.2001, 29.9187);
    if (key.contains('dakahlia') || key.contains('mansura')) return const LatLng(31.0409, 31.3785);
    if (key.contains('damietta')) return const LatLng(31.4175, 31.8144);
    if (key.contains('ismailia')) return const LatLng(30.5965, 32.2715);
    if (key.contains('port said')) return const LatLng(31.2653, 32.3019);
    if (key.contains('gharbia') || key.contains('tanta')) return const LatLng(30.7865, 31.0004);
    if (key.contains('sharqia') || key.contains('ramadan')) return const LatLng(30.2994, 31.7410);
    if (key.contains('asyut')) return const LatLng(27.1783, 31.1859);
    if (key.contains('sohag')) return const LatLng(26.5591, 31.6957);
    if (key.contains('giza')) return const LatLng(30.0131, 31.2089);
    return const LatLng(30.0444, 31.2357);
  }
}
