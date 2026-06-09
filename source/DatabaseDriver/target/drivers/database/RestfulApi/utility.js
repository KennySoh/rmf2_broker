"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.getHeader = getHeader;
function oidcGetToken(config) {
    const urlencoded = new URLSearchParams({
        username: config.auth.userId,
        password: config.auth.password,
        client_id: config.auth.ClientId || "OrcaHub_App",
        client_secret: config.auth.ClientSecret || "",
        grant_type: "password",
        scope: config.auth.scope || "email profile roles offline_access openid"
    });
    const myHeaders = new Headers({
        "Content-Type": "application/x-www-form-urlencoded"
    });
    const requestOptions = {
        method: 'POST',
        headers: myHeaders,
        body: urlencoded,
        redirect: 'follow'
    };
    return new Promise(res => {
        fetch(`${config.auth.authUrl}/connect/token`, requestOptions).then(x => {
            x.text().then(o => {
                try {
                    const ee = JSON.parse(o);
                    if (!ee.access_token)
                        return res({ type: "error", key: "wrong key" });
                    res({ type: "jwt", key: ee.access_token, expiry: ee.expires_in ? [new Date().getTime() + ee.expires_in * 500, new Date().getTime() + ee.expires_in * 1000] : undefined, refresh: ee.refresh_token });
                }
                catch (err) {
                    res({ type: "error", key: `${err}` });
                }
            });
        }).catch((err) => {
            res({ type: "error", key: `${err}` });
        });
    });
}
function refreshToken(config, refresh) {
    const urlencoded = new URLSearchParams({
        client_id: config.auth.ClientId || "OrcaHub_App",
        client_secret: config.auth.ClientSecret || "",
        grant_type: "refresh_token",
        refresh_token: refresh
    });
    const myHeaders = new Headers({
        "Content-Type": "application/x-www-form-urlencoded"
    });
    const requestOptions = {
        method: 'POST',
        headers: myHeaders,
        body: urlencoded,
        redirect: 'follow'
    };
    return new Promise(res => {
        fetch(`${config.auth.authUrl}/connect/token`, requestOptions).then(x => {
            x.text().then(o => {
                try {
                    const ee = JSON.parse(o);
                    if (!ee.access_token)
                        return res({ type: "error", key: "wrong key" });
                    res({ type: "jwt", key: ee.access_token, expiry: ee.expires_in ? [new Date().getTime() + ee.expires_in * 500, new Date().getTime() + ee.expires_in * 1000] : undefined, refresh: ee.refresh_token });
                }
                catch (err) {
                    res({ type: "error", key: `${err}` });
                }
            });
        }).catch((err) => {
            res({ type: "error", key: `${err}` });
        });
    });
}
function getHeader(config, auth) {
    return new Promise(res => {
        var _a;
        if ((_a = config.auth.authUrl) === null || _a === void 0 ? void 0 : _a.length) {
            const cur = new Date().getTime();
            const e = ((auth === null || auth === void 0 ? void 0 : auth.type) === "jwt" && auth.expiry) ?
                (cur < auth.expiry[0] && auth.refresh ? refreshToken(config, auth.refresh) : oidcGetToken(config)) :
                oidcGetToken(config);
            return e;
        }
        else {
            res({ type: "none", key: "ok" });
        }
    });
}
