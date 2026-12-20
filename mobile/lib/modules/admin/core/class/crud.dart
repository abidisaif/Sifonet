import 'dart:convert';
import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:sifonet/modules/admin/core/class/statusrequest.dart';
import 'package:sifonet/modules/admin/core/functions/checkinternet.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';

String _basicAuth =
    'Basic ${base64Encode(utf8.encode('dddd:sdfsdfsdfsdfdsf'))}';
Map<String, String> _myheaders = {
  // "content-type": "application/json",
  // "accept": "application/json",
  'authorization': _basicAuth,
};

class Crud {
  Future<Either<StatusRequest, Map>> postData(String linkurl, Map data) async {
    try {
      if (await checkInternet()) {
        var response = await http.post(
          Uri.parse(linkurl),
          headers: _myheaders
            ..putIfAbsent(
              'content-type',
              () => 'application/x-www-form-urlencoded',
            ),
          body: data,
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          Map responsebody = jsonDecode(response.body);
          return Right(responsebody);
        } else {
          return const Left(StatusRequest.server);
        }
      } else {
        return const Left(StatusRequest.offline);
      }
    } catch (_) {
      return const Left(StatusRequest.server);
    }
  }

  Future<Either<StatusRequest, Map>> addRequestWithImageOne(
    String url,
    Map<String, dynamic> data,
    File? image, [
    String? namerequest,
  ]) async {
    namerequest ??= "files";

    try {
      var uri = Uri.parse(url);
      var request = http.MultipartRequest("POST", uri);

      request.headers.addAll(_myheaders);

      // image
      if (image != null) {
        var length = await image.length();
        var stream = http.ByteStream(image.openRead());

        var multipartFile = http.MultipartFile(
          namerequest,
          stream,
          length,
          filename: basename(image.path),
        );

        request.files.add(multipartFile);
      }

      // fields
      data.forEach((key, value) {
        if (value != null) {
          request.fields[key] = value.toString();
        }
      });

      var myrequest = await request.send();
      var response = await http.Response.fromStream(myrequest);

      if (response.statusCode == 200 || response.statusCode == 201) {
        Map responsebody = jsonDecode(response.body);
        return Right(responsebody);
      } else {
        return const Left(StatusRequest.serverfailure);
      }
    } catch (e) {
      return const Left(StatusRequest.serverfailure);
    }
  }
}
