// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_nutrition_summary_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetDailyNutritionSummaryModelCollection on Isar {
  IsarCollection<DailyNutritionSummaryModel> get dailyNutritionSummaryModels =>
      this.collection();
}

const DailyNutritionSummaryModelSchema = CollectionSchema(
  name: r'DailyNutritionSummaryModel',
  id: 1852446407595844930,
  properties: {
    r'calories': PropertySchema(
      id: 0,
      name: r'calories',
      type: IsarType.long,
    ),
    r'carbsG': PropertySchema(
      id: 1,
      name: r'carbsG',
      type: IsarType.double,
    ),
    r'dateIso': PropertySchema(
      id: 2,
      name: r'dateIso',
      type: IsarType.string,
    ),
    r'fatG': PropertySchema(
      id: 3,
      name: r'fatG',
      type: IsarType.double,
    ),
    r'itemCount': PropertySchema(
      id: 4,
      name: r'itemCount',
      type: IsarType.long,
    ),
    r'mealCount': PropertySchema(
      id: 5,
      name: r'mealCount',
      type: IsarType.long,
    ),
    r'proteinG': PropertySchema(
      id: 6,
      name: r'proteinG',
      type: IsarType.double,
    ),
    r'updatedAt': PropertySchema(
      id: 7,
      name: r'updatedAt',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _dailyNutritionSummaryModelEstimateSize,
  serialize: _dailyNutritionSummaryModelSerialize,
  deserialize: _dailyNutritionSummaryModelDeserialize,
  deserializeProp: _dailyNutritionSummaryModelDeserializeProp,
  idName: r'id',
  indexes: {
    r'dateIso': IndexSchema(
      id: 3899260565642478538,
      name: r'dateIso',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'dateIso',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _dailyNutritionSummaryModelGetId,
  getLinks: _dailyNutritionSummaryModelGetLinks,
  attach: _dailyNutritionSummaryModelAttach,
  version: '3.1.0+1',
);

int _dailyNutritionSummaryModelEstimateSize(
  DailyNutritionSummaryModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.dateIso.length * 3;
  return bytesCount;
}

void _dailyNutritionSummaryModelSerialize(
  DailyNutritionSummaryModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.calories);
  writer.writeDouble(offsets[1], object.carbsG);
  writer.writeString(offsets[2], object.dateIso);
  writer.writeDouble(offsets[3], object.fatG);
  writer.writeLong(offsets[4], object.itemCount);
  writer.writeLong(offsets[5], object.mealCount);
  writer.writeDouble(offsets[6], object.proteinG);
  writer.writeDateTime(offsets[7], object.updatedAt);
}

DailyNutritionSummaryModel _dailyNutritionSummaryModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = DailyNutritionSummaryModel(
    calories: reader.readLongOrNull(offsets[0]) ?? 0,
    carbsG: reader.readDoubleOrNull(offsets[1]) ?? 0,
    dateIso: reader.readString(offsets[2]),
    fatG: reader.readDoubleOrNull(offsets[3]) ?? 0,
    id: id,
    itemCount: reader.readLongOrNull(offsets[4]) ?? 0,
    mealCount: reader.readLongOrNull(offsets[5]) ?? 0,
    proteinG: reader.readDoubleOrNull(offsets[6]) ?? 0,
    updatedAt: reader.readDateTime(offsets[7]),
  );
  return object;
}

P _dailyNutritionSummaryModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 1:
      return (reader.readDoubleOrNull(offset) ?? 0) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readDoubleOrNull(offset) ?? 0) as P;
    case 4:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 5:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 6:
      return (reader.readDoubleOrNull(offset) ?? 0) as P;
    case 7:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _dailyNutritionSummaryModelGetId(DailyNutritionSummaryModel object) {
  return object.id ?? Isar.autoIncrement;
}

List<IsarLinkBase<dynamic>> _dailyNutritionSummaryModelGetLinks(
    DailyNutritionSummaryModel object) {
  return [];
}

void _dailyNutritionSummaryModelAttach(
    IsarCollection<dynamic> col, Id id, DailyNutritionSummaryModel object) {
  object.id = id;
}

extension DailyNutritionSummaryModelByIndex
    on IsarCollection<DailyNutritionSummaryModel> {
  Future<DailyNutritionSummaryModel?> getByDateIso(String dateIso) {
    return getByIndex(r'dateIso', [dateIso]);
  }

  DailyNutritionSummaryModel? getByDateIsoSync(String dateIso) {
    return getByIndexSync(r'dateIso', [dateIso]);
  }

  Future<bool> deleteByDateIso(String dateIso) {
    return deleteByIndex(r'dateIso', [dateIso]);
  }

  bool deleteByDateIsoSync(String dateIso) {
    return deleteByIndexSync(r'dateIso', [dateIso]);
  }

  Future<List<DailyNutritionSummaryModel?>> getAllByDateIso(
      List<String> dateIsoValues) {
    final values = dateIsoValues.map((e) => [e]).toList();
    return getAllByIndex(r'dateIso', values);
  }

  List<DailyNutritionSummaryModel?> getAllByDateIsoSync(
      List<String> dateIsoValues) {
    final values = dateIsoValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'dateIso', values);
  }

  Future<int> deleteAllByDateIso(List<String> dateIsoValues) {
    final values = dateIsoValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'dateIso', values);
  }

  int deleteAllByDateIsoSync(List<String> dateIsoValues) {
    final values = dateIsoValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'dateIso', values);
  }

  Future<Id> putByDateIso(DailyNutritionSummaryModel object) {
    return putByIndex(r'dateIso', object);
  }

  Id putByDateIsoSync(DailyNutritionSummaryModel object,
      {bool saveLinks = true}) {
    return putByIndexSync(r'dateIso', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByDateIso(List<DailyNutritionSummaryModel> objects) {
    return putAllByIndex(r'dateIso', objects);
  }

  List<Id> putAllByDateIsoSync(List<DailyNutritionSummaryModel> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'dateIso', objects, saveLinks: saveLinks);
  }
}

extension DailyNutritionSummaryModelQueryWhereSort on QueryBuilder<
    DailyNutritionSummaryModel, DailyNutritionSummaryModel, QWhere> {
  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension DailyNutritionSummaryModelQueryWhere on QueryBuilder<
    DailyNutritionSummaryModel, DailyNutritionSummaryModel, QWhereClause> {
  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterWhereClause> idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterWhereClause> idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterWhereClause> idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterWhereClause> dateIsoEqualTo(String dateIso) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'dateIso',
        value: [dateIso],
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterWhereClause> dateIsoNotEqualTo(String dateIso) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'dateIso',
              lower: [],
              upper: [dateIso],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'dateIso',
              lower: [dateIso],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'dateIso',
              lower: [dateIso],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'dateIso',
              lower: [],
              upper: [dateIso],
              includeUpper: false,
            ));
      }
    });
  }
}

extension DailyNutritionSummaryModelQueryFilter on QueryBuilder<
    DailyNutritionSummaryModel, DailyNutritionSummaryModel, QFilterCondition> {
  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> caloriesEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'calories',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> caloriesGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'calories',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> caloriesLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'calories',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> caloriesBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'calories',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> carbsGEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'carbsG',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> carbsGGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'carbsG',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> carbsGLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'carbsG',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> carbsGBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'carbsG',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> dateIsoEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'dateIso',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> dateIsoGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'dateIso',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> dateIsoLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'dateIso',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> dateIsoBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'dateIso',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> dateIsoStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'dateIso',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> dateIsoEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'dateIso',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
          QAfterFilterCondition>
      dateIsoContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'dateIso',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
          QAfterFilterCondition>
      dateIsoMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'dateIso',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> dateIsoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'dateIso',
        value: '',
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> dateIsoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'dateIso',
        value: '',
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> fatGEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fatG',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> fatGGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'fatG',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> fatGLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'fatG',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> fatGBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'fatG',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> idIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'id',
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> idIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'id',
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> idEqualTo(Id? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> idGreaterThan(
    Id? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> idLessThan(
    Id? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> idBetween(
    Id? lower,
    Id? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> itemCountEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'itemCount',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> itemCountGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'itemCount',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> itemCountLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'itemCount',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> itemCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'itemCount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> mealCountEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'mealCount',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> mealCountGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'mealCount',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> mealCountLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'mealCount',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> mealCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'mealCount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> proteinGEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'proteinG',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> proteinGGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'proteinG',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> proteinGLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'proteinG',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> proteinGBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'proteinG',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> updatedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> updatedAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> updatedAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterFilterCondition> updatedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'updatedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension DailyNutritionSummaryModelQueryObject on QueryBuilder<
    DailyNutritionSummaryModel, DailyNutritionSummaryModel, QFilterCondition> {}

extension DailyNutritionSummaryModelQueryLinks on QueryBuilder<
    DailyNutritionSummaryModel, DailyNutritionSummaryModel, QFilterCondition> {}

extension DailyNutritionSummaryModelQuerySortBy on QueryBuilder<
    DailyNutritionSummaryModel, DailyNutritionSummaryModel, QSortBy> {
  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> sortByCalories() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'calories', Sort.asc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> sortByCaloriesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'calories', Sort.desc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> sortByCarbsG() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'carbsG', Sort.asc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> sortByCarbsGDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'carbsG', Sort.desc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> sortByDateIso() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateIso', Sort.asc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> sortByDateIsoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateIso', Sort.desc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> sortByFatG() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fatG', Sort.asc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> sortByFatGDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fatG', Sort.desc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> sortByItemCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'itemCount', Sort.asc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> sortByItemCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'itemCount', Sort.desc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> sortByMealCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mealCount', Sort.asc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> sortByMealCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mealCount', Sort.desc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> sortByProteinG() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'proteinG', Sort.asc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> sortByProteinGDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'proteinG', Sort.desc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> sortByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> sortByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }
}

extension DailyNutritionSummaryModelQuerySortThenBy on QueryBuilder<
    DailyNutritionSummaryModel, DailyNutritionSummaryModel, QSortThenBy> {
  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> thenByCalories() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'calories', Sort.asc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> thenByCaloriesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'calories', Sort.desc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> thenByCarbsG() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'carbsG', Sort.asc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> thenByCarbsGDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'carbsG', Sort.desc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> thenByDateIso() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateIso', Sort.asc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> thenByDateIsoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateIso', Sort.desc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> thenByFatG() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fatG', Sort.asc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> thenByFatGDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fatG', Sort.desc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> thenByItemCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'itemCount', Sort.asc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> thenByItemCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'itemCount', Sort.desc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> thenByMealCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mealCount', Sort.asc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> thenByMealCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mealCount', Sort.desc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> thenByProteinG() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'proteinG', Sort.asc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> thenByProteinGDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'proteinG', Sort.desc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> thenByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QAfterSortBy> thenByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }
}

extension DailyNutritionSummaryModelQueryWhereDistinct on QueryBuilder<
    DailyNutritionSummaryModel, DailyNutritionSummaryModel, QDistinct> {
  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QDistinct> distinctByCalories() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'calories');
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QDistinct> distinctByCarbsG() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'carbsG');
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QDistinct> distinctByDateIso({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dateIso', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QDistinct> distinctByFatG() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fatG');
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QDistinct> distinctByItemCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'itemCount');
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QDistinct> distinctByMealCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'mealCount');
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QDistinct> distinctByProteinG() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'proteinG');
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DailyNutritionSummaryModel,
      QDistinct> distinctByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedAt');
    });
  }
}

extension DailyNutritionSummaryModelQueryProperty on QueryBuilder<
    DailyNutritionSummaryModel, DailyNutritionSummaryModel, QQueryProperty> {
  QueryBuilder<DailyNutritionSummaryModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, int, QQueryOperations>
      caloriesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'calories');
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, double, QQueryOperations>
      carbsGProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'carbsG');
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, String, QQueryOperations>
      dateIsoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dateIso');
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, double, QQueryOperations>
      fatGProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fatG');
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, int, QQueryOperations>
      itemCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'itemCount');
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, int, QQueryOperations>
      mealCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'mealCount');
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, double, QQueryOperations>
      proteinGProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'proteinG');
    });
  }

  QueryBuilder<DailyNutritionSummaryModel, DateTime, QQueryOperations>
      updatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedAt');
    });
  }
}
