/* Narrow OpenSSL 4.1 PQC shim for FinHub Blood.
 * Exposes fixed-size ML-KEM-768 and ML-DSA-65 operations over raw key bytes.
 * OpenSSL's EVP APIs are audited native implementations; these bindings are
 * deliberately small and return only 1/0 status codes. */
#include <openssl/evp.h>
#include <openssl/params.h>
#include <stddef.h>
#include <stdint.h>
#include <string.h>

#define FH_MLKEM768_PUB 1184
#define FH_MLKEM768_PRIV 2400
#define FH_MLKEM768_CT 1088
#define FH_MLKEM768_SS 32
#define FH_MLDSA65_PUB 1952
#define FH_MLDSA65_PRIV 4032
#define FH_MLDSA65_SIG 3309

static EVP_PKEY *fh_gen_key(const char *alg) {
    EVP_PKEY_CTX *ctx = EVP_PKEY_CTX_new_from_name(NULL, alg, NULL);
    if (ctx == NULL) return NULL;
    if (EVP_PKEY_keygen_init(ctx) <= 0) { EVP_PKEY_CTX_free(ctx); return NULL; }
    EVP_PKEY *pkey = NULL;
    if (EVP_PKEY_keygen(ctx, &pkey) <= 0) { EVP_PKEY_CTX_free(ctx); return NULL; }
    EVP_PKEY_CTX_free(ctx);
    return pkey;
}

int openship_pqc_mlkem768_keygen(uint8_t *pub, uint8_t *priv) {
    EVP_PKEY *pkey = fh_gen_key("ML-KEM-768");
    if (pkey == NULL) return 0;
    size_t publen = FH_MLKEM768_PUB;
    size_t privlen = FH_MLKEM768_PRIV;
    int ok = EVP_PKEY_get_raw_public_key(pkey, pub, &publen) > 0 && publen == FH_MLKEM768_PUB;
    if (ok) ok = EVP_PKEY_get_raw_private_key(pkey, priv, &privlen) > 0 && privlen == FH_MLKEM768_PRIV;
    EVP_PKEY_free(pkey);
    return ok ? 1 : 0;
}

int openship_pqc_mlkem768_encapsulate(const uint8_t *pub, uint8_t *ct, uint8_t *ss) {
    EVP_PKEY *pkey = EVP_PKEY_new_raw_public_key_ex(NULL, "ML-KEM-768", NULL, pub, FH_MLKEM768_PUB);
    if (pkey == NULL) return 0;
    EVP_PKEY_CTX *ctx = EVP_PKEY_CTX_new(pkey, NULL);
    if (ctx == NULL) { EVP_PKEY_free(pkey); return 0; }
    int ok = EVP_PKEY_encapsulate_init(ctx, NULL) > 0;
    size_t ctlen = FH_MLKEM768_CT;
    size_t sslen = FH_MLKEM768_SS;
    if (ok) ok = EVP_PKEY_encapsulate(ctx, ct, &ctlen, ss, &sslen) > 0;
    if (ok) ok = ctlen == FH_MLKEM768_CT && sslen == FH_MLKEM768_SS;
    EVP_PKEY_CTX_free(ctx);
    EVP_PKEY_free(pkey);
    return ok ? 1 : 0;
}

int openship_pqc_mlkem768_decapsulate(const uint8_t *priv, const uint8_t *ct, uint8_t *ss) {
    EVP_PKEY *pkey = EVP_PKEY_new_raw_private_key_ex(NULL, "ML-KEM-768", NULL, priv, FH_MLKEM768_PRIV);
    if (pkey == NULL) return 0;
    EVP_PKEY_CTX *ctx = EVP_PKEY_CTX_new(pkey, NULL);
    if (ctx == NULL) { EVP_PKEY_free(pkey); return 0; }
    int ok = EVP_PKEY_decapsulate_init(ctx, NULL) > 0;
    size_t sslen = FH_MLKEM768_SS;
    if (ok) ok = EVP_PKEY_decapsulate(ctx, ss, &sslen, ct, FH_MLKEM768_CT) > 0;
    if (ok) ok = sslen == FH_MLKEM768_SS;
    EVP_PKEY_CTX_free(ctx);
    EVP_PKEY_free(pkey);
    return ok ? 1 : 0;
}

int openship_pqc_mldsa65_keygen(uint8_t *pub, uint8_t *priv) {
    EVP_PKEY *pkey = fh_gen_key("ML-DSA-65");
    if (pkey == NULL) return 0;
    size_t publen = FH_MLDSA65_PUB;
    size_t privlen = FH_MLDSA65_PRIV;
    int ok = EVP_PKEY_get_raw_public_key(pkey, pub, &publen) > 0 && publen == FH_MLDSA65_PUB;
    if (ok) ok = EVP_PKEY_get_raw_private_key(pkey, priv, &privlen) > 0 && privlen == FH_MLDSA65_PRIV;
    EVP_PKEY_free(pkey);
    return ok ? 1 : 0;
}

int openship_pqc_mldsa65_sign(uint8_t *sig, const uint8_t *priv, const uint8_t *msg, size_t msglen) {
    EVP_PKEY *pkey = EVP_PKEY_new_raw_private_key_ex(NULL, "ML-DSA-65", NULL, priv, FH_MLDSA65_PRIV);
    if (pkey == NULL) return 0;
    EVP_PKEY_CTX *ctx = EVP_PKEY_CTX_new_from_pkey(NULL, pkey, NULL);
    EVP_SIGNATURE *sigalg = EVP_SIGNATURE_fetch(NULL, "ML-DSA-65", NULL);
    if (ctx == NULL || sigalg == NULL) {
        if (ctx != NULL) EVP_PKEY_CTX_free(ctx);
        if (sigalg != NULL) EVP_SIGNATURE_free(sigalg);
        EVP_PKEY_free(pkey);
        return 0;
    }
    int ok = EVP_PKEY_sign_message_init(ctx, sigalg, NULL) > 0;
    size_t siglen = FH_MLDSA65_SIG;
    if (ok) ok = EVP_PKEY_sign(ctx, sig, &siglen, msg, msglen) > 0;
    if (ok) ok = siglen == FH_MLDSA65_SIG;
    EVP_SIGNATURE_free(sigalg);
    EVP_PKEY_CTX_free(ctx);
    EVP_PKEY_free(pkey);
    return ok ? 1 : 0;
}

int openship_pqc_mldsa65_verify(const uint8_t *pub, const uint8_t *sig, const uint8_t *msg, size_t msglen) {
    EVP_PKEY *pkey = EVP_PKEY_new_raw_public_key_ex(NULL, "ML-DSA-65", NULL, pub, FH_MLDSA65_PUB);
    if (pkey == NULL) return 0;
    EVP_PKEY_CTX *ctx = EVP_PKEY_CTX_new_from_pkey(NULL, pkey, NULL);
    EVP_SIGNATURE *sigalg = EVP_SIGNATURE_fetch(NULL, "ML-DSA-65", NULL);
    if (ctx == NULL || sigalg == NULL) {
        if (ctx != NULL) EVP_PKEY_CTX_free(ctx);
        if (sigalg != NULL) EVP_SIGNATURE_free(sigalg);
        EVP_PKEY_free(pkey);
        return 0;
    }
    int ok = EVP_PKEY_verify_message_init(ctx, sigalg, NULL) > 0;
    if (ok) ok = EVP_PKEY_verify(ctx, sig, FH_MLDSA65_SIG, msg, msglen) == 1;
    EVP_SIGNATURE_free(sigalg);
    EVP_PKEY_CTX_free(ctx);
    EVP_PKEY_free(pkey);
    return ok ? 1 : 0;
}
