/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.odata.entity;

import uim.odata.exceptions;
import std.json : JSONValue, JSONType, parseJSON;
import std.conv : to;

@safe:

/// Legacy OData entity. The client already uses Phobos JSONValue:
/// keep a single representation rather than mixing it with vibe Json.
class ODataEntity {
    private string _entityType;
    private JSONValue _properties;
    private string _id;
    private string _etag;

    this(string entityType) {
        JSONValue[string] empty;
        this(entityType, JSONValue(empty));
    }

    this(string entityType, JSONValue data) {
        if (data.type != JSONType.object)
            throw new ODataEntityException("Entity properties must be a JSON object");
        _entityType = entityType;
        _properties = data;
    }

    void set(T)(string propertyName, T value) {
        static if (is(T == JSONValue)) {
            _properties[propertyName] = value;
        } else static if (is(T == string) || is(T == bool)) {
            _properties[propertyName] = JSONValue(value);
        } else static if (is(T == int) || is(T == long)) {
            _properties[propertyName] = JSONValue(cast(long)value);
        } else static if (is(T == uint) || is(T == ulong)) {
            _properties[propertyName] = JSONValue(cast(ulong)value);
        } else static if (is(T == double) || is(T == float)) {
            _properties[propertyName] = JSONValue(cast(double)value);
        } else {
            _properties[propertyName] = JSONValue(value.to!string);
        }
    }

    // Phobos object() returns a ref into the union and is @system.
    // Copy only the GC-owned AA handle, never expose that interior ref.
    private static const(JSONValue[string]) readObject(const JSONValue value) @trusted {
        return value.object;
    }

    private static JSONValue[string] mutableObject(JSONValue value) @trusted {
        return value.object;
    }

    JSONValue get(string propertyName) const {
        auto found = propertyName in readObject(_properties);
        if (found is null)
            throw new ODataEntityException("Property not found: " ~ propertyName);
        // Return a detached value even for nested arrays and objects.
        return parseJSON(found.toString());
    }

    string getString(string propertyName) const {
        auto value = get(propertyName);
        return value.type == JSONType.string ? value.str : value.toString();
    }

    long getInt(string propertyName) const {
        auto value = get(propertyName);
        if (value.type == JSONType.integer) return value.integer;
        if (value.type == JSONType.uinteger && value.uinteger <= cast(ulong)long.max)
            return cast(long)value.uinteger;
        if (value.type == JSONType.string) return value.str.to!long;
        throw new ODataEntityException("Cannot convert property to integer: " ~ propertyName);
    }

    double getFloat(string propertyName) const {
        auto value = get(propertyName);
        if (value.type == JSONType.float_) return value.floating;
        if (value.type == JSONType.integer) return cast(double)value.integer;
        if (value.type == JSONType.uinteger) return cast(double)value.uinteger;
        if (value.type == JSONType.string) return value.str.to!double;
        throw new ODataEntityException("Cannot convert property to float: " ~ propertyName);
    }

    bool getBool(string propertyName) const {
        auto value = get(propertyName);
        if (value.type == JSONType.true_) return true;
        if (value.type == JSONType.false_) return false;
        throw new ODataEntityException("Cannot convert property to boolean: " ~ propertyName);
    }

    bool has(string propertyName) const {
        return (propertyName in readObject(_properties)) !is null;
    }

    void remove(string propertyName) {
        auto properties = mutableObject(_properties);
        properties.remove(propertyName);
        _properties = JSONValue(properties);
    }

    @property string entityType() const { return _entityType; }
    @property void id(string value) { _id = value; }
    @property string id() const { return _id; }
    @property void etag(string value) { _etag = value; }
    @property string etag() const { return _etag; }

    string[] propertyNames() const { return readObject(_properties).keys; }
    string toJSONString() const { return _properties.toPrettyString(); }
    /// Legacy client and examples use this spelling for serialized text.
    string toJSON() const { return toJSONString(); }
    JSONValue toJson() const { return parseJSON(_properties.toString()); }

    static ODataEntity fromJSON(string entityType, string jsonStr) {
        return new ODataEntity(entityType, parseJSON(jsonStr));
    }

    static ODataEntity fromJSONValue(string entityType, JSONValue json) {
        return new ODataEntity(entityType, json);
    }

    void merge(ODataEntity other) {
        auto detached = other.toJson();
        foreach (key, value; mutableObject(detached)) {
            _properties[key] = value;
        }
    }

    ODataEntity clone() const {
        auto copy = new ODataEntity(_entityType, toJson());
        copy._id = _id;
        copy._etag = _etag;
        return copy;
    }
}

unittest {
    import std.exception : assertThrown;
    auto entity = new ODataEntity("Product");
    entity.set("ProductID", 1);
    entity.set("ProductName", "0007");
    entity.set("UnitPrice", 18.5);
    entity.set("Active", true);
    entity.set("Unsigned", ulong.max);
    assert(entity.has("ProductID"));
    assert(entity.getInt("ProductID") == 1);
    assert(entity.getString("ProductName") == "0007");
    assert(entity.getFloat("UnitPrice") == 18.5);
    assert(entity.getBool("Active"));
    assert(entity.get("Unsigned").uinteger == ulong.max);
    assertThrown!ODataEntityException(entity.getInt("Unsigned"));
    assertThrown!ODataEntityException(entity.get("missing"));
    assertThrown!ODataEntityException(ODataEntity.fromJSON("Product", "[]"));

    auto loaded = ODataEntity.fromJSON("Product", entity.toJSON());
    assert(loaded.getString("ProductName") == "0007");
    entity.set("nested", parseJSON("{\"a\":2}"));
    auto copy = entity.clone();
    copy.set("nested", parseJSON("{\"a\":3}"));
    assert(entity.get("nested")["a"].integer == 2);
    entity.merge(copy);
    assert(entity.get("nested")["a"].integer == 3);
    copy.remove("ProductName");
    assert(entity.has("ProductName") && !copy.has("ProductName"));
}
