import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mousa_store/features/profile/domain/usecases/get_contact_info_use_case.dart';
import 'package:mousa_store/features/profile/presentation/bloc/contact_event.dart';
import 'package:mousa_store/features/profile/presentation/bloc/contact_state.dart';

final class ContactBloc extends Bloc<ContactEvent, ContactState> {
  ContactBloc({required GetContactInfoUseCase getContactInfoUseCase})
    : _getContactInfoUseCase = getContactInfoUseCase,
      super(const ContactInitial()) {
    on<ContactFetchRequested>(_onContactFetchRequested);
  }

  final GetContactInfoUseCase _getContactInfoUseCase;
  CancelToken? _cancelToken;

  Future<void> _onContactFetchRequested(
    ContactFetchRequested event,
    Emitter<ContactState> emit,
  ) async {
    _cancelToken?.cancel('Cancelled by a newer contact request');
    final cancelToken = CancelToken();
    _cancelToken = cancelToken;

    emit(const ContactLoading());
    final result = await _getContactInfoUseCase(cancelToken: cancelToken);
    if (cancelToken.isCancelled || isClosed) return;

    result.fold(
      (failure) => emit(ContactError(failure.errorMessage)),
      (contact) => emit(ContactLoaded(contact)),
    );
  }

  // Compatibility helper
  Future<void> getContactInfo() async {
    add(const ContactFetchRequested());
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('ContactBloc closed');
    return super.close();
  }
}
