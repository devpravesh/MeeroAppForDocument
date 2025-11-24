import 'dart:convert';

AdvisoryDetails advisoryDetailsFromJson(String str) =>
    AdvisoryDetails.fromJson(json.decode(str));

String advisoryDetailsToJson(AdvisoryDetails data) =>
    json.encode(data.toJson());

class AdvisoryDetails {
  String? status;
  List<Advisory>? advisory;
  List<Photo>? photo;
  List<Response>? response;
  List<DiseaseModel>? diseaseList;
  List<PestModel>? pestList;
  List<PhysiologicalDisorder>? physiologicalDisorder;
  List<NutrientDeficiency>? nutrientDeficiency;

  AdvisoryDetails({this.status, this.advisory, this.photo, this.response});

  AdvisoryDetails.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['advisory'] != null) {
      advisory = <Advisory>[];
      json['advisory'].forEach((v) {
        advisory!.add(Advisory.fromJson(v));
      });
    }
    if (json['photo'] != null) {
      photo = <Photo>[];
      json['photo'].forEach((v) {
        photo!.add(Photo.fromJson(v));
      });
    }
    if (json['response'] != null) {
      response = <Response>[];
      json['response'].forEach((v) {
        response!.add(Response.fromJson(v));
      });
    }
    if (json['disease'] != null) {
      diseaseList = <DiseaseModel>[];
      json['disease'].forEach((v) {
        diseaseList!.add(DiseaseModel.fromJson(v));
      });
    }
    if (json['pest'] != null) {
      pestList = <PestModel>[];
      json['pest'].forEach((v) {
        pestList!.add(PestModel.fromJson(v));
      });
    }
    if (json['physiologicalDisorder'] != null) {
      physiologicalDisorder = <PhysiologicalDisorder>[];
      json['physiologicalDisorder'].forEach((v) {
        physiologicalDisorder!.add(PhysiologicalDisorder.fromJson(v));
      });
    }
    if (json['nutrientDeficiency'] != null) {
      nutrientDeficiency = <NutrientDeficiency>[];
      json['nutrientDeficiency'].forEach((v) {
        nutrientDeficiency!.add(NutrientDeficiency.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    if (advisory != null) {
      data['advisory'] = advisory!.map((v) => v.toJson()).toList();
    }
    if (photo != null) {
      data['photo'] = photo!.map((v) => v.toJson()).toList();
    }
    if (response != null) {
      data['response'] = response!.map((v) => v.toJson()).toList();
    }
    if (physiologicalDisorder != null) {
      data['physiologicalDisorder'] =
          physiologicalDisorder!.map((v) => v.toJson()).toList();
    }
    if (nutrientDeficiency != null) {
      data['nutrientDeficiency'] =
          nutrientDeficiency!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Advisory {
  int? id;
  String? ticketNo;
  String? farmerName;
  String? farmBlockName;
  String? farmBlockExtension;
  String? cropName;
  String? cropVarietyName;
  String? advisoryDate;
  String? advisoryDateLang;
  String? remarks;
  String? audioFileName;
  String? status;
  String? createDate;

  String? cropStage;
  String? dateOfPlantation;
  String? plantingDistance;
  int? noOfPlantsPerAcre;
  String? canopyLevel;
  String? averagePlantHeight;
  String? averagePlantDiameter;
  int? noOfFruitsPerPlant;
  String? leafColor;
  String? stressCondition;
  String? stressLevel;
  dynamic overallPlantHealth;
  dynamic fruitQuality;
  dynamic clusterName;

  Advisory(
      {this.id,
      this.ticketNo,
      this.farmerName,
      this.farmBlockName,
      this.farmBlockExtension,
      this.cropName,
      this.cropVarietyName,
      this.advisoryDate,
      this.advisoryDateLang,
      this.remarks,
      this.audioFileName,
      this.status,
      this.createDate,
      this.cropStage,
      this.dateOfPlantation,
      this.plantingDistance,
      this.noOfPlantsPerAcre,
      this.canopyLevel,
      this.averagePlantHeight,
      this.averagePlantDiameter,
      this.noOfFruitsPerPlant,
      this.leafColor,
      this.stressCondition,
      this.stressLevel,
      this.fruitQuality,
      this.overallPlantHealth,
      this.clusterName});

  Advisory.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    ticketNo = json['ticketNo'];
    farmerName = json['farmerName'];
    farmBlockName = json['farmBlockName'];
    farmBlockExtension = json['farmBlockExtension'];
    cropName = json['cropName'];
    cropVarietyName = json['cropVarietyName'];
    advisoryDate = json['advisoryDate'];
    advisoryDateLang = json['advisoryDateLang'];
    remarks = json['remarks'];
    audioFileName = json['audioFileName'];
    status = json['status'];
    createDate = json['createDate'];

    cropStage = json['cropStage'];
    dateOfPlantation = json['dateOfPlantation'];
    plantingDistance = json['plantingDistance'];
    noOfPlantsPerAcre = json['noOfPlantsPerAcre'];
    canopyLevel = json['canopyLevel'];
    averagePlantHeight = json['averagePlantHeight'];
    averagePlantDiameter = json['averagePlantDiameter'];
    noOfFruitsPerPlant = json['noOfFruitsPerPlant'];
    leafColor = json['leafColor'];
    stressCondition = json['stressCondition'];
    stressLevel = json['stressLevel'];
    fruitQuality = json['fruitQuality'];
    overallPlantHealth = json['overallPlantHealth'];
    clusterName = json['clusterName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['ticketNo'] = ticketNo;
    data['farmerName'] = farmerName;
    data['farmBlockName'] = farmBlockName;
    data['farmBlockExtension'] = farmBlockExtension;
    data['cropName'] = cropName;
    data['cropVarietyName'] = cropVarietyName;
    data['advisoryDate'] = advisoryDate;
    data['advisoryDateLang'] = advisoryDateLang;
    data['remarks'] = remarks;
    data['audioFileName'] = audioFileName;
    data['status'] = status;
    data['createDate'] = createDate;

    data['cropStage'] = cropStage;
    data['dateOfPlantation'] = dateOfPlantation;
    data['plantingDistance'] = plantingDistance;
    data['noOfPlantsPerAcre'] = noOfPlantsPerAcre;
    data['canopyLevel'] = canopyLevel;
    data['averagePlantHeight'] = averagePlantHeight;
    data['averagePlantDiameter'] = averagePlantDiameter;
    data['noOfFruitsPerPlant'] = noOfFruitsPerPlant;
    data['leafColor'] = leafColor;
    data['stressCondition'] = stressCondition;
    data['stressLevel'] = stressLevel;
    data['fruitQuality'] = fruitQuality;
    data['overallPlantHealth'] = overallPlantHealth;
    data['clusterName'] = clusterName;

    return data;
  }
}

class DiseaseModel {
  String? diseaseName;
  String? diseaseLevel;
  String? productName;
  String? dosage;
  String? filePath;

  DiseaseModel(
      {this.diseaseName,
      this.diseaseLevel,
      this.productName,
      this.dosage,
      this.filePath});

  DiseaseModel.fromJson(Map<String, dynamic> json) {
    diseaseName = json['diseaseName'];
    diseaseLevel = json['diseaseLevel'];
    productName = json['productName'];
    dosage = json['dosage'];
    filePath = json['filePath'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['diseaseName'] = diseaseName;
    data['diseaseLevel'] = diseaseLevel;
    data['productName'] = productName;
    data['dosage'] = dosage;
    data['filePath'] = filePath;

    return data;
  }
}

class PestModel {
  String? pestName;
  String? pestLevel;
  String? productName;
  String? dosage;
  String? filePath;
  PestModel(
      {this.pestName,
      this.pestLevel,
      this.productName,
      this.dosage,
      this.filePath});
  PestModel.fromJson(Map<String, dynamic> json) {
    pestName = json['pestName'];
    pestLevel = json['pestLevel'];
    productName = json['productName'];
    dosage = json['dosage'];
    filePath = json['filePath'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['pestName'] = pestName;
    data['pestLevel'] = pestLevel;
    data['productName'] = productName;
    data['dosage'] = dosage;
    data['filePath'] = filePath;

    return data;
  }
}

class Photo {
  String? photoFileName;

  Photo({this.photoFileName});

  Photo.fromJson(Map<String, dynamic> json) {
    photoFileName = json['photoFileName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['photoFileName'] = photoFileName;
    return data;
  }
}

class Response {
  int? id;
  String? responseDate;
  String? responseDateLang;
  String? response;
  String? responseType;
  String? audioFileName;
  List<ResponsePhotos>? responsePhotos;

  Response(
      {this.id,
      this.responseDate,
      this.responseDateLang,
      this.response,
      this.responseType,
      this.audioFileName,
      this.responsePhotos});

  Response.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    responseDate = json['responseDate'];
    responseDateLang = json['responseDateLang'];
    response = json['response'];
    responseType = json['responseType'];
    audioFileName = json['audioFileName'];
    if (json['responsePhotos'] != null) {
      responsePhotos = <ResponsePhotos>[];
      json['responsePhotos'].forEach((v) {
        responsePhotos!.add(ResponsePhotos.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['responseDate'] = responseDate;
    data['responseDateLang'] = responseDateLang;
    data['response'] = response;
    data['responseType'] = responseType;
    data['audioFileName'] = audioFileName;
    if (responsePhotos != null) {
      data['responsePhotos'] = responsePhotos!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ResponsePhotos {
  String? photoFileName;

  ResponsePhotos({this.photoFileName});

  ResponsePhotos.fromJson(Map<String, dynamic> json) {
    photoFileName = json['photoFileName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['photoFileName'] = photoFileName;
    return data;
  }
}

class NutrientDeficiency {
  String? nutrientName;
  String? nutrientLevel;

  NutrientDeficiency({this.nutrientName, this.nutrientLevel});

  NutrientDeficiency.fromJson(Map<String, dynamic> json) {
    nutrientName = json['nutrientName'];
    nutrientLevel = json['nutrientLevel'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['nutrientName'] = nutrientName;
    data['nutrientLevel'] = nutrientLevel;
    return data;
  }
}

class PhysiologicalDisorder {
  String? disorderName;
  String? disorderLevel;

  PhysiologicalDisorder({this.disorderName, this.disorderLevel});

  PhysiologicalDisorder.fromJson(Map<String, dynamic> json) {
    disorderName = json['disorderName'];
    disorderLevel = json['disorderLevel'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['disorderName'] = disorderName;
    data['disorderLevel'] = disorderLevel;
    return data;
  }
}
