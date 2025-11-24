// // ignore_for_file: must_be_immutable
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../utils/Widget/tooltipwidget.dart';
import '../../utils/constants.dart';

class FormDateField extends StatelessWidget {
  FormDateField({
    super.key,
    this.label = "Date",
    this.isRequired = true,
    this.labelBold = false,
    this.widthOfField,
    this.contentPadding = const EdgeInsets.all(10),
    this.trailingIcon = const Icon(Icons.calendar_month),
    required TextEditingController dateController,
    required this.formatedDate,
  }) : _date_controller = dateController;

  final TextEditingController _date_controller;
  final String label;
  final EdgeInsetsGeometry contentPadding;
  final double? widthOfField;
  final void Function(String) formatedDate;

  /// isRequired is the Bydefault true
  bool isRequired;

  bool labelBold;
  final Icon trailingIcon;
  final now = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Row(
          children: [
            Text(
              "$label ",
              style: TextStyle(
                fontWeight: labelBold ? FontWeight.bold : formlabelfontweight,
              ),
            ),
            const SizedBox(
              width: 5,
            ),
            isRequired ? redstar : const SizedBox()
          ],
        ),
        const Spacer(),
        SizedBox(
          width: widthOfField,
          child: TextFormField(
            controller: _date_controller,
            validator: (value) {
              if (!isRequired) {
                return null;
              } else if (value!.isEmpty) {
                return Get.locale!.languageCode == "en"
                    ? "${'Please select'.tr} $label"
                    : "${'Please'.tr} $label ${'Select'.tr}";
                // "${'Please select'.tr} $label";
              } else {
                return null;
              }
            },
            // onSaved: (newValue) {
            //   print(_date_controller.text);
            //   formatedDate(DateFormat('yyyy-MM-dd')
            //       .format(DateTime.parse(_date_controller.text)));
            // },
            readOnly: true,
            onTap: () async {
              DateTime? pickedDate = await showDatePicker(
                  context: context,
                  initialDate: now,
                  firstDate: DateTime(1940),
                  lastDate: DateTime.now());

              if (pickedDate != null) {
                String formattedDate =
                    DateFormat('dd-MMM-yyyy').format(pickedDate);
                String formattedDateforApi =
                    DateFormat('yyyy-MM-dd').format(pickedDate);
                _date_controller.text = formattedDate;
                formatedDate(formattedDateforApi);
              }
            },
            decoration: InputDecoration(
                contentPadding: contentPadding,
                border: blueOutlineinputborder(),
                focusedBorder: blueOutlineinputborder(),
                enabledBorder: blueOutlineinputborder(),
                hintStyle: const TextStyle(fontSize: 14),
                hintText: Get.locale?.languageCode == "en"
                    ? '${'Please enter '.tr} $label'
                    : '${'Please'.tr} $label ${'Select'.tr}',
                // '${'Select'.tr} $label.',
                suffixIcon: trailingIcon),
          ),
        ),
      ],
    );
  }
}

class Formtextfield extends StatelessWidget {
  Formtextfield(
    this.label,
    this.controller, {
    this.inputType = InputType.text,
    this.isRequired = true,
    this.maxlength,
    this.minlength,
    this.labelBold = false,
    this.labelvisible = true,
    this.isReadOnly = false,
    this.isObsecure = false,
    this.showPlaceholder = false,
    this.textAlign = TextAlign.start,
    this.error,
    this.specialCharacterNotAllow = false,
    this.onChanged,
    this.errorBorder,
    this.textOnly = false,
    this.isSpecialCharAllow = true,
    this.isNumberInput,
    this.isMobileNumber = false,
    this.allowDecimal = false,
    super.key,
  });

  String label;
  bool isRequired;
  bool specialCharacterNotAllow;
  bool? isNumberInput;
  bool allowDecimal;
  bool textOnly;
  bool isSpecialCharAllow;
  bool isObsecure;
  bool labelBold;
  bool labelvisible;
  bool isMobileNumber;
  bool isReadOnly;
  InputBorder? errorBorder;
  bool showPlaceholder;
  TextAlign textAlign;
  int? maxlength;
  int? minlength;
  String? error;
  TextEditingController controller;
  final void Function(String value)? onChanged;
  InputType inputType;

  TextInputType _getKeyboardType() {
    switch (inputType) {
      case InputType.number:
        return TextInputType.numberWithOptions(decimal: allowDecimal);
      case InputType.email:
        return TextInputType.emailAddress;
      case InputType.password:
        return TextInputType.visiblePassword;
      default:
        return TextInputType.text;
    }
  }

  RegExp nameRegex = RegExp(
      r'^[\u0900-\u097F\u0A80-\u0AFFa-zA-Z\s]+$'); // Supports Hindi, Marathi, English

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          TextFormField(
            readOnly: isReadOnly,
            onChanged: onChanged,
            maxLength: maxlength,
            controller: controller,
            obscureText: isObsecure,
            keyboardType: _getKeyboardType(),
            textAlign: textAlign,
            inputFormatters: inputType == InputType.number
                ? [
                    FilteringTextInputFormatter.allow(
                      allowDecimal
                          ? RegExp(r'^\d*\.?\d*') // Allow decimals
                          : RegExp(r'^\d*'), // Only numbers
                    ),
                  ]
                : null,
            decoration: InputDecoration(
              prefixText: isMobileNumber ? "+91 " : null,
              suffixIcon: inputType == InputType.number
                  ? toolTipsForNumber
                  : isNumberInput != null
                      ? toolTipsForNumber
                      : null,
              floatingLabelBehavior: FloatingLabelBehavior.always,
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    Get.locale!.languageCode == "en"
                        ? "${'Enter'.tr} $label"
                        : "$label ${'Enter'.tr}",
                  ),
                  const SizedBox(
                    width: 5,
                  ),
                  if (isRequired) redstar
                ],
              ),
              errorText: error,
              counterText: "",
              isDense: true,
              hintStyle: const TextStyle(
                color: Colors.black,
              ),
              errorBorder: errorBorder,
              border: blueOutlineinputborder(),
              focusedBorder: blueOutlineinputborder(),
              enabledBorder: blueOutlineinputborder(),
            ),
            validator: (value) {
              if (isRequired) {
                if (value!.isEmpty) {
                  return Get.locale?.languageCode == "en"
                      ? '${'Please enter '.tr} $label'
                      : '${'Please'.tr} $label ${'Enter'.tr}';
                }

                // Check for valid mobile number
                if (isMobileNumber) {
                  if (!RegExp(r'^[6-9]\d{9}$').hasMatch(value)) {
                    return "Please enter valid mobile no.".tr;
                  }
                }

                // Special characters are not allowed
                if (specialCharacterNotAllow &&
                    RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(value)) {
                  return 'Special characters are not allowed'.tr;
                }

                // Validate text-only input (English, Hindi, Marathi)
                if (textOnly && value.isNotEmpty) {
                  // Check for invalid characters
                  if (!nameRegex.hasMatch(value.trim())) {
                    return "valid_name_error".trParams({
                      'label': label,
                    });
                  }
                  // Check for leading, trailing, or consecutive spaces
                  if (value.trim() != value ||
                      value.contains(RegExp(r'\s{2,}'))) {
                    return "valid_name_error".trParams({
                      'label': label,
                    });
                  }
                }

                // Validate email format
                if (inputType == InputType.email) {
                  if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
                          .hasMatch(value) ||
                      RegExp(r'@@').hasMatch(value)) {
                    return "Please enter valid email".tr;
                  }
                }
              } else if (value != null && value.isNotEmpty) {
                // Optional validation (non-empty field)
                if (inputType == InputType.email) {
                  if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
                          .hasMatch(value) ||
                      RegExp(r'@@').hasMatch(value)) {
                    return "Please enter valid email".tr;
                  }
                }
                if (isMobileNumber) {
                  if (!RegExp(r'^[6-9]\d{9}$').hasMatch(value)) {
                    return "Please enter valid mobile no.".tr;
                  }
                }
                if (minlength != null && value.length < minlength!) {
                  return "pleaseEnterAtLeastMinLengthCharacters".trParams({
                    'minlength': minlength.toString(),
                  });
                }
              } else {
                return null;
              }
              return null;
            },

            // validator: (value) {
            //   if (isRequired) {
            //     // Check if the field is empty
            //     if (value == null || value.trim().isEmpty) {
            //       return Get.locale?.languageCode == "en"
            //           ? '${'Please enter '.tr} $label'
            //           : '${'Please'.tr} $label ${'Enter'.tr}';
            //     }

            //     // Validate mobile number
            //     if (isMobileNumber) {
            //       if (!RegExp(r'^[6-9]\d{9}$').hasMatch(value)) {
            //         return "Please enter valid mobile no.".tr;
            //       }
            //     }

            //     // Validate special characters not allowed
            //     if (specialCharacterNotAllow) {
            //       if (RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(value)) {
            //         return 'Special characters are not allowed'.tr;
            //       }
            //     }

            //     // Validate text-only fields (Hindi, Marathi, English)
            //     // if (textOnly && value.isNotEmpty) {
            //     //   if (!nameRegex.hasMatch(value.trim())) {
            //     //     return "Please enter a valid $label without numbers or special characters."
            //     //         .tr;
            //     //   }
            //     // }
            //     if (textOnly && value.isNotEmpty) {
            //       if (!nameRegex.hasMatch(value.trim())) {
            //         return "valid_name_error".trParams({
            //           'label':
            //               label, // Dynamically replace @label with the actual label
            //         });
            //       }
            //     }

            //     // Validate email
            //     if (inputType == InputType.email) {
            //       if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
            //               .hasMatch(value) ||
            //           RegExp(r'@@').hasMatch(value)) {
            //         return "Please enter valid email".tr;
            //       }
            //     }
            //   } else if (value != null && value.isNotEmpty) {
            //     // Validate email if the field is optional but not empty
            //     if (inputType == InputType.email) {
            //       if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
            //               .hasMatch(value) ||
            //           RegExp(r'@@').hasMatch(value)) {
            //         return "Please enter valid email".tr;
            //       }
            //     }

            //     // Validate mobile number for optional fields
            //     if (isMobileNumber) {
            //       if (!RegExp(r'^[6-9]\d{9}$').hasMatch(value)) {
            //         return "Please enter valid mobile no.".tr;
            //       }
            //     }
            //   }
            //   return null;
            // },
          ),
        ],
      ),
    );
  }
}

enum InputType {
  text,
  number,
  email,
  password,
}


// class Formtextfield extends StatelessWidget {
//   Formtextfield(
//     this.label,
//     this.controller, {
//     this.inputType = InputType.text,
//     this.isRequired = true,
//     this.maxlength,
//     this.labelBold = false,
//     this.labelvisible = true,
//     this.isReadOnly = false,
//     this.isObsecure = false,
//     this.showPlaceholder = false,
//     this.textAlign = TextAlign.start,
//     this.error,
//     this.specialCharacterNotAllow = false,
//     this.onChanged,
//     this.errorBorder,
//     this.textOnly = false,
//     this.isSpecialCharAllow = true,
//     this.isNumberInput,
//     this.isMobileNumber = false,
//     this.allowDecimal = false,
//     super.key,
//   });
//   String label;

//   /// isRequired is the Bydefault true
//   bool isRequired;
//   bool specialCharacterNotAllow;
//   bool? isNumberInput;
//   bool allowDecimal;
//   bool textOnly;
//   bool isSpecialCharAllow;

//   /// Obsecure is the Bydefault false
//   bool isObsecure;
//   bool labelBold;
//   bool labelvisible;
//   bool isMobileNumber;
//   bool isReadOnly;
//   InputBorder? errorBorder;

//   /// showPlaceHolder is the Bydefault false
//   bool showPlaceholder;

//   TextAlign textAlign;
//   int? maxlength;
//   String? error;
//   TextEditingController controller;
//   final void Function(String value)? onChanged;
//   InputType inputType;
//   TextInputType _getKeyboardType() {
//     switch (inputType) {
//       case InputType.number:
//         return TextInputType.numberWithOptions(decimal: allowDecimal);
//       case InputType.email:
//         return TextInputType.emailAddress;
//       case InputType.password:
//         return TextInputType.visiblePassword;
//       default:
//         return TextInputType.text;
//     }
//   }

//   RegExp nameRegex = RegExp(r'^[a-zA-Z]+(?: [a-zA-Z]+)*$');
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 0),
//       child: Column(
//         // mainAxisAlignment: MainAxisAlignment.start,
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           TextFormField(
//             readOnly: isReadOnly,
//             onChanged: onChanged,
//             maxLength: maxlength,
//             controller: controller,
//             obscureText: isObsecure,
//             keyboardType: _getKeyboardType(),
//             textAlign: textAlign,
//             inputFormatters: inputType == InputType.number
//                 ? [
//                     FilteringTextInputFormatter.allow(
//                       allowDecimal
//                           ? RegExp(r'^\d*\.?\d*') // Allow decimals
//                           : RegExp(r'^\d*'), // Only numbers
//                     ),
//                   ]
//                 : null,
//             // inputFormatters: inputType == InputType.number
//             //     ? [
//             //         FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
//             //       ]
//             //     : isNumberInput != null
//             //         ? [
//             //             FilteringTextInputFormatter.allow(
//             //                 RegExp(r'^\d+\.?\d{0,3}')),
//             //           ]
//             //         : null,
//             decoration: InputDecoration(
//                 prefixText: isMobileNumber ? "+91 " : null,
//                 suffixIcon: inputType == InputType.number
//                     ? toolTipsForNumber
//                     : isNumberInput != null
//                         ? toolTipsForNumber
//                         : null,
//                 floatingLabelBehavior: FloatingLabelBehavior.always,
//                 label: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Text(
//                       Get.locale!.languageCode == "en"
//                           ? "${'Enter'.tr} $label"
//                           : "$label ${'Enter'.tr}",
//                     ),
//                     const SizedBox(
//                       width: 5,
//                     ),
//                     if (isRequired) redstar
//                   ],
//                 ),
//                 // labelText: Get.locale!.languageCode == "en"
//                 //     ? "${'Enter'.tr} $label"
//                 //     : "$label ${'Enter'.tr}",
//                 errorText: error,
//                 counterText: "",
//                 isDense: true,
//                 hintStyle: const TextStyle(
//                   color: Colors.black,
//                 ),
//                 // contentPadding: EdgeInsets.zero,
//                 errorBorder: errorBorder,
//                 border: blueOutlineinputborder(),
//                 focusedBorder: blueOutlineinputborder(),
//                 enabledBorder: blueOutlineinputborder()),
//             validator: (value) {
//               if (isRequired) {
//                 if (value!.isEmpty) {
//                   return Get.locale?.languageCode == "en"
//                       ? '${'Please enter '.tr} $label'
//                       : '${'Please'.tr} $label ${'Enter'.tr}';
//                 }

//                 if (isMobileNumber) {
//                   if (!RegExp(r'^[6-9]\d{9}$').hasMatch(value)) {
//                     return "Please enter valid mobile no.".tr;
//                   }
//                 }
//                 if (specialCharacterNotAllow) {
//                   if (RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(value)) {
//                     return 'Special characters are not allowed'.tr;
//                   }
//                 }

//                 if (textOnly && value.isNotEmpty) {
//                   if (!nameRegex.hasMatch(value)) {
//                     return "Please Enter Valid $label".tr;
//                   }
//                 }

//                 if (inputType == InputType.email) {
//                   if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
//                           .hasMatch(value) ||
//                       RegExp(r'@@').hasMatch(value)) {
//                     return "Please enter valid email".tr;
//                   }
//                 }
//               } else if (value != null && value.isNotEmpty) {
//                 debugPrint('I am here');
//                 if (inputType == InputType.email) {
//                   if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
//                           .hasMatch(value) ||
//                       RegExp(r'@@').hasMatch(value)) {
//                     return "Please enter valid email".tr;
//                   }
//                 }
//                 if (isMobileNumber) {
//                   if (!RegExp(r'^[6-9]\d{9}$').hasMatch(value)) {
//                     return "Please enter valid mobile no.".tr;
//                   }
//                 }
//               } else {
//                 return null;
//               }
//               return null;
//             },
//           ),
//         ],
//       ),
//     );
//   }
// }

// enum InputType {
//   text,
//   number,
//   email,
//   password,
//   // Add more input types as needed
// }