import 'package:flatter/main.dart';
import 'package:flutter/services.dart' hide appBuildNumber;
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      /*
      appBar: AppBar(
        title: const Text("About flatter"),
        leading: IconButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          icon: Icon(Icons.arrow_back),
        ),
      ),

       */
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text("flatter"),
              background: Image.asset("lib/assets/images/app_logo.png"),
            ),
            expandedHeight: 200,
          ),
          SliverList(
            delegate: SliverChildListDelegate.fixed([
              ListTile(
                leading: Icon(Icons.info),
                title: Text("Version+Build: $appVersionNumber+$appBuildNumber"),
                subtitle: Text("Flavor: $appFlavor"),
                onTap: () async {
                  await Clipboard.setData(ClipboardData(text: "flatter $appVersionNumber+$appBuildNumber, $appFlavor"));
                },
              ),
              ListTile(//evt auf desktop wegmachen? naja idk maybe auf den unsupported plattformen wegmachen, nicht so wichtig
                leading: Icon(Icons.info),
                title: Text("Installed from: ${appInstallerStore ?? "unsupported/other"}"),//ich glaube copy brauche ich hier nicht
              ),
              Divider(),
              ListTile(
                leading: ImageIcon(AssetImage("lib/assets/icon/github_icon.png")),
                title: Text("Flatter on GitHub"),
                trailing: Icon(Icons.link),
                onTap: () {
                  launchUrl(Uri.https("github.com","/dreamAviator/flatter"));
                },
              ),
              ListTile(
                leading: Icon(Icons.article),
                title: Text("View licenses"),
                trailing: Icon(Icons.arrow_forward),
                onTap: () {
                  showLicensePage(context: context);
                },
              ),
            ]),
          ),
        ]
      ),
    );
  }
}