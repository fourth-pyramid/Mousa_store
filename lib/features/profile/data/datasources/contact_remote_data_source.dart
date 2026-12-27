import 'package:dio/dio.dart';
import 'package:mousa_store/core/service/dio_helper.dart';
import 'package:mousa_store/features/profile/data/models/contact_model.dart';

abstract interface class ContactRemoteDataSource {
  Future<ContactModel> getContactInfo({CancelToken? cancelToken});
}

final class ContactRemoteDataSourceImpl implements ContactRemoteDataSource {
  const ContactRemoteDataSourceImpl();

  @override
  Future<ContactModel> getContactInfo({CancelToken? cancelToken}) async {
    final response = await DioHelper.getData(
      url: 'contacts',
      cancelToken: cancelToken,
    );
    final responseData = response.data is Map<String, dynamic>
        ? response.data as Map<String, dynamic>
        : (response.data is Map
              ? Map<String, dynamic>.from(response.data as Map)
              : <String, dynamic>{});

    if (responseData['success'] == true) {
      final data = responseData['data'];
      if (data is List && data.isNotEmpty) {
        final firstItem = data.first is Map
            ? Map<String, dynamic>.from(data.first as Map)
            : <String, dynamic>{};
        return ContactModel.fromJson(firstItem);
      }
      throw Exception('No contact information found');
    }
    throw Exception((responseData['message'] ?? 'Unknown error').toString());
  }
}
