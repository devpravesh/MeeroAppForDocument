
class FarmerModel {
  int? farmerId;
  String? salutation;
  String? firstName;
  String? middleName;
  String? lastName;
  String? aadharNo;

  String? fatherSalutation;
  String? fatherFirstName;
  String? fatherMiddleName;
  String? fatherLastName;
  String? mobile;
  String? alternateMobile;
  String? emailId;
  DateTime? birthDate;
  String? gender;
  String? street1;
  String? street2;
  int? countryId;
  String? countryName;
  int? stateId;
  String? stateName;
  int? cityId;
  String? cityName;
  int? pincodeId;
  String? pincodeName;
  String? districtName;
  String? blockName;
  String? panchayatName;
  String? villageName;
  dynamic giNo;
  int? educationLevelId;
  String? educationLevelName;
  int? farmerTypeId;
  String? farmerTypeName;
  String? totalAcreage;
  dynamic educationLevel;
  String? marraigeDate;
  String? marraigeDateLang;
  DateTime? createDate;
  String? filePath;
  int? isManagementUser;
  String? brandingFilePath;

  FarmerModel({
    this.farmerId,
    this.salutation,
    this.firstName,
    this.middleName,
    this.lastName,
    this.aadharNo,
    this.fatherSalutation,
    this.fatherFirstName,
    this.fatherMiddleName,
    this.fatherLastName,
    this.mobile,
    this.alternateMobile,
    this.emailId,
    this.birthDate,
    this.gender,
    this.street1,
    this.street2,
    this.countryId,
    this.countryName,
    this.stateId,
    this.stateName,
    this.cityId,
    this.cityName,
    this.pincodeId,
    this.pincodeName,
    this.districtName,
    this.blockName,
    this.panchayatName,
    this.villageName,
    this.giNo,
    this.educationLevelId,
    this.educationLevelName,
    this.farmerTypeId,
    this.farmerTypeName,
    this.totalAcreage,
    this.educationLevel,
    this.marraigeDate,
    this.marraigeDateLang,
    this.createDate,
    this.filePath,
    this.isManagementUser,
    this.brandingFilePath,
  });

  factory FarmerModel.fromJson(Map<String, dynamic> json) => FarmerModel(
        farmerId: json["farmerId"],
        salutation: json["salutation"],
        firstName: json["firstName"],
        middleName: json["middleName"],
        lastName: json["lastName"],
        aadharNo: json["aadharNo"],
        fatherSalutation: json["fatherSalutation"],
        fatherFirstName: json["fatherFirstName"],
        fatherMiddleName: json["fatherMiddleName"],
        fatherLastName: json["fatherLastName"],
        mobile: json["mobile"],
        alternateMobile: json["alternateMobile"],
        emailId: json["emailId"],
        birthDate: json["birthDate"] == null
            ? null
            : DateTime.parse(json["birthDate"]),
        gender: json["gender"],
        street1: json["street1"],
        street2: json["street2"],
        countryId: json["countryId"],
        countryName: json["countryName"],
        stateId: json["stateId"],
        stateName: json["stateName"],
        cityId: json["cityId"],
        cityName: json["cityName"],
        pincodeId: json["pincodeId"],
        pincodeName: json["pincodeName"],
        districtName: json["districtName"],
        blockName: json["blockName"],
        panchayatName: json["panchayatName"],
        villageName: json["villageName"],
        giNo: json["giNo"],
        educationLevelId: json["educationLevelId"],
        educationLevelName: json["educationLevelName"],
        farmerTypeId: json["farmerTypeId"],
        farmerTypeName: json["farmerTypeName"],
        totalAcreage: json["totalAcreage"],
        educationLevel: json["educationLevel"],
        marraigeDate: json["marraigeDate"],
        marraigeDateLang: json["marraigeDateLang"],
        createDate: json["createDate"] == null
            ? null
            : DateTime.parse(json["createDate"]),
        filePath: json["filePath"],
        isManagementUser: json["isManagementUser"],
        brandingFilePath: json["brandingFilePath"],
      );

  Map<String, dynamic> toJson() => {
        "farmerId": farmerId,
        "salutation": salutation,
        "firstName": firstName,
        "middleName": middleName,
        "lastName": lastName,
        "aadharNo": aadharNo,
        "fatherSalutation": fatherSalutation,
        "fatherFirstName": fatherFirstName,
        "fatherMiddleName": fatherMiddleName,
        "fatherLastName": fatherLastName,
        "mobile": mobile,
        "alternateMobile": alternateMobile,
        "emailId": emailId,
        "birthDate":
            "${birthDate!.year.toString().padLeft(4, '0')}-${birthDate!.month.toString().padLeft(2, '0')}-${birthDate!.day.toString().padLeft(2, '0')}",
        "gender": gender,
        "street1": street1,
        "street2": street2,
        "countryId": countryId,
        "countryName": countryName,
        "stateId": stateId,
        "stateName": stateName,
        "cityId": cityId,
        "cityName": cityName,
        "pincodeId": pincodeId,
        "pincodeName": pincodeName,
        "districtName": districtName,
        "blockName": blockName,
        "panchayatName": panchayatName,
        "villageName": villageName,
        "giNo": giNo,
        "educationLevelId": educationLevelId,
        "educationLevelName": educationLevelName,
        "farmerTypeId": farmerTypeId,
        "farmerTypeName": farmerTypeName,
        "totalAcreage": totalAcreage,
        "educationLevel": educationLevel,
        "marraigeDate": marraigeDate,
        "marraigeDateLang": marraigeDateLang,
        "createDate":
            "${createDate!.year.toString().padLeft(4, '0')}-${createDate!.month.toString().padLeft(2, '0')}-${createDate!.day.toString().padLeft(2, '0')}",
        "filePath": filePath,
        "isManagementUser": isManagementUser,
        "brandingFilePath": brandingFilePath,
      };
}