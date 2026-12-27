import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mousa_store/core/enums/request_status.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/policies/data/models/policy_page_model.dart';
import 'package:mousa_store/features/policies/domain/usecases/get_policy_page_use_case.dart';
import 'package:mousa_store/features/policies/presentation/bloc/policy_cubit.dart';

class MockGetPolicyPageUseCase extends Mock implements GetPolicyPageUseCase {}

void main() {
  late MockGetPolicyPageUseCase mockUseCase;

  setUp(() {
    mockUseCase = MockGetPolicyPageUseCase();
  });

  group('PolicyCubit Tests', () {
    blocTest<PolicyCubit, PolicyState>(
      'loadPage emits [loading, success] on valid slug',
      build: () {
        when(
          () => mockUseCase(
            'privacy-policy',
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer(
          (_) async => const Right(
            PolicyPageModel(
              slug: 'privacy-policy',
              title: 'Privacy Policy',
              subtitle: 'Your data matters',
              sections: [
                PolicySectionModel(
                  heading: 'Collection',
                  body: 'Details',
                  points: ['Point 1'],
                ),
              ],
            ),
          ),
        );
        return PolicyCubit(getPolicyPageUseCase: mockUseCase);
      },
      act: (cubit) => cubit.loadPage('privacy-policy'),
      expect: () => [
        predicate<PolicyState>((s) => s.status == RequestStatus.loading),
        predicate<PolicyState>(
          (s) =>
              s.status == RequestStatus.success &&
              s.page?.slug == 'privacy-policy' &&
              s.page?.sections.length == 1,
        ),
      ],
    );

    blocTest<PolicyCubit, PolicyState>(
      'loadPage emits [loading, failure with isNotFound] on 404',
      build: () {
        when(
          () => mockUseCase(
            'unknown-slug',
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer(
          (_) async => const Left(Failure.server('Not found', 404)),
        );
        return PolicyCubit(getPolicyPageUseCase: mockUseCase);
      },
      act: (cubit) => cubit.loadPage('unknown-slug'),
      expect: () => [
        predicate<PolicyState>((s) => s.status == RequestStatus.loading),
        predicate<PolicyState>(
          (s) => s.status == RequestStatus.failure && s.isNotFound,
        ),
      ],
    );
  });
}
