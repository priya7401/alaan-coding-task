import 'package:flutter/material.dart';
import 'package:flutter_application_1/service.dart';

class SampleView extends StatefulWidget {
  const SampleView({super.key});

  @override
  State<SampleView> createState() => _SampleViewState();
}

class _SampleViewState extends State<SampleView> {
  final textController = TextEditingController();
  Map<String, dynamic>? conversionRates, countriesList;
  String? fromCountryCode, toCountryCode;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((duration) {
      makeApiCalls();
    });
  }

  void makeApiCalls() async {
    // make api calls
    final Map<String, dynamic> countriesListApiResponse =
        await ApiService.fetchCountriesList();
    // convert map to list
    setState(() {
      countriesList = countriesListApiResponse;
      fromCountryCode = countriesList?.entries.first.key ?? "NA";
      toCountryCode = countriesList?.entries.first.key ?? "NA";
    });

    final conversionRatesList = await ApiService.fetchConversionRates();
    setState(() {
      conversionRates = conversionRatesList["eur"];
    });
  }

  @override
  void dispose() {
    textController.dispose();
    super.dispose();
  }

  double? convertedVal;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          TextField(
            controller: textController,
            decoration: InputDecoration(hintText: "Enter amount"),
          ),
          SizedBox(height: 20),
          DropdownButton(
            items:
                countriesList?.entries
                    .map(
                      (countryData) => DropdownMenuItem(
                        value: countryData.key,
                        child: Text(countryData.value.toString()),
                      ),
                    )
                    .toList(),
            onChanged: (country) {
              setState(() {
                fromCountryCode = country;
              });
            },
            value: fromCountryCode,
          ),
          SizedBox(height: 20),
          DropdownButton(
            items:
                countriesList?.entries
                    .map(
                      (countryData) => DropdownMenuItem(
                        value: countryData.key,
                        child: Text(countryData.value.toString()),
                      ),
                    )
                    .toList(),
            onChanged: (country) {
              setState(() {
                toCountryCode = country;
              });
            },
            value: toCountryCode,
          ),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              try {
                final amount = double.parse(textController.text);
                // eg: from = 'aed'   to = 'usd', amount = 10
                // 1 eur = 1.18179903 usd
                // 1 eur = 4.34015694 aed
                double? fromCountryAmt = conversionRates?[fromCountryCode];
                double? toCountryAmt = conversionRates?[toCountryCode];

                // 1 aed = 1/4.34 eur
                // 1 usd = 1.181 eur

                // 10 aed = 10 * (1/1.34) eur
                /// 1 eur = 1.18179903 usd
                /// 10 * (1/1.34) eur = (10 * (1/4.34) eur) * (1.18179903 usd)
                /// formula = (input * (1/fromCountryAmt)) * (toConutryAmt)
                ///

                final finalAmt =
                    (amount * (1 / (fromCountryAmt ?? 0.0))) *
                    (toCountryAmt ?? 0.0);
                setState(() {
                  convertedVal = finalAmt;
                });
              } catch (err) {
                debugPrint("unable to calculate conversion: $err");
              }
            },
            child: Text("Submit"),
          ),
          SizedBox(height: 20),
          if (convertedVal != null && convertedVal != 0.0)
            Text(convertedVal.toString()),
        ],
      ),
    );
  }
}
