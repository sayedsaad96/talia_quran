// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cloud_sync_queue_item.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetCloudSyncQueueItemCollection on Isar {
  IsarCollection<CloudSyncQueueItem> get cloudSyncQueueItems =>
      this.collection();
}

const CloudSyncQueueItemSchema = CollectionSchema(
  name: r'CloudSyncQueueItem',
  id: 7747758663488065088,
  properties: {
    r'attemptCount': PropertySchema(
      id: 0,
      name: r'attemptCount',
      type: IsarType.long,
    ),
    r'createdAt': PropertySchema(
      id: 1,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'kind': PropertySchema(id: 2, name: r'kind', type: IsarType.string),
    r'nextRetryAt': PropertySchema(
      id: 3,
      name: r'nextRetryAt',
      type: IsarType.dateTime,
    ),
    r'ownerUserId': PropertySchema(
      id: 4,
      name: r'ownerUserId',
      type: IsarType.string,
    ),
  },

  estimateSize: _cloudSyncQueueItemEstimateSize,
  serialize: _cloudSyncQueueItemSerialize,
  deserialize: _cloudSyncQueueItemDeserialize,
  deserializeProp: _cloudSyncQueueItemDeserializeProp,
  idName: r'id',
  indexes: {
    r'kind_ownerUserId': IndexSchema(
      id: 3192849093089552935,
      name: r'kind_ownerUserId',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'kind',
          type: IndexType.hash,
          caseSensitive: true,
        ),
        IndexPropertySchema(
          name: r'ownerUserId',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _cloudSyncQueueItemGetId,
  getLinks: _cloudSyncQueueItemGetLinks,
  attach: _cloudSyncQueueItemAttach,
  version: '3.4.1',
);

int _cloudSyncQueueItemEstimateSize(
  CloudSyncQueueItem object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.kind.length * 3;
  bytesCount += 3 + object.ownerUserId.length * 3;
  return bytesCount;
}

void _cloudSyncQueueItemSerialize(
  CloudSyncQueueItem object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.attemptCount);
  writer.writeDateTime(offsets[1], object.createdAt);
  writer.writeString(offsets[2], object.kind);
  writer.writeDateTime(offsets[3], object.nextRetryAt);
  writer.writeString(offsets[4], object.ownerUserId);
}

CloudSyncQueueItem _cloudSyncQueueItemDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = CloudSyncQueueItem();
  object.attemptCount = reader.readLong(offsets[0]);
  object.createdAt = reader.readDateTime(offsets[1]);
  object.id = id;
  object.kind = reader.readString(offsets[2]);
  object.nextRetryAt = reader.readDateTime(offsets[3]);
  object.ownerUserId = reader.readString(offsets[4]);
  return object;
}

P _cloudSyncQueueItemDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLong(offset)) as P;
    case 1:
      return (reader.readDateTime(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readDateTime(offset)) as P;
    case 4:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _cloudSyncQueueItemGetId(CloudSyncQueueItem object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _cloudSyncQueueItemGetLinks(
  CloudSyncQueueItem object,
) {
  return [];
}

void _cloudSyncQueueItemAttach(
  IsarCollection<dynamic> col,
  Id id,
  CloudSyncQueueItem object,
) {
  object.id = id;
}

extension CloudSyncQueueItemByIndex on IsarCollection<CloudSyncQueueItem> {
  Future<CloudSyncQueueItem?> getByKindOwnerUserId(
    String kind,
    String ownerUserId,
  ) {
    return getByIndex(r'kind_ownerUserId', [kind, ownerUserId]);
  }

  CloudSyncQueueItem? getByKindOwnerUserIdSync(
    String kind,
    String ownerUserId,
  ) {
    return getByIndexSync(r'kind_ownerUserId', [kind, ownerUserId]);
  }

  Future<bool> deleteByKindOwnerUserId(String kind, String ownerUserId) {
    return deleteByIndex(r'kind_ownerUserId', [kind, ownerUserId]);
  }

  bool deleteByKindOwnerUserIdSync(String kind, String ownerUserId) {
    return deleteByIndexSync(r'kind_ownerUserId', [kind, ownerUserId]);
  }

  Future<List<CloudSyncQueueItem?>> getAllByKindOwnerUserId(
    List<String> kindValues,
    List<String> ownerUserIdValues,
  ) {
    final len = kindValues.length;
    assert(
      ownerUserIdValues.length == len,
      'All index values must have the same length',
    );
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([kindValues[i], ownerUserIdValues[i]]);
    }

    return getAllByIndex(r'kind_ownerUserId', values);
  }

  List<CloudSyncQueueItem?> getAllByKindOwnerUserIdSync(
    List<String> kindValues,
    List<String> ownerUserIdValues,
  ) {
    final len = kindValues.length;
    assert(
      ownerUserIdValues.length == len,
      'All index values must have the same length',
    );
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([kindValues[i], ownerUserIdValues[i]]);
    }

    return getAllByIndexSync(r'kind_ownerUserId', values);
  }

  Future<int> deleteAllByKindOwnerUserId(
    List<String> kindValues,
    List<String> ownerUserIdValues,
  ) {
    final len = kindValues.length;
    assert(
      ownerUserIdValues.length == len,
      'All index values must have the same length',
    );
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([kindValues[i], ownerUserIdValues[i]]);
    }

    return deleteAllByIndex(r'kind_ownerUserId', values);
  }

  int deleteAllByKindOwnerUserIdSync(
    List<String> kindValues,
    List<String> ownerUserIdValues,
  ) {
    final len = kindValues.length;
    assert(
      ownerUserIdValues.length == len,
      'All index values must have the same length',
    );
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([kindValues[i], ownerUserIdValues[i]]);
    }

    return deleteAllByIndexSync(r'kind_ownerUserId', values);
  }

  Future<Id> putByKindOwnerUserId(CloudSyncQueueItem object) {
    return putByIndex(r'kind_ownerUserId', object);
  }

  Id putByKindOwnerUserIdSync(
    CloudSyncQueueItem object, {
    bool saveLinks = true,
  }) {
    return putByIndexSync(r'kind_ownerUserId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByKindOwnerUserId(List<CloudSyncQueueItem> objects) {
    return putAllByIndex(r'kind_ownerUserId', objects);
  }

  List<Id> putAllByKindOwnerUserIdSync(
    List<CloudSyncQueueItem> objects, {
    bool saveLinks = true,
  }) {
    return putAllByIndexSync(
      r'kind_ownerUserId',
      objects,
      saveLinks: saveLinks,
    );
  }
}

extension CloudSyncQueueItemQueryWhereSort
    on QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QWhere> {
  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension CloudSyncQueueItemQueryWhere
    on QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QWhereClause> {
  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterWhereClause>
  idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterWhereClause>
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

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterWhereClause>
  idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterWhereClause>
  idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterWhereClause>
  idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterWhereClause>
  kindEqualToAnyOwnerUserId(String kind) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'kind_ownerUserId', value: [kind]),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterWhereClause>
  kindNotEqualToAnyOwnerUserId(String kind) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'kind_ownerUserId',
                lower: [],
                upper: [kind],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'kind_ownerUserId',
                lower: [kind],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'kind_ownerUserId',
                lower: [kind],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'kind_ownerUserId',
                lower: [],
                upper: [kind],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterWhereClause>
  kindOwnerUserIdEqualTo(String kind, String ownerUserId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(
          indexName: r'kind_ownerUserId',
          value: [kind, ownerUserId],
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterWhereClause>
  kindEqualToOwnerUserIdNotEqualTo(String kind, String ownerUserId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'kind_ownerUserId',
                lower: [kind],
                upper: [kind, ownerUserId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'kind_ownerUserId',
                lower: [kind, ownerUserId],
                includeLower: false,
                upper: [kind],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'kind_ownerUserId',
                lower: [kind, ownerUserId],
                includeLower: false,
                upper: [kind],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'kind_ownerUserId',
                lower: [kind],
                upper: [kind, ownerUserId],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension CloudSyncQueueItemQueryFilter
    on QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QFilterCondition> {
  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  attemptCountEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'attemptCount', value: value),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  attemptCountGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'attemptCount',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  attemptCountLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'attemptCount',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  attemptCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'attemptCount',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  createdAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'createdAt', value: value),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  createdAtGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'createdAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  createdAtLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'createdAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  createdAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'createdAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  idGreaterThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  idLessThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  kindEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'kind',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  kindGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'kind',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  kindLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'kind',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  kindBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'kind',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  kindStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'kind',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  kindEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'kind',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  kindContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'kind',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  kindMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'kind',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  kindIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'kind', value: ''),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  kindIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'kind', value: ''),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  nextRetryAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'nextRetryAt', value: value),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  nextRetryAtGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'nextRetryAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  nextRetryAtLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'nextRetryAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  nextRetryAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'nextRetryAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  ownerUserIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'ownerUserId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  ownerUserIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'ownerUserId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  ownerUserIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'ownerUserId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  ownerUserIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'ownerUserId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  ownerUserIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'ownerUserId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  ownerUserIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'ownerUserId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  ownerUserIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'ownerUserId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  ownerUserIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'ownerUserId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  ownerUserIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'ownerUserId', value: ''),
      );
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterFilterCondition>
  ownerUserIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'ownerUserId', value: ''),
      );
    });
  }
}

extension CloudSyncQueueItemQueryObject
    on QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QFilterCondition> {}

extension CloudSyncQueueItemQueryLinks
    on QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QFilterCondition> {}

extension CloudSyncQueueItemQuerySortBy
    on QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QSortBy> {
  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterSortBy>
  sortByAttemptCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'attemptCount', Sort.asc);
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterSortBy>
  sortByAttemptCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'attemptCount', Sort.desc);
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterSortBy>
  sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterSortBy>
  sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterSortBy>
  sortByKind() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'kind', Sort.asc);
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterSortBy>
  sortByKindDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'kind', Sort.desc);
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterSortBy>
  sortByNextRetryAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nextRetryAt', Sort.asc);
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterSortBy>
  sortByNextRetryAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nextRetryAt', Sort.desc);
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterSortBy>
  sortByOwnerUserId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerUserId', Sort.asc);
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterSortBy>
  sortByOwnerUserIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerUserId', Sort.desc);
    });
  }
}

extension CloudSyncQueueItemQuerySortThenBy
    on QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QSortThenBy> {
  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterSortBy>
  thenByAttemptCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'attemptCount', Sort.asc);
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterSortBy>
  thenByAttemptCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'attemptCount', Sort.desc);
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterSortBy>
  thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterSortBy>
  thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterSortBy>
  thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterSortBy>
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterSortBy>
  thenByKind() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'kind', Sort.asc);
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterSortBy>
  thenByKindDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'kind', Sort.desc);
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterSortBy>
  thenByNextRetryAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nextRetryAt', Sort.asc);
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterSortBy>
  thenByNextRetryAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nextRetryAt', Sort.desc);
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterSortBy>
  thenByOwnerUserId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerUserId', Sort.asc);
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QAfterSortBy>
  thenByOwnerUserIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerUserId', Sort.desc);
    });
  }
}

extension CloudSyncQueueItemQueryWhereDistinct
    on QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QDistinct> {
  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QDistinct>
  distinctByAttemptCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'attemptCount');
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QDistinct>
  distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QDistinct>
  distinctByKind({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'kind', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QDistinct>
  distinctByNextRetryAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'nextRetryAt');
    });
  }

  QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QDistinct>
  distinctByOwnerUserId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ownerUserId', caseSensitive: caseSensitive);
    });
  }
}

extension CloudSyncQueueItemQueryProperty
    on QueryBuilder<CloudSyncQueueItem, CloudSyncQueueItem, QQueryProperty> {
  QueryBuilder<CloudSyncQueueItem, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<CloudSyncQueueItem, int, QQueryOperations>
  attemptCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'attemptCount');
    });
  }

  QueryBuilder<CloudSyncQueueItem, DateTime, QQueryOperations>
  createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<CloudSyncQueueItem, String, QQueryOperations> kindProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'kind');
    });
  }

  QueryBuilder<CloudSyncQueueItem, DateTime, QQueryOperations>
  nextRetryAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'nextRetryAt');
    });
  }

  QueryBuilder<CloudSyncQueueItem, String, QQueryOperations>
  ownerUserIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ownerUserId');
    });
  }
}
