// Offline self-check: the JWT that signJwt builds verifies with the matching public key.
import { generateKeyPairSync, createVerify } from "node:crypto";
import assert from "node:assert/strict";
import { signJwt } from "./fcm.mjs";
const { privateKey, publicKey } = generateKeyPairSync("rsa", { modulusLength: 2048 });
const sa = { client_email: "x@proj.iam.gserviceaccount.com", project_id: "proj", private_key: privateKey.export({ type: "pkcs8", format: "pem" }) };
const jwt = await signJwt(sa, 1_800_000_000);
const [h, b, s] = jwt.split(".");
const v = createVerify("RSA-SHA256"); v.update(`${h}.${b}`);
assert.ok(v.verify(publicKey, Buffer.from(s, "base64url")), "signature must verify");
const claims = JSON.parse(Buffer.from(b, "base64url"));
assert.equal(claims.aud, "https://oauth2.googleapis.com/token");
assert.equal(claims.exp - claims.iat, 3600);
console.log("fcm self-test OK: RS256 JWT signed with WebCrypto verifies");
