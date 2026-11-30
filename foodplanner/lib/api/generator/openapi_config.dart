<<<<<<< HEAD
<<<<<<< HEAD
// Openapi Generator last run: : 2026-11-24T10:07:41.311456
=======
// Openapi Generator last run: : 2026-10-20T10:50:58.139540
>>>>>>> a8debeb (All pages have been changed from vibe to camelCase)
=======
// Openapi Generator last run: : 2026-11-18T12:07:07.097734
>>>>>>> c3916de (First initial push of updated login page)
import 'package:openapi_generator_annotations/openapi_generator_annotations.dart';

@Openapi(
    additionalProperties:
        AdditionalProperties(pubName: 'foodplanner_api', pubAuthor: 'Giraf'),
    inputSpec:
        RemoteSpec(path: 'http://localhost:8080/swagger/v1/swagger.json'),
    generatorName: Generator.dart,
    outputDirectory: 'lib/api/openapi',
    forceAlwaysRun: true,
    skipIfSpecIsUnchanged: false,
    debugLogging: true,
    )
class ApiGenerator {}