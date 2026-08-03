// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorite_food_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetFavoriteFoodModelCollection on Isar {
  IsarCollection<FavoriteFoodModel> get favoriteFoodModels => this.collection();
}

const FavoriteFoodModelSchema = CollectionSchema(
  name: r'FavoriteFoodModel',
  id: -1879019782614020139,
  properties: {
    r'calories': PropertySchema(
      id: 0,
      name: r'calories',
      type: IsarType.double,
    ),
    r'carbsG': PropertySchema(
      id: 1,
      name: r'carbsG',
      type: IsarType.double,
    ),
    r'fatG': PropertySchema(
      id: 2,
      name: r'fatG',
      type: IsarType.double,
    ),
    r'favoritedAt': PropertySchema(
      id: 3,
      name: r'favoritedAt',
      type: IsarType.dateTime,
    ),
    r'foodId': PropertySchema(
      id: 4,
      name: r'foodId',
      type: IsarType.long,
    ),
    r'name': PropertySchema(
      id: 5,
      name: r'name',
      type: IsarType.string,
    ),
    r'notes': PropertySchema(
      id: 6,
      name: r'notes',
      type: IsarType.string,
    ),
    r'proteinG': PropertySchema(
      id: 7,
      name: r'proteinG',
      type: IsarType.double,
    ),
    r'serving': PropertySchema(
      id: 8,
      name: r'serving',
      type: IsarType.string,
    ),
    r'servingGrams': PropertySchema(
      id: 9,
      name: r'servingGrams',
      type: IsarType.double,
    )
  },
  estimateSize: _favoriteFoodModelEstimateSize,
  serialize: _favoriteFoodModelSerialize,
  deserialize: _favoriteFoodModelDeserialize,
  deserializeProp: _favoriteFoodModelDeserializeProp,
  idName: r'id',
  indexes: {
    r'foodId': IndexSchema(
      id: 6823679418906861405,
      name: r'foodId',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'foodId',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    ),
    r'favoritedAt': IndexSchema(
      id: 3964569135151680135,
      name: r'favoritedAt',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'favoritedAt',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _favoriteFoodModelGetId,
  getLinks: _favoriteFoodModelGetLinks,
  attach: _favoriteFoodModelAttach,
  version: '3.1.0+1',
);

int _favoriteFoodModelEstimateSize(
  FavoriteFoodModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.name.length * 3;
  {
    final value = object.notes;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.serving.length * 3;
  return bytesCount;
}

void _favoriteFoodModelSerialize(
  FavoriteFoodModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDouble(offsets[0], object.calories);
  writer.writeDouble(offsets[1], object.carbsG);
  writer.writeDouble(offsets[2], object.fatG);
  writer.writeDateTime(offsets[3], object.favoritedAt);
  writer.writeLong(offsets[4], object.foodId);
  writer.writeString(offsets[5], object.name);
  writer.writeString(offsets[6], object.notes);
  writer.writeDouble(offsets[7], object.proteinG);
  writer.writeString(offsets[8], object.serving);
  writer.writeDouble(offsets[9], object.servingGrams);
}

FavoriteFoodModel _favoriteFoodModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = FavoriteFoodModel(
    calories: reader.readDouble(offsets[0]),
    carbsG: reader.readDouble(offsets[1]),
    fatG: reader.readDouble(offsets[2]),
    favoritedAt: reader.readDateTime(offsets[3]),
    foodId: reader.readLong(offsets[4]),
    id: id,
    name: reader.readString(offsets[5]),
    notes: reader.readStringOrNull(offsets[6]),
    proteinG: reader.readDouble(offsets[7]),
    serving: reader.readString(offsets[8]),
    servingGrams: reader.readDouble(offsets[9]),
  );
  return object;
}

P _favoriteFoodModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDouble(offset)) as P;
    case 1:
      return (reader.readDouble(offset)) as P;
    case 2:
      return (reader.readDouble(offset)) as P;
    case 3:
      return (reader.readDateTime(offset)) as P;
    case 4:
      return (reader.readLong(offset)) as P;
    case 5:
      return (reader.readString(offset)) as P;
    case 6:
      return (reader.readStringOrNull(offset)) as P;
    case 7:
      return (reader.readDouble(offset)) as P;
    case 8:
      return (reader.readString(offset)) as P;
    case 9:
      return (reader.readDouble(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _favoriteFoodModelGetId(FavoriteFoodModel object) {
  return object.id ?? Isar.autoIncrement;
}

List<IsarLinkBase<dynamic>> _favoriteFoodModelGetLinks(
    FavoriteFoodModel object) {
  return [];
}

void _favoriteFoodModelAttach(
    IsarCollection<dynamic> col, Id id, FavoriteFoodModel object) {
  object.id = id;
}

extension FavoriteFoodModelByIndex on IsarCollection<FavoriteFoodModel> {
  Future<FavoriteFoodModel?> getByFoodId(int foodId) {
    return getByIndex(r'foodId', [foodId]);
  }

  FavoriteFoodModel? getByFoodIdSync(int foodId) {
    return getByIndexSync(r'foodId', [foodId]);
  }

  Future<bool> deleteByFoodId(int foodId) {
    return deleteByIndex(r'foodId', [foodId]);
  }

  bool deleteByFoodIdSync(int foodId) {
    return deleteByIndexSync(r'foodId', [foodId]);
  }

  Future<List<FavoriteFoodModel?>> getAllByFoodId(List<int> foodIdValues) {
    final values = foodIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'foodId', values);
  }

  List<FavoriteFoodModel?> getAllByFoodIdSync(List<int> foodIdValues) {
    final values = foodIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'foodId', values);
  }

  Future<int> deleteAllByFoodId(List<int> foodIdValues) {
    final values = foodIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'foodId', values);
  }

  int deleteAllByFoodIdSync(List<int> foodIdValues) {
    final values = foodIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'foodId', values);
  }

  Future<Id> putByFoodId(FavoriteFoodModel object) {
    return putByIndex(r'foodId', object);
  }

  Id putByFoodIdSync(FavoriteFoodModel object, {bool saveLinks = true}) {
    return putByIndexSync(r'foodId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByFoodId(List<FavoriteFoodModel> objects) {
    return putAllByIndex(r'foodId', objects);
  }

  List<Id> putAllByFoodIdSync(List<FavoriteFoodModel> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'foodId', objects, saveLinks: saveLinks);
  }
}

extension FavoriteFoodModelQueryWhereSort
    on QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QWhere> {
  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterWhere> anyFoodId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'foodId'),
      );
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterWhere>
      anyFavoritedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'favoritedAt'),
      );
    });
  }
}

extension FavoriteFoodModelQueryWhere
    on QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QWhereClause> {
  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterWhereClause>
      idNotEqualTo(Id id) {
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

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterWhereClause>
      idBetween(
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

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterWhereClause>
      foodIdEqualTo(int foodId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'foodId',
        value: [foodId],
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterWhereClause>
      foodIdNotEqualTo(int foodId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'foodId',
              lower: [],
              upper: [foodId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'foodId',
              lower: [foodId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'foodId',
              lower: [foodId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'foodId',
              lower: [],
              upper: [foodId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterWhereClause>
      foodIdGreaterThan(
    int foodId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'foodId',
        lower: [foodId],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterWhereClause>
      foodIdLessThan(
    int foodId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'foodId',
        lower: [],
        upper: [foodId],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterWhereClause>
      foodIdBetween(
    int lowerFoodId,
    int upperFoodId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'foodId',
        lower: [lowerFoodId],
        includeLower: includeLower,
        upper: [upperFoodId],
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterWhereClause>
      favoritedAtEqualTo(DateTime favoritedAt) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'favoritedAt',
        value: [favoritedAt],
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterWhereClause>
      favoritedAtNotEqualTo(DateTime favoritedAt) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'favoritedAt',
              lower: [],
              upper: [favoritedAt],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'favoritedAt',
              lower: [favoritedAt],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'favoritedAt',
              lower: [favoritedAt],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'favoritedAt',
              lower: [],
              upper: [favoritedAt],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterWhereClause>
      favoritedAtGreaterThan(
    DateTime favoritedAt, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'favoritedAt',
        lower: [favoritedAt],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterWhereClause>
      favoritedAtLessThan(
    DateTime favoritedAt, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'favoritedAt',
        lower: [],
        upper: [favoritedAt],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterWhereClause>
      favoritedAtBetween(
    DateTime lowerFavoritedAt,
    DateTime upperFavoritedAt, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'favoritedAt',
        lower: [lowerFavoritedAt],
        includeLower: includeLower,
        upper: [upperFavoritedAt],
        includeUpper: includeUpper,
      ));
    });
  }
}

extension FavoriteFoodModelQueryFilter
    on QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QFilterCondition> {
  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      caloriesEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'calories',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      caloriesGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'calories',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      caloriesLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'calories',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      caloriesBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'calories',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      carbsGEqualTo(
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

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      carbsGGreaterThan(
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

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      carbsGLessThan(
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

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      carbsGBetween(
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

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      fatGEqualTo(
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

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      fatGGreaterThan(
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

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      fatGLessThan(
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

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      fatGBetween(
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

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      favoritedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'favoritedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      favoritedAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'favoritedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      favoritedAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'favoritedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      favoritedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'favoritedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      foodIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'foodId',
        value: value,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      foodIdGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'foodId',
        value: value,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      foodIdLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'foodId',
        value: value,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      foodIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'foodId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      idIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'id',
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      idIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'id',
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      idEqualTo(Id? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      idGreaterThan(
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

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      idLessThan(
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

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      idBetween(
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

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      nameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      nameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      nameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      nameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'name',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      nameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      nameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      nameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      nameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'name',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      nameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      nameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      notesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'notes',
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      notesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'notes',
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      notesEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'notes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      notesGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'notes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      notesLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'notes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      notesBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'notes',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      notesStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'notes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      notesEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'notes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      notesContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'notes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      notesMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'notes',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      notesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'notes',
        value: '',
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      notesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'notes',
        value: '',
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      proteinGEqualTo(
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

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      proteinGGreaterThan(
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

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      proteinGLessThan(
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

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      proteinGBetween(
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

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      servingEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'serving',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      servingGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'serving',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      servingLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'serving',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      servingBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'serving',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      servingStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'serving',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      servingEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'serving',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      servingContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'serving',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      servingMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'serving',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      servingIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'serving',
        value: '',
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      servingIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'serving',
        value: '',
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      servingGramsEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'servingGrams',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      servingGramsGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'servingGrams',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      servingGramsLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'servingGrams',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterFilterCondition>
      servingGramsBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'servingGrams',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }
}

extension FavoriteFoodModelQueryObject
    on QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QFilterCondition> {}

extension FavoriteFoodModelQueryLinks
    on QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QFilterCondition> {}

extension FavoriteFoodModelQuerySortBy
    on QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QSortBy> {
  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      sortByCalories() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'calories', Sort.asc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      sortByCaloriesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'calories', Sort.desc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      sortByCarbsG() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'carbsG', Sort.asc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      sortByCarbsGDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'carbsG', Sort.desc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      sortByFatG() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fatG', Sort.asc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      sortByFatGDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fatG', Sort.desc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      sortByFavoritedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'favoritedAt', Sort.asc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      sortByFavoritedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'favoritedAt', Sort.desc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      sortByFoodId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'foodId', Sort.asc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      sortByFoodIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'foodId', Sort.desc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      sortByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      sortByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      sortByNotes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notes', Sort.asc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      sortByNotesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notes', Sort.desc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      sortByProteinG() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'proteinG', Sort.asc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      sortByProteinGDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'proteinG', Sort.desc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      sortByServing() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'serving', Sort.asc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      sortByServingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'serving', Sort.desc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      sortByServingGrams() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'servingGrams', Sort.asc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      sortByServingGramsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'servingGrams', Sort.desc);
    });
  }
}

extension FavoriteFoodModelQuerySortThenBy
    on QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QSortThenBy> {
  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      thenByCalories() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'calories', Sort.asc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      thenByCaloriesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'calories', Sort.desc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      thenByCarbsG() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'carbsG', Sort.asc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      thenByCarbsGDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'carbsG', Sort.desc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      thenByFatG() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fatG', Sort.asc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      thenByFatGDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fatG', Sort.desc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      thenByFavoritedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'favoritedAt', Sort.asc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      thenByFavoritedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'favoritedAt', Sort.desc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      thenByFoodId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'foodId', Sort.asc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      thenByFoodIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'foodId', Sort.desc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      thenByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      thenByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      thenByNotes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notes', Sort.asc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      thenByNotesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notes', Sort.desc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      thenByProteinG() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'proteinG', Sort.asc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      thenByProteinGDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'proteinG', Sort.desc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      thenByServing() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'serving', Sort.asc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      thenByServingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'serving', Sort.desc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      thenByServingGrams() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'servingGrams', Sort.asc);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QAfterSortBy>
      thenByServingGramsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'servingGrams', Sort.desc);
    });
  }
}

extension FavoriteFoodModelQueryWhereDistinct
    on QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QDistinct> {
  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QDistinct>
      distinctByCalories() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'calories');
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QDistinct>
      distinctByCarbsG() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'carbsG');
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QDistinct>
      distinctByFatG() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fatG');
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QDistinct>
      distinctByFavoritedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'favoritedAt');
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QDistinct>
      distinctByFoodId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'foodId');
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QDistinct> distinctByName(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'name', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QDistinct> distinctByNotes(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'notes', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QDistinct>
      distinctByProteinG() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'proteinG');
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QDistinct>
      distinctByServing({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'serving', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QDistinct>
      distinctByServingGrams() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'servingGrams');
    });
  }
}

extension FavoriteFoodModelQueryProperty
    on QueryBuilder<FavoriteFoodModel, FavoriteFoodModel, QQueryProperty> {
  QueryBuilder<FavoriteFoodModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<FavoriteFoodModel, double, QQueryOperations> caloriesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'calories');
    });
  }

  QueryBuilder<FavoriteFoodModel, double, QQueryOperations> carbsGProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'carbsG');
    });
  }

  QueryBuilder<FavoriteFoodModel, double, QQueryOperations> fatGProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fatG');
    });
  }

  QueryBuilder<FavoriteFoodModel, DateTime, QQueryOperations>
      favoritedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'favoritedAt');
    });
  }

  QueryBuilder<FavoriteFoodModel, int, QQueryOperations> foodIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'foodId');
    });
  }

  QueryBuilder<FavoriteFoodModel, String, QQueryOperations> nameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'name');
    });
  }

  QueryBuilder<FavoriteFoodModel, String?, QQueryOperations> notesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'notes');
    });
  }

  QueryBuilder<FavoriteFoodModel, double, QQueryOperations> proteinGProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'proteinG');
    });
  }

  QueryBuilder<FavoriteFoodModel, String, QQueryOperations> servingProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'serving');
    });
  }

  QueryBuilder<FavoriteFoodModel, double, QQueryOperations>
      servingGramsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'servingGrams');
    });
  }
}
