import "package:flutter/material.dart";

class UnGranted extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const UnGranted({super.key, required this.title, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox(
        width: MediaQuery.of(context).size.width,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset("assets/images/whatsapp.png", height: 80, width: 80),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Center(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  //  "Storage Permission Required",
                  style: TextStyle(fontSize: 15.0),
                ),
              ),
            ),
            ElevatedButton(
              onPressed: onTap,
              child: const Padding(
                padding: EdgeInsets.all(15),
                child: Text('Check permission'),
              ),
            )
          ],
        ),
      ),
    );
  }
}
