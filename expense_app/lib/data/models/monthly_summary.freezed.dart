// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'monthly_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$MonthlySummary {
  int get yearMonth => throw _privateConstructorUsedError;
  double get totalSpent => throw _privateConstructorUsedError;
  double get budgetLimit => throw _privateConstructorUsedError;
  Map<String, double> get spentByCategory => throw _privateConstructorUsedError;
  List<Expense> get recentExpenses => throw _privateConstructorUsedError;

  /// Create a copy of MonthlySummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MonthlySummaryCopyWith<MonthlySummary> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MonthlySummaryCopyWith<$Res> {
  factory $MonthlySummaryCopyWith(
          MonthlySummary value, $Res Function(MonthlySummary) then) =
      _$MonthlySummaryCopyWithImpl<$Res, MonthlySummary>;
  @useResult
  $Res call(
      {int yearMonth,
      double totalSpent,
      double budgetLimit,
      Map<String, double> spentByCategory,
      List<Expense> recentExpenses});
}

/// @nodoc
class _$MonthlySummaryCopyWithImpl<$Res, $Val extends MonthlySummary>
    implements $MonthlySummaryCopyWith<$Res> {
  _$MonthlySummaryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MonthlySummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? yearMonth = null,
    Object? totalSpent = null,
    Object? budgetLimit = null,
    Object? spentByCategory = null,
    Object? recentExpenses = null,
  }) {
    return _then(_value.copyWith(
      yearMonth: null == yearMonth
          ? _value.yearMonth
          : yearMonth // ignore: cast_nullable_to_non_nullable
              as int,
      totalSpent: null == totalSpent
          ? _value.totalSpent
          : totalSpent // ignore: cast_nullable_to_non_nullable
              as double,
      budgetLimit: null == budgetLimit
          ? _value.budgetLimit
          : budgetLimit // ignore: cast_nullable_to_non_nullable
              as double,
      spentByCategory: null == spentByCategory
          ? _value.spentByCategory
          : spentByCategory // ignore: cast_nullable_to_non_nullable
              as Map<String, double>,
      recentExpenses: null == recentExpenses
          ? _value.recentExpenses
          : recentExpenses // ignore: cast_nullable_to_non_nullable
              as List<Expense>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$MonthlySummaryImplCopyWith<$Res>
    implements $MonthlySummaryCopyWith<$Res> {
  factory _$$MonthlySummaryImplCopyWith(_$MonthlySummaryImpl value,
          $Res Function(_$MonthlySummaryImpl) then) =
      __$$MonthlySummaryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int yearMonth,
      double totalSpent,
      double budgetLimit,
      Map<String, double> spentByCategory,
      List<Expense> recentExpenses});
}

/// @nodoc
class __$$MonthlySummaryImplCopyWithImpl<$Res>
    extends _$MonthlySummaryCopyWithImpl<$Res, _$MonthlySummaryImpl>
    implements _$$MonthlySummaryImplCopyWith<$Res> {
  __$$MonthlySummaryImplCopyWithImpl(
      _$MonthlySummaryImpl _value, $Res Function(_$MonthlySummaryImpl) _then)
      : super(_value, _then);

  /// Create a copy of MonthlySummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? yearMonth = null,
    Object? totalSpent = null,
    Object? budgetLimit = null,
    Object? spentByCategory = null,
    Object? recentExpenses = null,
  }) {
    return _then(_$MonthlySummaryImpl(
      yearMonth: null == yearMonth
          ? _value.yearMonth
          : yearMonth // ignore: cast_nullable_to_non_nullable
              as int,
      totalSpent: null == totalSpent
          ? _value.totalSpent
          : totalSpent // ignore: cast_nullable_to_non_nullable
              as double,
      budgetLimit: null == budgetLimit
          ? _value.budgetLimit
          : budgetLimit // ignore: cast_nullable_to_non_nullable
              as double,
      spentByCategory: null == spentByCategory
          ? _value._spentByCategory
          : spentByCategory // ignore: cast_nullable_to_non_nullable
              as Map<String, double>,
      recentExpenses: null == recentExpenses
          ? _value._recentExpenses
          : recentExpenses // ignore: cast_nullable_to_non_nullable
              as List<Expense>,
    ));
  }
}

/// @nodoc

class _$MonthlySummaryImpl extends _MonthlySummary {
  const _$MonthlySummaryImpl(
      {required this.yearMonth,
      required this.totalSpent,
      required this.budgetLimit,
      required final Map<String, double> spentByCategory,
      required final List<Expense> recentExpenses})
      : _spentByCategory = spentByCategory,
        _recentExpenses = recentExpenses,
        super._();

  @override
  final int yearMonth;
  @override
  final double totalSpent;
  @override
  final double budgetLimit;
  final Map<String, double> _spentByCategory;
  @override
  Map<String, double> get spentByCategory {
    if (_spentByCategory is EqualUnmodifiableMapView) return _spentByCategory;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_spentByCategory);
  }

  final List<Expense> _recentExpenses;
  @override
  List<Expense> get recentExpenses {
    if (_recentExpenses is EqualUnmodifiableListView) return _recentExpenses;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_recentExpenses);
  }

  @override
  String toString() {
    return 'MonthlySummary(yearMonth: $yearMonth, totalSpent: $totalSpent, budgetLimit: $budgetLimit, spentByCategory: $spentByCategory, recentExpenses: $recentExpenses)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MonthlySummaryImpl &&
            (identical(other.yearMonth, yearMonth) ||
                other.yearMonth == yearMonth) &&
            (identical(other.totalSpent, totalSpent) ||
                other.totalSpent == totalSpent) &&
            (identical(other.budgetLimit, budgetLimit) ||
                other.budgetLimit == budgetLimit) &&
            const DeepCollectionEquality()
                .equals(other._spentByCategory, _spentByCategory) &&
            const DeepCollectionEquality()
                .equals(other._recentExpenses, _recentExpenses));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      yearMonth,
      totalSpent,
      budgetLimit,
      const DeepCollectionEquality().hash(_spentByCategory),
      const DeepCollectionEquality().hash(_recentExpenses));

  /// Create a copy of MonthlySummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MonthlySummaryImplCopyWith<_$MonthlySummaryImpl> get copyWith =>
      __$$MonthlySummaryImplCopyWithImpl<_$MonthlySummaryImpl>(
          this, _$identity);
}

abstract class _MonthlySummary extends MonthlySummary {
  const factory _MonthlySummary(
      {required final int yearMonth,
      required final double totalSpent,
      required final double budgetLimit,
      required final Map<String, double> spentByCategory,
      required final List<Expense> recentExpenses}) = _$MonthlySummaryImpl;
  const _MonthlySummary._() : super._();

  @override
  int get yearMonth;
  @override
  double get totalSpent;
  @override
  double get budgetLimit;
  @override
  Map<String, double> get spentByCategory;
  @override
  List<Expense> get recentExpenses;

  /// Create a copy of MonthlySummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MonthlySummaryImplCopyWith<_$MonthlySummaryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
