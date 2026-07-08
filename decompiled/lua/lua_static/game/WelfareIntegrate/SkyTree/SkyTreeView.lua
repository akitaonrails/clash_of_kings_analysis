local SkyTreeView = class("SkyTreeView", cc.Node)

local progress_start_pos = cc.p(14, 57)
local progress_start_end = cc.p(386.65496826172, 55.749187469482)

local bezier_pos = {
    "14|57",
    "14.677526473999|56.657489776611",
    "15.363815307617|56.311534881592",
    "16.041683197021|55.970802307129",
    "16.71968460083|55.630970001221",
    "17.386486053467|55.297706604004",
    "18.048522949219|54.967754364014",
    "18.750720977783|54.618808746338",
    "19.387454986572|54.30330657959",
    "20.096508026123|53.952987670898",
    "20.764591217041|53.623893737793",
    "21.411333084106|53.306228637695",
    "22.084945678711|52.97632598877",
    "22.769367218018|52.642127990723",
    "23.473472595215|52.299377441406",
    "24.145183563232|51.97339630127",
    "24.818893432617|51.647430419922",
    "25.462953567505|51.336734771729",
    "26.137413024902|51.012344360352",
    "26.834283828735|50.678218841553",
    "27.463901519775|50.377254486084",
    "28.153888702393|50.048435211182",
    "28.831214904785|49.726669311523",
    "29.470481872559|49.423908233643",
    "30.184167861938|49.086971282959",
    "30.840696334839|48.778015136719",
    "31.521490097046|48.458652496338",
    "32.152332305908|48.163642883301",
    "32.83984375|47.843143463135",
    "33.507831573486|47.53275680542",
    "34.146976470947|47.236705780029",
    "34.823844909668|46.924182891846",
    "35.495590209961|46.615043640137",
    "36.168403625488|46.306434631348",
    "36.853977203369|45.993022918701",
    "37.485771179199|45.705139160156",
    "38.143348693848|45.406463623047",
    "38.81791305542|45.101100921631",
    "39.512607574463|44.787704467773",
    "40.132911682129|44.508800506592",
    "40.826435089111|44.198017120361",
    "41.500617980957|43.896957397461",
    "42.162200927734|43.6025390625",
    "42.807804107666|43.316204071045",
    "43.457717895508|43.028930664062",
    "44.139251708984|42.728721618652",
    "44.806785583496|42.435726165771",
    "45.424591064453|42.165481567383",
    "46.116149902344|41.864025115967",
    "46.781658172607|41.574974060059",
    "47.408477783203|41.303672790527",
    "48.075412750244|41.016021728516",
    "48.733551025391|40.733184814453",
    "49.415817260742|40.441051483154",
    "50.061832427979|40.165451049805",
    "50.717853546143|39.886589050293",
    "51.39001083374|39.601917266846",
    "52.046779632568|39.324798583984",
    "52.686847686768|39.055713653564",
    "53.337421417236|38.783210754395",
    "54.013652801514|38.501022338867",
    "54.634105682373|38.243072509766",
    "55.324317932129|37.957202911377",
    "55.977199554443|37.687843322754",
    "56.631328582764|37.418998718262",
    "57.241428375244|37.169170379639",
    "57.922477722168|36.89134979248",
    "58.572952270508|36.627048492432",
    "59.204837799072|36.371280670166",
    "59.856647491455|36.108459472656",
    "60.509273529053|35.846340179443",
    "61.176551818848|35.579406738281",
    "61.830730438232|35.318771362305",
    "62.499614715576|35.053352355957",
    "63.149608612061|34.796478271484",
    "63.776287078857|34.549797058105",
    "64.436584472656|34.290924072266",
    "65.058860778809|34.04793548584",
    "65.729202270508|33.787246704102",
    "66.386428833008|33.532737731934",
    "67.009155273438|33.292572021484",
    "67.691528320312|33.030502319336",
    "68.324089050293|32.788600921631",
    "68.944793701172|32.552196502686",
    "69.629173278809|32.29264831543",
    "70.280059814453|32.046890258789",
    "70.92610168457|31.804004669189",
    "71.56135559082|31.566194534302",
    "72.218551635742|31.32123374939",
    "72.826065063477|31.09575843811",
    "73.502334594727|30.845855712891",
    "74.11247253418|30.621377944946",
    "74.79670715332|30.370756149292",
    "75.405151367188|30.148891448975",
    "76.052360534668|29.913915634155",
    "76.704879760742|29.678091049194",
    "77.332778930664|29.452186584473",
    "78.012634277344|29.20871925354",
    "78.635459899902|28.986707687378",
    "79.285209655762|28.756156921387",
    "79.91593170166|28.533390045166",
    "80.580238342285|28.299861907959",
    "81.18091583252|28.089677810669",
    "81.858222961426|27.853792190552",
    "82.494537353516|27.63325881958",
    "83.142066955566|27.409912109375",
    "83.755813598633|27.199214935303",
    "84.391372680664|26.98205947876",
    "85.060516357422|26.754558563232",
    "85.69905090332|26.538547515869",
    "86.304649353027|26.334659576416",
    "86.96785736084|26.112468719482",
    "87.60009765625|25.901725769043",
    "88.226753234863|25.693870544434",
    "88.865356445312|25.483110427856",
    "89.518524169922|25.268648147583",
    "90.162322998047|25.058355331421",
    "90.766426086426|24.862022399902",
    "91.405250549316|24.655448913574",
    "92.069831848145|24.441688537598",
    "92.673362731934|24.24857711792",
    "93.300445556641|24.048946380615",
    "93.967735290527|23.837661743164",
    "94.610610961914|23.635223388672",
    "95.206344604492|23.448612213135",
    "95.861389160156|23.244506835938",
    "96.509780883789|23.043601989746",
    "97.14640045166|22.847438812256",
    "97.753707885742|22.661312103271",
    "98.375038146973|22.471912384033",
    "99.011581420898|22.278945922852",
    "99.635063171387|22.090995788574",
    "100.26820373535|21.90119934082",
    "100.9005355835|21.71272277832",
    "101.55842590332|21.517772674561",
    "102.16335296631|21.339546203613",
    "102.83551025391|21.142673492432",
    "103.46075439453|20.960636138916",
    "104.0597076416|20.787250518799",
    "104.72703552246|20.59521484375",
    "105.32974243164|20.422817230225",
    "105.98407745361|20.236770629883",
    "106.58744812012|20.066246032715",
    "107.20559692383|19.892578125",
    "107.86457824707|19.708583831787",
    "108.46380615234|19.542308807373",
    "109.08838653564|19.370044708252",
    "109.75238800049|19.188079833984",
    "110.3568572998|19.02347946167",
    "110.98782348633|18.852741241455",
    "111.63538360596|18.678649902344",
    "112.22869873047|18.520156860352",
    "112.85971832275|18.352657318115",
    "113.48597717285|18.187511444092",
    "114.14850616455|18.013980865479",
    "114.75645446777|17.855819702148",
    "115.36847686768|17.69762802124",
    "116.0048828125|17.534240722656",
    "116.61657714844|17.378261566162",
    "117.23550415039|17.221496582031",
    "117.90126800537|17.054061889648",
    "118.48900604248|16.907276153564",
    "119.11563873291|16.751842498779",
    "119.75401306152|16.594627380371",
    "120.36361694336|16.445560455322",
    "121.01137542725|16.288307189941",
    "121.60962677002|16.144119262695",
    "122.23757171631|15.993858337402",
    "122.88419342041|15.840286254883",
    "123.50549316406|15.693840026855",
    "124.11860656738|15.550388336182",
    "124.72052764893|15.410591125488",
    "125.34481048584|15.266677856445",
    "125.9898223877|15.119148254395",
    "126.59436798096|14.981948852539",
    "127.21255493164|14.842720031738",
    "127.83876037598|14.702793121338",
    "128.45457458496|14.566276550293",
    "129.10781860352|14.42264175415",
    "129.689453125|14.295776367188",
    "130.31491088867|14.160423278809",
    "130.95991516113|14.022018432617",
    "131.58819580078|13.888339996338",
    "132.1773223877|13.764022827148",
    "132.79214477539|13.635345458984",
    "133.43264770508|13.50244140625",
    "134.04043579102|13.377414703369",
    "134.66122436523|13.25080871582",
    "135.28503417969|13.124706268311",
    "135.90657043457|13.000175476074",
    "136.5142364502|12.879501342773",
    "137.12878417969|12.758541107178",
    "137.73233032227|12.640815734863",
    "138.38989257812|12.513744354248",
    "138.99688720703|12.397560119629",
    "139.5855255127|12.285903930664",
    "140.22216796875|12.166275024414",
    "140.84140014648|12.051044464111",
    "141.44671630859|11.939483642578",
    "142.0654296875|11.826553344727",
    "142.68011474609|11.715461730957",
    "143.31213378906|11.602382659912",
    "143.90036010742|11.498184204102",
    "144.53144836426|11.387519836426",
    "145.14086914062|11.281757354736",
    "145.74490356445|11.177997589111",
    "146.40034484863|11.066619873047",
    "146.99645996094|10.966411590576",
    "147.59872436523|10.866230010986",
    "148.20536804199|10.766395568848",
    "148.83116149902|10.664539337158",
    "149.43978881836|10.566577911377",
    "150.30574035645|10.429084777832",
    "151.27369689941|10.278003692627",
    "151.91345214844|10.179664611816",
    "152.53550720215|10.085205078125",
    "153.15405273438|9.9924125671387",
    "153.74085998535|9.9054222106934",
    "154.35179138184|9.8159408569336",
    "154.97201538086|9.7262268066406",
    "155.60386657715|9.6360015869141",
    "156.20057678223|9.5518798828125",
    "156.79360961914|9.4693260192871",
    "157.39924621582|9.3860893249512",
    "158.03410339355|9.3000106811523",
    "158.64529418945|9.2182731628418",
    "159.26820373535|9.1361083984375",
    "159.88043212891|9.0564804077148",
    "160.49546813965|8.977611541748",
    "161.09376525879|8.9019660949707",
    "161.71226501465|8.824893951416",
    "162.29467773438|8.753360748291",
    "162.8998260498|8.6801071166992",
    "163.50903320312|8.6074676513672",
    "164.14654541016|8.532642364502",
    "164.77201843262|8.4604110717773",
    "165.38012695312|8.3913116455078",
    "165.95112609863|8.3274307250977",
    "166.576171875|8.2586288452148",
    "167.16793823242|8.1945724487305",
    "167.77830505371|8.1295967102051",
    "168.46257019043|8.0580902099609",
    "169.1696472168|7.9856758117676",
    "169.86143493652|7.9162826538086",
    "170.57725524902|7.8459930419922",
    "171.29763793945|7.7768135070801",
    "172.01071166992|7.7098770141602",
    "172.72842407227|7.6440544128418",
    "173.40196228027|7.5836944580078",
    "174.08050537109|7.5242691040039",
    "174.8182220459|7.4612426757812",
    "175.53230285645|7.401798248291",
    "176.27276611328|7.3417892456055",
    "176.96926879883|7.2868537902832",
    "177.65773010254|7.2339973449707",
    "178.39378356934|7.1790733337402",
    "179.0968170166|7.1281471252441",
    "179.78790283203|7.0795478820801",
    "180.51342773438|7.0300827026367",
    "181.2008972168|6.9846878051758",
    "181.90310668945|6.9398002624512",
    "182.61187744141|6.8960151672363",
    "183.34432983398|6.852367401123",
    "184.04220581055|6.8122978210449",
    "184.73728942871|6.7738609313965",
    "185.40872192383|6.7381286621094",
    "186.11688232422|6.7019309997559",
    "186.80308532715|6.6683082580566",
    "187.50192260742|6.6355438232422",
    "188.17053222656|6.6055908203125",
    "188.87536621094|6.5754890441895",
    "189.5724029541|6.5472106933594",
    "190.27536010742|6.520191192627",
    "190.9605255127|6.4953079223633",
    "191.68789672852|6.4704627990723",
    "192.38626098633|6.448127746582",
    "193.10568237305|6.4266777038574",
    "193.83494567871|6.4065475463867",
    "194.50659179688|6.3894462585449",
    "195.18978881836|6.3734664916992",
    "195.89962768555|6.3583717346191",
    "196.58840942383|6.3452033996582",
    "197.26135253906|6.3337364196777",
    "197.98414611816|6.3229675292969",
    "198.67712402344|6.3141403198242",
    "199.3882598877|6.3066139221191",
    "200.08790588379|6.3007202148438",
    "200.80743408203|6.2962226867676",
    "201.48356628418|6.2934417724609",
    "202.20936584473|6.2920150756836",
    "202.90112304688|6.2921562194824",
    "203.58392333984|6.2937355041504",
    "204.29058837891|6.296875",
    "205.03056335449|6.3018035888672",
    "205.71060180664|6.3078155517578",
    "206.40577697754|6.3154220581055",
    "207.12339782715|6.3248329162598",
    "207.81069946289|6.3353271484375",
    "208.51495361328|6.3475799560547",
    "209.2265625|6.3615074157715",
    "209.93563842773|6.3769302368164",
    "210.64724731445|6.3939590454102",
    "211.33322143555|6.4118461608887",
    "212.05619812012|6.432258605957",
    "212.76794433594|6.4539222717285",
    "213.46180725098|6.4765357971191",
    "214.13822937012|6.5000038146973",
    "214.81878662109|6.525032043457",
    "215.53637695312|6.5529594421387",
    "216.20048522949|6.5802116394043",
    "216.91516113281|6.6110534667969",
    "217.6141204834|6.6427268981934",
    "218.33561706543|6.6769981384277",
    "219.0532989502|6.7126693725586",
    "219.76768493652|6.7497444152832",
    "220.46223449707|6.7872924804688",
    "221.17010498047|6.8270797729492",
    "221.87088012695|6.8679809570312",
    "222.58183288574|6.9110145568848",
    "223.27714538574|6.9545974731445",
    "223.95690917969|6.9986381530762",
    "224.62275695801|7.0431518554688",
    "225.33163452148|7.0920295715332",
    "226.01400756836|7.1405372619629",
    "226.72924804688|7.1929054260254",
    "227.43940734863|7.2464561462402",
    "228.15805053711|7.3022117614746",
    "228.83865356445|7.3564758300781",
    "229.52578735352|7.4126968383789",
    "230.23974609375|7.4726371765137",
    "230.9370880127|7.5326919555664",
    "231.67544555664|7.5978927612305",
    "232.40664672852|7.6641044616699",
    "233.08253479004|7.7267608642578",
    "233.78082275391|7.7929534912109",
    "234.47286987305|7.8600273132324",
    "235.1990814209|7.9319801330566",
    "235.89764404297|8.0027084350586",
    "236.58317565918|8.0735664367676",
    "237.30242919922|8.1494445800781",
    "237.96870422363|8.2211418151855",
    "238.67761230469|8.2989082336426",
    "239.37115478516|8.3764724731445",
    "240.09008789062|8.4584159851074",
    "240.78086853027|8.538631439209",
    "241.4582824707|8.6187019348145",
    "242.16780090332|8.7040634155273",
    "242.86413574219|8.7893218994141",
    "243.53829956055|8.8732719421387",
    "244.25709533691|8.9642944335938",
    "244.96195983887|9.0550727844238",
    "245.67974853516|9.1490631103516",
    "246.37757873535|9.2419319152832",
    "247.09159851074|9.3384857177734",
    "247.79803466797|9.4355278015137",
    "248.50592041016|9.5342788696289",
    "249.18333435059|9.6302032470703",
    "249.88067626953|9.7303886413574",
    "250.55703735352|9.8289680480957",
    "251.23835754395|9.9296607971191",
    "251.94668579102|10.035827636719",
    "252.66296386719|10.144721984863",
    "253.35691833496|10.251697540283",
    "254.03045654297|10.356906890869",
    "254.72914123535|10.467491149902",
    "255.43936157227|10.581398010254",
    "256.11822509766|10.691692352295",
    "256.83142089844|10.809051513672",
    "257.5397644043|10.927124023438",
    "258.22332763672|11.042491912842",
    "258.90740966797|11.159339904785",
    "259.66644287109|11.290630340576",
    "260.26513671875|11.395404815674",
    "260.99694824219|11.524925231934",
    "261.66110229492|11.643856048584",
    "262.35809326172|11.770080566406",
    "263.07507324219|11.901432037354",
    "263.79150390625|12.034214019775",
    "264.49346923828|12.165786743164",
    "265.12664794922|12.285732269287",
    "265.64443969727|12.384700775146",
    "266.25964355469|12.503322601318",
    "266.68804931641|12.58659362793",
    "267.29223632812|12.704940795898",
    "267.89663696289|12.824424743652",
    "268.54864501953|12.954524993896",
    "269.23193359375|13.092220306396",
    "269.943359375|13.237041473389",
    "270.66244506836|13.384948730469",
    "271.35427856445|13.528686523438",
    "272.07000732422|13.678871154785",
    "272.75241088867|13.823463439941",
    "273.46670532227|13.976280212402",
    "274.17071533203|14.128364562988",
    "274.8616027832|14.279029846191",
    "275.5686340332|14.43465423584",
    "276.26300048828|14.588920593262",
    "276.94662475586|14.742179870605",
    "277.67395019531|14.906734466553",
    "278.36883544922|15.065383911133",
    "279.09289550781|15.232196807861",
    "279.8122253418|15.399433135986",
    "280.53555297852|15.569114685059",
    "281.25735473633|15.739952087402",
    "281.95935058594|15.907554626465",
    "282.68634033203|16.082622528076",
    "283.40319824219|16.256755828857",
    "284.10607910156|16.428936004639",
    "284.82138061523|16.605617523193",
    "285.54144287109|16.784969329834",
    "286.26190185547|16.965915679932",
    "286.96484375|17.143905639648",
    "287.66711425781|17.323135375977",
    "288.39016723633|17.509155273438",
    "289.08117675781|17.688323974609",
    "289.76593017578|17.867225646973",
    "290.49264526367|18.05855178833",
    "291.25537109375|18.260990142822",
    "291.97286987305|18.452934265137",
    "292.68804931641|18.64571762085",
    "293.30453491211|18.813056945801",
    "293.87728881836|18.969509124756",
    "294.46685791016|19.131511688232",
    "295.07540893555|19.299766540527",
    "295.67962646484|19.467864990234",
    "296.41659545898|19.674289703369",
    "297.09756469727|19.866397857666",
    "297.72763061523|20.045307159424",
    "298.10702514648|20.153575897217",
    "298.72030639648|20.329452514648",
    "299.35430908203|20.512382507324",
    "300.04830932617|20.713905334473",
    "300.74407958984|20.917308807373",
    "301.45532226562|21.12663269043",
    "302.1448059082|21.330905914307",
    "302.85955810547|21.544059753418",
    "303.55181884766|21.751876831055",
    "304.28039550781|21.972026824951",
    "305.00161743164|22.19140625",
    "305.69882202148|22.404857635498",
    "306.43099975586|22.630458831787",
    "307.15536499023|22.855121612549",
    "307.88348388672|23.082401275635",
    "308.59869384766|23.307079315186",
    "309.27667236328|23.521366119385",
    "310.01998901367|23.757747650146",
    "310.69998168945|23.975318908691",
    "311.38110351562|24.194526672363",
    "312.09658813477|24.426158905029",
    "312.82235717773|24.662548065186",
    "313.51913452148|24.890850067139",
    "314.22885131836|25.124753952026",
    "314.93453979492|25.358686447144",
    "315.65045166016|25.597375869751",
    "316.3600769043|25.835355758667",
    "317.07949829102|26.07799911499",
    "317.75997924805|26.308805465698",
    "318.47470092773|26.552556991577",
    "319.19808959961|26.800682067871",
    "319.92514038086|27.051462173462",
    "320.67803955078|27.312656402588",
    "321.35879516602|27.550140380859",
    "322.06903076172|27.79921913147",
    "322.76412963867|28.044286727905",
    "323.49362182617|28.30287361145",
    "324.177734375|28.546649932861",
    "324.90170288086|28.805994033813",
    "325.61343383789|29.062305450439",
    "326.34722900391|29.327949523926",
    "327.05310058594|29.584842681885",
    "327.8005065918|29.858276367188",
    "328.51916503906|30.122570037842",
    "329.27233886719|30.401021957397",
    "329.99676513672|30.670236587524",
    "330.70162963867|30.933506011963",
    "331.41915893555|31.202836990356",
    "332.10809326172|31.462690353394",
    "332.83557128906|31.738422393799",
    "333.57009887695|32.018218994141",
    "334.29208374023|32.29460144043",
    "334.9856262207|32.561359405518",
    "335.69250488281|32.834533691406",
    "336.42758178711|33.11994934082",
    "337.13095092773|33.394371032715",
    "337.85623168945|33.678661346436",
    "338.59625244141|33.970115661621",
    "339.29037475586|34.244758605957",
    "340.02789306641|34.537921905518",
    "340.75698852539|34.829090118408",
    "341.43606567383|35.101501464844",
    "342.18734741211|35.404235839844",
    "342.86169433594|35.677177429199",
    "343.56387329102|35.962608337402",
    "344.27355957031|36.252349853516",
    "344.97131347656|36.538455963135",
    "345.68704223633|36.833194732666",
    "346.38656616211|37.122493743896",
    "347.12249755859|37.428176879883",
    "347.85580444336|37.734107971191",
    "348.56970214844|38.033222198486",
    "349.28329467773|38.333473205566",
    "350.02593994141|38.647277832031",
    "350.76892089844|38.962585449219",
    "351.48968505859|39.26976776123",
    "352.22085571289|39.582683563232",
    "352.95532226562|39.898338317871",
    "353.6623840332|40.203449249268",
    "354.37448120117|40.511974334717",
    "355.08349609375|40.820381164551",
    "355.80767822266|41.136653900146",
    "356.53671264648|41.456329345703",
    "357.23788452148|41.764999389648",
    "357.96133422852|42.084705352783",
    "358.66525268555|42.397006988525",
    "359.39804077148|42.723373413086",
    "360.1520690918|43.060531616211",
    "360.87475585938|43.384956359863",
    "361.62915039062|43.724937438965",
    "362.33728027344|44.045310974121",
    "363.03991699219|44.364364624023",
    "363.76544189453|44.695045471191",
    "364.50897216797|45.035209655762",
    "365.21441650391|45.359153747559",
    "365.95602416992|45.700973510742",
    "366.66271972656|46.027900695801",
    "367.37530517578|46.358730316162",
    "368.11907958984|46.705303192139",
    "368.85772705078|47.050750732422",
    "369.58639526367|47.392780303955",
    "370.36987304688|47.761909484863",
    "371.13470458984|48.123615264893",
    "371.85610961914|48.466014862061",
    "372.49984741211|48.772560119629",
    "372.89730834961|48.962310791016",
    "373.48873901367|49.245307922363",
    "374.16192626953|49.568420410156",
    "374.91796875|49.932529449463",
    "375.67706298828|50.299396514893",
    "376.40505981445|50.652465820312",
    "377.12710571289|51.003841400146",
    "377.87896728516|51.370960235596",
    "378.59436035156|51.721458435059",
    "379.35025024414|52.093048095703",
    "380.06063842773|52.443431854248",
    "380.79446411133|52.80655670166",
    "381.54528808594|53.179317474365",
    "382.28704833984|53.548812866211",
    "383.03567504883|53.922966003418",
    "383.77932739258|54.295860290527",
    "384.49969482422|54.658218383789",
    "385.21166992188|55.017486572266",
    "385.95993041992|55.396270751953",
    "386.65496826172|55.749187469482"
}


function SkyTreeView:create(id, viewSize) 
    local view = SkyTreeView.new()
    Drequire("game.WelfareIntegrate.SkyTree.SkyTreeView_ui"):create(view,1,viewSize)
    if view:initView(id) == false then
        return nil
    end
    return view
end

function SkyTreeView:initView(id)
    self.m_isInit = false
    CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
    local iconName = CCCommonUtilsForLua:call("getPropByIdGroup","goods","36013158","icon")
    self.ui.m_spItem:setSpriteFrame(string.format("%s.png", iconName))
    self.m_inAni = false
    self.m_targetIndex = {
        start_pos = 0,
        end_pos = 0,
        add_index = 0
    }
    self.ctrl = require("game.WelfareIntegrate.SkyTree.SkyTreeController").getInstance()
    self.ui.m_btnPreview:setOpacity(0)

    local act = ActivityController:call("getActObj", tostring(id))
	if act then
		self.ctrl.v_endTime = act:getProperty("endTime") * 1000
	end

    local animation_init = true
    self.m_aniLevelup =  self:createAnimation("sk_SkyTree_levelup.atlas", "SkyTree_levelup.json")
    if self.m_aniLevelup then
        self.ui.m_spTreeAni:addChild(self.m_aniLevelup)
        self.m_aniLevelup:setVisible(false)
        self.m_aniLevelup:registerSpineEventHandler(
            function(event) 
                -- self.m_inAni = false
                self:setFruitLevelup()
                if self.m_callback then
                    local delay = cc.DelayTime:create(0.3)
                    local callfunc = cc.CallFunc:create(self.m_callback)
                    local sequence = cc.Sequence:create(delay, callfunc)
                    self.ui.m_actionNode:stopAllActions()
                    self.ui.m_actionNode:runAction(sequence)
                    self.m_callback = nil
                end
            end, spEventType.SP_ANIMATION_COMPLETE)  
    else
        animation_init = fasle
    end

    self.m_aniWatering =  self:createAnimation("sk_SkyTree_watering.atlas", "SkyTree_watering.json")
    if self.m_aniWatering then
        self.ui.m_spTreeAni:addChild(self.m_aniWatering)
        self.m_aniWatering:setVisible(false)
        self.m_aniWatering:registerSpineEventHandler(
            function(event) 
                self:waterCallback()
            end, spEventType.SP_ANIMATION_COMPLETE)
    else
        animation_init = fasle
    end

    self.m_aniFruit =  self:createAnimation("sk_SkyTree_fruit.atlas", "SkyTree_fruit.json")
    if self.m_aniFruit then
        self.ui.m_spFruitAni:addChild(self.m_aniFruit)
        self.m_aniFruit:setVisible(false)
    else
        animation_init = fasle
    end

    local size = self.ui.m_spProgressPoint:getContentSize()
    local params = {}
    params.tblParticles ={"skytree_juanxian_lizi.plist"}
    params.tblPositions = {cc.p(size.width/2,size.height/2)}
    params.isCreateNewParNode = true
    params.scale = 2
    self.ui.m_spProgressPoint:addChild(createParticlesNode(params))

    tolua.cast(self.ui.m_progressBar, "cc.ProgressTimer")
    local callback = function() 
        -- self.m_isInit = true
		-- self:refreshView(self.ctrl:getCurrentTreeIndex())
        -- self:update()
	end
    if animation_init then
        self.ctrl:reqInfoData(callback)
    end

    return true
end

function SkyTreeView:waterCallback()
    self.m_inWater = false
    if self.m_showLevelup then
        self.m_showLevelup = false
        self.m_aniLevelup:setVisible(true)
        self.m_aniLevelup:setAnimation(0, "animation", false) 
    else
        self.m_inAni = false
    end
    if self.m_currentReward then
        createTableFlyReward(self.m_currentReward)
        self.m_currentReward = nil
    end
end

function SkyTreeView:reqInfoDataCallback()
    self.m_isInit = true
    self:refreshView(self.ctrl:getCurrentTreeIndex())
    self:updateView()
end

function SkyTreeView:onEnter()
    registerScriptObserver(self, self.updateView, "SkyTreeView:update")
    registerScriptObserver(self, self.reqInfoDataCallback, "SkyTreeView:reqInfoDataCallback")


    if self.v_scheduleId3 then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId3)
    end
    self:showBldTips()
    self.v_scheduleId3 = self:getScheduler():scheduleScriptFunc(function(dt) self:showBldTips() end, 10, false)
end

function SkyTreeView:onExit()
    unregisterScriptObserver(self,"SkyTreeView:update")
    unregisterScriptObserver(self,"SkyTreeView:reqInfoDataCallback")

    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
    if self.v_scheduleId3 then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId3)
    end
    if self.v_scheduleMovePoint then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleMovePoint)
    end
end

function SkyTreeView:onClickSelect()
    if not self.m_isInit then
        return
    end
    if self.ctrl:isSelectTree() then
        return
    end

    -- local view = Drequire("game.WelfareIntegrate.SkyTree.SkyTreeSelectView"):create(self)
    local view = Drequire("game.WelfareIntegrate.SkyTree.SkyTreeInfoView"):create(self)
    PopupViewController:addPopupView(view)
end

function SkyTreeView:onClickPreview()
    if not self.m_isInit then
        return
    end
    local view = Drequire("game.WelfareIntegrate.SkyTree.SkyTreeInfoView"):create()
    PopupViewController:addPopupView(view)
end

function SkyTreeView:onClickGet()
    if not self.m_isInit then
        return
    end
    if not self.ctrl:isCanDonate() then
        YesNoDialog:call("show", getLang("52665759")) 
        return
    end
    local view = Drequire("game.WelfareIntegrate.SkyTree.SkyTreeDonateView"):create(self)
    PopupViewController:addPopupInView(view)
end

function SkyTreeView:setCurrentTree(idx)
    local callback = function() 
		self:setDataCallBack()
	end
    self.ctrl:reqChooseSeed(idx, callback)
end

function SkyTreeView:setFruitLevelup(hide)
    self.m_aniFruit:setVisible(false)
    local array = string.split(self.m_info.bigIcon, ".")
    if self.ctrl.m_level == 2 then
        self.ui.m_spTree:setVisible(true)
        self.ui.m_spTree:setSpriteFrame(array[1] .. "_big.png")
    elseif self.ctrl.m_level == 3 then
        self.ui.m_spTree:setVisible(false)
        self.m_aniFruit:setVisible(true)
        self.m_aniFruit:setAnimation(0, array[1], true) 
    else
        self.ui.m_spTree:setVisible(true) 
        self.ui.m_spTree:setSpriteFrame(self.m_info.bigIcon)
    end
end

function SkyTreeView:refreshView(idx, animation)
    if idx < 0 then
        local frame = CCLoadSprite:call("loadResource", "tiankongzhijing_juanxian_lanshuguan1.png")
        self.ui.m_spTree:setSpriteFrame(frame)
        self.ui.m_lbLv:setString("")
        self.ui.m_lbExp:setString("")
        self.ui.m_btnSelect:setOpacity(255)
        self.ui.m_lbLevelDes:setString(_lang(self.ctrl.m_LevelDes[0]))
        self.ui.m_progressBar:setPercentage(0)
        self.m_aniFruit:setVisible(false)
        self.ui.m_spTree:setVisible(true) 
        self:resetStartProgressPoint()
    else
        self.ui.m_spProgressPoint:setVisible(true)

        local info = self.ctrl:getTreeInfoData()[idx]
        self.m_info = info
        -- self.ui.m_spTree:setSpriteFrame(info.bigIcon)
        self.ui.m_lbLv:setString("LV" .. self.ctrl.m_level)
        local exp = self.ctrl.m_currentTimes / self.ctrl.m_needTimes
        exp = math.ceil(exp * 100)
        if animation then            
            self.m_aniWatering:setVisible(true)
            -- self.m_aniWatering:setTimeScale(1)
            self.m_aniWatering:setAnimation(0, "animation", false) 

            if exp == 0 then
                self:movePointTo(1, 100)
                local delayTime = cc.DelayTime:create(1.5)
                local function fun(  )
                    self.ui.m_lbExp:setString(0 .. "%")
                    self.ui.m_progressBar:setPercentage(0)
                    self:resetStartProgressPoint()
                end
                local callFunc = cc.CallFunc:create(fun)
                self.ui.m_progressBar:runAction(cc.Sequence:create(delayTime, callFunc))
                self.ui.m_lbExp:setString(100 .. "%")

                self.m_showLevelup = true
            else
                self:movePointTo(1, exp)
                self.ui.m_lbExp:setString(exp .. "%")

                if exp >= 100 then
                    self.m_showLevelup = true
                end
            end

            if not self.m_showLevelup then
                self.m_inWater = true
            end
        else
            self.ui.m_lbExp:setString(exp .. "%")
            self.ui.m_progressBar:setPercentage(exp)
            self:setPointPos(exp)
            self:setFruitLevelup()
            if exp ==0 then
                self:resetStartProgressPoint()
            end
        end
        self.ui.m_btnSelect:setOpacity(0)
        self.ui.m_lbLevelDes:setString(_lang(self.ctrl.m_LevelDes[self.ctrl.m_level + 1]))
    end
    self.ui.m_itemSum2:setString(self.ctrl.m_wed)
    if self.ctrl.m_wed < self.ctrl.m_needWed then
        self.ui.m_itemSum2:setColor(cc.c3b(255, 20, 20))
    else
        self.ui.m_itemSum2:setColor(cc.c3b(255, 255, 255))
    end
    self.ui.m_itemNum2:setString("/"..self.ctrl.m_needWed)
    
    self.ui.m_btnAdvance:setEnabled(self.ctrl:isSelectTree())

    if self.ctrl:isHarvestFruits() then
        self.ui.m_btnAdvance:setVisible(true)
        self.ui.m_btnAdvance2:setVisible(false)
        self.ui.m_lbBtn:setString(getLang("52665754"))
    else
        self.ui.m_btnAdvance:setVisible(self.ctrl.m_wed >= self.ctrl.m_needWed)
        self.ui.m_btnAdvance2:setVisible(self.ctrl.m_wed < self.ctrl.m_needWed)

        if self.ui.m_btnAdvance2:isVisible() then
            self.ui.m_lbBtn:setString(getLang("164069"))
        else
            self.ui.m_lbBtn:setString(getLang("52665753"))
        end
    end
end

function SkyTreeView:setPointPos(exp)
    if self.v_scheduleMovePoint then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleMovePoint)
    end
    local index = math.floor(exp / 100 * #bezier_pos)
    index = math.max(1, index)
    local pos = bezier_pos[index]
    local tbl = string.split(pos, "|")
    self.ui.m_spProgressPoint:setPosition(cc.p(tonumber(tbl[1]), tonumber(tbl[2])))
    self.m_targetIndex.end_pos = math.ceil(exp / 100 * #bezier_pos)
    self.m_targetIndex.start_pos = self.m_targetIndex.end_pos
end

function SkyTreeView:movePointTo(time, exp)
    self.m_targetIndex.add_index = math.floor(10/time)
    self.m_targetIndex.end_pos = math.ceil(exp / 100 * #bezier_pos)
    if self.v_scheduleMovePoint then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleMovePoint)
    end
    function function_name()
        if self.m_targetIndex.start_pos >= self.m_targetIndex.end_pos then
            if self.v_scheduleMovePoint then
                self:getScheduler():unscheduleScriptEntry(self.v_scheduleMovePoint)
            end
            return
        end
        local index = math.max(1, self.m_targetIndex.start_pos)
        local pos = bezier_pos[index]
        local tbl = string.split(pos, "|")
        self.m_targetIndex.start_pos = self.m_targetIndex.start_pos + self.m_targetIndex.add_index
        self.ui.m_spProgressPoint:setPosition(cc.p(tonumber(tbl[1]), tonumber(tbl[2])))

        local x, y = self.ui.m_spProgressPoint:getPosition()
        local exp = math.floor((x - progress_start_pos.x) / (progress_start_end.x - progress_start_pos.x) * 100)
        self.ui.m_progressBar:setPercentage(exp)
    end
    self.v_scheduleMovePoint = self:getScheduler():scheduleScriptFunc(function_name, 0.01, false)
end

function SkyTreeView:resetStartProgressPoint()
    self.ui.m_spProgressPoint:setVisible(false)
    self.ui.m_spProgressPoint:setPosition(progress_start_pos)
    self.m_targetIndex.start_pos = 0;
end

function SkyTreeView:updateView()
    if not self.updateStamp then
        return
    end
    -- 剩余时间
    self.v_endTime = (tonumber(self.ctrl.v_endTime) or 2199990000000) / 1000
    local _stamp = GlobalData:call("getTimeStamp")
    if self.v_endTime > GlobalData:call("getTimeStamp") then
        self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        local view = self
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) view:updateStamp() end, 1, false)
    end
end

function SkyTreeView:updateStamp()
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_endTime - _stamp
    if _time >= 0 then
        self.ui.m_labelStamp:setString(getLang("671104")..format_time(_time))
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
    end
end

function SkyTreeView:addReward(reward)
    local rwdArr = luaToArray(reward)
    local rwdInfo = RewardController:call("retReward", rwdArr)
end

function SkyTreeView:onClickAdvance()
    if self.m_inAni then
        if not self.m_inWater then
            return
        end
    end

    if self.m_getFruits then
        return
    end

    if self.m_showLevelup then
        return
    end

    if self.m_inWater then
        self:refreshView(self.ctrl.m_currentTreeIndex, false)
        -- self.m_aniWatering:setTimeScale(10000)
        self.m_aniWatering:clearTracks()
        self:waterCallback()
        self.m_inWater = false
    end

    if self.ctrl:isHarvestFruits() then
        local callback = function(tbl) 
            self:setDataCallBack()
            local rwdData = tbl.fruitsRewardArr
            local function callBack()	
                createTableFlyReward(rwdData)
                self.m_getFruits = false
            end
            local view = Drequire("game.CommonPopup.RewardShowAndGetNewView").create(tbl.fruitsRewardArr, getLang("52665754"))
            view:setCalllBack(callBack)
            PopupViewController:addPopupView(view)
        end
        self.m_getFruits = true
        self.ctrl:reqHarvestFruits(callback) 
        return
    end
    
    local callback = function(tbl) 
        if tbl and tbl.waterRewardArr then
            self.m_currentReward = tbl.waterRewardArr
            if self.addReward then
                self:addReward(tbl.waterRewardArr)
            end
        end
        if tbl and tbl.levelRewardArr then
            local rwdData = tbl.levelRewardArr
            if not self.addReward then
                return
            end
            self:addReward(rwdData)
            self.m_callback = function()
                local function callBack()	
                    createTableFlyReward(rwdData)
                    self.m_inAni = false
                end
                local view = Drequire("game.CommonPopup.RewardShowAndGetNewView").create(tbl.levelRewardArr, getLang("113184"))
                view:setCalllBack(callBack)
                PopupViewController:addPopupView(view)
            end
        end
        self:setDataCallBack(true)
	end
    self.ctrl:reqWater(callback)
    self.m_inAni = true
end

function SkyTreeView:setDataCallBack(animation)
    self.ctrl:setCurrentTree(self.ctrl.m_currentTreeIndex)
    self:refreshView(self.ctrl.m_currentTreeIndex, animation)
end

function SkyTreeView:onClickTip()
	local params = {}
    params.title = getLang("52665760")
    params.info = getLang("52665761")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function SkyTreeView:createAnimation(fileName, jsonName)
    --添加界面效果以及动画
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local json = rootPath .. jsonName
    local atlas = rootPath .. fileName
    
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
         local animationObj = IFSkeletonAnimation:call("create", json, atlas)       
        if animationObj then         
            return animationObj
        end
    end
    return nil
end

function SkyTreeView:showBldTips()
    self.ui.m_spBubble:stopAllActions()
    local node = self.ui.m_spBubble
    local cb = function()
        node:setOpacity(255)
        local chTab = sp:getChildren()
        for i = 1, #chTab do
            chTab[i]:stopAllActions()
            chTab[i]:setOpacity(255)
        end	
    end

	local function runAction(sp)
		sp:stopAllActions()
		sp:setVisible(true)
		local fadeIn = cc.FadeIn:create(0.5)
		local fadeOut = cc.FadeOut:create(0.5)
		local seq = cc.Sequence:create(fadeIn, fadeOut)
		local repeatAction = cc.Repeat:create(seq,3)
		local chTab = sp:getChildren()
		local cb = function()
            sp:setOpacity(255)
			for i = 1, #chTab do
				chTab[i]:setOpacity(255)
			end	
		end
		for i = 1, #chTab do
            local action = cc.Sequence:create(repeatAction:clone())
			chTab[i]:runAction(action)
		end
        local action = cc.Sequence:create(repeatAction, cc.CallFunc:create(cb))
        sp:runAction(action)
	end
	runAction(self.ui.m_spBubble)
end

return SkyTreeView