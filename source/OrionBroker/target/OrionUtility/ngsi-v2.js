"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.ngsi_v2_post_entities = ngsi_v2_post_entities;
exports.ngsi_v2_update = ngsi_v2_update;
exports.ngsi_v2_update_attr = ngsi_v2_update_attr;
const master = `http://${process.env.HOST_NGSI_LD}:${process.env.PORT_NGSI_LD}`;
function ngsi_v2_post_entities(data, sink, isKeyValue) {
    return new Promise(res => {
        const isRaw = (sink.type === "event" || sink.type === "keyvalue");
        if ((sink.type === "v2" && !isKeyValue) || isRaw)
            return res(data);
        if (isRaw) {
            return res(isKeyValue ? data : Object.entries(data).reduce((p, x) => {
                if (x[0] === "id" || x[0] === "type")
                    return p;
                p[x[0]] = x[1].value;
                return p;
            }, { id: data.id, type: data.type }));
        }
        const val = isKeyValue ? Object.entries(data).reduce((p, c) => {
            p[c[0]] = c[0] === "id" || c[0] === "type" ? c[1] : { value: c[1].type === "DateTime" ? {
                    "@type": "Date-Time", "@value": c[1].value
                } : c[1] };
            return p;
        }, {}) : data;
        if (sink.type === "v2")
            return res(val);
        const v = Object.entries(data).reduce((p, c) => {
            var _a;
            p[c[0]] = Object.entries(c[1].metadata || {}).reduce((x, y) => {
                x[0] = y[1].value || y[1];
                return x;
            }, { type: ((_a = c[1].type) === null || _a === void 0 ? void 0 : _a.startsWith("geo:")) ? "GeoProperty" : "Property", value: c[1].value });
            return p;
        }, {});
        v.id = data.id;
        v.type = data.type;
        return res(v);
    });
}
function ngsi_v2_update(id, data, sink, service, isKeyValue, method) {
    return new Promise(res => {
        if (sink.type === "v2" || sink.type === "ld" || method === "PUT") {
            return ngsi_v2_post_entities(data, sink, isKeyValue).then(val => {
                delete val.id;
                delete val.type;
                res(val);
            });
        }
        fetch(`${master}/ngsi-ld/v1/${encodeURIComponent(id)}?options=keyValues`, {
            method: "get",
            headers: Object.assign({}, { "content-type": "application/json" }, service ? { "NGSILD-Path": service } : {})
        }).then(op => {
            op.json().then(x => {
                const cur = isKeyValue ? data : Object.entries(data).reduce((p, c) => {
                    p[c[0]] = c[1].value;
                    return p;
                }, {});
                res(Object.assign(x, cur));
            }).catch(() => res({}));
        });
    });
}
function ngsi_v2_update_attr(id, attr, data, sink, service) {
    return new Promise(res => {
        if (sink.type === "v2") {
            return res({ value: data.value, metadata: data.metadata || { observedAt: new Date().toISOString() } });
        }
        ;
        if (sink.type === "ld") {
            return res(Object.entries(data.metadata || {}).reduce((p, c) => {
                if (c[0] === "value")
                    return p;
                p[c[0]] = c[1].type === "DateTime" ? { "@type": "Date-Time", "@value": c[1].value } : c[1];
                return p;
            }, { observedAt: new Date().toISOString(), value: (data.type === "DateTime" ? { "@type": "Date-Time", "@value": data.value } : data.value) }));
        }
        fetch(`${master}/ngsi-ld/v1/${encodeURIComponent(id)}?options=keyValues"`, {
            method: "get",
            headers: Object.assign({}, { "content-type": "application/json" }, service ? { "NGSILD-Path": service } : {})
        }).then(op => {
            op.json().then(x => {
                return res(Object.assign(x, { [attr]: data.value }));
            }).catch(() => res({}));
        });
    });
}
