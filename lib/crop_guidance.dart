import 'package:flutter/material.dart';
import 'app_language.dart';

class CropGuidancePage extends StatefulWidget {
  const CropGuidancePage({super.key});

  @override
  State<CropGuidancePage> createState() => _CropGuidancePageState();
}

class _CropGuidancePageState extends State<CropGuidancePage> {
  final _search = TextEditingController();
  String _crop = 'All crops';

  static const _guides = <Map<String, String>>[
    {'crop':'Tomato','problem':'Leaf curl','type':'Disease / virus','symptoms':'Leaves become small, curled and yellow; plants may remain stunted.','action':'Remove badly affected plants where practical. Control whiteflies and weeds around the field. Use healthy seedlings and resistant varieties suited to your area.','prevention':'Use insect-proof nursery nets, keep the field weed-free and monitor the underside of leaves.'},
    {'crop':'Tomato','problem':'Fruit borer','type':'Pest','symptoms':'Small holes in fruits, often with frass near the entry hole; fruits may rot.','action':'Collect and destroy affected fruits. Use pheromone traps for monitoring and seek local agricultural advice for suitable control options.','prevention':'Inspect plants regularly, remove damaged fruits and avoid unnecessary pesticide sprays.'},
    {'crop':'Tomato','problem':'Early blight','type':'Fungal disease','symptoms':'Brown leaf spots with circular, target-like rings, often on older leaves.','action':'Remove affected lower leaves, avoid overhead irrigation and improve airflow. Ask a local agriculture officer about a suitable registered fungicide if the problem spreads.','prevention':'Use crop rotation, healthy seed/seedlings and avoid keeping leaves wet for long periods.'},
    {'crop':'Paddy','problem':'Stem borer','type':'Pest','symptoms':'Dead central shoots (dead hearts) in vegetative crop or white empty panicles at flowering.','action':'Check plants across the field and remove affected tillers where practical. Use locally recommended integrated pest management and consult the agriculture department before treatment.','prevention':'Monitor the field regularly, use balanced fertilizer and follow local crop advisories.'},
    {'crop':'Paddy','problem':'Blast','type':'Fungal disease','symptoms':'Spindle-shaped spots with grey centres and brown margins on leaves; neck infection can affect panicles.','action':'Avoid excess nitrogen. Remove heavily affected plant material where practical and get local confirmation before applying any plant-protection product.','prevention':'Use locally recommended tolerant varieties, healthy seed and balanced nutrients.'},
    {'crop':'Paddy','problem':'Brown planthopper','type':'Pest','symptoms':'Hoppers gather near the base of plants; patches turn yellow and may dry in a circular pattern.','action':'Check the base of plants. Avoid excessive nitrogen and unnecessary broad-spectrum sprays; contact a local agriculture officer for threshold-based advice.','prevention':'Maintain recommended spacing and fertilizer rates and conserve natural enemies.'},
    {'crop':'Maize','problem':'Fall armyworm','type':'Pest','symptoms':'Window-pane feeding and ragged holes on young leaves; sawdust-like frass may be present in the whorl.','action':'Scout plants early and destroy egg masses/larvae when practical. Use locally approved integrated pest management guidance; do not apply unlabelled mixtures.','prevention':'Monitor the crop from early growth, remove volunteer maize and follow local advisories.'},
    {'crop':'Maize','problem':'Leaf blight','type':'Fungal disease','symptoms':'Long, grey-brown or tan lesions running along the leaf.','action':'Remove badly affected residues after harvest and rotate with non-host crops. Ask a local expert to confirm the disease before treatment.','prevention':'Use recommended varieties, crop rotation and balanced fertilizer.'},
    {'crop':'Ragi','problem':'Blast','type':'Fungal disease','symptoms':'Spindle-shaped lesions on leaves; neck or finger infection can reduce grain formation.','action':'Use clean seed and remove severely affected plant parts where practical. Seek local advice for suitable disease management.','prevention':'Choose locally recommended varieties and avoid excess nitrogen.'},
    {'crop':'Cotton','problem':'Aphids / jassids','type':'Pest','symptoms':'Aphids form clusters on tender growth; jassid feeding may cause leaf edges to yellow or redden and curl.','action':'Check leaf undersides and monitor beneficial insects. Avoid routine sprays; get local threshold-based advice before choosing a control.','prevention':'Use recommended varieties, balanced nutrients and regular field scouting.'},
    {'crop':'Onion','problem':'Thrips','type':'Pest','symptoms':'Silvery streaks or patches on leaves, tiny insects between leaf folds and leaf drying.','action':'Inspect leaf folds and monitor crop regularly. Maintain suitable irrigation and ask a local expert about integrated control if damage increases.','prevention':'Keep the field free of weeds and avoid water stress.'},
    {'crop':'Chilli','problem':'Fruit / shoot borer','type':'Pest','symptoms':'Wilted shoot tips or fruits with holes and internal feeding damage.','action':'Prune wilted shoots and collect damaged fruits. Use monitoring traps where recommended and seek local advice for control options.','prevention':'Scout weekly, remove damaged plant parts and maintain field sanitation.'},
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cropNames = _guides.map((item) => item['crop']!).toSet().toList()..sort();
    final crops = ['All crops', ...cropNames];
    final query = _search.text.trim().toLowerCase();
    final results = _guides.where((item) {
      final cropMatch = _crop == 'All crops' || item['crop'] == _crop;
      final textMatch = query.isEmpty || item.values.any((value) => value.toLowerCase().contains(query));
      return cropMatch && textMatch;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Crop Guidance')),
        backgroundColor: const Color(0xFF176B3A),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFFE5F3E7), borderRadius: BorderRadius.circular(16)),
            child: const Row(
              children: [
                Icon(Icons.eco_outlined, color: Color(0xFF176B3A), size: 38),
                SizedBox(width: 12),
                Expanded(child: Text('Find common crop pests and diseases, understand symptoms and learn basic prevention steps.', style: TextStyle(fontWeight: FontWeight.w600))),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: tr('Search crop or problem'),
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.text.isEmpty ? null : IconButton(onPressed: () { _search.clear(); setState(() {}); }, icon: const Icon(Icons.clear)),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: _crop,
            decoration: InputDecoration(labelText: tr('Select crop'), border: const OutlineInputBorder()),
            items: crops.map((crop) => DropdownMenuItem(value: crop, child: Text(crop == 'All crops' ? tr(crop) : crop))).toList(),
            onChanged: (value) { if (value != null) setState(() => _crop = value); },
          ),
          const SizedBox(height: 12),
          Text('${results.length} ${tr('guides found')}', style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          if (results.isEmpty)
            Padding(
              padding: const EdgeInsets.all(28),
              child: Column(children: [const Icon(Icons.search_off, size: 42, color: Colors.black38), const SizedBox(height: 8), Text(tr('No guidance found'))]),
            ),
          ...results.map((item) => Card(
            color: Colors.white,
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: Colors.black12)),
            child: ExpansionTile(
              leading: const CircleAvatar(backgroundColor: Color(0xFFE5F3E7), child: Icon(Icons.grass, color: Color(0xFF176B3A))),
              title: Text(item['problem']!, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${item['crop']} • ${item['type']}'),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                _section('Symptoms', item['symptoms']!, Icons.visibility_outlined),
                _section('What to do', item['action']!, Icons.task_alt),
                _section('Prevention', item['prevention']!, Icons.shield_outlined),
              ],
            ),
          )),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFFFFF4DF), borderRadius: BorderRadius.circular(12)),
            child: Text(tr('Important: This is general educational guidance, not a confirmed diagnosis. Similar symptoms can have different causes. Check with your local Raitha Samparka Kendra or agriculture officer before using pesticides, and always follow the product label.'), style: const TextStyle(fontSize: 12, height: 1.4)),
          ),
        ],
      ),
    );
  }

  Widget _section(String title, String body, IconData icon) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 19, color: const Color(0xFF176B3A)),
      const SizedBox(width: 8),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tr(title), style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 3),
        Text(body, style: const TextStyle(height: 1.35)),
      ])),
    ]),
  );
}
