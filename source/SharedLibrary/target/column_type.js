"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.ComplexArray = exports.ComplexModel = exports.ParamModel = exports.ColumnComplexArray = exports.ColumnComplex = exports.ColumnOptions = exports.ColumnDropdown = exports.ColumnFile = exports.ColumnString = exports.ColumnFloat = exports.ColumnDate = exports.ColumnBoolean = exports.ColumnInteger = exports.ColumnBase = void 0;
const utility_1 = require("./utility");
class ColumnBase {
    constructor(name, pk, desc, alias) {
        this._name = name;
        this._pk = !!pk;
        this.description = Object.assign({ description: null, meta: null, required: false }, desc || {});
        if (alias === undefined) {
            alias = (0, utility_1.replaceAll)((0, utility_1.replaceAll)(name, "_", " "), "-", " ").split(" ").filter(x => x.length).map((x, i) => {
                if (i === 0)
                    return x;
                return x.substring(0, 1).toUpperCase() + x.substring(1).toLowerCase();
            }).join("");
            alias = alias.replace(/[^a-zA-Z0-9]+/g, '');
        }
        this._alias = alias;
    }
    copy(c) {
        this._name = c.name;
        this._pk = c.isPK;
        this._alias = c._alias;
        this.description = c.description;
    }
    overwriteAlias(s) {
        this._alias = s;
    }
    get display() { return this._alias || this._name; }
    get alias() { return this._alias; }
    get name() { return this._name; }
    get isPK() { return this._pk; }
    set PK(v) { this._pk = v; }
    get isRequried() { return !!this.description.required || this._pk; }
    ;
    changeName(s) {
        this._name = s;
    }
}
exports.ColumnBase = ColumnBase;
class ColumnInteger extends ColumnBase {
    constructor(name, pk, desc, alias) {
        super(name, pk, desc, alias);
    }
    clone() {
        return new ColumnInteger(this.name, this.isPK, this.description, this.alias);
    }
    get type() { return "integer"; }
}
exports.ColumnInteger = ColumnInteger;
class ColumnBoolean extends ColumnBase {
    constructor(name, pk, desc, alias) {
        super(name, pk, desc, alias);
    }
    clone() {
        return new ColumnBoolean(this.name, this.isPK, this.description, this.alias);
    }
    get type() { return "boolean"; }
}
exports.ColumnBoolean = ColumnBoolean;
class ColumnDate extends ColumnBase {
    constructor(name, pk, desc, alias) {
        super(name, pk, desc, alias);
    }
    clone() {
        return new ColumnDate(this.name, this.isPK, this.description, this.alias);
    }
    get type() { return "date"; }
}
exports.ColumnDate = ColumnDate;
class ColumnFloat extends ColumnBase {
    constructor(name, pk, desc, alias) {
        super(name, pk, desc, alias);
    }
    clone() {
        const e = new ColumnFloat(this.name, this.isPK, this.description, this.alias);
        e.precision = this.precision;
        return e;
    }
    get type() { return "number"; }
}
exports.ColumnFloat = ColumnFloat;
class ColumnString extends ColumnBase {
    constructor(name, subType, maxLength, pk, desc, alias) {
        super(name, pk, desc, alias);
        this._subType = subType || "string";
        this._maxLength = maxLength;
    }
    get MaxLength() { return this._maxLength; }
    get SubType() { return this._subType; }
    get type() { return "string"; }
    clone() {
        const e = new ColumnString(this.name, this._subType, this.MaxLength, this.isPK, this.description, this.alias);
        return e;
    }
}
exports.ColumnString = ColumnString;
class ColumnFile extends ColumnBase {
    constructor(name, desc, alias) {
        super(name, false, desc, alias);
    }
    get type() { return "file"; }
    clone() {
        const e = new ColumnFile(this.name, this.description, this.alias);
        return e;
    }
}
exports.ColumnFile = ColumnFile;
class ColumnDropdown extends ColumnBase {
    constructor(name, options, pk, desc, alias) {
        super(name, pk, desc, alias);
        this._options = options;
    }
    get type() { return "dropdown"; }
    get options() { return this._options; }
    clone() {
        const e = new ColumnDropdown(this.name, this.options, this.isPK, this.description, this.alias);
        return e;
    }
}
exports.ColumnDropdown = ColumnDropdown;
class ColumnOptions extends ColumnBase {
    constructor(name, options, pk, desc, alias) {
        super(name, pk, desc, alias);
        this._options = options;
    }
    get type() { return "options"; }
    get options() { return this._options; }
    clone() {
        const e = new ColumnOptions(this.name, this.options, this.isPK, this.description, this.alias);
        return e;
    }
}
exports.ColumnOptions = ColumnOptions;
class ColumnComplex extends ColumnBase {
    constructor(name, options, pk, desc, alias) {
        super(name, pk, desc, alias);
        this._options = options;
    }
    get type() { return "complex"; }
    get options() { return this._options; }
    clone() {
        const e = new ColumnComplex(this.name, this.options, this.isPK, this.description, this.alias);
        return e;
    }
}
exports.ColumnComplex = ColumnComplex;
class ColumnComplexArray extends ColumnBase {
    constructor(name, options, pk, desc, alias) {
        super(name, pk, desc, alias);
        this._options = options;
    }
    get type() { return "arrayModel"; }
    get options() { return this._options; }
    clone() {
        const e = new ColumnComplexArray(this.name, this.options, this.isPK, this.description, this.alias);
        return e;
    }
}
exports.ColumnComplexArray = ColumnComplexArray;
class ParamModel {
    constructor(name, pk, desc, alias) {
        this._name = name;
        this._pk = pk === true;
        this.description = Object.assign({ description: null, meta: null, required: false }, desc || {});
        this._alias = alias;
    }
    get type() { return "arrayModel"; }
    get display() { return this._alias || this._name; }
    get name() { return this._name; }
    get isPK() { return this._pk; }
    set PK(v) { this._pk = v; }
    get alias() { return this._alias; }
    clone() {
        const e = new ParamModel(this.name, this.isPK, this.description, this.alias);
        return e;
    }
    overwriteAlias(s) {
        this._alias = s;
    }
}
exports.ParamModel = ParamModel;
class ComplexModel {
    constructor(name, child, desc, alias) {
        this._name = name;
        this.description = Object.assign({ description: null, meta: null, required: false }, desc || {});
        this.child = child;
        this._alias = alias;
    }
    get display() { return this._alias || this._name; }
    get type() { return "complexModel"; }
    get isPK() { return false; }
    get name() { return this._name; }
    get alias() { return this._alias; }
    get isRequried() { return !!this.description.required; }
    clone() {
        const e = new ComplexModel(this.name, this.child, this.description, this.alias);
        return e;
    }
    overwriteAlias(s) {
        this._alias = s;
    }
}
exports.ComplexModel = ComplexModel;
class ComplexArray {
    constructor(name, child, desc, alias) {
        this._name = name;
        this.description = Object.assign({ description: null, meta: null, required: false }, desc || {});
        this.child = child;
        this._alias = alias;
    }
    get display() { return this._alias || this._name; }
    get type() { return "complexArray"; }
    get isPK() { return false; }
    get name() { return this._name; }
    get alias() { return this._alias; }
    clone() {
        const e = new ComplexArray(this.name, this.child, this.description, this.alias);
        return e;
    }
    overwriteAlias(s) {
        this._alias = s;
    }
}
exports.ComplexArray = ComplexArray;
