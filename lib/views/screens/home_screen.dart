import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  ImagePicker picker = ImagePicker();
  File? image;
  Position? posicaoUsuario;
  void pegarPosicao() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever ||
        permission == LocationPermission.unableToDetermine) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever ||
          permission == LocationPermission.unableToDetermine) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Permissão da câmera negada')));
        return;
      }
    }
    posicaoUsuario = await Geolocator.getCurrentPosition();
    setState(() {});
  }

  void tirarFoto() async {
    bool cameraPermitida = await Permission.camera.isGranted;
    if (cameraPermitida) {
      XFile? foto = await picker.pickImage(source: ImageSource.camera);
      if (foto != null) {
        setState(() {
          image = File(foto.path);
        });
        pegarPosicao();
      }
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Permissão da câmera negada')));
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    Permission.camera.request();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsetsGeometry.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(width: double.maxFinite,),
              if (image != null)
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      alignment: Alignment.center,
                      width: 350,
                      height: 350,
                      decoration: BoxDecoration(
                        image: DecorationImage(image: FileImage(image!)),
                        color: Color(0XFFFCFCFC),
                        border: Border.all(),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Container(
                        padding: EdgeInsets.all(16),
                        decoration:  BoxDecoration(
                        color: Color(0XFFFCFCFC),
                        border: Border.all(),
                        borderRadius: BorderRadius.circular(16),
                      ),
                        child: Text(
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                          '${ posicaoUsuario == null ? '' : posicaoUsuario!.latitude} \n ${ posicaoUsuario == null ? '' : posicaoUsuario!.longitude}',
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        child: ListTile(
          onTap: () {
            tirarFoto();
          },
          title: Center(child: Icon(Icons.camera_alt)),
        ),
      ),
    );
  }
}
