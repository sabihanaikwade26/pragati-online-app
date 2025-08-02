// To parse this JSON data, do
//
//     final soapResponseModel = soapResponseModelFromJson(jsonString);


/*{
"version": "1.0",
"encoding": "UTF-8",
"SOAP-ENV$Envelope": {
"SOAP-ENV:encodingStyle": "http://schemas.xmlsoap.org/soap/encoding/",
"xmlns": [{}],
"xmlns$SOAP-ENV": "http://schemas.xmlsoap.org/soap/envelope/",
"xmlns$xsd": "http://www.w3.org/2001/XMLSchema",
"xmlns$xsi": "http://www.w3.org/2001/XMLSchema-instance",
"xmlns$SOAP-ENC": "http://schemas.xmlsoap.org/soap/encoding/",
"SOAP-ENV$Body": {
"ns1$liteCampusResponse": {
"xmlns": [{}],
"xmlns$ns1": "http://www.ulektz.com/soap/EdulektzWebServices",
"return": {
"xsi:type": "xsd:string",
"$t": "{\"output\":{\"status\":\"success\",\"Result\":{\"liteCampus\":false}}}"}}}}}*/

import 'dart:convert';

SoapResponseModel soapResponseModelFromJson(str) => SoapResponseModel.fromJson(json.decode(str));

//String soapResponseModelToJson(SoapResponseModel data) => json.encode(data.toJson());

class SoapResponseModel {
  String version;
  String encoding;
  SoapEnvEnvelope soapEnvEnvelope;

  SoapResponseModel({
    this.version,
    this.encoding,
    this.soapEnvEnvelope,
  });

  factory SoapResponseModel.fromJson(Map<String, dynamic> json) => SoapResponseModel(
    version: json["version"] == null ? null : json["version"],
    encoding: json["encoding"] == null ? null : json["encoding"],
    soapEnvEnvelope: json["SOAP-ENV\u0024Envelope"] == null ? null : SoapEnvEnvelope.fromJson(json["SOAP-ENV\u0024Envelope"]),
  );

  /*Map<String, dynamic> toJson() => {
    "version": version == null ? null : version,
    "encoding": encoding == null ? null : encoding,
    "SOAP-ENV\u0024Envelope": soapEnvEnvelope == null ? null : soapEnvEnvelope.toJson(),
  };*/
}

class SoapEnvEnvelope {
  String soapEnvEncodingStyle;
  List<Xmln> xmlns;
  String xmlnsSoapEnv;
  String xmlnsXsd;
  String xmlnsXsi;
  String xmlnsSoapEnc;
  //SoapEnvBody soapEnvBody;
  Map<String, dynamic> soapEnvBody;

  SoapEnvEnvelope({
    this.soapEnvEncodingStyle,
    this.xmlns,
    this.xmlnsSoapEnv,
    this.xmlnsXsd,
    this.xmlnsXsi,
    this.xmlnsSoapEnc,
    this.soapEnvBody,
  });

  factory SoapEnvEnvelope.fromJson(Map<String, dynamic> json) => SoapEnvEnvelope(
    soapEnvEncodingStyle: json["SOAP-ENV:encodingStyle"] == null ? null : json["SOAP-ENV:encodingStyle"],
    xmlns: json["xmlns"] == null ? null : List<Xmln>.from(json["xmlns"].map((x) => Xmln.fromJson(x))),
    xmlnsSoapEnv: json["xmlns\u0024SOAP-ENV"] == null ? null : json["xmlns\u0024SOAP-ENV"],
    xmlnsXsd: json["xmlns\u0024xsd"] == null ? null : json["xmlns\u0024xsd"],
    xmlnsXsi: json["xmlns\u0024xsi"] == null ? null : json["xmlns\u0024xsi"],
    xmlnsSoapEnc: json["xmlns\u0024SOAP-ENC"] == null ? null : json["xmlns\u0024SOAP-ENC"],
    //soapEnvBody: json["SOAP-ENV\u0024Body"] == null ? null : SoapEnvBody.fromJson(json["SOAP-ENV\u0024Body"]),
    soapEnvBody: json["SOAP-ENV\u0024Body"] == null ? null : json["SOAP-ENV\u0024Body"],
  );

  /*Map<String, dynamic> toJson() => {
    "SOAP-ENV:encodingStyle": soapEnvEncodingStyle == null ? null : soapEnvEncodingStyle,
    "xmlns": xmlns == null ? null : List<dynamic>.from(xmlns.map((x) => x.toJson())),
    "xmlns\u0024SOAP-ENV": xmlnsSoapEnv == null ? null : xmlnsSoapEnv,
    "xmlns\u0024xsd": xmlnsXsd == null ? null : xmlnsXsd,
    "xmlns\u0024xsi": xmlnsXsi == null ? null : xmlnsXsi,
    "xmlns\u0024SOAP-ENC": xmlnsSoapEnc == null ? null : xmlnsSoapEnc,
    "SOAP-ENV\u0024Body": soapEnvBody == null ? null : soapEnvBody.toJson(),
  };*/
}

class SoapEnvBody {
  Ns1LiteCampusResponse ns1MethodResponse;

  String url;

  setUrl(String url){
    this.url = url;
  }

  SoapEnvBody({
    this.ns1MethodResponse,
  });

  factory SoapEnvBody.fromJson(Map<String, dynamic> json, String url) => SoapEnvBody(
    ns1MethodResponse: json["ns1\u0024${url}Response"] == null ? null : Ns1LiteCampusResponse.fromJson(json["ns1\u0024${url}Response"]),
  );

  /*Map<String, dynamic> toJson() => {
    "ns1\u0024liteCampusResponse": ns1LiteCampusResponse == null ? null : ns1LiteCampusResponse.toJson(),
  };*/
}

class Ns1LiteCampusResponse {
  List<Xmln> xmlns;
  String xmlnsNs1;
  Return ns1MethodResponseReturn;

  Ns1LiteCampusResponse({
    this.xmlns,
    this.xmlnsNs1,
    this.ns1MethodResponseReturn,
  });

  factory Ns1LiteCampusResponse.fromJson(Map<String, dynamic> json) => Ns1LiteCampusResponse(
    xmlns: json["xmlns"] == null ? null : List<Xmln>.from(json["xmlns"].map((x) => Xmln.fromJson(x))),
    xmlnsNs1: json["xmlns\u0024ns1"] == null ? null : json["xmlns\u0024ns1"],
    ns1MethodResponseReturn: json["return"] == null ? null : Return.fromJson(json["return"]),
  );

  Map<String, dynamic> toJson() => {
    "xmlns": xmlns == null ? null : List<dynamic>.from(xmlns.map((x) => x.toJson())),
    "xmlns\u0024ns1": xmlnsNs1 == null ? null : xmlnsNs1,
    "return": ns1MethodResponseReturn == null ? null : ns1MethodResponseReturn.toJson(),
  };
}

class Return {
  String xsiType;
  String t;

  Return({
    this.xsiType,
    this.t,
  });

  factory Return.fromJson(Map<String, dynamic> json) => Return(
    xsiType: json["xsi:type"] == null ? null : json["xsi:type"],
    t: json["\u0024t"] == null ? null : json["\u0024t"],
  );

  Map<String, dynamic> toJson() => {
    "xsi:type": xsiType == null ? null : xsiType,
    "\u0024t": t == null ? null : t,
  };
}

class Xmln {
  Xmln();

  factory Xmln.fromJson(Map<String, dynamic> json) => Xmln(
  );

  Map<String, dynamic> toJson() => {
  };
}
