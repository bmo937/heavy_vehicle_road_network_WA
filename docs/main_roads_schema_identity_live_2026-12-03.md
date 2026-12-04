# Main Roads HVS schema investigation

Research evidence only. Nothing here is a routing rule.

- Source service: `https://gisservices.mainroads.wa.gov.au/arcgis/rest/services/OpenData/HVS_Networks_DataPortal/MapServer`
- Generated (UTC): 2026-12-03T23:49:59.247860Z
- Regenerate: `dart run tool/main_roads_schema_probe.dart --identity-only`

**Identity-only run: sample requests succeeded** (full-layer investigation was not run).

## Layer 78 identity evidence

Metadata declarations and bounded query samples are separate. Each request includes its URI and parameters, including failures. Samples are not a complete snapshot and do not establish stability or a common source revision. Matching OBJECTIDs are observational, not stable graph identities.

### Metadata and representation samples

```json
{
  "layerId": 78,
  "sampleSize": 10,
  "sampleIsCompleteSnapshot": false,
  "note": "Samples cannot establish identifier stability across revisions.",
  "serviceMetadata": {
    "status": "success",
    "requestUri": "https://gisservices.mainroads.wa.gov.au/arcgis/rest/services/OpenData/HVS_Networks_DataPortal/MapServer?f=json",
    "query": {
      "f": "json"
    },
    "currentVersion": 10.91,
    "capabilities": "Query,Map,Data",
    "supportedQueryFormats": "JSON, geoJSON, PBF",
    "response": {
      "currentVersion": 10.91,
      "cimVersion": "2.9.0",
      "serviceDescription": "",
      "mapName": "HVS Networks",
      "description": "",
      "copyrightText": "",
      "supportsDynamicLayers": true,
      "layers": [
        {
          "id": 0,
          "name": "Road Train Assembly Area",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 1,
          "name": "Heavy Vehicle Rest Area",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 2,
          "name": "Major Rest Area",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 3,
          "name": "Minor Rest Area",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 4,
          "name": "Roadhouse",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 5,
          "name": "Restricted Structures",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            6,
            782,
            7,
            8,
            9,
            10,
            11,
            12,
            13,
            783,
            14,
            15,
            16,
            17,
            18,
            19,
            20,
            21,
            22,
            23,
            24,
            25
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 6,
          "name": "2 Axle Special Purpose Vehicle",
          "parentLayerId": 5,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 782,
          "name": "3 Axle Special Purpose Vehicle",
          "parentLayerId": 5,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 7,
          "name": "4 Axle Special Purpose Vehicle",
          "parentLayerId": 5,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 8,
          "name": "3 Axle All Terrain Special Purpose Vehicle",
          "parentLayerId": 5,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 9,
          "name": "4 Axle All Terrain Special Purpose Vehicle",
          "parentLayerId": 5,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 10,
          "name": "Class 1 RAV Low Loader Overmass Category 1",
          "parentLayerId": 5,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 11,
          "name": "Class 1 RAV Low Loader Overmass Category 2",
          "parentLayerId": 5,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 12,
          "name": "Class 1 RAV Low Loader Overmass Category 3",
          "parentLayerId": 5,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 13,
          "name": "Heavy Lift Tow Truck 21t Tandem Drive",
          "parentLayerId": 5,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 783,
          "name": "Heavy Lift Tow Truck 23t Tandem Drive",
          "parentLayerId": 5,
          "defaultVisibility": false,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 14,
          "name": "Heavy Lift Tow Truck 23.5t Tri Drive",
          "parentLayerId": 5,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 15,
          "name": "Heavy Lift Tow Truck 27t Tri Drive",
          "parentLayerId": 5,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 16,
          "name": "Wheel Agricultural Machine 12t/Axle",
          "parentLayerId": 5,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 17,
          "name": "Wheel Agricultural Machine 14t/Axle",
          "parentLayerId": 5,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 18,
          "name": "Dual Tracked Agricultural Machine",
          "parentLayerId": 5,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 19,
          "name": "Half Tracked Agricultural Machine",
          "parentLayerId": 5,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 20,
          "name": "Quad Tracked Agricultural Machine",
          "parentLayerId": 5,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 21,
          "name": "Block Truck Overmass Tandem Drive",
          "parentLayerId": 5,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 22,
          "name": "Block Truck Overmass Tri Drive",
          "parentLayerId": 5,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 23,
          "name": "2 Axle Bus Coach Fire Truck",
          "parentLayerId": 5,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 24,
          "name": "Australian Defence Force Vehicle",
          "parentLayerId": 5,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 25,
          "name": "2 Axle Fire Truck",
          "parentLayerId": 5,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 26,
          "name": "WA Agricultural Pilot Zones",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 27,
          "name": "Tandem Drive Networks 1-10",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            28,
            33,
            38,
            43,
            48,
            53,
            58,
            63,
            68,
            73,
            78
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 28,
          "name": "Tandem Drive Network 1",
          "parentLayerId": 27,
          "defaultVisibility": true,
          "subLayerIds": [
            29,
            30,
            31,
            32
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 29,
          "name": "Tandem Drive Network 1 Bridges",
          "parentLayerId": 28,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 30,
          "name": "Tandem Drive Network 1 Intersections",
          "parentLayerId": 28,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 31,
          "name": "Tandem Drive Network 1 With Conditions",
          "parentLayerId": 28,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 32,
          "name": "Tandem Drive Network 1 Without Conditions",
          "parentLayerId": 28,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 33,
          "name": "Tandem Drive Network 2",
          "parentLayerId": 27,
          "defaultVisibility": true,
          "subLayerIds": [
            34,
            35,
            36,
            37
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 34,
          "name": "Tandem Drive Network 2 Bridges",
          "parentLayerId": 33,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 35,
          "name": "Tandem Drive Network 2 Intersections",
          "parentLayerId": 33,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 36,
          "name": "Tandem Drive Network 2 With Conditions",
          "parentLayerId": 33,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 37,
          "name": "Tandem Drive Network 2 Without Conditions",
          "parentLayerId": 33,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 38,
          "name": "Tandem Drive Network 3",
          "parentLayerId": 27,
          "defaultVisibility": true,
          "subLayerIds": [
            39,
            40,
            41,
            42
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 39,
          "name": "Tandem Drive Network 3 Bridges",
          "parentLayerId": 38,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 40,
          "name": "Tandem Drive Network 3 Intersections",
          "parentLayerId": 38,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 41,
          "name": "Tandem Drive Network 3 With Conditions",
          "parentLayerId": 38,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 42,
          "name": "Tandem Drive Network 3 Without Conditions",
          "parentLayerId": 38,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 43,
          "name": "Tandem Drive Network 4",
          "parentLayerId": 27,
          "defaultVisibility": true,
          "subLayerIds": [
            44,
            45,
            46,
            47
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 44,
          "name": "Tandem Drive Network 4 Bridges",
          "parentLayerId": 43,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 45,
          "name": "Tandem Drive Network 4 Intersections",
          "parentLayerId": 43,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 46,
          "name": "Tandem Drive Network 4 With Conditions",
          "parentLayerId": 43,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 47,
          "name": "Tandem Drive Network 4 Without Conditions",
          "parentLayerId": 43,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 48,
          "name": "Tandem Drive Network 5",
          "parentLayerId": 27,
          "defaultVisibility": true,
          "subLayerIds": [
            49,
            50,
            51,
            52
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 49,
          "name": "Tandem Drive Network 5 Bridges",
          "parentLayerId": 48,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 50,
          "name": "Tandem Drive Network 5 Intersections",
          "parentLayerId": 48,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 51,
          "name": "Tandem Drive Network 5 With Conditions",
          "parentLayerId": 48,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 52,
          "name": "Tandem Drive Network 5 Without Conditions",
          "parentLayerId": 48,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 53,
          "name": "Tandem Drive Network 6",
          "parentLayerId": 27,
          "defaultVisibility": true,
          "subLayerIds": [
            54,
            55,
            56,
            57
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 54,
          "name": "Tandem Drive Network 6 Bridges",
          "parentLayerId": 53,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 55,
          "name": "Tandem Drive Network 6 Intersections",
          "parentLayerId": 53,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 56,
          "name": "Tandem Drive Network 6 With Conditions",
          "parentLayerId": 53,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 57,
          "name": "Tandem Drive Network 6 Without Conditions",
          "parentLayerId": 53,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 58,
          "name": "Tandem Drive Network 7",
          "parentLayerId": 27,
          "defaultVisibility": true,
          "subLayerIds": [
            59,
            60,
            61,
            62
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 59,
          "name": "Tandem Drive Network 7 Bridges",
          "parentLayerId": 58,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 60,
          "name": "Tandem Drive Network 7 Intersections",
          "parentLayerId": 58,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 61,
          "name": "Tandem Drive Network 7 With Conditions",
          "parentLayerId": 58,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 62,
          "name": "Tandem Drive Network 7 Without Conditions",
          "parentLayerId": 58,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 63,
          "name": "Tandem Drive Network 8",
          "parentLayerId": 27,
          "defaultVisibility": true,
          "subLayerIds": [
            64,
            65,
            66,
            67
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 64,
          "name": "Tandem Drive Network 8 Bridges",
          "parentLayerId": 63,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 65,
          "name": "Tandem Drive Network 8 Intersections",
          "parentLayerId": 63,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 66,
          "name": "Tandem Drive Network 8 With Conditions",
          "parentLayerId": 63,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 67,
          "name": "Tandem Drive Network 8 Without Conditions",
          "parentLayerId": 63,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 68,
          "name": "Tandem Drive Network 9",
          "parentLayerId": 27,
          "defaultVisibility": true,
          "subLayerIds": [
            69,
            70,
            71,
            72
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 69,
          "name": "Tandem Drive Network 9 Bridges",
          "parentLayerId": 68,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 70,
          "name": "Tandem Drive Network 9 Intersections",
          "parentLayerId": 68,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 71,
          "name": "Tandem Drive Network 9 With Conditions",
          "parentLayerId": 68,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 72,
          "name": "Tandem Drive Network 9 Without Conditions",
          "parentLayerId": 68,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 73,
          "name": "Tandem Drive Network 10",
          "parentLayerId": 27,
          "defaultVisibility": true,
          "subLayerIds": [
            74,
            75,
            76,
            77
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 74,
          "name": "Tandem Drive Network 10 Bridges",
          "parentLayerId": 73,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 75,
          "name": "Tandem Drive Network 10 Intersections",
          "parentLayerId": 73,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 76,
          "name": "Tandem Drive Network 10 With Conditions",
          "parentLayerId": 73,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 77,
          "name": "Tandem Drive Network 10 Without Conditions",
          "parentLayerId": 73,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 78,
          "name": "Tandem Drive 1-10 All Networks",
          "parentLayerId": 27,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 79,
          "name": "Tandem Drive Concessional Level 1",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            80,
            85,
            90,
            95,
            100,
            105,
            110,
            115,
            120,
            125,
            130
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 80,
          "name": "Tandem Drive Network 1.1",
          "parentLayerId": 79,
          "defaultVisibility": true,
          "subLayerIds": [
            81,
            82,
            83,
            84
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 81,
          "name": "Tandem Drive 1.1 Bridges",
          "parentLayerId": 80,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 82,
          "name": "Tandem Drive 1.1 Intersections",
          "parentLayerId": 80,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 83,
          "name": "Tandem Drive 1.1 With Conditions",
          "parentLayerId": 80,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 84,
          "name": "Tandem Drive 1.1 Without Conditions",
          "parentLayerId": 80,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 85,
          "name": "Tandem Drive Network 2.1",
          "parentLayerId": 79,
          "defaultVisibility": true,
          "subLayerIds": [
            86,
            87,
            88,
            89
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 86,
          "name": "Tandem Drive 2.1 Bridges",
          "parentLayerId": 85,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 87,
          "name": "Tandem Drive 2.1 Intersections",
          "parentLayerId": 85,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 88,
          "name": "Tandem Drive 2.1 With Conditions",
          "parentLayerId": 85,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 89,
          "name": "Tandem Drive 2.1 Without Conditions",
          "parentLayerId": 85,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 90,
          "name": "Tandem Drive Network 3.1",
          "parentLayerId": 79,
          "defaultVisibility": true,
          "subLayerIds": [
            91,
            92,
            93,
            94
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 91,
          "name": "Tandem Drive 3.1 Bridges",
          "parentLayerId": 90,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 92,
          "name": "Tandem Drive 3.1 Intersections",
          "parentLayerId": 90,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 93,
          "name": "Tandem Drive 3.1 With Conditions",
          "parentLayerId": 90,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 94,
          "name": "Tandem Drive 3.1 Without Conditions",
          "parentLayerId": 90,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 95,
          "name": "Tandem Drive Network 4.1",
          "parentLayerId": 79,
          "defaultVisibility": true,
          "subLayerIds": [
            96,
            97,
            98,
            99
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 96,
          "name": "Tandem Drive 4.1 Bridges",
          "parentLayerId": 95,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 97,
          "name": "Tandem Drive 4.1 Intersections",
          "parentLayerId": 95,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 98,
          "name": "Tandem Drive 4.1 With Conditions",
          "parentLayerId": 95,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 99,
          "name": "Tandem Drive 4.1 Without Conditions",
          "parentLayerId": 95,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 100,
          "name": "Tandem Drive Network 5.1",
          "parentLayerId": 79,
          "defaultVisibility": true,
          "subLayerIds": [
            101,
            102,
            103,
            104
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 101,
          "name": "Tandem Drive 5.1 Bridges",
          "parentLayerId": 100,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 102,
          "name": "Tandem Drive 5.1 Intersections",
          "parentLayerId": 100,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 103,
          "name": "Tandem Drive 5.1 With Conditions",
          "parentLayerId": 100,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 104,
          "name": "Tandem Drive 5.1 Without Conditions",
          "parentLayerId": 100,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 105,
          "name": "Tandem Drive Network 6.1",
          "parentLayerId": 79,
          "defaultVisibility": true,
          "subLayerIds": [
            106,
            107,
            108,
            109
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 106,
          "name": "Tandem Drive 6.1 Bridges",
          "parentLayerId": 105,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 107,
          "name": "Tandem Drive 6.1 Intersections",
          "parentLayerId": 105,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 108,
          "name": "Tandem Drive 6.1 With Conditions",
          "parentLayerId": 105,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 109,
          "name": "Tandem Drive 6.1 Without Conditions",
          "parentLayerId": 105,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 110,
          "name": "Tandem Drive Network 7.1",
          "parentLayerId": 79,
          "defaultVisibility": true,
          "subLayerIds": [
            111,
            112,
            113,
            114
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 111,
          "name": "Tandem Drive 7.1 Bridges",
          "parentLayerId": 110,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 112,
          "name": "Tandem Drive 7.1 Intersections",
          "parentLayerId": 110,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 113,
          "name": "Tandem Drive 7.1 With Conditions",
          "parentLayerId": 110,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 114,
          "name": "Tandem Drive 7.1 Without Conditions",
          "parentLayerId": 110,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 115,
          "name": "Tandem Drive Network 8.1",
          "parentLayerId": 79,
          "defaultVisibility": true,
          "subLayerIds": [
            116,
            117,
            118,
            119
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 116,
          "name": "Tandem Drive 8.1 Bridges",
          "parentLayerId": 115,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 117,
          "name": "Tandem Drive 8.1 Intersections",
          "parentLayerId": 115,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 118,
          "name": "Tandem Drive 8.1 With Conditions",
          "parentLayerId": 115,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 119,
          "name": "Tandem Drive 8.1 Without Conditions",
          "parentLayerId": 115,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 120,
          "name": "Tandem Drive Network 9.1",
          "parentLayerId": 79,
          "defaultVisibility": true,
          "subLayerIds": [
            121,
            122,
            123,
            124
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 121,
          "name": "Tandem Drive 9.1 Bridges",
          "parentLayerId": 120,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 122,
          "name": "Tandem Drive 9.1 Intersections",
          "parentLayerId": 120,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 123,
          "name": "Tandem Drive 9.1 With Conditions",
          "parentLayerId": 120,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 124,
          "name": "Tandem Drive 9.1 Without Conditions",
          "parentLayerId": 120,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 125,
          "name": "Tandem Drive Network 10.1",
          "parentLayerId": 79,
          "defaultVisibility": true,
          "subLayerIds": [
            126,
            127,
            128,
            129
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 126,
          "name": "Tandem Drive 10.1 Bridges",
          "parentLayerId": 125,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 127,
          "name": "Tandem Drive 10.1 Intersections",
          "parentLayerId": 125,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 128,
          "name": "Tandem Drive 10.1 With Conditions",
          "parentLayerId": 125,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 129,
          "name": "Tandem Drive 10.1 Without Conditions",
          "parentLayerId": 125,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 130,
          "name": "Tandem Drive Level 1 All Networks",
          "parentLayerId": 79,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 131,
          "name": "Tandem Drive Concessional Level 2",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            132,
            137,
            142,
            147,
            152,
            157,
            162,
            167,
            172
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 132,
          "name": "Tandem Drive Network 2.2",
          "parentLayerId": 131,
          "defaultVisibility": true,
          "subLayerIds": [
            133,
            134,
            135,
            136
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 133,
          "name": "Tandem Drive Network 2.2 Bridges",
          "parentLayerId": 132,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 134,
          "name": "Tandem Drive Network 2.2 Intersections",
          "parentLayerId": 132,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 135,
          "name": "Tandem Drive Network 2.2 With Conditions",
          "parentLayerId": 132,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 136,
          "name": "Tandem Drive Network 2.2 Without Conditions",
          "parentLayerId": 132,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 137,
          "name": "Tandem Drive Network 3.2",
          "parentLayerId": 131,
          "defaultVisibility": true,
          "subLayerIds": [
            138,
            139,
            140,
            141
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 138,
          "name": "Tandem Drive Network 3.2 Bridges",
          "parentLayerId": 137,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 139,
          "name": "Tandem Drive Network 3.2 Intersections",
          "parentLayerId": 137,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 140,
          "name": "Tandem Drive Network 3.2 With Conditions",
          "parentLayerId": 137,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 141,
          "name": "Tandem Drive Network 3.2 Without Conditions",
          "parentLayerId": 137,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 142,
          "name": "Tandem Drive Network 4.2",
          "parentLayerId": 131,
          "defaultVisibility": true,
          "subLayerIds": [
            143,
            144,
            145,
            146
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 143,
          "name": "Tandem Drive Network 4.2 Bridges",
          "parentLayerId": 142,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 144,
          "name": "Tandem Drive Network 4.2 Intersections",
          "parentLayerId": 142,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 145,
          "name": "Tandem Drive Network 4.2 With Conditions",
          "parentLayerId": 142,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 146,
          "name": "Tandem Drive Network 4.2 Without Conditions",
          "parentLayerId": 142,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 147,
          "name": "Tandem Drive Network 5.2",
          "parentLayerId": 131,
          "defaultVisibility": true,
          "subLayerIds": [
            148,
            149,
            150,
            151
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 148,
          "name": "Tandem Drive Network 5.2 Bridges",
          "parentLayerId": 147,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 149,
          "name": "Tandem Drive Network 5.2 Intersections",
          "parentLayerId": 147,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 150,
          "name": "Tandem Drive Network 5.2 With Conditions",
          "parentLayerId": 147,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 151,
          "name": "Tandem Drive Network 5.2 Without Conditions",
          "parentLayerId": 147,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 152,
          "name": "Tandem Drive Network 6.2",
          "parentLayerId": 131,
          "defaultVisibility": true,
          "subLayerIds": [
            153,
            154,
            155,
            156
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 153,
          "name": "Tandem Drive Network 6.2 Bridges",
          "parentLayerId": 152,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 154,
          "name": "Tandem Drive Network 6.2 Intersections",
          "parentLayerId": 152,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 155,
          "name": "Tandem Drive Network 6.2 With Conditions",
          "parentLayerId": 152,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 156,
          "name": "Tandem Drive Network 6.2 Without Conditions",
          "parentLayerId": 152,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 157,
          "name": "Tandem Drive Network 7.2",
          "parentLayerId": 131,
          "defaultVisibility": true,
          "subLayerIds": [
            158,
            159,
            160,
            161
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 158,
          "name": "Tandem Drive Network 7.2 Bridges",
          "parentLayerId": 157,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 159,
          "name": "Tandem Drive Network 7.2 Intersections",
          "parentLayerId": 157,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 160,
          "name": "Tandem Drive Network 7.2 With Conditions",
          "parentLayerId": 157,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 161,
          "name": "Tandem Drive Network 7.2 Without Conditions",
          "parentLayerId": 157,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 162,
          "name": "Tandem Drive Network 9.2",
          "parentLayerId": 131,
          "defaultVisibility": true,
          "subLayerIds": [
            163,
            164,
            165,
            166
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 163,
          "name": "Tandem Drive Network 9.2 Bridges",
          "parentLayerId": 162,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 164,
          "name": "Tandem Drive Network 9.2 Intersections",
          "parentLayerId": 162,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 165,
          "name": "Tandem Drive Network 9.2 With Conditions",
          "parentLayerId": 162,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 166,
          "name": "Tandem Drive Network 9.2 Without Conditions",
          "parentLayerId": 162,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 167,
          "name": "Tandem Drive Network 10.2",
          "parentLayerId": 131,
          "defaultVisibility": true,
          "subLayerIds": [
            168,
            169,
            170,
            171
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 168,
          "name": "Tandem Drive Network 10.2 Bridges",
          "parentLayerId": 167,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 169,
          "name": "Tandem Drive Network 10.2 Intersections",
          "parentLayerId": 167,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 170,
          "name": "Tandem Drive Network 10.2 With Conditions",
          "parentLayerId": 167,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 171,
          "name": "Tandem Drive Network 10.2 Without Conditions",
          "parentLayerId": 167,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 172,
          "name": "Tandem Drive Level 2 All Networks",
          "parentLayerId": 131,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 173,
          "name": "Tandem Drive Concessional Level 3",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            174,
            179,
            184,
            189,
            194,
            199,
            204,
            209,
            214
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 174,
          "name": "Tandem Drive Network 2.3",
          "parentLayerId": 173,
          "defaultVisibility": true,
          "subLayerIds": [
            175,
            176,
            177,
            178
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 175,
          "name": "Tandem Drive Network 2.3 Bridges",
          "parentLayerId": 174,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 176,
          "name": "Tandem Drive Network 2.3 Intersections",
          "parentLayerId": 174,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 177,
          "name": "Tandem Drive Network 2.3 With Conditions",
          "parentLayerId": 174,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 178,
          "name": "Tandem Drive Network 2.3 Without Conditions",
          "parentLayerId": 174,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 179,
          "name": "Tandem Drive Network 3.3",
          "parentLayerId": 173,
          "defaultVisibility": true,
          "subLayerIds": [
            180,
            181,
            182,
            183
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 180,
          "name": "Tandem Drive Network 3.3 Bridges",
          "parentLayerId": 179,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 181,
          "name": "Tandem Drive Network 3.3 Intersections",
          "parentLayerId": 179,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 182,
          "name": "Tandem Drive Network 3.3 With Conditions",
          "parentLayerId": 179,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 183,
          "name": "Tandem Drive Network 3.3 Without Conditions",
          "parentLayerId": 179,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 184,
          "name": "Tandem Drive Network 4.3",
          "parentLayerId": 173,
          "defaultVisibility": true,
          "subLayerIds": [
            185,
            186,
            187,
            188
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 185,
          "name": "Tandem Drive Network 4.3 Bridges",
          "parentLayerId": 184,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 186,
          "name": "Tandem Drive Network 4.3 Intersections",
          "parentLayerId": 184,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 187,
          "name": "Tandem Drive Network 4.3 With Conditions",
          "parentLayerId": 184,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 188,
          "name": "Tandem Drive Network 4.3 Without Conditions",
          "parentLayerId": 184,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 189,
          "name": "Tandem Drive Network 5.3",
          "parentLayerId": 173,
          "defaultVisibility": true,
          "subLayerIds": [
            190,
            191,
            192,
            193
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 190,
          "name": "Tandem Drive Network 5.3 Bridges",
          "parentLayerId": 189,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 191,
          "name": "Tandem Drive Network 5.3 Intersections",
          "parentLayerId": 189,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 192,
          "name": "Tandem Drive Network 5.3 With Conditions",
          "parentLayerId": 189,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 193,
          "name": "Tandem Drive Network 5.3 Without Conditions",
          "parentLayerId": 189,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 194,
          "name": "Tandem Drive Network 6.3",
          "parentLayerId": 173,
          "defaultVisibility": true,
          "subLayerIds": [
            195,
            196,
            197,
            198
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 195,
          "name": "Tandem Drive Network 6.3 Bridges",
          "parentLayerId": 194,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 196,
          "name": "Tandem Drive Network 6.3 Intersections",
          "parentLayerId": 194,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 197,
          "name": "Tandem Drive Network 6.3 With Conditions",
          "parentLayerId": 194,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 198,
          "name": "Tandem Drive Network 6.3 Without Conditions",
          "parentLayerId": 194,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 199,
          "name": "Tandem Drive Network 7.3",
          "parentLayerId": 173,
          "defaultVisibility": true,
          "subLayerIds": [
            200,
            201,
            202,
            203
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 200,
          "name": "Tandem Drive Network 7.3 Bridges",
          "parentLayerId": 199,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 201,
          "name": "Tandem Drive Network 7.3 Intersections",
          "parentLayerId": 199,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 202,
          "name": "Tandem Drive Network 7.3 With Conditions",
          "parentLayerId": 199,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 203,
          "name": "Tandem Drive Network 7.3 Without Conditions",
          "parentLayerId": 199,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 204,
          "name": "Tandem Drive Network 9.3",
          "parentLayerId": 173,
          "defaultVisibility": true,
          "subLayerIds": [
            205,
            206,
            207,
            208
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 205,
          "name": "Tandem Drive Network 9.3 Bridges",
          "parentLayerId": 204,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 206,
          "name": "Tandem Drive Network 9.3 Intersections",
          "parentLayerId": 204,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 207,
          "name": "Tandem Drive Network 9.3 With Conditions",
          "parentLayerId": 204,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 208,
          "name": "Tandem Drive Network 9.3 Without Conditions",
          "parentLayerId": 204,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 209,
          "name": "Tandem Drive Network 10.3",
          "parentLayerId": 173,
          "defaultVisibility": true,
          "subLayerIds": [
            210,
            211,
            212,
            213
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 210,
          "name": "Tandem Drive Network 10.3 Bridges",
          "parentLayerId": 209,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 211,
          "name": "Tandem Drive Network 10.3 Intersections",
          "parentLayerId": 209,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 212,
          "name": "Tandem Drive Network 10.3 With Conditions",
          "parentLayerId": 209,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 213,
          "name": "Tandem Drive Network 10.3 Without Conditions",
          "parentLayerId": 209,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 214,
          "name": "Tandem Drive Level 3 All Networks",
          "parentLayerId": 173,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 215,
          "name": "Tri Drive Networks 1-5",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            216,
            221,
            226,
            231,
            236,
            241
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 216,
          "name": "Tri Drive Network 1",
          "parentLayerId": 215,
          "defaultVisibility": true,
          "subLayerIds": [
            217,
            218,
            219,
            220
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 217,
          "name": "Tri Drive Network 1 Bridges",
          "parentLayerId": 216,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 218,
          "name": "Tri Drive Network 1 Intersections",
          "parentLayerId": 216,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 219,
          "name": "Tri Drive Network 1 With Conditions",
          "parentLayerId": 216,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 220,
          "name": "Tri Drive Network 1 Without Conditions",
          "parentLayerId": 216,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 221,
          "name": "Tri Drive Network 2",
          "parentLayerId": 215,
          "defaultVisibility": true,
          "subLayerIds": [
            222,
            223,
            224,
            225
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 222,
          "name": "Tri Drive Network 2 Bridges",
          "parentLayerId": 221,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 223,
          "name": "Tri Drive Network 2 Intersections",
          "parentLayerId": 221,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 224,
          "name": "Tri Drive Network 2 With Conditions",
          "parentLayerId": 221,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 225,
          "name": "Tri Drive Network 2 Without Conditions",
          "parentLayerId": 221,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 226,
          "name": "Tri Drive Network 3",
          "parentLayerId": 215,
          "defaultVisibility": true,
          "subLayerIds": [
            227,
            228,
            229,
            230
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 227,
          "name": "Tri Drive Network 3 Bridges",
          "parentLayerId": 226,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 228,
          "name": "Tri Drive Network 3 Intersections",
          "parentLayerId": 226,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 229,
          "name": "Tri Drive Network 3 With Conditions",
          "parentLayerId": 226,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 230,
          "name": "Tri Drive Network 3 Without Conditions",
          "parentLayerId": 226,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 231,
          "name": "Tri Drive Network 4",
          "parentLayerId": 215,
          "defaultVisibility": true,
          "subLayerIds": [
            232,
            233,
            234,
            235
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 232,
          "name": "Tri Drive Network 4 Bridges",
          "parentLayerId": 231,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 233,
          "name": "Tri Drive Network 4 Intersections",
          "parentLayerId": 231,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 234,
          "name": "Tri Drive Network 4 With Conditions",
          "parentLayerId": 231,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 235,
          "name": "Tri Drive Network 4 Without Conditions",
          "parentLayerId": 231,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 236,
          "name": "Tri Drive Network 5",
          "parentLayerId": 215,
          "defaultVisibility": true,
          "subLayerIds": [
            237,
            238,
            239,
            240
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 237,
          "name": "Tri Drive Network 5 Bridges",
          "parentLayerId": 236,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 238,
          "name": "Tri Drive Network 5 Intersections",
          "parentLayerId": 236,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 239,
          "name": "Tri Drive Network 5 With Conditions",
          "parentLayerId": 236,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 240,
          "name": "Tri Drive Network 5 Without Conditions",
          "parentLayerId": 236,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 241,
          "name": "Tri Drive 1-5 All Networks",
          "parentLayerId": 215,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 242,
          "name": "Tri Drive Concessional Level 1",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            243,
            248,
            253,
            258,
            263,
            268
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 243,
          "name": "Tri Drive Network 1.1",
          "parentLayerId": 242,
          "defaultVisibility": true,
          "subLayerIds": [
            244,
            245,
            246,
            247
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 244,
          "name": "Tri Drive Network 1.1 Bridges",
          "parentLayerId": 243,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 245,
          "name": "Tri Drive Network 1.1 Intersections",
          "parentLayerId": 243,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 246,
          "name": "Tri Drive Network 1.1 With Conditions",
          "parentLayerId": 243,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 247,
          "name": "Tri Drive Network 1.1 Without Conditions",
          "parentLayerId": 243,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 248,
          "name": "Tri Drive Network 2.1",
          "parentLayerId": 242,
          "defaultVisibility": true,
          "subLayerIds": [
            249,
            250,
            251,
            252
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 249,
          "name": "Tri Drive Network 2.1 Bridges",
          "parentLayerId": 248,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 250,
          "name": "Tri Drive Network 2.1 Intersections",
          "parentLayerId": 248,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 251,
          "name": "Tri Drive Network 2.1 With Conditions",
          "parentLayerId": 248,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 252,
          "name": "Tri Drive Network 2.1 Without Conditions",
          "parentLayerId": 248,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 253,
          "name": "Tri Drive Network 3.1",
          "parentLayerId": 242,
          "defaultVisibility": true,
          "subLayerIds": [
            254,
            255,
            256,
            257
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 254,
          "name": "Tri Drive Network 3.1 Bridges",
          "parentLayerId": 253,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 255,
          "name": "Tri Drive Network 3.1 Intersections",
          "parentLayerId": 253,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 256,
          "name": "Tri Drive Network 3.1 With Conditions",
          "parentLayerId": 253,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 257,
          "name": "Tri Drive Network 3.1 Without Conditions",
          "parentLayerId": 253,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 258,
          "name": "Tri Drive Network 4.1",
          "parentLayerId": 242,
          "defaultVisibility": true,
          "subLayerIds": [
            259,
            260,
            261,
            262
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 259,
          "name": "Tri Drive Network 4.1 Bridges",
          "parentLayerId": 258,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 260,
          "name": "Tri Drive Network 4.1 Intersections",
          "parentLayerId": 258,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 261,
          "name": "Tri Drive Network 4.1 With Conditions",
          "parentLayerId": 258,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 262,
          "name": "Tri Drive Network 4.1 Without Conditions",
          "parentLayerId": 258,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 263,
          "name": "Tri Drive Network 5.1",
          "parentLayerId": 242,
          "defaultVisibility": true,
          "subLayerIds": [
            264,
            265,
            266,
            267
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 264,
          "name": "Tri Drive Network 5.1 Bridges",
          "parentLayerId": 263,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 265,
          "name": "Tri Drive Network 5.1 Intersections",
          "parentLayerId": 263,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 266,
          "name": "Tri Drive Network 5.1 With Conditions",
          "parentLayerId": 263,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 267,
          "name": "Tri Drive Network 5.1 Without Conditions",
          "parentLayerId": 263,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 268,
          "name": "Tri Drive Level 1 All Networks",
          "parentLayerId": 242,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 269,
          "name": "Tri Drive Concessional Level 2",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            270,
            275,
            280,
            285,
            290,
            295
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 270,
          "name": "Tri Drive Network 1.2",
          "parentLayerId": 269,
          "defaultVisibility": true,
          "subLayerIds": [
            271,
            272,
            273,
            274
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 271,
          "name": "Tri Drive Network 1.2 Bridges",
          "parentLayerId": 270,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 272,
          "name": "Tri Drive Network 1.2 Intersections",
          "parentLayerId": 270,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 273,
          "name": "Tri Drive Network 1.2 With Conditions",
          "parentLayerId": 270,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 274,
          "name": "Tri Drive Network 1.2 Without Conditions",
          "parentLayerId": 270,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 275,
          "name": "Tri Drive Network 2.2",
          "parentLayerId": 269,
          "defaultVisibility": true,
          "subLayerIds": [
            276,
            277,
            278,
            279
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 276,
          "name": "Tri Drive Network 2.2 Bridges",
          "parentLayerId": 275,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 277,
          "name": "Tri Drive Network 2.2 Intersections",
          "parentLayerId": 275,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 278,
          "name": "Tri Drive Network 2.2 With Conditions",
          "parentLayerId": 275,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 279,
          "name": "Tri Drive Network 2.2 Without Conditions",
          "parentLayerId": 275,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 280,
          "name": "Tri Drive Network 3.2",
          "parentLayerId": 269,
          "defaultVisibility": true,
          "subLayerIds": [
            281,
            282,
            283,
            284
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 281,
          "name": "Tri Drive Network 3.2 Bridges",
          "parentLayerId": 280,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 282,
          "name": "Tri Drive Network 3.2 Intersections",
          "parentLayerId": 280,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 283,
          "name": "Tri Drive Network 3.2 With Conditions",
          "parentLayerId": 280,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 284,
          "name": "Tri Drive Network 3.2 Without Conditions",
          "parentLayerId": 280,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 285,
          "name": "Tri Drive Network 4.2",
          "parentLayerId": 269,
          "defaultVisibility": true,
          "subLayerIds": [
            286,
            287,
            288,
            289
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 286,
          "name": "Tri Drive Network 4.2 Bridges",
          "parentLayerId": 285,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 287,
          "name": "Tri Drive Network 4.2 Intersections",
          "parentLayerId": 285,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 288,
          "name": "Tri Drive Network 4.2 With Conditions",
          "parentLayerId": 285,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 289,
          "name": "Tri Drive Network 4.2 Without Conditions",
          "parentLayerId": 285,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 290,
          "name": "Tri Drive Network 5.2",
          "parentLayerId": 269,
          "defaultVisibility": true,
          "subLayerIds": [
            291,
            292,
            293,
            294
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 291,
          "name": "Tri Drive Network 5.2 Bridges",
          "parentLayerId": 290,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 292,
          "name": "Tri Drive Network 5.2 Intersections",
          "parentLayerId": 290,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 293,
          "name": "Tri Drive Network 5.2 With Conditions",
          "parentLayerId": 290,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 294,
          "name": "Tri Drive Network 5.2 Without Conditions",
          "parentLayerId": 290,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 295,
          "name": "Tri Drive Level 2 All Networks",
          "parentLayerId": 269,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 296,
          "name": "Tri Drive Concessional Level 3",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            297,
            302,
            307,
            312,
            317,
            322
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 297,
          "name": "Tri Drive Network 1.3",
          "parentLayerId": 296,
          "defaultVisibility": true,
          "subLayerIds": [
            298,
            299,
            300,
            301
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 298,
          "name": "Tri Drive Network 1.3 Bridges",
          "parentLayerId": 297,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 299,
          "name": "Tri Drive Network 1.3 Intersections",
          "parentLayerId": 297,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 300,
          "name": "Tri Drive Network 1.3 With Conditions",
          "parentLayerId": 297,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 301,
          "name": "Tri Drive Network 1.3 Without Conditions",
          "parentLayerId": 297,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 302,
          "name": "Tri Drive Network 2.3",
          "parentLayerId": 296,
          "defaultVisibility": true,
          "subLayerIds": [
            303,
            304,
            305,
            306
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 303,
          "name": "Tri Drive Network 2.3 Bridges",
          "parentLayerId": 302,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 304,
          "name": "Tri Drive Network 2.3 Intersections",
          "parentLayerId": 302,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 305,
          "name": "Tri Drive Network 2.3 With Conditions",
          "parentLayerId": 302,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 306,
          "name": "Tri Drive Network 2.3 Without Conditions",
          "parentLayerId": 302,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 307,
          "name": "Tri Drive Network 3.3",
          "parentLayerId": 296,
          "defaultVisibility": true,
          "subLayerIds": [
            308,
            309,
            310,
            311
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 308,
          "name": "Tri Drive Network 3.3 Bridges",
          "parentLayerId": 307,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 309,
          "name": "Tri Drive Network 3.3 Intersections",
          "parentLayerId": 307,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 310,
          "name": "Tri Drive Network 3.3 With Conditions",
          "parentLayerId": 307,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 311,
          "name": "Tri Drive Network 3.3 Without Conditions",
          "parentLayerId": 307,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 312,
          "name": "Tri Drive Network 4.3",
          "parentLayerId": 296,
          "defaultVisibility": true,
          "subLayerIds": [
            313,
            314,
            315,
            316
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 313,
          "name": "Tri Drive Network 4.3 Bridges",
          "parentLayerId": 312,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 314,
          "name": "Tri Drive Network 4.3 Intersections",
          "parentLayerId": 312,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 315,
          "name": "Tri Drive Network 4.3 With Conditions",
          "parentLayerId": 312,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 316,
          "name": "Tri Drive Network 4.3 Without Conditions",
          "parentLayerId": 312,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 317,
          "name": "Tri Drive Network 5.3",
          "parentLayerId": 296,
          "defaultVisibility": true,
          "subLayerIds": [
            318,
            319,
            320,
            321
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 318,
          "name": "Tri Drive Network 5.3 Bridges",
          "parentLayerId": 317,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 319,
          "name": "Tri Drive Network 5.3 Intersections",
          "parentLayerId": 317,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 320,
          "name": "Tri Drive Network 5.3 With Conditions",
          "parentLayerId": 317,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 321,
          "name": "Tri Drive Network 5.3 Without Conditions",
          "parentLayerId": 317,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 322,
          "name": "Tri Drive Level 3 All Networks",
          "parentLayerId": 296,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 323,
          "name": "PBS Tandem Drive Network Level 1",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            324,
            329,
            334,
            339
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 324,
          "name": "PBS Tandem Drive Network 2B.1",
          "parentLayerId": 323,
          "defaultVisibility": true,
          "subLayerIds": [
            325,
            326,
            327,
            328
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 325,
          "name": "PBS Tandem Drive Network 2B.1 Bridges",
          "parentLayerId": 324,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 326,
          "name": "PBS Tandem Drive Network 2B.1 Intersections",
          "parentLayerId": 324,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 327,
          "name": "PBS Tandem Drive Network 2B.1 With Conditions",
          "parentLayerId": 324,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 328,
          "name": "PBS Tandem Drive Network 2B.1 Without Conditions",
          "parentLayerId": 324,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 329,
          "name": "PBS Tandem Drive Network 3B.1",
          "parentLayerId": 323,
          "defaultVisibility": true,
          "subLayerIds": [
            330,
            331,
            332,
            333
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 330,
          "name": "PBS Tandem Drive Network 3B.1 Bridges",
          "parentLayerId": 329,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 331,
          "name": "PBS Tandem Drive Network 3B.1 Intersections",
          "parentLayerId": 329,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 332,
          "name": "PBS Tandem Drive Network 3B.1 With Conditions",
          "parentLayerId": 329,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 333,
          "name": "PBS Tandem Drive Network 3B.1 Without Conditions",
          "parentLayerId": 329,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 334,
          "name": "PBS Tandem Drive Network 4B.1",
          "parentLayerId": 323,
          "defaultVisibility": true,
          "subLayerIds": [
            335,
            336,
            337,
            338
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 335,
          "name": "PBS Tandem Drive Network 4B.1 Bridges",
          "parentLayerId": 334,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 336,
          "name": "PBS Tandem Drive Network 4B.1 Intersections",
          "parentLayerId": 334,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 337,
          "name": "PBS Tandem Drive Network 4B.1 With Conditions",
          "parentLayerId": 334,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 338,
          "name": "PBS Tandem Drive Network 4B.1 Without Conditions",
          "parentLayerId": 334,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 339,
          "name": "PBS Tandem Drive Level 1 All Networks",
          "parentLayerId": 323,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 340,
          "name": "PBS Tandem Drive Network Level 2",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            341,
            346,
            351,
            356
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 341,
          "name": "PBS Tandem Drive Network 2B.2",
          "parentLayerId": 340,
          "defaultVisibility": true,
          "subLayerIds": [
            342,
            343,
            344,
            345
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 342,
          "name": "PBS Tandem Drive Network 2B.2 Bridges",
          "parentLayerId": 341,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 343,
          "name": "PBS Tandem Drive Network 2B.2 Intersections",
          "parentLayerId": 341,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 344,
          "name": "PBS Tandem Drive Network 2B.2 With Conditions",
          "parentLayerId": 341,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 345,
          "name": "PBS Tandem Drive Network 2B.2 Without Conditions",
          "parentLayerId": 341,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 346,
          "name": "PBS Tandem Drive Network 3B.2",
          "parentLayerId": 340,
          "defaultVisibility": true,
          "subLayerIds": [
            347,
            348,
            349,
            350
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 347,
          "name": "PBS Tandem Drive Network 3B.2 Bridges",
          "parentLayerId": 346,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 348,
          "name": "PBS Tandem Drive Network 3B.2 Intersections",
          "parentLayerId": 346,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 349,
          "name": "PBS Tandem Drive Network 3B.2 With Conditions",
          "parentLayerId": 346,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 350,
          "name": "PBS Tandem Drive Network 3B.2 Without Conditions",
          "parentLayerId": 346,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 351,
          "name": "PBS Tandem Drive Network 4B.2",
          "parentLayerId": 340,
          "defaultVisibility": true,
          "subLayerIds": [
            352,
            353,
            354,
            355
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 352,
          "name": "PBS Tandem Drive Network 4B.2 Bridges",
          "parentLayerId": 351,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 353,
          "name": "PBS Tandem Drive Network 4B.2 Intersections",
          "parentLayerId": 351,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 354,
          "name": "PBS Tandem Drive Network 4B.2 With Conditions",
          "parentLayerId": 351,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 355,
          "name": "PBS Tandem Drive Network 4B.2 Without Conditions",
          "parentLayerId": 351,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 356,
          "name": "PBS Tandem Drive Level 2 All Networks",
          "parentLayerId": 340,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 357,
          "name": "PBS Tandem Drive Network Level 3",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            358,
            363,
            368,
            373
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 358,
          "name": "PBS Tandem Drive Network 2B.3",
          "parentLayerId": 357,
          "defaultVisibility": true,
          "subLayerIds": [
            359,
            360,
            361,
            362
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 359,
          "name": "PBS Tandem Drive Network 2B.3 Bridges",
          "parentLayerId": 358,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 360,
          "name": "PBS Tandem Drive Network 2B.3 Intersections",
          "parentLayerId": 358,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 361,
          "name": "PBS Tandem Drive Network 2B.3 With Conditions",
          "parentLayerId": 358,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 362,
          "name": "PBS Tandem Drive Network 2B.3 Without Conditions",
          "parentLayerId": 358,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 363,
          "name": "PBS Tandem Drive Network 3B.3",
          "parentLayerId": 357,
          "defaultVisibility": true,
          "subLayerIds": [
            364,
            365,
            366,
            367
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 364,
          "name": "PBS Tandem Drive Network 3B.3 Bridges",
          "parentLayerId": 363,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 365,
          "name": "PBS Tandem Drive Network 3B.3 Intersections",
          "parentLayerId": 363,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 366,
          "name": "PBS Tandem Drive Network 3B.3 With Conditions",
          "parentLayerId": 363,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 367,
          "name": "PBS Tandem Drive Network 3B.3 Without Conditions",
          "parentLayerId": 363,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 368,
          "name": "PBS Tandem Drive Network 4B.3",
          "parentLayerId": 357,
          "defaultVisibility": true,
          "subLayerIds": [
            369,
            370,
            371,
            372
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 369,
          "name": "PBS Tandem Drive Network 4B.3 Bridges",
          "parentLayerId": 368,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 370,
          "name": "PBS Tandem Drive Network 4B.3 Intersections",
          "parentLayerId": 368,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 371,
          "name": "PBS Tandem Drive Network 4B.3 With Conditions",
          "parentLayerId": 368,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 372,
          "name": "PBS Tandem Drive Network 4B.3 Without Conditions",
          "parentLayerId": 368,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 373,
          "name": "PBS Tandem Drive Level 3 All Networks",
          "parentLayerId": 357,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 374,
          "name": "PBS Tandem Drive Quad Axle Network Level 1",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            375,
            380,
            385,
            390,
            395,
            400,
            405,
            410
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 375,
          "name": "PBS Tandem Drive Quad Axle Network 1.1",
          "parentLayerId": 374,
          "defaultVisibility": true,
          "subLayerIds": [
            376,
            377,
            378,
            379
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 376,
          "name": "PBS Tandem Drive Quad Axle Network 1.1 Bridges",
          "parentLayerId": 375,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 377,
          "name": "PBS Tandem Drive Quad Axle Network 1.1 Intersections",
          "parentLayerId": 375,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 378,
          "name": "PBS Tandem Drive Quad Axle Network 1.1 With Conditions",
          "parentLayerId": 375,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 379,
          "name": "PBS Tandem Drive Quad Axle Network 1.1 Without Conditions",
          "parentLayerId": 375,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 380,
          "name": "PBS Tandem Drive Quad Axle Network 2.1",
          "parentLayerId": 374,
          "defaultVisibility": true,
          "subLayerIds": [
            381,
            382,
            383,
            384
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 381,
          "name": "PBS Tandem Drive Quad Axle Network 2.1 Bridges",
          "parentLayerId": 380,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 382,
          "name": "PBS Tandem Drive Quad Axle Network 2.1 Intersections",
          "parentLayerId": 380,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 383,
          "name": "PBS Tandem Drive Quad Axle Network 2.1 With Conditions",
          "parentLayerId": 380,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 384,
          "name": "PBS Tandem Drive Quad Axle Network 2.1 Without Conditions",
          "parentLayerId": 380,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 385,
          "name": "PBS Tandem Drive Quad Axle Network 2B.1",
          "parentLayerId": 374,
          "defaultVisibility": true,
          "subLayerIds": [
            386,
            387,
            388,
            389
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 386,
          "name": "PBS Tandem Drive Quad Axle Network 2B.1 Bridges",
          "parentLayerId": 385,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 387,
          "name": "PBS Tandem Drive Quad Axle Network 2B.1 Intersections",
          "parentLayerId": 385,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 388,
          "name": "PBS Tandem Drive Quad Axle Network 2B.1 With Conditions",
          "parentLayerId": 385,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 389,
          "name": "PBS Tandem Drive Quad Axle Network 2B.1 Without Conditions",
          "parentLayerId": 385,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 390,
          "name": "PBS Tandem Drive Quad Axle Network 3.1",
          "parentLayerId": 374,
          "defaultVisibility": true,
          "subLayerIds": [
            391,
            392,
            393,
            394
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 391,
          "name": "PBS Tandem Drive Quad Axle Network 3.1 Bridges",
          "parentLayerId": 390,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 392,
          "name": "PBS Tandem Drive Quad Axle Network 3.1 Intersections",
          "parentLayerId": 390,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 393,
          "name": "PBS Tandem Drive Quad Axle Network 3.1 With Conditions",
          "parentLayerId": 390,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 394,
          "name": "PBS Tandem Drive Quad Axle Network 3.1 Without Conditions",
          "parentLayerId": 390,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 395,
          "name": "PBS Tandem Drive Quad Axle Network 3B.1",
          "parentLayerId": 374,
          "defaultVisibility": true,
          "subLayerIds": [
            396,
            397,
            398,
            399
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 396,
          "name": "PBS Tandem Drive Quad Axle Network 3B.1 Bridges",
          "parentLayerId": 395,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 397,
          "name": "PBS Tandem Drive Quad Axle Network 3B.1 Intersections",
          "parentLayerId": 395,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 398,
          "name": "PBS Tandem Drive Quad Axle Network 3B.1 With Conditions",
          "parentLayerId": 395,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 399,
          "name": "PBS Tandem Drive Quad Axle Network 3B.1 Without Conditions",
          "parentLayerId": 395,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 400,
          "name": "PBS Tandem Drive Quad Axle Network 4.1",
          "parentLayerId": 374,
          "defaultVisibility": true,
          "subLayerIds": [
            401,
            402,
            403,
            404
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 401,
          "name": "PBS Tandem Drive Quad Axle Network 4.1 Bridges",
          "parentLayerId": 400,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 402,
          "name": "PBS Tandem Drive Quad Axle Network 4.1 Intersections",
          "parentLayerId": 400,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 403,
          "name": "PBS Tandem Drive Quad Axle Network 4.1 With Conditions",
          "parentLayerId": 400,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 404,
          "name": "PBS Tandem Drive Quad Axle Network 4.1 Without Conditions",
          "parentLayerId": 400,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 405,
          "name": "PBS Tandem Drive Quad Axle Network 4B.1",
          "parentLayerId": 374,
          "defaultVisibility": true,
          "subLayerIds": [
            406,
            407,
            408,
            409
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 406,
          "name": "PBS Tandem Drive Quad Axle Network 4B.1 Bridges",
          "parentLayerId": 405,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 407,
          "name": "PBS Tandem Drive Quad Axle Network 4B.1 Intersections",
          "parentLayerId": 405,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 408,
          "name": "PBS Tandem Drive Quad Axle Network 4B.1 With Conditions",
          "parentLayerId": 405,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 409,
          "name": "PBS Tandem Drive Quad Axle Network 4B.1 Without Conditions",
          "parentLayerId": 405,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 410,
          "name": "PBS Tandem Drive Quad Axle Level 1 All Networks",
          "parentLayerId": 374,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 411,
          "name": "PBS Tandem Drive Quad Axle Network Level 2",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            412,
            417,
            422,
            427,
            432,
            437,
            442,
            447
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 412,
          "name": "PBS Tandem Drive Quad Axle Network 1.2",
          "parentLayerId": 411,
          "defaultVisibility": true,
          "subLayerIds": [
            413,
            414,
            415,
            416
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 413,
          "name": "PBS Tandem Drive Quad Axle Network 1.2 Bridges",
          "parentLayerId": 412,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 414,
          "name": "PBS Tandem Drive Quad Axle Network 1.2 Intersections",
          "parentLayerId": 412,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 415,
          "name": "PBS Tandem Drive Quad Axle Network 1.2 With Conditions",
          "parentLayerId": 412,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 416,
          "name": "PBS Tandem Drive Quad Axle Network 1.2 Without Conditions",
          "parentLayerId": 412,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 417,
          "name": "PBS Tandem Drive Quad Axle Network 2.2",
          "parentLayerId": 411,
          "defaultVisibility": true,
          "subLayerIds": [
            418,
            419,
            420,
            421
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 418,
          "name": "PBS Tandem Drive Quad Axle Network 2.2 Bridges",
          "parentLayerId": 417,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 419,
          "name": "PBS Tandem Drive Quad Axle Network 2.2 Intersections",
          "parentLayerId": 417,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 420,
          "name": "PBS Tandem Drive Quad Axle Network 2.2 With Conditions",
          "parentLayerId": 417,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 421,
          "name": "PBS Tandem Drive Quad Axle Network 2.2 Without Conditions",
          "parentLayerId": 417,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 422,
          "name": "PBS Tandem Drive Quad Axle Network 2B.2",
          "parentLayerId": 411,
          "defaultVisibility": true,
          "subLayerIds": [
            423,
            424,
            425,
            426
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 423,
          "name": "PBS Tandem Drive Quad Axle Network 2B.2 Bridges",
          "parentLayerId": 422,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 424,
          "name": "PBS Tandem Drive Quad Axle Network 2B.2 Intersections",
          "parentLayerId": 422,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 425,
          "name": "PBS Tandem Drive Quad Axle Network 2B.2 With Conditions",
          "parentLayerId": 422,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 426,
          "name": "PBS Tandem Drive Quad Axle Network 2B.2 Without Conditions",
          "parentLayerId": 422,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 427,
          "name": "PBS Tandem Drive Quad Axle Network 3.2",
          "parentLayerId": 411,
          "defaultVisibility": true,
          "subLayerIds": [
            428,
            429,
            430,
            431
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 428,
          "name": "PBS Tandem Drive Quad Axle Network 3.2 Bridges",
          "parentLayerId": 427,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 429,
          "name": "PBS Tandem Drive Quad Axle Network 3.2 Intersections",
          "parentLayerId": 427,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 430,
          "name": "PBS Tandem Drive Quad Axle Network 3.2 With Conditions",
          "parentLayerId": 427,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 431,
          "name": "PBS Tandem Drive Quad Axle Network 3.2 Without Conditions",
          "parentLayerId": 427,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 432,
          "name": "PBS Tandem Drive Quad Axle Network 3B.2",
          "parentLayerId": 411,
          "defaultVisibility": true,
          "subLayerIds": [
            433,
            434,
            435,
            436
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 433,
          "name": "PBS Tandem Drive Quad Axle Network 3B.2 Bridges",
          "parentLayerId": 432,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 434,
          "name": "PBS Tandem Drive Quad Axle Network 3B.2 Intersections",
          "parentLayerId": 432,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 435,
          "name": "PBS Tandem Drive Quad Axle Network 3B.2 With Conditions",
          "parentLayerId": 432,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 436,
          "name": "PBS Tandem Drive Quad Axle Network 3B.2 Without Conditions",
          "parentLayerId": 432,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 437,
          "name": "PBS Tandem Drive Quad Axle Network 4.2",
          "parentLayerId": 411,
          "defaultVisibility": true,
          "subLayerIds": [
            438,
            439,
            440,
            441
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 438,
          "name": "PBS Tandem Drive Quad Axle Network 4.2 Bridges",
          "parentLayerId": 437,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 439,
          "name": "PBS Tandem Drive Quad Axle Network 4.2 Intersections",
          "parentLayerId": 437,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 440,
          "name": "PBS Tandem Drive Quad Axle Network 4.2 With Conditions",
          "parentLayerId": 437,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 441,
          "name": "PBS Tandem Drive Quad Axle Network 4.2 Without Conditions",
          "parentLayerId": 437,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 442,
          "name": "PBS Tandem Drive Quad Axle Network 4B.2",
          "parentLayerId": 411,
          "defaultVisibility": true,
          "subLayerIds": [
            443,
            444,
            445,
            446
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 443,
          "name": "PBS Tandem Drive Quad Axle Network 4B.2 Bridges",
          "parentLayerId": 442,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 444,
          "name": "PBS Tandem Drive Quad Axle Network 4B.2 Intersections",
          "parentLayerId": 442,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 445,
          "name": "PBS Tandem Drive Quad Axle Network 4B.2 With Conditions",
          "parentLayerId": 442,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 446,
          "name": "PBS Tandem Drive Quad Axle Network 4B.2 Without Conditions",
          "parentLayerId": 442,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 447,
          "name": "PBS Tandem Drive Quad Axle Level 2 All Networks",
          "parentLayerId": 411,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 448,
          "name": "PBS Tandem Drive Quad Axle Network Level 3",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            449,
            454,
            459,
            464,
            469,
            474,
            479,
            484
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 449,
          "name": "PBS Tandem Drive Quad Axle Network 1.3",
          "parentLayerId": 448,
          "defaultVisibility": true,
          "subLayerIds": [
            450,
            451,
            452,
            453
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 450,
          "name": "PBS Tandem Drive Quad Axle Network 1.3 Bridges",
          "parentLayerId": 449,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 451,
          "name": "PBS Tandem Drive Quad Axle Network 1.3 Intersections",
          "parentLayerId": 449,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 452,
          "name": "PBS Tandem Drive Quad Axle Network 1.3 With Conditions",
          "parentLayerId": 449,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 453,
          "name": "PBS Tandem Drive Quad Axle Network 1.3 Without Conditions",
          "parentLayerId": 449,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 454,
          "name": "PBS Tandem Drive Quad Axle Network 2.3",
          "parentLayerId": 448,
          "defaultVisibility": true,
          "subLayerIds": [
            455,
            456,
            457,
            458
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 455,
          "name": "PBS Tandem Drive Quad Axle Network 2.3 Bridges",
          "parentLayerId": 454,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 456,
          "name": "PBS Tandem Drive Quad Axle Network 2.3 Intersections",
          "parentLayerId": 454,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 457,
          "name": "PBS Tandem Drive Quad Axle Network 2.3 With Conditions",
          "parentLayerId": 454,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 458,
          "name": "PBS Tandem Drive Quad Axle Network 2.3 Without Conditions",
          "parentLayerId": 454,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 459,
          "name": "PBS Tandem Drive Quad Axle Network 2B.3",
          "parentLayerId": 448,
          "defaultVisibility": true,
          "subLayerIds": [
            460,
            461,
            462,
            463
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 460,
          "name": "PBS Tandem Drive Quad Axle Network 2B.3 Bridges",
          "parentLayerId": 459,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 461,
          "name": "PBS Tandem Drive Quad Axle Network 2B.3 Intersections",
          "parentLayerId": 459,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 462,
          "name": "PBS Tandem Drive Quad Axle Network 2B.3 With Conditions",
          "parentLayerId": 459,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 463,
          "name": "PBS Tandem Drive Quad Axle Network 2B.3 Without Conditions",
          "parentLayerId": 459,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 464,
          "name": "PBS Tandem Drive Quad Axle Network 3.3",
          "parentLayerId": 448,
          "defaultVisibility": true,
          "subLayerIds": [
            465,
            466,
            467,
            468
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 465,
          "name": "PBS Tandem Drive Quad Axle Network 3.3 Bridges",
          "parentLayerId": 464,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 466,
          "name": "PBS Tandem Drive Quad Axle Network 3.3 Intersections",
          "parentLayerId": 464,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 467,
          "name": "PBS Tandem Drive Quad Axle Network 3.3 With Conditions",
          "parentLayerId": 464,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 468,
          "name": "PBS Tandem Drive Quad Axle Network 3.3 Without Conditions",
          "parentLayerId": 464,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 469,
          "name": "PBS Tandem Drive Quad Axle Network 3B.3",
          "parentLayerId": 448,
          "defaultVisibility": true,
          "subLayerIds": [
            470,
            471,
            472,
            473
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 470,
          "name": "PBS Tandem Drive Quad Axle Network 3B.3 Bridges",
          "parentLayerId": 469,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 471,
          "name": "PBS Tandem Drive Quad Axle Network 3B.3 Intersections",
          "parentLayerId": 469,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 472,
          "name": "PBS Tandem Drive Quad Axle Network 3B.3 With Conditions",
          "parentLayerId": 469,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 473,
          "name": "PBS Tandem Drive Quad Axle Network 3B.3 Without Conditions",
          "parentLayerId": 469,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 474,
          "name": "PBS Tandem Drive Quad Axle Network 4.3",
          "parentLayerId": 448,
          "defaultVisibility": true,
          "subLayerIds": [
            475,
            476,
            477,
            478
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 475,
          "name": "PBS Tandem Drive Quad Axle Network 4.3 Bridges",
          "parentLayerId": 474,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 476,
          "name": "PBS Tandem Drive Quad Axle Network 4.3 Intersections",
          "parentLayerId": 474,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 477,
          "name": "PBS Tandem Drive Quad Axle Network 4.3 With Conditions",
          "parentLayerId": 474,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 478,
          "name": "PBS Tandem Drive Quad Axle Network 4.3 Without Conditions",
          "parentLayerId": 474,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 479,
          "name": "PBS Tandem Drive Quad Axle Network 4B.3",
          "parentLayerId": 448,
          "defaultVisibility": true,
          "subLayerIds": [
            480,
            481,
            482,
            483
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 480,
          "name": "PBS Tandem Drive Quad Axle Network 4B.3 Bridges",
          "parentLayerId": 479,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 481,
          "name": "PBS Tandem Drive Quad Axle Network 4B.3 Intersections",
          "parentLayerId": 479,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 482,
          "name": "PBS Tandem Drive Quad Axle Network 4B.3 With Conditions",
          "parentLayerId": 479,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 483,
          "name": "PBS Tandem Drive Quad Axle Network 4B.3 Without Conditions",
          "parentLayerId": 479,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 484,
          "name": "PBS Tandem Drive Quad Axle Level 3 All Networks",
          "parentLayerId": 448,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 485,
          "name": "PBS Tri Drive Network Level 1",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            486,
            491,
            496,
            501
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 486,
          "name": "PBS Tri Drive Network 2B.1",
          "parentLayerId": 485,
          "defaultVisibility": true,
          "subLayerIds": [
            487,
            488,
            489,
            490
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 487,
          "name": "PBS Tri Drive Network 2B.1 Bridges",
          "parentLayerId": 486,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 488,
          "name": "PBS Tri Drive Network 2B.1 Intersections",
          "parentLayerId": 486,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 489,
          "name": "PBS Tri Drive Network 2B.1 With Conditions",
          "parentLayerId": 486,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 490,
          "name": "PBS Tri Drive Network 2B.1 Without Conditions",
          "parentLayerId": 486,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 491,
          "name": "PBS Tri Drive Network 3B.1",
          "parentLayerId": 485,
          "defaultVisibility": true,
          "subLayerIds": [
            492,
            493,
            494,
            495
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 492,
          "name": "PBS Tri Drive Network 3B.1 Bridges",
          "parentLayerId": 491,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 493,
          "name": "PBS Tri Drive Network 3B.1 Intersections",
          "parentLayerId": 491,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 494,
          "name": "PBS Tri Drive Network 3B.1 With Conditions",
          "parentLayerId": 491,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 495,
          "name": "PBS Tri Drive Network 3B.1 Without Conditions",
          "parentLayerId": 491,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 496,
          "name": "PBS Tri Drive Network 4B.1",
          "parentLayerId": 485,
          "defaultVisibility": true,
          "subLayerIds": [
            497,
            498,
            499,
            500
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 497,
          "name": "PBS Tri Drive Network 4B.1 Bridges",
          "parentLayerId": 496,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 498,
          "name": "PBS Tri Drive Network 4B.1 Intersections",
          "parentLayerId": 496,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 499,
          "name": "PBS Tri Drive Network 4B.1 With Conditions",
          "parentLayerId": 496,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 500,
          "name": "PBS Tri Drive Network 4B.1 Without Conditions",
          "parentLayerId": 496,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 501,
          "name": "PBS Tri Drive Level 1 All Networks",
          "parentLayerId": 485,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 502,
          "name": "PBS Tri Drive Network Level 2",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            503,
            508,
            513,
            518
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 503,
          "name": "PBS Tri Drive Network 2B.2",
          "parentLayerId": 502,
          "defaultVisibility": true,
          "subLayerIds": [
            504,
            505,
            506,
            507
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 504,
          "name": "PBS Tri Drive Network 2B.2 Bridges",
          "parentLayerId": 503,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 505,
          "name": "PBS Tri Drive Network 2B.2 Intersections",
          "parentLayerId": 503,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 506,
          "name": "PBS Tri Drive Network 2B.2 With Conditions",
          "parentLayerId": 503,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 507,
          "name": "PBS Tri Drive Network 2B.2 Without Conditions",
          "parentLayerId": 503,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 508,
          "name": "PBS Tri Drive Network 3B.2",
          "parentLayerId": 502,
          "defaultVisibility": true,
          "subLayerIds": [
            509,
            510,
            511,
            512
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 509,
          "name": "PBS Tri Drive Network 3B.2 Bridges",
          "parentLayerId": 508,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 510,
          "name": "PBS Tri Drive Network 3B.2 Intersections",
          "parentLayerId": 508,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 511,
          "name": "PBS Tri Drive Network 3B.2 With Conditions",
          "parentLayerId": 508,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 512,
          "name": "PBS Tri Drive Network 3B.2 Without Conditions",
          "parentLayerId": 508,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 513,
          "name": "PBS Tri Drive Network 4B.2",
          "parentLayerId": 502,
          "defaultVisibility": true,
          "subLayerIds": [
            514,
            515,
            516,
            517
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 514,
          "name": "PBS Tri Drive Network 4B.2 Bridges",
          "parentLayerId": 513,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 515,
          "name": "PBS Tri Drive Network 4B.2 Intersections",
          "parentLayerId": 513,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 516,
          "name": "PBS Tri Drive Network 4B.2 With Conditions",
          "parentLayerId": 513,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 517,
          "name": "PBS Tri Drive Network 4B.2 Without Conditions",
          "parentLayerId": 513,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 518,
          "name": "PBS Tri Drive Level 2 All Networks",
          "parentLayerId": 502,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 519,
          "name": "PBS Tri Drive Network Level 3",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            520,
            525,
            530,
            535
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 520,
          "name": "PBS Tri Drive Network 2B.3",
          "parentLayerId": 519,
          "defaultVisibility": true,
          "subLayerIds": [
            521,
            522,
            523,
            524
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 521,
          "name": "PBS Tri Drive Network 2B.3 Bridges",
          "parentLayerId": 520,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 522,
          "name": "PBS Tri Drive Network 2B.3 Intersections",
          "parentLayerId": 520,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 523,
          "name": "PBS Tri Drive Network 2B.3 With Conditions",
          "parentLayerId": 520,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 524,
          "name": "PBS Tri Drive Network 2B.3 Without Conditions",
          "parentLayerId": 520,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 525,
          "name": "PBS Tri Drive Network 3B.3",
          "parentLayerId": 519,
          "defaultVisibility": true,
          "subLayerIds": [
            526,
            527,
            528,
            529
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 526,
          "name": "PBS Tri Drive Network 3B.3 Bridges",
          "parentLayerId": 525,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 527,
          "name": "PBS Tri Drive Network 3B.3 Intersections",
          "parentLayerId": 525,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 528,
          "name": "PBS Tri Drive Network 3B.3 With Conditions",
          "parentLayerId": 525,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 529,
          "name": "PBS Tri Drive Network 3B.3 Without Conditions",
          "parentLayerId": 525,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 530,
          "name": "PBS Tri Drive Network 4B.3",
          "parentLayerId": 519,
          "defaultVisibility": true,
          "subLayerIds": [
            531,
            532,
            533,
            534
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 531,
          "name": "PBS Tri Drive Network 4B.3 Bridges",
          "parentLayerId": 530,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 532,
          "name": "PBS Tri Drive Network 4B.3 Intersections",
          "parentLayerId": 530,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 533,
          "name": "PBS Tri Drive Network 4B.3 With Conditions",
          "parentLayerId": 530,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 534,
          "name": "PBS Tri Drive Network 4B.3 Without Conditions",
          "parentLayerId": 530,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 535,
          "name": "PBS Tri Drive Level 3 All Networks",
          "parentLayerId": 519,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 536,
          "name": "PBS Tri Drive Quad Axle Network Level 1",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            537,
            542,
            547,
            552,
            557,
            562,
            567,
            572
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 537,
          "name": "PBS Tri Drive Quad Axle Network 1.1",
          "parentLayerId": 536,
          "defaultVisibility": true,
          "subLayerIds": [
            538,
            539,
            540,
            541
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 538,
          "name": "PBS Tri Drive Quad Axle Network 1.1 Bridges",
          "parentLayerId": 537,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 539,
          "name": "PBS Tri Drive Quad Axle Network 1.1 Intersections",
          "parentLayerId": 537,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 540,
          "name": "PBS Tri Drive Quad Axle Network 1.1 With Conditions",
          "parentLayerId": 537,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 541,
          "name": "PBS Tri Drive Quad Axle Network 1.1 Without Conditions",
          "parentLayerId": 537,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 542,
          "name": "PBS Tri Drive Quad Axle Network 2.1",
          "parentLayerId": 536,
          "defaultVisibility": true,
          "subLayerIds": [
            543,
            544,
            545,
            546
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 543,
          "name": "PBS Tri Drive Quad Axle Network 2.1 Bridges",
          "parentLayerId": 542,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 544,
          "name": "PBS Tri Drive Quad Axle Network 2.1 Intersections",
          "parentLayerId": 542,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 545,
          "name": "PBS Tri Drive Quad Axle Network 2.1 With Conditions",
          "parentLayerId": 542,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 546,
          "name": "PBS Tri Drive Quad Axle Network 2.1 Without Conditions",
          "parentLayerId": 542,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 547,
          "name": "PBS Tri Drive Quad Axle Network 2B.1",
          "parentLayerId": 536,
          "defaultVisibility": true,
          "subLayerIds": [
            548,
            549,
            550,
            551
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 548,
          "name": "PBS Tri Drive Quad Axle Network 2B.1 Bridges",
          "parentLayerId": 547,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 549,
          "name": "PBS Tri Drive Quad Axle Network 2B.1 Intersections",
          "parentLayerId": 547,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 550,
          "name": "PBS Tri Drive Quad Axle Network 2B.1 With Conditions",
          "parentLayerId": 547,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 551,
          "name": "PBS Tri Drive Quad Axle Network 2B.1 Without Conditions",
          "parentLayerId": 547,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 552,
          "name": "PBS Tri Drive Quad Axle Network 3.1",
          "parentLayerId": 536,
          "defaultVisibility": true,
          "subLayerIds": [
            553,
            554,
            555,
            556
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 553,
          "name": "PBS Tri Drive Quad Axle Network 3.1 Bridges",
          "parentLayerId": 552,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 554,
          "name": "PBS Tri Drive Quad Axle Network 3.1 Intersections",
          "parentLayerId": 552,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 555,
          "name": "PBS Tri Drive Quad Axle Network 3.1 With Conditions",
          "parentLayerId": 552,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 556,
          "name": "PBS Tri Drive Quad Axle Network 3.1 Without Conditions",
          "parentLayerId": 552,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 557,
          "name": "PBS Tri Drive Quad Axle Network 3B.1",
          "parentLayerId": 536,
          "defaultVisibility": true,
          "subLayerIds": [
            558,
            559,
            560,
            561
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 558,
          "name": "PBS Tri Drive Quad Axle Network 3B.1 Bridges",
          "parentLayerId": 557,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 559,
          "name": "PBS Tri Drive Quad Axle Network 3B.1 Intersections",
          "parentLayerId": 557,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 560,
          "name": "PBS Tri Drive Quad Axle Network 3B.1 With Conditions",
          "parentLayerId": 557,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 561,
          "name": "PBS Tri Drive Quad Axle Network 3B.1 Without Conditions",
          "parentLayerId": 557,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 562,
          "name": "PBS Tri Drive Quad Axle Network 4.1",
          "parentLayerId": 536,
          "defaultVisibility": true,
          "subLayerIds": [
            563,
            564,
            565,
            566
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 563,
          "name": "PBS Tri Drive Quad Axle Network 4.1 Bridges",
          "parentLayerId": 562,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 564,
          "name": "PBS Tri Drive Quad Axle Network 4.1 Intersections",
          "parentLayerId": 562,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 565,
          "name": "PBS Tri Drive Quad Axle Network 4.1 With Conditions",
          "parentLayerId": 562,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 566,
          "name": "PBS Tri Drive Quad Axle Network 4.1 Without Conditions",
          "parentLayerId": 562,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 567,
          "name": "PBS Tri Drive Quad Axle Network 4B.1",
          "parentLayerId": 536,
          "defaultVisibility": true,
          "subLayerIds": [
            568,
            569,
            570,
            571
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 568,
          "name": "PBS Tri Drive Quad Axle Network 4B.1 Bridges",
          "parentLayerId": 567,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 569,
          "name": "PBS Tri Drive Quad Axle Network 4B.1 Intersections",
          "parentLayerId": 567,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 570,
          "name": "PBS Tri Drive Quad Axle Network 4B.1 With Conditions",
          "parentLayerId": 567,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 571,
          "name": "PBS Tri Drive Quad Axle Network 4B.1 Without Conditions",
          "parentLayerId": 567,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 572,
          "name": "PBS Tri Drive Quad Axle Level 1 All Networks",
          "parentLayerId": 536,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 573,
          "name": "PBS Tri Drive Quad Axle Network Level 2",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            574,
            579,
            584,
            589,
            594,
            599,
            604,
            609
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 574,
          "name": "PBS Tri Drive Quad Axle Network 1.2",
          "parentLayerId": 573,
          "defaultVisibility": true,
          "subLayerIds": [
            575,
            576,
            577,
            578
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 575,
          "name": "PBS Tri Drive Quad Axle Network 1.2 Bridges",
          "parentLayerId": 574,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 576,
          "name": "PBS Tri Drive Quad Axle Network 1.2 Intersections",
          "parentLayerId": 574,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 577,
          "name": "PBS Tri Drive Quad Axle Network 1.2 With Conditions",
          "parentLayerId": 574,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 578,
          "name": "PBS Tri Drive Quad Axle Network 1.2 Without Conditions",
          "parentLayerId": 574,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 579,
          "name": "PBS Tri Drive Quad Axle Network 2.2",
          "parentLayerId": 573,
          "defaultVisibility": true,
          "subLayerIds": [
            580,
            581,
            582,
            583
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 580,
          "name": "PBS Tri Drive Quad Axle Network 2.2 Bridges",
          "parentLayerId": 579,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 581,
          "name": "PBS Tri Drive Quad Axle Network 2.2 Intersections",
          "parentLayerId": 579,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 582,
          "name": "PBS Tri Drive Quad Axle Network 2.2 With Conditions",
          "parentLayerId": 579,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 583,
          "name": "PBS Tri Drive Quad Axle Network 2.2 Without Conditions",
          "parentLayerId": 579,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 584,
          "name": "PBS Tri Drive Quad Axle Network 2B.2",
          "parentLayerId": 573,
          "defaultVisibility": true,
          "subLayerIds": [
            585,
            586,
            587,
            588
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 585,
          "name": "PBS Tri Drive Quad Axle Network 2B.2 Bridges",
          "parentLayerId": 584,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 586,
          "name": "PBS Tri Drive Quad Axle Network 2B.2 Intersections",
          "parentLayerId": 584,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 587,
          "name": "PBS Tri Drive Quad Axle Network 2B.2 With Conditions",
          "parentLayerId": 584,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 588,
          "name": "PBS Tri Drive Quad Axle Network 2B.2 Without Conditions",
          "parentLayerId": 584,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 589,
          "name": "PBS Tri Drive Quad Axle Network 3.2",
          "parentLayerId": 573,
          "defaultVisibility": true,
          "subLayerIds": [
            590,
            591,
            592,
            593
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 590,
          "name": "PBS Tri Drive Quad Axle Network 3.2 Bridges",
          "parentLayerId": 589,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 591,
          "name": "PBS Tri Drive Quad Axle Network 3.2 Intersections",
          "parentLayerId": 589,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 592,
          "name": "PBS Tri Drive Quad Axle Network 3.2 With Conditions",
          "parentLayerId": 589,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 593,
          "name": "PBS Tri Drive Quad Axle Network 3.2 Without Conditions",
          "parentLayerId": 589,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 594,
          "name": "PBS Tri Drive Quad Axle Network 3B.2",
          "parentLayerId": 573,
          "defaultVisibility": true,
          "subLayerIds": [
            595,
            596,
            597,
            598
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 595,
          "name": "PBS Tri Drive Quad Axle Network 3B.2 Bridges",
          "parentLayerId": 594,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 596,
          "name": "PBS Tri Drive Quad Axle Network 3B.2 Intersections",
          "parentLayerId": 594,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 597,
          "name": "PBS Tri Drive Quad Axle Network 3B.2 With Conditions",
          "parentLayerId": 594,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 598,
          "name": "PBS Tri Drive Quad Axle Network 3B.2 Without Conditions",
          "parentLayerId": 594,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 599,
          "name": "PBS Tri Drive Quad Axle Network 4.2",
          "parentLayerId": 573,
          "defaultVisibility": true,
          "subLayerIds": [
            600,
            601,
            602,
            603
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 600,
          "name": "PBS Tri Drive Quad Axle Network 4.2 Bridges",
          "parentLayerId": 599,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 601,
          "name": "PBS Tri Drive Quad Axle Network 4.2 Intersections",
          "parentLayerId": 599,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 602,
          "name": "PBS Tri Drive Quad Axle Network 4.2 With Conditions",
          "parentLayerId": 599,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 603,
          "name": "PBS Tri Drive Quad Axle Network 4.2 Without Conditions",
          "parentLayerId": 599,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 604,
          "name": "PBS Tri Drive Quad Axle Network 4B.2",
          "parentLayerId": 573,
          "defaultVisibility": true,
          "subLayerIds": [
            605,
            606,
            607,
            608
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 605,
          "name": "PBS Tri Drive Quad Axle Network 4B.2 Bridges",
          "parentLayerId": 604,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 606,
          "name": "PBS Tri Drive Quad Axle Network 4B.2 Intersections",
          "parentLayerId": 604,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 607,
          "name": "PBS Tri Drive Quad Axle Network 4B.2 With Conditions",
          "parentLayerId": 604,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 608,
          "name": "PBS Tri Drive Quad Axle Network 4B.2 Without Conditions",
          "parentLayerId": 604,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 609,
          "name": "PBS Tri Drive Quad Axle Level 2 All Networks",
          "parentLayerId": 573,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 610,
          "name": "PBS Tri Drive Quad Axle Network Level 3",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            611,
            616,
            621,
            626,
            631,
            636,
            641,
            646
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 611,
          "name": "PBS Tri Drive Quad Axle Network 1.3",
          "parentLayerId": 610,
          "defaultVisibility": true,
          "subLayerIds": [
            612,
            613,
            614,
            615
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 612,
          "name": "PBS Tri Drive Quad Axle Network 1.3 Bridges",
          "parentLayerId": 611,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 613,
          "name": "PBS Tri Drive Quad Axle Network 1.3 Intersections",
          "parentLayerId": 611,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 614,
          "name": "PBS Tri Drive Quad Axle Network 1.3 With Conditions",
          "parentLayerId": 611,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 615,
          "name": "PBS Tri Drive Quad Axle Network 1.3 Without Conditions",
          "parentLayerId": 611,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 616,
          "name": "PBS Tri Drive Quad Axle Network 2.3",
          "parentLayerId": 610,
          "defaultVisibility": true,
          "subLayerIds": [
            617,
            618,
            619,
            620
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 617,
          "name": "PBS Tri Drive Quad Axle Network 2.3 Bridges",
          "parentLayerId": 616,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 618,
          "name": "PBS Tri Drive Quad Axle Network 2.3 Intersections",
          "parentLayerId": 616,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 619,
          "name": "PBS Tri Drive Quad Axle Network 2.3 With Conditions",
          "parentLayerId": 616,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 620,
          "name": "PBS Tri Drive Quad Axle Network 2.3 Without Conditions",
          "parentLayerId": 616,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 621,
          "name": "PBS Tri Drive Quad Axle Network 2B.3",
          "parentLayerId": 610,
          "defaultVisibility": true,
          "subLayerIds": [
            622,
            623,
            624,
            625
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 622,
          "name": "PBS Tri Drive Quad Axle Network 2B.3 Bridges",
          "parentLayerId": 621,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 623,
          "name": "PBS Tri Drive Quad Axle Network 2B.3 Intersections",
          "parentLayerId": 621,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 624,
          "name": "PBS Tri Drive Quad Axle Network 2B.3 With Conditions",
          "parentLayerId": 621,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 625,
          "name": "PBS Tri Drive Quad Axle Network 2B.3 Without Conditions",
          "parentLayerId": 621,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 626,
          "name": "PBS Tri Drive Quad Axle Network 3.3",
          "parentLayerId": 610,
          "defaultVisibility": true,
          "subLayerIds": [
            627,
            628,
            629,
            630
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 627,
          "name": "PBS Tri Drive Quad Axle Network 3.3 Bridges",
          "parentLayerId": 626,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 628,
          "name": "PBS Tri Drive Quad Axle Network 3.3 Intersections",
          "parentLayerId": 626,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 629,
          "name": "PBS Tri Drive Quad Axle Network 3.3 With Conditions",
          "parentLayerId": 626,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 630,
          "name": "PBS Tri Drive Quad Axle Network 3.3 Without Conditions",
          "parentLayerId": 626,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 631,
          "name": "PBS Tri Drive Quad Axle Network 3B.3",
          "parentLayerId": 610,
          "defaultVisibility": true,
          "subLayerIds": [
            632,
            633,
            634,
            635
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 632,
          "name": "PBS Tri Drive Quad Axle Network 3B.3 Bridges",
          "parentLayerId": 631,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 633,
          "name": "PBS Tri Drive Quad Axle Network 3B.3 Intersections",
          "parentLayerId": 631,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 634,
          "name": "PBS Tri Drive Quad Axle Network 3B.3 With Conditions",
          "parentLayerId": 631,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 635,
          "name": "PBS Tri Drive Quad Axle Network 3B.3 Without Conditions",
          "parentLayerId": 631,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 636,
          "name": "PBS Tri Drive Quad Axle Network 4.3",
          "parentLayerId": 610,
          "defaultVisibility": true,
          "subLayerIds": [
            637,
            638,
            639,
            640
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 637,
          "name": "PBS Tri Drive Quad Axle Network 4.3 Bridges",
          "parentLayerId": 636,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 638,
          "name": "PBS Tri Drive Quad Axle Network 4.3 Intersections",
          "parentLayerId": 636,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 639,
          "name": "PBS Tri Drive Quad Axle Network 4.3 With Conditions",
          "parentLayerId": 636,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 640,
          "name": "PBS Tri Drive Quad Axle Network 4.3 Without Conditions",
          "parentLayerId": 636,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 641,
          "name": "PBS Tri Drive Quad Axle Network 4B.3",
          "parentLayerId": 610,
          "defaultVisibility": true,
          "subLayerIds": [
            642,
            643,
            644,
            645
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 642,
          "name": "PBS Tri Drive Quad Axle Network 4B.3 Bridges",
          "parentLayerId": 641,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 643,
          "name": "PBS Tri Drive Quad Axle Network 4B.3 Intersections",
          "parentLayerId": 641,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 644,
          "name": "PBS Tri Drive Quad Axle Network 4B.3 With Conditions",
          "parentLayerId": 641,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 645,
          "name": "PBS Tri Drive Quad Axle Network 4B.3 Without Conditions",
          "parentLayerId": 641,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 646,
          "name": "PBS Tri Drive Quad Axle Level 3 All Networks",
          "parentLayerId": 610,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 784,
          "name": "Accredited Containerised Freight Networks",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            785,
            790,
            795,
            800,
            805,
            810,
            815,
            820,
            825
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 785,
          "name": "ACF Network 1",
          "parentLayerId": 784,
          "defaultVisibility": true,
          "subLayerIds": [
            786,
            787,
            788,
            789
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 786,
          "name": "ACF Network 1 Bridges",
          "parentLayerId": 785,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 787,
          "name": "ACF Network 1 Intersections",
          "parentLayerId": 785,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 788,
          "name": "ACF Network 1 With Conditions",
          "parentLayerId": 785,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 789,
          "name": "ACF Network 1 Without Conditions",
          "parentLayerId": 785,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 790,
          "name": "ACF Network 2",
          "parentLayerId": 784,
          "defaultVisibility": true,
          "subLayerIds": [
            791,
            792,
            793,
            794
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 791,
          "name": "ACF Network 2 Bridges",
          "parentLayerId": 790,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 792,
          "name": "ACF Network 2 Intersections",
          "parentLayerId": 790,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 793,
          "name": "ACF Network 2 With Conditions",
          "parentLayerId": 790,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 794,
          "name": "ACF Network 2 Without Conditions",
          "parentLayerId": 790,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 795,
          "name": "ACF Network 3",
          "parentLayerId": 784,
          "defaultVisibility": true,
          "subLayerIds": [
            796,
            797,
            798,
            799
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 796,
          "name": "ACF Network 3 Bridges",
          "parentLayerId": 795,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 797,
          "name": "ACF Network 3 Intersections",
          "parentLayerId": 795,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 798,
          "name": "ACF Network 3 With Conditions",
          "parentLayerId": 795,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 799,
          "name": "ACF Network 3 Without Conditions",
          "parentLayerId": 795,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 800,
          "name": "ACF Network 4",
          "parentLayerId": 784,
          "defaultVisibility": true,
          "subLayerIds": [
            801,
            802,
            803,
            804
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 801,
          "name": "ACF Network 4 Bridges",
          "parentLayerId": 800,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 802,
          "name": "ACF Network 4 Intersections",
          "parentLayerId": 800,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 803,
          "name": "ACF Network 4 With Conditions",
          "parentLayerId": 800,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 804,
          "name": "ACF Network 4 Without Conditions",
          "parentLayerId": 800,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 805,
          "name": "ACF Network 5",
          "parentLayerId": 784,
          "defaultVisibility": true,
          "subLayerIds": [
            806,
            807,
            808,
            809
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 806,
          "name": "ACF Network 5 Bridges",
          "parentLayerId": 805,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 807,
          "name": "ACF Network 5 Intersections",
          "parentLayerId": 805,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 808,
          "name": "ACF Network 5 With Conditions",
          "parentLayerId": 805,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 809,
          "name": "ACF Network 5 Without Conditions",
          "parentLayerId": 805,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 810,
          "name": "ACF Network 6",
          "parentLayerId": 784,
          "defaultVisibility": true,
          "subLayerIds": [
            811,
            812,
            813,
            814
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 811,
          "name": "ACF Network 6 Bridges",
          "parentLayerId": 810,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 812,
          "name": "ACF Network 6 Intersections",
          "parentLayerId": 810,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 813,
          "name": "ACF Network 6 With Conditions",
          "parentLayerId": 810,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 814,
          "name": "ACF Network 6 Without Conditions",
          "parentLayerId": 810,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 815,
          "name": "ACF Network 7",
          "parentLayerId": 784,
          "defaultVisibility": true,
          "subLayerIds": [
            816,
            817,
            818,
            819
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 816,
          "name": "ACF Network 7 Bridges",
          "parentLayerId": 815,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 817,
          "name": "ACF Network 7 Intersections",
          "parentLayerId": 815,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 818,
          "name": "ACF Network 7 With Conditions",
          "parentLayerId": 815,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 819,
          "name": "ACF Network 7 Without Conditions",
          "parentLayerId": 815,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 820,
          "name": "ACF Network 8",
          "parentLayerId": 784,
          "defaultVisibility": true,
          "subLayerIds": [
            821,
            822,
            823,
            824
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 821,
          "name": "ACF Network 8 Bridges",
          "parentLayerId": 820,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 822,
          "name": "ACF Network 8 Intersections",
          "parentLayerId": 820,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 823,
          "name": "ACF Network 8 With Conditions",
          "parentLayerId": 820,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 824,
          "name": "ACF Network 8 Without Conditions",
          "parentLayerId": 820,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 825,
          "name": "ACF All Networks",
          "parentLayerId": 784,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 647,
          "name": "Road Train with Long Trailers",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            648,
            649,
            650,
            651
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 648,
          "name": "Road Train with Long Trailers Bridges",
          "parentLayerId": 647,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 649,
          "name": "Road Train with Long Trailers Intersections",
          "parentLayerId": 647,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 650,
          "name": "Road Train with Long Trailers With Conditions",
          "parentLayerId": 647,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 651,
          "name": "Road Train with Long Trailers Without Conditions",
          "parentLayerId": 647,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 652,
          "name": "Import / Export Containerised Cargo",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            653,
            658,
            663,
            668,
            673
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 653,
          "name": "Import / Export Containerised Cargo Network 1",
          "parentLayerId": 652,
          "defaultVisibility": true,
          "subLayerIds": [
            654,
            655,
            656,
            657
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 654,
          "name": "Import / Export Containerised Cargo Network 1 Bridges",
          "parentLayerId": 653,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 655,
          "name": "Import / Export Containerised Cargo Network 1 Intersections",
          "parentLayerId": 653,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 656,
          "name": "Import / Export Containerised Cargo Network 1 With Conditions",
          "parentLayerId": 653,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 657,
          "name": "Import / Export Containerised Cargo Network 1 Without Conditions",
          "parentLayerId": 653,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 658,
          "name": "Import / Export Containerised Cargo Network 2",
          "parentLayerId": 652,
          "defaultVisibility": true,
          "subLayerIds": [
            659,
            660,
            661,
            662
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 659,
          "name": "Import / Export Containerised Cargo Network 2 Bridges",
          "parentLayerId": 658,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 660,
          "name": "Import / Export Containerised Cargo Network 2 Intersections",
          "parentLayerId": 658,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 661,
          "name": "Import / Export Containerised Cargo Network 2 With Conditions",
          "parentLayerId": 658,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 662,
          "name": "Import / Export Containerised Cargo Network 2 Without Conditions",
          "parentLayerId": 658,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 663,
          "name": "Import / Export Containerised Cargo Network 3",
          "parentLayerId": 652,
          "defaultVisibility": true,
          "subLayerIds": [
            664,
            665,
            666,
            667
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 664,
          "name": "Import / Export Containerised Cargo Network 3 Bridges",
          "parentLayerId": 663,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 665,
          "name": "Import / Export Containerised Cargo Network 3 Intersections",
          "parentLayerId": 663,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 666,
          "name": "Import / Export Containerised Cargo Network 3 With Conditions",
          "parentLayerId": 663,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 667,
          "name": "Import / Export Containerised Cargo Network 3 Without Conditions",
          "parentLayerId": 663,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 668,
          "name": "Import / Export Containerised Cargo Network 4",
          "parentLayerId": 652,
          "defaultVisibility": true,
          "subLayerIds": [
            669,
            670,
            671,
            672
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 669,
          "name": "Import / Export Containerised Cargo Network 4 Bridges",
          "parentLayerId": 668,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 670,
          "name": "Import / Export Containerised Cargo Network 4 Intersections",
          "parentLayerId": 668,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 671,
          "name": "Import / Export Containerised Cargo Network 4 With Conditions",
          "parentLayerId": 668,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 672,
          "name": "Import / Export Containerised Cargo Network 4 Without Conditions",
          "parentLayerId": 668,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 673,
          "name": "Import / Export Containerised Cargo All Networks",
          "parentLayerId": 652,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 674,
          "name": "Concessional Livestock",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            675,
            680
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 675,
          "name": "Concessional Livestock Network 1",
          "parentLayerId": 674,
          "defaultVisibility": true,
          "subLayerIds": [
            676,
            677,
            678,
            679
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 676,
          "name": "Concessional Livestock Network 1 Bridges",
          "parentLayerId": 675,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 677,
          "name": "Concessional Livestock Network 1 Intersections",
          "parentLayerId": 675,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 678,
          "name": "Concessional Livestock Network 1 With Conditions",
          "parentLayerId": 675,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 679,
          "name": "Concessional Livestock Network 1 Without Conditions",
          "parentLayerId": 675,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 680,
          "name": "Concessional Livestock Network 2",
          "parentLayerId": 674,
          "defaultVisibility": true,
          "subLayerIds": [
            681,
            682,
            683,
            684
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 681,
          "name": "Concessional Livestock Network 2 Bridges",
          "parentLayerId": 680,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 682,
          "name": "Concessional Livestock Network 2 Intersections",
          "parentLayerId": 680,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 683,
          "name": "Concessional Livestock Network 2 With Conditions",
          "parentLayerId": 680,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 684,
          "name": "Concessional Livestock Network 2 Without Conditions",
          "parentLayerId": 680,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 686,
          "name": "Oversize Networks",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            687,
            692,
            697,
            702,
            707,
            708,
            713,
            718,
            723,
            728,
            733,
            738,
            743,
            748,
            770
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 687,
          "name": "27.5m Oversize B-Double Network",
          "parentLayerId": 686,
          "defaultVisibility": true,
          "subLayerIds": [
            688,
            689,
            690,
            691
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 688,
          "name": "27.5m Oversize B-Double Network Bridges",
          "parentLayerId": 687,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 689,
          "name": "27.5m Oversize B-Double Network Intersections",
          "parentLayerId": 687,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 690,
          "name": "27.5m Oversize B-Double Network With Conditions",
          "parentLayerId": 687,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 691,
          "name": "27.5m Oversize B-Double Network Without Conditions",
          "parentLayerId": 687,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 692,
          "name": "27.5m Oversize Road Train Network",
          "parentLayerId": 686,
          "defaultVisibility": true,
          "subLayerIds": [
            693,
            694,
            695,
            696
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 693,
          "name": "27.5m Oversize Road Train Network Bridges",
          "parentLayerId": 692,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 694,
          "name": "27.5m Oversize Road Train Network Intersections",
          "parentLayerId": 692,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 695,
          "name": "27.5m Oversize Road Train Network With Conditions",
          "parentLayerId": 692,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 696,
          "name": "27.5m Oversize Road Train Network Without Conditions",
          "parentLayerId": 692,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 697,
          "name": "36.5m Oversize Road Train Network",
          "parentLayerId": 686,
          "defaultVisibility": true,
          "subLayerIds": [
            698,
            699,
            700,
            701
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 698,
          "name": "36.5m Oversize Road Train Network Bridges",
          "parentLayerId": 697,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 699,
          "name": "36.5m Oversize Road Train Network Intersections",
          "parentLayerId": 697,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 700,
          "name": "36.5m Oversize Road Train Network With Conditions",
          "parentLayerId": 697,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 701,
          "name": "36.5m Oversize Road Train Network Without Conditions",
          "parentLayerId": 697,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 702,
          "name": "53.5m Oversize Road Train Network",
          "parentLayerId": 686,
          "defaultVisibility": true,
          "subLayerIds": [
            703,
            704,
            705,
            706
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 703,
          "name": "53.5m Oversize Road Train Network Bridges",
          "parentLayerId": 702,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 704,
          "name": "53.5m Oversize Road Train Network Intersections",
          "parentLayerId": 702,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 705,
          "name": "53.5m Oversize Road Train Network With Conditions",
          "parentLayerId": 702,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 706,
          "name": "53.5m Oversize Road Train Network Without Conditions",
          "parentLayerId": 702,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 707,
          "name": "Oversize Road Train All Networks",
          "parentLayerId": 686,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 708,
          "name": "Oversize Divisible Products Network 1",
          "parentLayerId": 686,
          "defaultVisibility": true,
          "subLayerIds": [
            709,
            710,
            711,
            712
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 709,
          "name": "Oversize Divisible Products Network 1 Bridges",
          "parentLayerId": 708,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 710,
          "name": "Oversize Divisible Products Network 1 Intersections",
          "parentLayerId": 708,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 711,
          "name": "Oversize Divisible Products Network 1 With Conditions",
          "parentLayerId": 708,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 712,
          "name": "Oversize Divisible Products Network 1 Without Conditions",
          "parentLayerId": 708,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 713,
          "name": "Oversize Divisible Products Network 2",
          "parentLayerId": 686,
          "defaultVisibility": true,
          "subLayerIds": [
            714,
            715,
            716,
            717
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 714,
          "name": "Oversize Divisible Products Network 2 Bridges",
          "parentLayerId": 713,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 715,
          "name": "Oversize Divisible Products Network 2 Intersections",
          "parentLayerId": 713,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 716,
          "name": "Oversize Divisible Products Network 2 With Conditions",
          "parentLayerId": 713,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 717,
          "name": "Oversize Divisible Products Network 2 Without Conditions",
          "parentLayerId": 713,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 718,
          "name": "Oversize Divisible Products Network 3",
          "parentLayerId": 686,
          "defaultVisibility": true,
          "subLayerIds": [
            719,
            720,
            721,
            722
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 719,
          "name": "Oversize Divisible Products Network 3 Bridges",
          "parentLayerId": 718,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 720,
          "name": "Oversize Divisible Products Network 3 Intersections",
          "parentLayerId": 718,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 721,
          "name": "Oversize Divisible Products Network 3 With Conditions",
          "parentLayerId": 718,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 722,
          "name": "Oversize Divisible Products Network 3 Without Conditions",
          "parentLayerId": 718,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 723,
          "name": "Oversize Divisible Products Network 4",
          "parentLayerId": 686,
          "defaultVisibility": true,
          "subLayerIds": [
            724,
            725,
            726,
            727
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 724,
          "name": "Oversize Divisible Products Network 4 Bridges",
          "parentLayerId": 723,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 725,
          "name": "Oversize Divisible Products Network 4 Intersections",
          "parentLayerId": 723,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 726,
          "name": "Oversize Divisible Products Network 4 With Conditions",
          "parentLayerId": 723,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 727,
          "name": "Oversize Divisible Products Network 4 Without Conditions",
          "parentLayerId": 723,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 728,
          "name": "Oversize Divisible Products Network 5",
          "parentLayerId": 686,
          "defaultVisibility": true,
          "subLayerIds": [
            729,
            730,
            731,
            732
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 729,
          "name": "Oversize Divisible Products Network 5 Bridges",
          "parentLayerId": 728,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 730,
          "name": "Oversize Divisible Products Network 5 Intersections",
          "parentLayerId": 728,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 731,
          "name": "Oversize Divisible Products Network 5 With Conditions",
          "parentLayerId": 728,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 732,
          "name": "Oversize Divisible Products Network 5 Without Conditions",
          "parentLayerId": 728,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 733,
          "name": "Oversize Divisible Products Network 6",
          "parentLayerId": 686,
          "defaultVisibility": true,
          "subLayerIds": [
            734,
            735,
            736,
            737
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 734,
          "name": "Oversize Divisible Products Network 6 Bridges",
          "parentLayerId": 733,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 735,
          "name": "Oversize Divisible Products Network 6 Intersections",
          "parentLayerId": 733,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 736,
          "name": "Oversize Divisible Products Network 6 With Conditions",
          "parentLayerId": 733,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 737,
          "name": "Oversize Divisible Products Network 6 Without Conditions",
          "parentLayerId": 733,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 738,
          "name": "Oversize Divisible Products Network 7",
          "parentLayerId": 686,
          "defaultVisibility": true,
          "subLayerIds": [
            739,
            740,
            741,
            742
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 739,
          "name": "Oversize Divisible Products Network 7 Bridges",
          "parentLayerId": 738,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 740,
          "name": "Oversize Divisible Products Network 7 Intersections",
          "parentLayerId": 738,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 741,
          "name": "Oversize Divisible Products Network 7 With Conditions",
          "parentLayerId": 738,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 742,
          "name": "Oversize Divisible Products Network 7 Without Conditions",
          "parentLayerId": 738,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 743,
          "name": "Oversize Divisible Products Network 8",
          "parentLayerId": 686,
          "defaultVisibility": true,
          "subLayerIds": [
            744,
            745,
            746,
            747
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 744,
          "name": "Oversize Divisible Products Network 8 Bridges",
          "parentLayerId": 743,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 745,
          "name": "Oversize Divisible Products Network 8 Intersections",
          "parentLayerId": 743,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 746,
          "name": "Oversize Divisible Products Network 8 With Conditions",
          "parentLayerId": 743,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 747,
          "name": "Oversize Divisible Products Network 8 Without Conditions",
          "parentLayerId": 743,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 748,
          "name": "Oversize Divisible Products All Networks",
          "parentLayerId": 686,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 770,
          "name": "Platform Trailer Relocation Network",
          "parentLayerId": 686,
          "defaultVisibility": true,
          "subLayerIds": [
            771,
            772,
            773,
            774
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 771,
          "name": "Platform Trailer Relocation Network Bridges",
          "parentLayerId": 770,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 772,
          "name": "Platform Trailer Relocation Network Intersections",
          "parentLayerId": 770,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 773,
          "name": "Platform Trailer Relocation Network With Conditions",
          "parentLayerId": 770,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 774,
          "name": "Platform Trailer Relocation Network Without Conditions",
          "parentLayerId": 770,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 775,
          "name": "Australian Defence Force Vehicle Network",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": [
            776,
            777,
            778,
            779
          ],
          "minScale": 0,
          "maxScale": 0,
          "type": "Group Layer",
          "supportsDynamicLegends": false
        },
        {
          "id": 776,
          "name": "Category 2 Australian Defence Force Vehicle Bridges",
          "parentLayerId": 775,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 777,
          "name": "Category 2 Australian Defence Force Vehicle Intersections",
          "parentLayerId": 775,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 778,
          "name": "Category 2 Australian Defence Force Vehicle With Conditions",
          "parentLayerId": 775,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 779,
          "name": "Category 2 Australian Defence Force Vehicle Without Conditions",
          "parentLayerId": 775,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPolyline",
          "supportsDynamicLegends": true
        },
        {
          "id": 780,
          "name": "Drive Over Structures",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        },
        {
          "id": 781,
          "name": "Drive Under Structures",
          "parentLayerId": -1,
          "defaultVisibility": true,
          "subLayerIds": null,
          "minScale": 0,
          "maxScale": 0,
          "type": "Feature Layer",
          "geometryType": "esriGeometryPoint",
          "supportsDynamicLegends": true
        }
      ],
      "tables": [],
      "spatialReference": {
        "wkid": 7844,
        "latestWkid": 7844,
        "xyTolerance": 8.983152841195215e-9,
        "zTolerance": 0.001,
        "mTolerance": 0.001,
        "falseX": -400,
        "falseY": -400,
        "xyUnits": 999999999.9999999,
        "falseZ": -100000,
        "zUnits": 10000,
        "falseM": -100000,
        "mUnits": 10000
      },
      "singleFusedMapCache": false,
      "initialExtent": {
        "xmin": 106.48424394511459,
        "ymin": -36.92989867201548,
        "xmax": 134.05538452348628,
        "ymax": -13.701773123773474,
        "spatialReference": {
          "wkid": 7844,
          "latestWkid": 7844,
          "xyTolerance": 8.983152841195215e-9,
          "zTolerance": 0.001,
          "mTolerance": 0.001,
          "falseX": -400,
          "falseY": -400,
          "xyUnits": 999999999.9999999,
          "falseZ": -100000,
          "zUnits": 10000,
          "falseM": -100000,
          "mUnits": 10000
        }
      },
      "fullExtent": {
        "xmin": -180,
        "ymin": -90,
        "xmax": 180,
        "ymax": 90,
        "spatialReference": {
          "wkid": 7844,
          "latestWkid": 7844,
          "xyTolerance": 8.983152841195215e-9,
          "zTolerance": 0.001,
          "mTolerance": 0.001,
          "falseX": -400,
          "falseY": -400,
          "xyUnits": 999999999.9999999,
          "falseZ": -100000,
          "zUnits": 10000,
          "falseM": -100000,
          "mUnits": 10000
        }
      },
      "datesInUnknownTimezone": false,
      "minScale": 0,
      "maxScale": 0,
      "units": "esriDecimalDegrees",
      "supportedImageFormatTypes": "PNG32,PNG24,PNG,JPG,DIB,TIFF,EMF,PS,PDF,GIF,SVG,SVGZ,BMP",
      "documentInfo": {
        "Title": "Untitled.aprx",
        "Author": "",
        "Comments": "",
        "Subject": "",
        "Category": "",
        "AntialiasingMode": "None",
        "TextAntialiasingMode": "Force",
        "Version": "2.9.0",
        "Keywords": "opendata,ext-service,hvs,networks,azle,quad,cargo,tandem,roadhouse,rest,areas,oversize,structures,PBS,tri,zones"
      },
      "supportsQueryDomains": true,
      "capabilities": "Query,Map,Data",
      "supportedQueryFormats": "JSON, geoJSON, PBF",
      "exportTilesAllowed": false,
      "referenceScale": 0.0,
      "datumTransformations": [
        {
          "geoTransforms": [
            {
              "wkid": 108447,
              "latestWkid": 108447,
              "transformForward": true,
              "name": "GDA_1994_To_GDA2020_NTv2_2_Conformal_and_Distortion"
            }
          ]
        },
        {
          "geoTransforms": [
            {
              "wkid": 108447,
              "latestWkid": 108447,
              "transformForward": false,
              "name": "GDA_1994_To_GDA2020_NTv2_2_Conformal_and_Distortion"
            }
          ]
        },
        {
          "geoTransforms": [
            {
              "wkid": 9691,
              "latestWkid": 9691,
              "transformForward": true,
              "name": "WGS_1984_To_GDA2020_4"
            }
          ]
        },
        {
          "geoTransforms": [
            {
              "wkid": 9691,
              "latestWkid": 9691,
              "transformForward": false,
              "name": "WGS_1984_To_GDA2020_4"
            }
          ]
        }
      ],
      "supportsDatumTransformation": true,
      "archivingInfo": {
        "supportsHistoricMoment": false
      },
      "supportsClipping": true,
      "supportsSpatialFilter": true,
      "supportsTimeRelation": true,
      "supportsQueryDataElements": true,
      "maxRecordCount": 2000,
      "maxImageHeight": 4096,
      "maxImageWidth": 4096,
      "supportedExtensions": "KmlServer, WMSServer"
    }
  },
  "layerMetadata": {
    "status": "success",
    "requestUri": "https://gisservices.mainroads.wa.gov.au/arcgis/rest/services/OpenData/HVS_Networks_DataPortal/MapServer/78?f=json",
    "query": {
      "f": "json"
    },
    "currentVersion": 10.91,
    "name": "Tandem Drive 1-10 All Networks",
    "capabilities": "Query,Map,Data",
    "supportedQueryFormats": "JSON, geoJSON, PBF",
    "fields": [
      {
        "name": "ROAD",
        "type": "esriFieldTypeString",
        "alias": "ROAD",
        "length": 30,
        "domain": null
      },
      {
        "name": "ROAD_NAME",
        "type": "esriFieldTypeString",
        "alias": "ROAD_NAME",
        "length": 240,
        "domain": null
      },
      {
        "name": "START_SLK",
        "type": "esriFieldTypeDouble",
        "alias": "START_SLK",
        "domain": null
      },
      {
        "name": "END_SLK",
        "type": "esriFieldTypeDouble",
        "alias": "END_SLK",
        "domain": null
      },
      {
        "name": "START_TRUE_DIST",
        "type": "esriFieldTypeDouble",
        "alias": "START_TRUE_DIST",
        "domain": null
      },
      {
        "name": "END_TRUE_DIST",
        "type": "esriFieldTypeDouble",
        "alias": "END_TRUE_DIST",
        "domain": null
      },
      {
        "name": "NETWORK_TYPE",
        "type": "esriFieldTypeString",
        "alias": "NETWORK_TYPE",
        "length": 30,
        "domain": null
      },
      {
        "name": "LG_NAME",
        "type": "esriFieldTypeString",
        "alias": "LG_NAME",
        "length": 30,
        "domain": null
      },
      {
        "name": "NETWORK_CATEGORY",
        "type": "esriFieldTypeString",
        "alias": "NETWORK_CATEGORY",
        "length": 80,
        "domain": null
      },
      {
        "name": "MAX_NETWORK",
        "type": "esriFieldTypeDouble",
        "alias": "MAX_NETWORK",
        "domain": null
      },
      {
        "name": "ROUTE_NE_ID",
        "type": "esriFieldTypeDouble",
        "alias": "ROUTE_NE_ID",
        "domain": null
      },
      {
        "name": "GEOLOC",
        "type": "esriFieldTypeGeometry",
        "alias": "GEOLOC",
        "domain": null
      },
      {
        "name": "OBJECTID",
        "type": "esriFieldTypeOID",
        "alias": "OBJECTID",
        "domain": null
      },
      {
        "name": "GEOLOC.STLength()",
        "type": "esriFieldTypeDouble",
        "alias": "GEOLOC.STLength()",
        "domain": null
      }
    ],
    "response": {
      "currentVersion": 10.91,
      "cimVersion": "2.9.0",
      "id": 78,
      "name": "Tandem Drive 1-10 All Networks",
      "type": "Feature Layer",
      "description": "",
      "geometryType": "esriGeometryPolyline",
      "sourceSpatialReference": {
        "wkid": 7844,
        "latestWkid": 7844,
        "xyTolerance": 8.983152841195215e-9,
        "zTolerance": 0.001,
        "mTolerance": 0.001,
        "falseX": -400,
        "falseY": -400,
        "xyUnits": 999999999.9999999,
        "falseZ": 0,
        "zUnits": 1,
        "falseM": 0,
        "mUnits": 1
      },
      "copyrightText": "",
      "parentLayer": {
        "id": 27,
        "name": "Tandem Drive Networks 1-10"
      },
      "subLayers": [],
      "minScale": 0,
      "maxScale": 0,
      "referenceScale": 0.0,
      "drawingInfo": {
        "renderer": {
          "type": "uniqueValue",
          "field1": "MAX_NETWORK",
          "uniqueValueInfos": [
            {
              "symbol": {
                "type": "esriSLS",
                "style": "esriSLSSolid",
                "color": [
                  230,
                  0,
                  0,
                  255
                ],
                "width": 1.5
              },
              "value": "1",
              "label": "Tandem Drive Network 1"
            },
            {
              "symbol": {
                "type": "esriSLS",
                "style": "esriSLSSolid",
                "color": [
                  255,
                  171,
                  0,
                  255
                ],
                "width": 1.5
              },
              "value": "2",
              "label": "Tandem Drive Network 2"
            },
            {
              "symbol": {
                "type": "esriSLS",
                "style": "esriSLSSolid",
                "color": [
                  115,
                  222,
                  255,
                  255
                ],
                "width": 1.5
              },
              "value": "3",
              "label": "Tandem Drive Network 3"
            },
            {
              "symbol": {
                "type": "esriSLS",
                "style": "esriSLSSolid",
                "color": [
                  0,
                  77,
                  168,
                  255
                ],
                "width": 1.5
              },
              "value": "4",
              "label": "Tandem Drive Network 4"
            },
            {
              "symbol": {
                "type": "esriSLS",
                "style": "esriSLSSolid",
                "color": [
                  166,
                  245,
                  122,
                  255
                ],
                "width": 1.5
              },
              "value": "5",
              "label": "Tandem Drive Network 5"
            },
            {
              "symbol": {
                "type": "esriSLS",
                "style": "esriSLSSolid",
                "color": [
                  77,
                  115,
                  0,
                  255
                ],
                "width": 1.5
              },
              "value": "6",
              "label": "Tandem Drive Network 6"
            },
            {
              "symbol": {
                "type": "esriSLS",
                "style": "esriSLSSolid",
                "color": [
                  232,
                  191,
                  255,
                  255
                ],
                "width": 1.5
              },
              "value": "7",
              "label": "Tandem Drive Network 7"
            },
            {
              "symbol": {
                "type": "esriSLS",
                "style": "esriSLSSolid",
                "color": [
                  168,
                  0,
                  230,
                  255
                ],
                "width": 1.5
              },
              "value": "8",
              "label": "Tandem Drive Network 8"
            },
            {
              "symbol": {
                "type": "esriSLS",
                "style": "esriSLSSolid",
                "color": [
                  214,
                  194,
                  158,
                  255
                ],
                "width": 1.5
              },
              "value": "9",
              "label": "Tandem Drive Network 9"
            },
            {
              "symbol": {
                "type": "esriSLS",
                "style": "esriSLSSolid",
                "color": [
                  138,
                  69,
                  69,
                  255
                ],
                "width": 1.5
              },
              "value": "10",
              "label": "Tandem Drive Network 10"
            }
          ],
          "fieldDelimiter": ",",
          "authoringInfo": {
            "colorRamp": {
              "type": "multipart",
              "colorRamps": [
                {
                  "type": "algorithmic",
                  "algorithm": "esriCIELabAlgorithm",
                  "fromColor": [
                    176,
                    106,
                    161,
                    255
                  ],
                  "toColor": [
                    176,
                    106,
                    161,
                    255
                  ]
                },
                {
                  "type": "algorithmic",
                  "algorithm": "esriCIELabAlgorithm",
                  "fromColor": [
                    114,
                    247,
                    94,
                    255
                  ],
                  "toColor": [
                    114,
                    247,
                    94,
                    255
                  ]
                },
                {
                  "type": "algorithmic",
                  "algorithm": "esriCIELabAlgorithm",
                  "fromColor": [
                    247,
                    179,
                    89,
                    255
                  ],
                  "toColor": [
                    247,
                    179,
                    89,
                    255
                  ]
                },
                {
                  "type": "algorithmic",
                  "algorithm": "esriCIELabAlgorithm",
                  "fromColor": [
                    120,
                    240,
                    240,
                    255
                  ],
                  "toColor": [
                    120,
                    240,
                    240,
                    255
                  ]
                },
                {
                  "type": "algorithmic",
                  "algorithm": "esriCIELabAlgorithm",
                  "fromColor": [
                    89,
                    163,
                    247,
                    255
                  ],
                  "toColor": [
                    89,
                    163,
                    247,
                    255
                  ]
                },
                {
                  "type": "algorithmic",
                  "algorithm": "esriCIELabAlgorithm",
                  "fromColor": [
                    83,
                    128,
                    47,
                    255
                  ],
                  "toColor": [
                    83,
                    128,
                    47,
                    255
                  ]
                },
                {
                  "type": "algorithmic",
                  "algorithm": "esriCIELabAlgorithm",
                  "fromColor": [
                    99,
                    76,
                    217,
                    255
                  ],
                  "toColor": [
                    99,
                    76,
                    217,
                    255
                  ]
                },
                {
                  "type": "algorithmic",
                  "algorithm": "esriCIELabAlgorithm",
                  "fromColor": [
                    217,
                    89,
                    93,
                    255
                  ],
                  "toColor": [
                    217,
                    89,
                    93,
                    255
                  ]
                },
                {
                  "type": "algorithmic",
                  "algorithm": "esriCIELabAlgorithm",
                  "fromColor": [
                    237,
                    86,
                    245,
                    255
                  ],
                  "toColor": [
                    237,
                    86,
                    245,
                    255
                  ]
                },
                {
                  "type": "algorithmic",
                  "algorithm": "esriCIELabAlgorithm",
                  "fromColor": [
                    86,
                    125,
                    135,
                    255
                  ],
                  "toColor": [
                    86,
                    125,
                    135,
                    255
                  ]
                },
                {
                  "type": "algorithmic",
                  "algorithm": "esriCIELabAlgorithm",
                  "fromColor": [
                    148,
                    242,
                    168,
                    255
                  ],
                  "toColor": [
                    148,
                    242,
                    168,
                    255
                  ]
                },
                {
                  "type": "algorithmic",
                  "algorithm": "esriCIELabAlgorithm",
                  "fromColor": [
                    225,
                    242,
                    114,
                    255
                  ],
                  "toColor": [
                    225,
                    242,
                    114,
                    255
                  ]
                },
                {
                  "type": "algorithmic",
                  "algorithm": "esriCIELabAlgorithm",
                  "fromColor": [
                    153,
                    132,
                    98,
                    255
                  ],
                  "toColor": [
                    153,
                    132,
                    98,
                    255
                  ]
                }
              ]
            }
          }
        },
        "scaleSymbols": true,
        "transparency": 0,
        "labelingInfo": null
      },
      "defaultVisibility": true,
      "extent": {
        "xmin": 113.40844242500009,
        "ymin": -35.06831551899995,
        "xmax": 129.09120379600006,
        "ymax": -14.313847142999975,
        "spatialReference": {
          "wkid": 7844,
          "latestWkid": 7844,
          "xyTolerance": 8.983152841195215e-9,
          "zTolerance": 0.001,
          "mTolerance": 0.001,
          "falseX": -400,
          "falseY": -400,
          "xyUnits": 999999999.9999999,
          "falseZ": -100000,
          "zUnits": 10000,
          "falseM": -100000,
          "mUnits": 10000
        }
      },
      "hasAttachments": false,
      "htmlPopupType": "esriServerHTMLPopupTypeAsHTMLText",
      "displayField": "ROAD",
      "typeIdField": null,
      "subtypeFieldName": null,
      "subtypeField": null,
      "defaultSubtypeCode": null,
      "fields": [
        {
          "name": "ROAD",
          "type": "esriFieldTypeString",
          "alias": "ROAD",
          "length": 30,
          "domain": null
        },
        {
          "name": "ROAD_NAME",
          "type": "esriFieldTypeString",
          "alias": "ROAD_NAME",
          "length": 240,
          "domain": null
        },
        {
          "name": "START_SLK",
          "type": "esriFieldTypeDouble",
          "alias": "START_SLK",
          "domain": null
        },
        {
          "name": "END_SLK",
          "type": "esriFieldTypeDouble",
          "alias": "END_SLK",
          "domain": null
        },
        {
          "name": "START_TRUE_DIST",
          "type": "esriFieldTypeDouble",
          "alias": "START_TRUE_DIST",
          "domain": null
        },
        {
          "name": "END_TRUE_DIST",
          "type": "esriFieldTypeDouble",
          "alias": "END_TRUE_DIST",
          "domain": null
        },
        {
          "name": "NETWORK_TYPE",
          "type": "esriFieldTypeString",
          "alias": "NETWORK_TYPE",
          "length": 30,
          "domain": null
        },
        {
          "name": "LG_NAME",
          "type": "esriFieldTypeString",
          "alias": "LG_NAME",
          "length": 30,
          "domain": null
        },
        {
          "name": "NETWORK_CATEGORY",
          "type": "esriFieldTypeString",
          "alias": "NETWORK_CATEGORY",
          "length": 80,
          "domain": null
        },
        {
          "name": "MAX_NETWORK",
          "type": "esriFieldTypeDouble",
          "alias": "MAX_NETWORK",
          "domain": null
        },
        {
          "name": "ROUTE_NE_ID",
          "type": "esriFieldTypeDouble",
          "alias": "ROUTE_NE_ID",
          "domain": null
        },
        {
          "name": "GEOLOC",
          "type": "esriFieldTypeGeometry",
          "alias": "GEOLOC",
          "domain": null
        },
        {
          "name": "OBJECTID",
          "type": "esriFieldTypeOID",
          "alias": "OBJECTID",
          "domain": null
        },
        {
          "name": "GEOLOC.STLength()",
          "type": "esriFieldTypeDouble",
          "alias": "GEOLOC.STLength()",
          "domain": null
        }
      ],
      "geometryField": {
        "name": "GEOLOC",
        "type": "esriFieldTypeGeometry",
        "alias": "GEOLOC"
      },
      "indexes": [
        {
          "name": "R340462_pk",
          "fields": "OBJECTID",
          "isAscending": true,
          "isUnique": true,
          "description": ""
        },
        {
          "name": "S336563_idx",
          "fields": "GEOLOC",
          "isAscending": true,
          "isUnique": true,
          "description": ""
        }
      ],
      "subtypes": [],
      "relationships": [],
      "canModifyLayer": true,
      "canScaleSymbols": false,
      "hasLabels": false,
      "capabilities": "Query,Map,Data",
      "maxRecordCount": 2000,
      "supportsStatistics": true,
      "supportsExceedsLimitStatistics": true,
      "supportsAdvancedQueries": true,
      "supportedQueryFormats": "JSON, geoJSON, PBF",
      "isDataVersioned": false,
      "ownershipBasedAccessControlForFeatures": {
        "allowOthersToQuery": true
      },
      "useStandardizedQueries": true,
      "supportedSpatialRelationships": [
        "esriSpatialRelIntersects",
        "esriSpatialRelContains",
        "esriSpatialRelCrosses",
        "esriSpatialRelEnvelopeIntersects",
        "esriSpatialRelIndexIntersects",
        "esriSpatialRelOverlaps",
        "esriSpatialRelTouches",
        "esriSpatialRelWithin",
        "esriSpatialRelRelation"
      ],
      "advancedQueryCapabilities": {
        "useStandardizedQueries": true,
        "supportsStatistics": true,
        "supportsPercentileStatistics": true,
        "supportsHavingClause": true,
        "supportsOrderBy": true,
        "supportsDistinct": true,
        "supportsCountDistinct": true,
        "supportsPagination": true,
        "supportsLod": false,
        "supportsQueryWithLodSR": false,
        "supportsTrueCurve": true,
        "supportsQueryWithDatumTransformation": true,
        "supportsReturningQueryExtent": true,
        "supportsQueryWithDistance": true,
        "supportsSqlExpression": true,
        "supportsTimeRelation": true,
        "supportsSqlFormat": false,
        "supportsQueryAnalytic": true
      },
      "supportsDatumTransformation": true,
      "advancedQueryAnalyticCapabilities": {
        "supportsLinearRegression": true,
        "supportsAsync": false,
        "supportsPercentileAnalytic": true
      },
      "dateFieldsTimeReference": {
        "timeZone": "W. Australia Standard Time",
        "respectsDaylightSaving": false
      },
      "preferredTimeReference": null,
      "datesInUnknownTimezone": false,
      "hasGeometryProperties": true,
      "geometryProperties": {
        "shapeLengthFieldName": "GEOLOC.STLength()",
        "units": "esriDecimalDegrees"
      },
      "hasMetadata": true,
      "isDataArchived": false,
      "archivingInfo": {
        "supportsQueryWithHistoricMoment": false,
        "startArchivingMoment": -1
      },
      "supportsCoordinatesQuantization": true,
      "supportsDynamicLegends": true
    }
  },
  "esriJsonSample": {
    "status": "success",
    "requestUri": "https://gisservices.mainroads.wa.gov.au/arcgis/rest/services/OpenData/HVS_Networks_DataPortal/MapServer/78/query?where=1%3D1&outFields=%2A&returnGeometry=true&orderByFields=OBJECTID&outSR=4326&resultOffset=0&resultRecordCount=10&f=json",
    "query": {
      "where": "1=1",
      "outFields": "*",
      "returnGeometry": "true",
      "orderByFields": "OBJECTID",
      "outSR": "4326",
      "resultOffset": "0",
      "resultRecordCount": "10",
      "f": "json"
    },
    "responseMetadata": {
      "displayFieldName": "ROAD",
      "fieldAliases": {
        "ROAD": "ROAD",
        "ROAD_NAME": "ROAD_NAME",
        "START_SLK": "START_SLK",
        "END_SLK": "END_SLK",
        "START_TRUE_DIST": "START_TRUE_DIST",
        "END_TRUE_DIST": "END_TRUE_DIST",
        "NETWORK_TYPE": "NETWORK_TYPE",
        "LG_NAME": "LG_NAME",
        "NETWORK_CATEGORY": "NETWORK_CATEGORY",
        "MAX_NETWORK": "MAX_NETWORK",
        "ROUTE_NE_ID": "ROUTE_NE_ID",
        "OBJECTID": "OBJECTID",
        "GEOLOC.STLength()": "GEOLOC.STLength()"
      },
      "geometryType": "esriGeometryPolyline",
      "spatialReference": {
        "wkid": 4326,
        "latestWkid": 4326
      },
      "fields": [
        {
          "name": "ROAD",
          "type": "esriFieldTypeString",
          "alias": "ROAD",
          "length": 30
        },
        {
          "name": "ROAD_NAME",
          "type": "esriFieldTypeString",
          "alias": "ROAD_NAME",
          "length": 240
        },
        {
          "name": "START_SLK",
          "type": "esriFieldTypeDouble",
          "alias": "START_SLK"
        },
        {
          "name": "END_SLK",
          "type": "esriFieldTypeDouble",
          "alias": "END_SLK"
        },
        {
          "name": "START_TRUE_DIST",
          "type": "esriFieldTypeDouble",
          "alias": "START_TRUE_DIST"
        },
        {
          "name": "END_TRUE_DIST",
          "type": "esriFieldTypeDouble",
          "alias": "END_TRUE_DIST"
        },
        {
          "name": "NETWORK_TYPE",
          "type": "esriFieldTypeString",
          "alias": "NETWORK_TYPE",
          "length": 30
        },
        {
          "name": "LG_NAME",
          "type": "esriFieldTypeString",
          "alias": "LG_NAME",
          "length": 30
        },
        {
          "name": "NETWORK_CATEGORY",
          "type": "esriFieldTypeString",
          "alias": "NETWORK_CATEGORY",
          "length": 80
        },
        {
          "name": "MAX_NETWORK",
          "type": "esriFieldTypeDouble",
          "alias": "MAX_NETWORK"
        },
        {
          "name": "ROUTE_NE_ID",
          "type": "esriFieldTypeDouble",
          "alias": "ROUTE_NE_ID"
        },
        {
          "name": "OBJECTID",
          "type": "esriFieldTypeOID",
          "alias": "OBJECTID"
        },
        {
          "name": "GEOLOC.STLength()",
          "type": "esriFieldTypeDouble",
          "alias": "GEOLOC.STLength()"
        }
      ],
      "exceededTransferLimit": true
    },
    "sampledFeatureCount": 10,
    "exceededTransferLimit": true,
    "missingGlobalIdCount": 10,
    "invalidGlobalIdCount": 0,
    "duplicateValidGlobalIdCount": 0,
    "rows": [
      {
        "objectId": 1,
        "globalIdPresent": false,
        "globalId": null,
        "observedAttributes": {
          "ROAD": "H323",
          "ROAD_NAME": "Tonkin Hwy (Northbound) off to The Promenade Rty",
          "START_SLK": 0.0,
          "END_SLK": 0.34,
          "START_TRUE_DIST": 0.0,
          "END_TRUE_DIST": 0.34,
          "NETWORK_TYPE": "State Road",
          "LG_NAME": null,
          "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
          "MAX_NETWORK": 7.0,
          "ROUTE_NE_ID": 536445645.0,
          "OBJECTID": 1,
          "GEOLOC.STLength()": 0.0033843622487212096
        }
      },
      {
        "objectId": 2,
        "globalIdPresent": false,
        "globalId": null,
        "observedAttributes": {
          "ROAD": "1020009",
          "ROAD_NAME": "Maida Vale Rd",
          "START_SLK": 2.835,
          "END_SLK": 2.93,
          "START_TRUE_DIST": 2.835,
          "END_TRUE_DIST": 2.93,
          "NETWORK_TYPE": "Local Road",
          "LG_NAME": "Kalamunda",
          "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
          "MAX_NETWORK": 6.0,
          "ROUTE_NE_ID": 226394.0,
          "OBJECTID": 2,
          "GEOLOC.STLength()": 0.000992242899698456
        }
      },
      {
        "objectId": 3,
        "globalIdPresent": false,
        "globalId": null,
        "observedAttributes": {
          "ROAD": "1020729",
          "ROAD_NAME": "Everitt Pl",
          "START_SLK": 0.0,
          "END_SLK": 0.05,
          "START_TRUE_DIST": 0.0,
          "END_TRUE_DIST": 0.05,
          "NETWORK_TYPE": "Local Road",
          "LG_NAME": "Kalamunda",
          "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
          "MAX_NETWORK": 6.0,
          "ROUTE_NE_ID": 214275.0,
          "OBJECTID": 3,
          "GEOLOC.STLength()": 0.0004586818069206583
        }
      },
      {
        "objectId": 4,
        "globalIdPresent": false,
        "globalId": null,
        "observedAttributes": {
          "ROAD": "3090004",
          "ROAD_NAME": "Gnowangerup - Kwobrup Rd",
          "START_SLK": 0.0,
          "END_SLK": 20.92,
          "START_TRUE_DIST": 0.0,
          "END_TRUE_DIST": 20.92,
          "NETWORK_TYPE": "Local Road",
          "LG_NAME": "Kent",
          "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
          "MAX_NETWORK": 7.0,
          "ROUTE_NE_ID": 217098.0,
          "OBJECTID": 4,
          "GEOLOC.STLength()": 0.19257438621432812
        }
      },
      {
        "objectId": 5,
        "globalIdPresent": false,
        "globalId": null,
        "observedAttributes": {
          "ROAD": "H1012",
          "ROAD_NAME": "Menang Dr on to Albany Hwy",
          "START_SLK": 0.0,
          "END_SLK": 0.52,
          "START_TRUE_DIST": 0.0,
          "END_TRUE_DIST": 0.52,
          "NETWORK_TYPE": "State Road",
          "LG_NAME": null,
          "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
          "MAX_NETWORK": 7.0,
          "ROUTE_NE_ID": 608617507.0,
          "OBJECTID": 5,
          "GEOLOC.STLength()": 0.005526289126172566
        }
      },
      {
        "objectId": 6,
        "globalIdPresent": false,
        "globalId": null,
        "observedAttributes": {
          "ROAD": "1030953",
          "ROAD_NAME": "Beeliar Dr",
          "START_SLK": 0.0,
          "END_SLK": 4.595,
          "START_TRUE_DIST": 0.0,
          "END_TRUE_DIST": 4.595,
          "NETWORK_TYPE": "Local Road",
          "LG_NAME": "Cockburn (C)",
          "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
          "MAX_NETWORK": 4.0,
          "ROUTE_NE_ID": 203379.0,
          "OBJECTID": 6,
          "GEOLOC.STLength()": 0.09613997175036348
        }
      },
      {
        "objectId": 7,
        "globalIdPresent": false,
        "globalId": null,
        "observedAttributes": {
          "ROAD": "1090978",
          "ROAD_NAME": "Bushmead Rd",
          "START_SLK": 0.18,
          "END_SLK": 1.71,
          "START_TRUE_DIST": 0.18,
          "END_TRUE_DIST": 1.71,
          "NETWORK_TYPE": "Local Road",
          "LG_NAME": "Swan (C)",
          "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
          "MAX_NETWORK": 7.0,
          "ROUTE_NE_ID": 206359.0,
          "OBJECTID": 7,
          "GEOLOC.STLength()": 0.015661164647874055
        }
      },
      {
        "objectId": 8,
        "globalIdPresent": false,
        "globalId": null,
        "observedAttributes": {
          "ROAD": "5050671",
          "ROAD_NAME": "Stock St",
          "START_SLK": 0.0,
          "END_SLK": 0.17,
          "START_TRUE_DIST": 0.0,
          "END_TRUE_DIST": 0.17,
          "NETWORK_TYPE": "Local Road",
          "LG_NAME": "Greater Geraldton (C)",
          "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
          "MAX_NETWORK": 4.0,
          "ROUTE_NE_ID": 361844700.0,
          "OBJECTID": 8,
          "GEOLOC.STLength()": 0.001560011538418867
        }
      },
      {
        "objectId": 9,
        "globalIdPresent": false,
        "globalId": null,
        "observedAttributes": {
          "ROAD": "5050672",
          "ROAD_NAME": "Dalgety St",
          "START_SLK": 0.0,
          "END_SLK": 0.18,
          "START_TRUE_DIST": 0.0,
          "END_TRUE_DIST": 0.18,
          "NETWORK_TYPE": "Local Road",
          "LG_NAME": "Greater Geraldton (C)",
          "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
          "MAX_NETWORK": 4.0,
          "ROUTE_NE_ID": 361844714.0,
          "OBJECTID": 9,
          "GEOLOC.STLength()": 0.0016500093382630615
        }
      },
      {
        "objectId": 10,
        "globalIdPresent": false,
        "globalId": null,
        "observedAttributes": {
          "ROAD": "H435",
          "ROAD_NAME": "Tapper Rd - Verde Dr Rty",
          "START_SLK": 0.0,
          "END_SLK": 0.2,
          "START_TRUE_DIST": 0.0,
          "END_TRUE_DIST": 0.2,
          "NETWORK_TYPE": "State Road",
          "LG_NAME": null,
          "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
          "MAX_NETWORK": 4.0,
          "ROUTE_NE_ID": 549771151.0,
          "OBJECTID": 10,
          "GEOLOC.STLength()": 0.0019133552473256223
        }
      }
    ]
  },
  "geoJsonSample": {
    "status": "success",
    "requestUri": "https://gisservices.mainroads.wa.gov.au/arcgis/rest/services/OpenData/HVS_Networks_DataPortal/MapServer/78/query?where=1%3D1&outFields=%2A&returnGeometry=true&orderByFields=OBJECTID&outSR=4326&resultOffset=0&resultRecordCount=10&f=geojson",
    "query": {
      "where": "1=1",
      "outFields": "*",
      "returnGeometry": "true",
      "orderByFields": "OBJECTID",
      "outSR": "4326",
      "resultOffset": "0",
      "resultRecordCount": "10",
      "f": "geojson"
    },
    "responseMetadata": {
      "type": "FeatureCollection",
      "exceededTransferLimit": true,
      "properties": {
        "exceededTransferLimit": true
      }
    },
    "sampledFeatureCount": 10,
    "exceededTransferLimit": true,
    "missingGlobalIdCount": 10,
    "invalidGlobalIdCount": 0,
    "duplicateValidGlobalIdCount": 0,
    "rows": [
      {
        "objectId": 1,
        "globalIdPresent": false,
        "globalId": null,
        "observedAttributes": {
          "ROAD": "H323",
          "ROAD_NAME": "Tonkin Hwy (Northbound) off to The Promenade Rty",
          "START_SLK": 0,
          "END_SLK": 0.34,
          "START_TRUE_DIST": 0,
          "END_TRUE_DIST": 0.34,
          "NETWORK_TYPE": "State Road",
          "LG_NAME": null,
          "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
          "MAX_NETWORK": 7,
          "ROUTE_NE_ID": 536445645,
          "OBJECTID": 1,
          "GEOLOC.STLength()": 0.0033843622487212096
        },
        "geoJsonFeatureId": 1
      },
      {
        "objectId": 2,
        "globalIdPresent": false,
        "globalId": null,
        "observedAttributes": {
          "ROAD": "1020009",
          "ROAD_NAME": "Maida Vale Rd",
          "START_SLK": 2.835,
          "END_SLK": 2.93,
          "START_TRUE_DIST": 2.835,
          "END_TRUE_DIST": 2.93,
          "NETWORK_TYPE": "Local Road",
          "LG_NAME": "Kalamunda",
          "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
          "MAX_NETWORK": 6,
          "ROUTE_NE_ID": 226394,
          "OBJECTID": 2,
          "GEOLOC.STLength()": 0.000992242899698456
        },
        "geoJsonFeatureId": 2
      },
      {
        "objectId": 3,
        "globalIdPresent": false,
        "globalId": null,
        "observedAttributes": {
          "ROAD": "1020729",
          "ROAD_NAME": "Everitt Pl",
          "START_SLK": 0,
          "END_SLK": 0.05,
          "START_TRUE_DIST": 0,
          "END_TRUE_DIST": 0.05,
          "NETWORK_TYPE": "Local Road",
          "LG_NAME": "Kalamunda",
          "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
          "MAX_NETWORK": 6,
          "ROUTE_NE_ID": 214275,
          "OBJECTID": 3,
          "GEOLOC.STLength()": 0.0004586818069206583
        },
        "geoJsonFeatureId": 3
      },
      {
        "objectId": 4,
        "globalIdPresent": false,
        "globalId": null,
        "observedAttributes": {
          "ROAD": "3090004",
          "ROAD_NAME": "Gnowangerup - Kwobrup Rd",
          "START_SLK": 0,
          "END_SLK": 20.92,
          "START_TRUE_DIST": 0,
          "END_TRUE_DIST": 20.92,
          "NETWORK_TYPE": "Local Road",
          "LG_NAME": "Kent",
          "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
          "MAX_NETWORK": 7,
          "ROUTE_NE_ID": 217098,
          "OBJECTID": 4,
          "GEOLOC.STLength()": 0.19257438621432812
        },
        "geoJsonFeatureId": 4
      },
      {
        "objectId": 5,
        "globalIdPresent": false,
        "globalId": null,
        "observedAttributes": {
          "ROAD": "H1012",
          "ROAD_NAME": "Menang Dr on to Albany Hwy",
          "START_SLK": 0,
          "END_SLK": 0.52,
          "START_TRUE_DIST": 0,
          "END_TRUE_DIST": 0.52,
          "NETWORK_TYPE": "State Road",
          "LG_NAME": null,
          "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
          "MAX_NETWORK": 7,
          "ROUTE_NE_ID": 608617507,
          "OBJECTID": 5,
          "GEOLOC.STLength()": 0.005526289126172566
        },
        "geoJsonFeatureId": 5
      },
      {
        "objectId": 6,
        "globalIdPresent": false,
        "globalId": null,
        "observedAttributes": {
          "ROAD": "1030953",
          "ROAD_NAME": "Beeliar Dr",
          "START_SLK": 0,
          "END_SLK": 4.595,
          "START_TRUE_DIST": 0,
          "END_TRUE_DIST": 4.595,
          "NETWORK_TYPE": "Local Road",
          "LG_NAME": "Cockburn (C)",
          "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
          "MAX_NETWORK": 4,
          "ROUTE_NE_ID": 203379,
          "OBJECTID": 6,
          "GEOLOC.STLength()": 0.09613997175036348
        },
        "geoJsonFeatureId": 6
      },
      {
        "objectId": 7,
        "globalIdPresent": false,
        "globalId": null,
        "observedAttributes": {
          "ROAD": "1090978",
          "ROAD_NAME": "Bushmead Rd",
          "START_SLK": 0.18,
          "END_SLK": 1.71,
          "START_TRUE_DIST": 0.18,
          "END_TRUE_DIST": 1.71,
          "NETWORK_TYPE": "Local Road",
          "LG_NAME": "Swan (C)",
          "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
          "MAX_NETWORK": 7,
          "ROUTE_NE_ID": 206359,
          "OBJECTID": 7,
          "GEOLOC.STLength()": 0.015661164647874055
        },
        "geoJsonFeatureId": 7
      },
      {
        "objectId": 8,
        "globalIdPresent": false,
        "globalId": null,
        "observedAttributes": {
          "ROAD": "5050671",
          "ROAD_NAME": "Stock St",
          "START_SLK": 0,
          "END_SLK": 0.17,
          "START_TRUE_DIST": 0,
          "END_TRUE_DIST": 0.17,
          "NETWORK_TYPE": "Local Road",
          "LG_NAME": "Greater Geraldton (C)",
          "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
          "MAX_NETWORK": 4,
          "ROUTE_NE_ID": 361844700,
          "OBJECTID": 8,
          "GEOLOC.STLength()": 0.001560011538418867
        },
        "geoJsonFeatureId": 8
      },
      {
        "objectId": 9,
        "globalIdPresent": false,
        "globalId": null,
        "observedAttributes": {
          "ROAD": "5050672",
          "ROAD_NAME": "Dalgety St",
          "START_SLK": 0,
          "END_SLK": 0.18,
          "START_TRUE_DIST": 0,
          "END_TRUE_DIST": 0.18,
          "NETWORK_TYPE": "Local Road",
          "LG_NAME": "Greater Geraldton (C)",
          "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
          "MAX_NETWORK": 4,
          "ROUTE_NE_ID": 361844714,
          "OBJECTID": 9,
          "GEOLOC.STLength()": 0.0016500093382630615
        },
        "geoJsonFeatureId": 9
      },
      {
        "objectId": 10,
        "globalIdPresent": false,
        "globalId": null,
        "observedAttributes": {
          "ROAD": "H435",
          "ROAD_NAME": "Tapper Rd - Verde Dr Rty",
          "START_SLK": 0,
          "END_SLK": 0.2,
          "START_TRUE_DIST": 0,
          "END_TRUE_DIST": 0.2,
          "NETWORK_TYPE": "State Road",
          "LG_NAME": null,
          "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
          "MAX_NETWORK": 4,
          "ROUTE_NE_ID": 549771151,
          "OBJECTID": 10,
          "GEOLOC.STLength()": 0.0019133552473256223
        },
        "geoJsonFeatureId": 10
      }
    ]
  },
  "representationComparison": {
    "matchingBasis": "Exact integer OBJECTID within these bounded samples only; not stable identity or proof of the same source revision.",
    "rowsWithNonIntegerObjectId": {
      "esriJson": 0,
      "geoJson": 0
    },
    "objectIds": [
      {
        "objectId": 1,
        "esriJsonRows": [
          {
            "objectId": 1,
            "globalIdPresent": false,
            "globalId": null,
            "observedAttributes": {
              "ROAD": "H323",
              "ROAD_NAME": "Tonkin Hwy (Northbound) off to The Promenade Rty",
              "START_SLK": 0.0,
              "END_SLK": 0.34,
              "START_TRUE_DIST": 0.0,
              "END_TRUE_DIST": 0.34,
              "NETWORK_TYPE": "State Road",
              "LG_NAME": null,
              "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
              "MAX_NETWORK": 7.0,
              "ROUTE_NE_ID": 536445645.0,
              "OBJECTID": 1,
              "GEOLOC.STLength()": 0.0033843622487212096
            }
          }
        ],
        "geoJsonRows": [
          {
            "objectId": 1,
            "globalIdPresent": false,
            "globalId": null,
            "observedAttributes": {
              "ROAD": "H323",
              "ROAD_NAME": "Tonkin Hwy (Northbound) off to The Promenade Rty",
              "START_SLK": 0,
              "END_SLK": 0.34,
              "START_TRUE_DIST": 0,
              "END_TRUE_DIST": 0.34,
              "NETWORK_TYPE": "State Road",
              "LG_NAME": null,
              "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
              "MAX_NETWORK": 7,
              "ROUTE_NE_ID": 536445645,
              "OBJECTID": 1,
              "GEOLOC.STLength()": 0.0033843622487212096
            },
            "geoJsonFeatureId": 1
          }
        ],
        "unambiguousMatch": true
      },
      {
        "objectId": 2,
        "esriJsonRows": [
          {
            "objectId": 2,
            "globalIdPresent": false,
            "globalId": null,
            "observedAttributes": {
              "ROAD": "1020009",
              "ROAD_NAME": "Maida Vale Rd",
              "START_SLK": 2.835,
              "END_SLK": 2.93,
              "START_TRUE_DIST": 2.835,
              "END_TRUE_DIST": 2.93,
              "NETWORK_TYPE": "Local Road",
              "LG_NAME": "Kalamunda",
              "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
              "MAX_NETWORK": 6.0,
              "ROUTE_NE_ID": 226394.0,
              "OBJECTID": 2,
              "GEOLOC.STLength()": 0.000992242899698456
            }
          }
        ],
        "geoJsonRows": [
          {
            "objectId": 2,
            "globalIdPresent": false,
            "globalId": null,
            "observedAttributes": {
              "ROAD": "1020009",
              "ROAD_NAME": "Maida Vale Rd",
              "START_SLK": 2.835,
              "END_SLK": 2.93,
              "START_TRUE_DIST": 2.835,
              "END_TRUE_DIST": 2.93,
              "NETWORK_TYPE": "Local Road",
              "LG_NAME": "Kalamunda",
              "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
              "MAX_NETWORK": 6,
              "ROUTE_NE_ID": 226394,
              "OBJECTID": 2,
              "GEOLOC.STLength()": 0.000992242899698456
            },
            "geoJsonFeatureId": 2
          }
        ],
        "unambiguousMatch": true
      },
      {
        "objectId": 3,
        "esriJsonRows": [
          {
            "objectId": 3,
            "globalIdPresent": false,
            "globalId": null,
            "observedAttributes": {
              "ROAD": "1020729",
              "ROAD_NAME": "Everitt Pl",
              "START_SLK": 0.0,
              "END_SLK": 0.05,
              "START_TRUE_DIST": 0.0,
              "END_TRUE_DIST": 0.05,
              "NETWORK_TYPE": "Local Road",
              "LG_NAME": "Kalamunda",
              "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
              "MAX_NETWORK": 6.0,
              "ROUTE_NE_ID": 214275.0,
              "OBJECTID": 3,
              "GEOLOC.STLength()": 0.0004586818069206583
            }
          }
        ],
        "geoJsonRows": [
          {
            "objectId": 3,
            "globalIdPresent": false,
            "globalId": null,
            "observedAttributes": {
              "ROAD": "1020729",
              "ROAD_NAME": "Everitt Pl",
              "START_SLK": 0,
              "END_SLK": 0.05,
              "START_TRUE_DIST": 0,
              "END_TRUE_DIST": 0.05,
              "NETWORK_TYPE": "Local Road",
              "LG_NAME": "Kalamunda",
              "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
              "MAX_NETWORK": 6,
              "ROUTE_NE_ID": 214275,
              "OBJECTID": 3,
              "GEOLOC.STLength()": 0.0004586818069206583
            },
            "geoJsonFeatureId": 3
          }
        ],
        "unambiguousMatch": true
      },
      {
        "objectId": 4,
        "esriJsonRows": [
          {
            "objectId": 4,
            "globalIdPresent": false,
            "globalId": null,
            "observedAttributes": {
              "ROAD": "3090004",
              "ROAD_NAME": "Gnowangerup - Kwobrup Rd",
              "START_SLK": 0.0,
              "END_SLK": 20.92,
              "START_TRUE_DIST": 0.0,
              "END_TRUE_DIST": 20.92,
              "NETWORK_TYPE": "Local Road",
              "LG_NAME": "Kent",
              "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
              "MAX_NETWORK": 7.0,
              "ROUTE_NE_ID": 217098.0,
              "OBJECTID": 4,
              "GEOLOC.STLength()": 0.19257438621432812
            }
          }
        ],
        "geoJsonRows": [
          {
            "objectId": 4,
            "globalIdPresent": false,
            "globalId": null,
            "observedAttributes": {
              "ROAD": "3090004",
              "ROAD_NAME": "Gnowangerup - Kwobrup Rd",
              "START_SLK": 0,
              "END_SLK": 20.92,
              "START_TRUE_DIST": 0,
              "END_TRUE_DIST": 20.92,
              "NETWORK_TYPE": "Local Road",
              "LG_NAME": "Kent",
              "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
              "MAX_NETWORK": 7,
              "ROUTE_NE_ID": 217098,
              "OBJECTID": 4,
              "GEOLOC.STLength()": 0.19257438621432812
            },
            "geoJsonFeatureId": 4
          }
        ],
        "unambiguousMatch": true
      },
      {
        "objectId": 5,
        "esriJsonRows": [
          {
            "objectId": 5,
            "globalIdPresent": false,
            "globalId": null,
            "observedAttributes": {
              "ROAD": "H1012",
              "ROAD_NAME": "Menang Dr on to Albany Hwy",
              "START_SLK": 0.0,
              "END_SLK": 0.52,
              "START_TRUE_DIST": 0.0,
              "END_TRUE_DIST": 0.52,
              "NETWORK_TYPE": "State Road",
              "LG_NAME": null,
              "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
              "MAX_NETWORK": 7.0,
              "ROUTE_NE_ID": 608617507.0,
              "OBJECTID": 5,
              "GEOLOC.STLength()": 0.005526289126172566
            }
          }
        ],
        "geoJsonRows": [
          {
            "objectId": 5,
            "globalIdPresent": false,
            "globalId": null,
            "observedAttributes": {
              "ROAD": "H1012",
              "ROAD_NAME": "Menang Dr on to Albany Hwy",
              "START_SLK": 0,
              "END_SLK": 0.52,
              "START_TRUE_DIST": 0,
              "END_TRUE_DIST": 0.52,
              "NETWORK_TYPE": "State Road",
              "LG_NAME": null,
              "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
              "MAX_NETWORK": 7,
              "ROUTE_NE_ID": 608617507,
              "OBJECTID": 5,
              "GEOLOC.STLength()": 0.005526289126172566
            },
            "geoJsonFeatureId": 5
          }
        ],
        "unambiguousMatch": true
      },
      {
        "objectId": 6,
        "esriJsonRows": [
          {
            "objectId": 6,
            "globalIdPresent": false,
            "globalId": null,
            "observedAttributes": {
              "ROAD": "1030953",
              "ROAD_NAME": "Beeliar Dr",
              "START_SLK": 0.0,
              "END_SLK": 4.595,
              "START_TRUE_DIST": 0.0,
              "END_TRUE_DIST": 4.595,
              "NETWORK_TYPE": "Local Road",
              "LG_NAME": "Cockburn (C)",
              "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
              "MAX_NETWORK": 4.0,
              "ROUTE_NE_ID": 203379.0,
              "OBJECTID": 6,
              "GEOLOC.STLength()": 0.09613997175036348
            }
          }
        ],
        "geoJsonRows": [
          {
            "objectId": 6,
            "globalIdPresent": false,
            "globalId": null,
            "observedAttributes": {
              "ROAD": "1030953",
              "ROAD_NAME": "Beeliar Dr",
              "START_SLK": 0,
              "END_SLK": 4.595,
              "START_TRUE_DIST": 0,
              "END_TRUE_DIST": 4.595,
              "NETWORK_TYPE": "Local Road",
              "LG_NAME": "Cockburn (C)",
              "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
              "MAX_NETWORK": 4,
              "ROUTE_NE_ID": 203379,
              "OBJECTID": 6,
              "GEOLOC.STLength()": 0.09613997175036348
            },
            "geoJsonFeatureId": 6
          }
        ],
        "unambiguousMatch": true
      },
      {
        "objectId": 7,
        "esriJsonRows": [
          {
            "objectId": 7,
            "globalIdPresent": false,
            "globalId": null,
            "observedAttributes": {
              "ROAD": "1090978",
              "ROAD_NAME": "Bushmead Rd",
              "START_SLK": 0.18,
              "END_SLK": 1.71,
              "START_TRUE_DIST": 0.18,
              "END_TRUE_DIST": 1.71,
              "NETWORK_TYPE": "Local Road",
              "LG_NAME": "Swan (C)",
              "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
              "MAX_NETWORK": 7.0,
              "ROUTE_NE_ID": 206359.0,
              "OBJECTID": 7,
              "GEOLOC.STLength()": 0.015661164647874055
            }
          }
        ],
        "geoJsonRows": [
          {
            "objectId": 7,
            "globalIdPresent": false,
            "globalId": null,
            "observedAttributes": {
              "ROAD": "1090978",
              "ROAD_NAME": "Bushmead Rd",
              "START_SLK": 0.18,
              "END_SLK": 1.71,
              "START_TRUE_DIST": 0.18,
              "END_TRUE_DIST": 1.71,
              "NETWORK_TYPE": "Local Road",
              "LG_NAME": "Swan (C)",
              "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
              "MAX_NETWORK": 7,
              "ROUTE_NE_ID": 206359,
              "OBJECTID": 7,
              "GEOLOC.STLength()": 0.015661164647874055
            },
            "geoJsonFeatureId": 7
          }
        ],
        "unambiguousMatch": true
      },
      {
        "objectId": 8,
        "esriJsonRows": [
          {
            "objectId": 8,
            "globalIdPresent": false,
            "globalId": null,
            "observedAttributes": {
              "ROAD": "5050671",
              "ROAD_NAME": "Stock St",
              "START_SLK": 0.0,
              "END_SLK": 0.17,
              "START_TRUE_DIST": 0.0,
              "END_TRUE_DIST": 0.17,
              "NETWORK_TYPE": "Local Road",
              "LG_NAME": "Greater Geraldton (C)",
              "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
              "MAX_NETWORK": 4.0,
              "ROUTE_NE_ID": 361844700.0,
              "OBJECTID": 8,
              "GEOLOC.STLength()": 0.001560011538418867
            }
          }
        ],
        "geoJsonRows": [
          {
            "objectId": 8,
            "globalIdPresent": false,
            "globalId": null,
            "observedAttributes": {
              "ROAD": "5050671",
              "ROAD_NAME": "Stock St",
              "START_SLK": 0,
              "END_SLK": 0.17,
              "START_TRUE_DIST": 0,
              "END_TRUE_DIST": 0.17,
              "NETWORK_TYPE": "Local Road",
              "LG_NAME": "Greater Geraldton (C)",
              "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
              "MAX_NETWORK": 4,
              "ROUTE_NE_ID": 361844700,
              "OBJECTID": 8,
              "GEOLOC.STLength()": 0.001560011538418867
            },
            "geoJsonFeatureId": 8
          }
        ],
        "unambiguousMatch": true
      },
      {
        "objectId": 9,
        "esriJsonRows": [
          {
            "objectId": 9,
            "globalIdPresent": false,
            "globalId": null,
            "observedAttributes": {
              "ROAD": "5050672",
              "ROAD_NAME": "Dalgety St",
              "START_SLK": 0.0,
              "END_SLK": 0.18,
              "START_TRUE_DIST": 0.0,
              "END_TRUE_DIST": 0.18,
              "NETWORK_TYPE": "Local Road",
              "LG_NAME": "Greater Geraldton (C)",
              "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
              "MAX_NETWORK": 4.0,
              "ROUTE_NE_ID": 361844714.0,
              "OBJECTID": 9,
              "GEOLOC.STLength()": 0.0016500093382630615
            }
          }
        ],
        "geoJsonRows": [
          {
            "objectId": 9,
            "globalIdPresent": false,
            "globalId": null,
            "observedAttributes": {
              "ROAD": "5050672",
              "ROAD_NAME": "Dalgety St",
              "START_SLK": 0,
              "END_SLK": 0.18,
              "START_TRUE_DIST": 0,
              "END_TRUE_DIST": 0.18,
              "NETWORK_TYPE": "Local Road",
              "LG_NAME": "Greater Geraldton (C)",
              "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
              "MAX_NETWORK": 4,
              "ROUTE_NE_ID": 361844714,
              "OBJECTID": 9,
              "GEOLOC.STLength()": 0.0016500093382630615
            },
            "geoJsonFeatureId": 9
          }
        ],
        "unambiguousMatch": true
      },
      {
        "objectId": 10,
        "esriJsonRows": [
          {
            "objectId": 10,
            "globalIdPresent": false,
            "globalId": null,
            "observedAttributes": {
              "ROAD": "H435",
              "ROAD_NAME": "Tapper Rd - Verde Dr Rty",
              "START_SLK": 0.0,
              "END_SLK": 0.2,
              "START_TRUE_DIST": 0.0,
              "END_TRUE_DIST": 0.2,
              "NETWORK_TYPE": "State Road",
              "LG_NAME": null,
              "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
              "MAX_NETWORK": 4.0,
              "ROUTE_NE_ID": 549771151.0,
              "OBJECTID": 10,
              "GEOLOC.STLength()": 0.0019133552473256223
            }
          }
        ],
        "geoJsonRows": [
          {
            "objectId": 10,
            "globalIdPresent": false,
            "globalId": null,
            "observedAttributes": {
              "ROAD": "H435",
              "ROAD_NAME": "Tapper Rd - Verde Dr Rty",
              "START_SLK": 0,
              "END_SLK": 0.2,
              "START_TRUE_DIST": 0,
              "END_TRUE_DIST": 0.2,
              "NETWORK_TYPE": "State Road",
              "LG_NAME": null,
              "NETWORK_CATEGORY": "Tandem Drive Networks 1-10",
              "MAX_NETWORK": 4,
              "ROUTE_NE_ID": 549771151,
              "OBJECTID": 10,
              "GEOLOC.STLength()": 0.0019133552473256223
            },
            "geoJsonFeatureId": 10
          }
        ],
        "unambiguousMatch": true
      }
    ]
  },
  "allRequestsSuccessful": true
}
```

Production currently consumes GeoJSON only. Using Esri JSON would require preserving all existing CRS, transformation, pagination, count, OBJECTID, topology and provenance checks; a sample does not establish that this is possible. Production remains fail closed without a verified stable GlobalID contract.

## Limitations

- Identity samples request geometry but do not validate topology, intersections or joins; other schema queries omit geometry.
- Attribute pagination relies on the service transfer-limit flag; counts and OBJECTID sets are not independently verified by this schema probe.
- "Ambiguous" means multiple layer-78 candidates; no candidate was forced.
- Blank condition fields are not evidence of an unrestricted road.
- Textual observations need later semantic interpretation.
