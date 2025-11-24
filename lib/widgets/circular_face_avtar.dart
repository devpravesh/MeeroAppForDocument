// import 'package:flutter/material.dart';

// class CircularFaceAvatar extends StatelessWidget {
//   final String? imageUrl;
//   final double size;
//   final double cropHeight;

//   const CircularFaceAvatar({
//     super.key,
//     required this.imageUrl,
//     this.size = 80,
//     this.cropHeight = 160, // controls how much vertical area is shown
//   });

//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       width: size,
//       height: size,
//       child: ClipOval(
//         child: OverflowBox(
//           maxHeight: double.infinity,
//           alignment: Alignment.topCenter,
//           child: Image.network(
//             imageUrl ?? '',
//             width: size,
//             height: cropHeight,
//             fit: BoxFit.cover,
//             errorBuilder: (context, error, stackTrace) {
//               return _placeholder();
//             },
//             loadingBuilder: (context, child, loadingProgress) {
//               if (loadingProgress == null) return child;
//               return Center(child: CircularProgressIndicator(strokeWidth: 2));
//             },
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _placeholder() {
//     return CircleAvatar(
//       radius: size / 2,
//       backgroundColor: Colors.grey[200],
//       child: Icon(Icons.person, size: size / 2),
//     );
//   }
// }


import 'package:flutter/material.dart';

class FaceCropAvatar extends StatelessWidget {
  final String imageUrl;
  final double diameter;

  const FaceCropAvatar({
    super.key,
    required this.imageUrl,
    this.diameter = 80,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: diameter,
      height: diameter,
      child: ClipOval(
        child: OverflowBox(
          // maxHeight: double.infinity,
          alignment: Alignment.topCenter,
          child: Image.network(
            imageUrl,
            width: diameter,
            height: diameter * 2.2, // Adjust multiplier for zooming
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => CircleAvatar(
              radius: diameter / 2,
              backgroundColor: Colors.grey[300],
              child: Icon(Icons.person, size: diameter * 0.6),
            ),
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
